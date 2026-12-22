"""Check relative links and heading anchors in README.md and docs/*.md.

Run from the repo root: python3 scripts/linkcheck.py

External links are never fetched. tcrf.net links are listed as "not checked,
by request" (The Cutting Room Floor doesn't permit automated access; see CLAUDE.md).
Any link or URL to robotron-2084.co.uk is a failure: the owner asked not to be
linked or fetched, to save bandwidth; it is credited as plain text (CLAUDE.md).
"""
import re
from pathlib import Path
from urllib.parse import urlparse


def slug(h):
    h = re.sub(r'`', '', h.strip().lower())
    h = re.sub(r'[^\w\- ]', '', h, flags=re.UNICODE)
    return h.replace(' ', '-')


def anchors(path):
    out = set()
    for line in Path(path).read_text().split('\n'):
        m = re.match(r'#{1,6}\s+(.*)', line)
        if m:
            out.add(slug(m.group(1)))
    return out


NO_LINK = re.compile(r'(?:https?://|www\.)(?:[\w-]+\.)*robotron-2084\.co\.uk', re.I)


def is_tcrf(url):
    host = (urlparse(url).hostname or '').lower()
    return host == 'tcrf.net' or host.endswith('.tcrf.net')


files = [Path('README.md')] + sorted(Path('docs').glob('*.md'))
bad = n = 0
tcrf, other = set(), set()
for f in files:
    t = f.read_text()
    for i, line in enumerate(t.split('\n'), 1):
        if NO_LINK.search(line):
            print('LINK TO robotron-2084.co.uk (credit as plain text, see CLAUDE.md):', f'{f}:{i}')
            bad += 1
    # Links inside code fences and inline code are examples, not links.
    t = re.sub(r'```.*?```', '', t, flags=re.S)
    t = re.sub(r'`[^`\n]*`', '', t)
    targets = (re.findall(r'\]\(((?:[^()\s]|\([^()\s]*\))+)(?:\s+"[^"]*")?\)', t)
               + re.findall(r'(?:src|href)="([^"]+)"', t))
    for tg in targets:
        n += 1
        if tg.startswith('http'):
            (tcrf if is_tcrf(tg) else other).add(tg)
            continue
        pth, _, frag = tg.partition('#')
        dest = (f.parent / pth) if pth else f
        if pth and not dest.exists():
            print('MISSING FILE', f, '->', tg)
            bad += 1
            continue
        if frag and dest.suffix == '.md' and frag not in anchors(dest) and slug(frag) not in anchors(dest):
            print('MISSING ANCHOR', f, '->', tg)
            bad += 1

print(f'{n} link targets seen; {bad} link problems')
print(f'{len(other)} other external links: not fetched (this tool only checks relative links)')
print(f'{len(tcrf)} tcrf.net links: not checked, by request')
for u in sorted(tcrf):
    print('  not checked, by request:', u)
