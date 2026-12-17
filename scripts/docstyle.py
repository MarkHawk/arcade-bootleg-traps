"""Check the documentation against docs/STYLE.md.

Run from the repo root: python3 scripts/docstyle.py

Standard library only. Nothing is fetched. Every problem is printed as
"file:line: problem", and the exit status is 1 if there is any.

What it checks:
- every page in docs/ is listed under "Page types" in docs/STYLE.md (game, research or general);
- the back link to the README under the title of every page in docs/;
- game pages: the title line, "In short" first, the template sections present and in order, and no
  other name for them; research articles: "In short" first, then "Prior art and sources checked"
  with "Caveats" after it;
- the first image (the main GIF or still) sits in "In short";
- images use <img> with a width of 720 (own line) or 360 (table cell), unless excepted;
- every image, or table of images, is followed by an italic caption;
- US spellings from a short, conservative list, and "programme" for code (quoted text, code and
  URLs are skipped);
- relative links, image sources and heading anchors resolve.

Page types and exceptions are read from docs/STYLE.md ("Page types" and "Legitimate exceptions"), so
they are defined once, there.
"""
import re
import sys
from pathlib import Path

STYLE = Path('docs/STYLE.md')

GAME_SECTIONS = ['In short', 'The bootlegs', 'In MAME', 'Rerun', 'Prior art and sources checked', 'Caveats']
ALIASES = {'The bootleg': 'The bootlegs'}
WRONG_NAMES = {
    'Tests in MAME': 'In MAME', 'Demonstration (MAME 0.285)': 'In MAME', 'Demonstrations': 'In MAME',
    'Try it in MAME': 'In MAME or Rerun', 'Try it': 'Rerun', 'Limits': 'Caveats', 'Prior art': 'Prior art and sources checked',
}
BACK_LINK = '[Back to the README](../README.md)'
GAME_TITLE = re.compile(r'^# .+ \(.+, \d{4}(–\d{2,4})?\) – \S')
WIDTHS_OWN_LINE = {'720', '360'}
WIDTH_TABLE = '360'

# Conservative: only words whose UK form is the clear norm in this repo.
US_WORDS = {
    'color': 'colour', 'colors': 'colours', 'colored': 'coloured', 'coloring': 'colouring',
    'behavior': 'behaviour', 'behaviors': 'behaviours', 'favorite': 'favourite', 'honor': 'honour',
    'center': 'centre', 'centers': 'centres', 'centered': 'centred', 'gray': 'grey',
    'labeled': 'labelled', 'labeling': 'labelling', 'modeled': 'modelled', 'modeling': 'modelling',
    'traveled': 'travelled', 'traveling': 'travelling', 'catalog': 'catalogue', 'artifact': 'artefact',
    'artifacts': 'artefacts', 'neighbor': 'neighbour', 'neighbors': 'neighbours', 'analyze': 'analyse',
    'analyzed': 'analysed', 'dialog': 'dialogue', 'programme': 'program (for code)',
}
US_RE = re.compile(r'\b(' + '|'.join(sorted(US_WORDS, key=len, reverse=True)) + r')\b', re.I)

problems = []


def report(path, line, msg):
    problems.append(f'{path}:{line}: {msg}')


def slug(h):
    h = re.sub(r'`', '', h.strip().lower())
    h = re.sub(r'[^\w\- ]', '', h, flags=re.UNICODE)
    return h.replace(' ', '-')


def clean_lines(text):
    """The page's lines with fenced code and HTML comments blanked, so line numbers hold."""
    out, in_fence, in_comment = [], False, False
    for line in text.split('\n'):
        if line.lstrip().startswith('```'):
            in_fence = not in_fence
            out.append('')
            continue
        if in_fence:
            out.append('')
            continue
        res = ''
        i = 0
        while i < len(line):
            if in_comment:
                j = line.find('-->', i)
                if j < 0:
                    i = len(line)
                else:
                    in_comment, i = False, j + 3
            else:
                j = line.find('<!--', i)
                if j < 0:
                    res += line[i:]
                    i = len(line)
                else:
                    res += line[i:j]
                    in_comment, i = True, j + 4
        out.append(res)
    return out


def no_code(line):
    return re.sub(r'`[^`\n]*`', '', line)


def table_rows(lines, heading):
    """Rows (lists of cells) of the first table after a '## heading' line in STYLE.md."""
    rows, inside, seen_table = [], False, False
    for line in lines:
        if line.startswith('## '):
            if inside:
                break
            inside = line[3:].strip() == heading
            continue
        if not inside:
            continue
        if line.startswith('|'):
            seen_table = True
            cells = [c.strip() for c in line.strip().strip('|').split('|')]
            if cells and not set(cells[0]) <= set('-: ') and cells[0] != 'Page':
                rows.append(cells)
        elif seen_table:
            break
    return rows


def read_style():
    lines = clean_lines(STYLE.read_text())
    types, exceptions = {}, {}
    for cells in table_rows(lines, 'Page types'):
        types[cells[0].strip('`')] = cells[1].strip().lower()
    for cells in table_rows(lines, 'Legitimate exceptions'):
        exceptions.setdefault(cells[0].strip('`'), set()).add(cells[1].strip('`').strip())
    if not types:
        report(STYLE, 1, 'no "Page types" table found')
    return types, exceptions


def headings(lines):
    out = []
    for i, line in enumerate(lines, 1):
        m = re.match(r'(#{1,6})\s+(.*)', line)
        if m:
            out.append((i, len(m.group(1)), m.group(2).strip()))
    return out


def anchors_of(path, cache={}):
    if path not in cache:
        cache[path] = {slug(h) for _, _, h in headings(clean_lines(Path(path).read_text()))}
    return cache[path]


def section_range(heads, name, total):
    """(start, end) line numbers of the H2 section called name, or None."""
    h2 = [(n, t) for n, lvl, t in heads if lvl == 2]
    for k, (n, t) in enumerate(h2):
        if t == name:
            end = h2[k + 1][0] if k + 1 < len(h2) else total + 1
            return n, end
    return None


def check_back_link(path, lines):
    idx = next((i for i, l in enumerate(lines) if l.startswith('# ')), None)
    if idx is None:
        report(path, 1, 'no title line ("# ...")')
        return
    nxt = next((i for i in range(idx + 1, len(lines)) if lines[i].strip()), None)
    if nxt is None or lines[nxt].strip() != BACK_LINK:
        report(path, (nxt or idx) + 1, f'the line under the title must be {BACK_LINK}')


def check_sections(path, heads, kind, excepted):
    h2 = [(n, t) for n, lvl, t in heads if lvl == 2]
    for n, t in h2:
        if t in WRONG_NAMES:
            report(path, n, f'section "{t}": use "{WRONG_NAMES[t]}" (STYLE.md)')
    if not h2 or h2[0][1] != 'In short':
        report(path, h2[0][0] if h2 else 1, 'the first section must be "## In short"')
    names = [(n, ALIASES.get(t, t)) for n, t in h2]
    if kind == 'game':
        title = next(((n, t) for n, lvl, t in heads if lvl == 1), None)
        if title and not GAME_TITLE.match('# ' + title[1]):
            report(path, title[0], 'title must read "# Game (Maker, Year) – tagline"')
        found = []
        for want in GAME_SECTIONS:
            hits = [n for n, t in names if t == want]
            if not hits:
                if f'no-section: {want}' not in excepted:
                    report(path, 1, f'missing section "## {want}" (or add it to Legitimate exceptions in STYLE.md)')
                continue
            if f'no-section: {want}' in excepted:
                report(path, hits[0], f'section "## {want}" is present but listed as an exception in STYLE.md')
            found.append((hits[0], want))
        for (a, wa), (b, wb) in zip(found, found[1:]):
            if b < a:
                report(path, b, f'"## {wb}" must come after "## {wa}"')
        rerun = next((n for n, t in names if t == 'Rerun'), None)
        if rerun:
            for n, t in names:
                if n > rerun and t not in ('Prior art and sources checked', 'Caveats'):
                    report(path, n, f'"## {t}" comes after Rerun; only Prior art and Caveats may')
    elif kind == 'research':
        prior = next((n for n, t in names if t == 'Prior art and sources checked'), None)
        cav = next((n for n, t in names if t == 'Caveats'), None)
        rerun = next((n for n, t in names if t == 'Rerun'), None)
        if prior is None:
            report(path, 1, 'missing section "## Prior art and sources checked"')
        if prior and cav and cav < prior:
            report(path, cav, '"## Caveats" must come after "## Prior art and sources checked"')
        if prior and rerun and rerun > prior:
            report(path, rerun, '"## Rerun" must come before "## Prior art and sources checked"')


IMG_TAG = re.compile(r'<img\b[^>]*>')
MD_IMG = re.compile(r'!\[[^\]]*\]\(([^)\s]+)[^)]*\)')


def check_images(path, lines, heads, kind, excepted):
    images = []  # (line, src, is_gif)
    total = len(lines)
    i = 0
    while i < total:
        line = no_code(lines[i])
        if not (IMG_TAG.search(line) or MD_IMG.search(line)):
            i += 1
            continue
        in_table = line.lstrip().startswith('|')
        start = i
        if in_table:
            while start > 0 and lines[start - 1].lstrip().startswith('|'):
                start -= 1
            end = i
            while end + 1 < total and lines[end + 1].lstrip().startswith('|'):
                end += 1
        else:
            end = i
        for j in range(start, end + 1):
            l = no_code(lines[j])
            for m in MD_IMG.finditer(l):
                report(path, j + 1, f'image {m.group(1)} uses Markdown syntax: use <img src="..." width="..." alt="...">')
                images.append((j + 1, m.group(1)))
            for m in IMG_TAG.finditer(l):
                tag = m.group(0)
                src = re.search(r'src="([^"]+)"', tag)
                src = src.group(1) if src else ''
                images.append((j + 1, src))
                w = re.search(r'width="(\d+)"', tag)
                name = src.rsplit('/', 1)[-1]
                if not re.search(r'alt="[^"]+"', tag):
                    report(path, j + 1, f'image {name} has no alt text')
                if not w:
                    report(path, j + 1, f'image {name} has no width')
                    continue
                w = w.group(1)
                if f'width: {name} {w}' in excepted:
                    continue
                if in_table and w != WIDTH_TABLE:
                    report(path, j + 1, f'image {name} in a table is {w} wide: use {WIDTH_TABLE}')
                elif not in_table and w not in WIDTHS_OWN_LINE:
                    report(path, j + 1, f'image {name} is {w} wide: use 720 or 360, or list it in Legitimate exceptions')
        # caption: one blank line, then an italic paragraph
        k = end + 1
        if k >= total or lines[k].strip() or k + 1 >= total:
            report(path, end + 1, 'image needs a blank line and then an italic caption')
        else:
            cap = lines[k + 1]
            if not (cap.startswith('*') and not cap.startswith('**')):
                report(path, k + 2, 'image needs an italic caption ("*...*") after one blank line')
            else:
                last = k + 1
                while last + 1 < total and lines[last + 1].strip():
                    last += 1
                if not lines[last].rstrip().endswith('*'):
                    report(path, last + 1, 'caption must end with "*" (one italic paragraph)')
        i = end + 1
    if kind in ('game', 'research') and images:
        rng = section_range(heads, 'In short', total)
        first = images[0]
        if not rng or not (rng[0] <= first[0] < rng[1]):
            report(path, first[0], f'the first image ({first[1].rsplit("/", 1)[-1]}) must sit in "## In short"')


def check_spelling(path, lines):
    open_quote = False  # a quotation that runs on from the line before
    for i, line in enumerate(lines, 1):
        if not line.strip():
            open_quote = False
        l = no_code(line)
        l = re.sub(r'\]\([^)]*\)', ']', l)
        l = re.sub(r'(?:src|href)="[^"]*"', '', l)
        l = re.sub(r'https?://\S+', '', l)
        if open_quote:
            q = l.find('"')
            l, open_quote = ('', True) if q < 0 else (l[q + 1:], False)
        l = re.sub(r'"[^"\n]*"|“[^”\n]*”', '', l)
        if '"' in l:  # an unmatched opening quote: skip to the end of the line
            l, open_quote = l[:l.index('"')], True
        for m in US_RE.finditer(l):
            word = m.group(1)
            what = 'terminology' if word.lower() == 'programme' else 'US spelling'
            report(path, i, f'{what} "{word}": use "{US_WORDS[word.lower()]}"')


NO_LINK = re.compile(r'(?:https?://|www\.)(?:[\w-]+\.)*robotron-2084\.co\.uk', re.I)


def check_links(path, lines):
    for i, raw in enumerate(lines, 1):
        if NO_LINK.search(raw):
            report(path, i, 'link or URL to robotron-2084.co.uk: credit it as plain text (CLAUDE.md)')
        l = no_code(raw)
        targets = (re.findall(r'\]\(((?:[^()\s]|\([^()\s]*\))+)(?:\s+"[^"]*")?\)', l)
                   + re.findall(r'(?:src|href)="([^"]+)"', l))
        for tg in targets:
            if re.match(r'[a-z]+:', tg):
                continue
            pth, _, frag = tg.partition('#')
            dest = (path.parent / pth) if pth else path
            if pth and not dest.exists():
                report(path, i, f'link target not found: {tg}')
                continue
            if frag and dest.suffix == '.md' and frag not in anchors_of(dest) and slug(frag) not in anchors_of(dest):
                report(path, i, f'anchor not found: {tg}')


def main():
    if not STYLE.exists():
        print('run from the repo root: docs/STYLE.md not found')
        return 2
    types, exceptions = read_style()
    files = [Path('README.md')] + sorted(p for p in Path('docs').glob('*.md') if not p.name.startswith('_'))
    for path in files:
        key = str(path)
        kind = types.get(key)
        if kind is None:
            report(path, 1, 'page not listed under "Page types" in docs/STYLE.md')
            kind = 'general'
        lines = clean_lines(path.read_text())
        heads = headings(lines)
        excepted = exceptions.get(key, set())
        if path.parent.name == 'docs':
            check_back_link(path, lines)
        if kind in ('game', 'research'):
            check_sections(path, heads, kind, excepted)
        check_images(path, lines, heads, kind, excepted)
        check_spelling(path, lines)
        check_links(path, lines)
    for key in types:
        if not Path(key).exists():
            report(STYLE, 1, f'"Page types" lists {key}, which does not exist')
    for p in problems:
        print(p)
    print(f'{len(files)} pages checked; {len(problems)} problems')
    return 1 if problems else 0


if __name__ == '__main__':
    sys.exit(main())
