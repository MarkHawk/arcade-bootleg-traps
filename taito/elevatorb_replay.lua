-- elevatorb_replay.lua: replay the natural run in which the Elevator Action bootleg garbled its own graphics, for
-- taito/demo_elevator.sh. Nothing poked (except EA_REPAIR, below), ROMs unedited.
--
-- The bootleg (`elevatorb`) made its running ROM sum's pointer ($85C1) never reset, so the IRQ routine at $6500 reads
-- one byte a frame through all 64 KB, a lap every 65,536 frames. In $D400-$D4FF 64 of those reads hit mirrors of
-- EXRHR, the port through which the Z80 reads graphics ROM, and each read advances the graphics-ROM pointer. The game
-- fills its 12 KB of character RAM by reading EXRHR 12,288 times ($265C-$2673 or $2676-$268A), with interrupts on. A
-- sum read during that copy makes every later byte of the copy land one place out.
--
-- Play: the run that found it. Attract spells of random length (no input) alternate with short games by a
-- random-input bot (coin, start, random stick and buttons). EA_SEED seeds the choices (math.random); every input is
-- timed on the frame count from power-on. Same seed, same MAME version and same ROMs give the same run.
-- Checks every character-RAM copy when it ends against the graphics ROM it was copied from (character RAM is
-- write-only on the CPU bus; it is read through MAME's :characterram share). Bytes other code wrote during the copy
-- are left out (the game edits character RAM itself).
-- From the copy that ends on EA_HIT, every frame: tiles on screen drawn from a character holding a wrongly copied byte
-- (enabled layers, cells inside the visible area after scroll; cover by another layer not checked) and sprites drawn
-- from such a pattern. Layout from MAME's taitosj_v.cpp. Stops 120 frames after the next copy that ends correct, or
-- at EA_HIT + 20,000.
-- EA_REPAIR=1: at the hit, rewrite the wrongly copied bytes from the graphics ROM (the comparison side, "repaired by
-- poke"). EA_SNAPFROM, EA_SNAPTO, EA_STEP: "SNAP nnnn seq fF" snapshots for scripts/gif_pair.py.
package.path = "taito/?.lua;" .. package.path
local L = require("elevator_lib")
if L.rerun() then return end
local env = function(k, d) return tonumber(os.getenv(k) or "") or d end
local seed, RHIT = env("EA_SEED", 1796013157), env("EA_HIT", 513082)
local SF, ST, STEP = env("EA_SNAPFROM", RHIT - 300), env("EA_SNAPTO", RHIT + 1500), env("EA_STEP", 6)
local REPAIR = os.getenv("EA_REPAIR") ~= nil
math.randomseed(seed)
L.log(string.format("replay: seed %d, hit frame %d%s", seed, RHIT, REPAIR and ", REPAIR at the hit (comparison side)" or ""))
local cram = manager.machine.memory.shares[":characterram"]
local gfx = manager.machine.memory.regions[":gfx"]

-- graphics pointer ($D509/$D50A), copy detection, other writers
local gptr, copying, copyfr, copystart, ncopy, sumhits, copyf0 = 0, false, -1, 0, 0, 0, -1
local other = {}
L.KEEP.gp = L.mm:install_write_tap(0xD500, 0xD5FF, "gp", function(off, data)
  local r = off & 0x0F
  if r == 9 then gptr = (gptr & 0xFF00) | data elseif r == 10 then gptr = (gptr & 0x00FF) | (data << 8) end
end)
L.KEEP.ex = L.mm:install_read_tap(0xD400, 0xD4FF, "ex", function(off, data)
  if (off & 0x0C) ~= 4 then return end
  local pc = L.main.state["PC"].value
  if pc >= 0x2660 and pc <= 0x268C then
    if not copying then copying = true; copystart = gptr; other = {}; copyf0 = L.frame end
    copyfr = L.frame
  elseif pc >= 0x6506 and pc <= 0x6509 then
    if copying then sumhits = sumhits + 1; L.log(string.format("SUM read EXRHR $%04X DURING A COPY", off)) end
  end
  gptr = (gptr + 1) & 0xFFFF
end)
L.KEEP.cw = L.mm:install_write_tap(0x9000, 0xBFFF, "cw", function(off, data)
  if copying then
    local pc = L.main.state["PC"].value
    if not (pc >= 0x2660 and pc <= 0x268C) then other[off - 0x9000] = true end
  end
end)

-- the bot (unchanged from the run that found the hit: the same random calls in the same order)
local mode, until_f, game_f0 = "attract", 0, 0
local function new_attract() mode = "attract"; until_f = L.frame + math.random(3000, 30000) end
local function new_game() mode = "game"; game_f0 = L.frame; until_f = L.frame + 20000 end
new_attract()
local stick, held_until = 0, 0
local function inputs(f)
  local g = L.mm:read_u8(0x80AC)
  if mode == "attract" then
    if f >= until_f then new_game() end
  else
    local t = f - game_f0
    L.set_input(":IN2", "Coin 1", t >= 10 and t < 16)
    L.set_input(":IN2", "1 Player Start", t >= 70 and t < 76)
    if f >= held_until then stick = math.random(0, 5); held_until = f + math.random(4, 40) end
    local on = t > 120
    L.set_input(":IN0", "P1 Left", on and stick == 1)
    L.set_input(":IN0", "P1 Right", on and stick == 2)
    L.set_input(":IN0", "P1 Up", on and stick == 3)
    L.set_input(":IN0", "P1 Down", on and stick == 4)
    L.set_input(":IN0", "P1 Button 1", on and math.random() < 0.15)
    L.set_input(":IN0", "P1 Button 2", on and math.random() < 0.05)
    if (t > 600 and g == 0x08) or f >= until_f then
      for _, n in ipairs({"P1 Left", "P1 Right", "P1 Up", "P1 Down", "P1 Button 1", "P1 Button 2"}) do L.set_input(":IN0", n, false) end
      new_attract()
    end
  end
end

local function check_copy()
  local bad = 0
  for i = 0, 0x2FFF do
    if not other[i] and cram:read_u8(i) ~= gfx:read_u8((copystart + i) & 0x7FFF) then bad = bad + 1 end
  end
  return bad
end

-- damage counting from the hit
local wrong, hitcopy, flipwarn = nil, -1, false
local sh = manager.machine.memory.shares
local vram = {sh[":videoram_1"], sh[":videoram_2"], sh[":videoram_3"]}
local spr, colsc, scr, cbank, vmode = sh[":spriteram"], sh[":colscrolly"], sh[":scroll"], sh[":colorbank"], sh[":video_mode"]
local function count_damage()
  local ch, sp, left = {}, {}, 0
  for o, v in pairs(wrong) do
    if cram:read_u8(o) == v then
      left = left + 1
      local bank = o >= 0x1800 and 1 or 0
      local r = (o % 0x1800) & 0x7FF            -- bitplanes $800 apart; a character is 8 bytes, a sprite 32
      ch[bank * 256 + (r >> 3)] = true; sp[bank * 64 + (r >> 5)] = true
    else wrong[o] = nil end
  end
  if left == 0 then return 0, 0, 0 end
  local vm, cb0, cb1 = vmode:read_u8(0), cbank:read_u8(0), cbank:read_u8(1)
  if (vm & 3) ~= 0 and not flipwarn then flipwarn = true; L.log("WARNING: screen flip set; counts assume no flip") end
  local lbank = {(cb0 & 0x08) ~= 0 and 1 or 0, (cb0 & 0x80) ~= 0 and 1 or 0, (cb1 & 0x08) ~= 0 and 1 or 0}
  local tiles, sprites = 0, 0
  for w = 0, 2 do
    if (vm & (0x10 << w)) ~= 0 then
      local vs, base = scr:read_u8(2 * w + 1), lbank[w + 1] * 256
      for cx = 0, 31 do
        local sy = -colsc:read_u8(32 * w + cx) - vs
        for cy = 0, 31 do
          local y = (8 * cy + sy) % 256
          if (y - 240) % 256 > 24 and ch[base + vram[w + 1]:read_u8(cy * 32 + cx)] then tiles = tiles + 1 end
        end
      end
    end
  end
  if (vm & 0x80) ~= 0 then
    local page = (vm & 0x04) ~= 0 and 0x80 or 0
    for which = 0, 31 do
      if which < 0x10 or which > 0x17 then
        local o = page + which * 4
        local sx, sy = (spr:read_u8(o) - 1) & 0xFF, (240 - spr:read_u8(o + 1)) & 0xFF
        local code = spr:read_u8(o + 3)
        if sy < 240 and sp[((code & 0x40) ~= 0 and 64 or 0) + (code & 0x3F)] and sy + 15 >= 16
          and ((sx <= 254 and sx + 15 >= 3) or sx - 256 + 15 >= 3) then sprites = sprites + 1 end
      end
    end
  end
  return tiles, sprites, left
end
local pk = {t = 0, tf = 0, s = 0, sf = 0, n1 = 0, a = -1, z = -1, s4 = 0, s4a = -1, s4z = -1}

local endf, ns = RHIT + 20000, 0
L.KEEP.stop = emu.add_machine_stop_notifier(function() L.log(string.format("STOPPED at frame %d (hit frame %d)", L.frame, RHIT)) end)
L.every_frame(function()
  local f = L.frame
  inputs(f)
  if f >= SF and f <= ST and (f - SF) % STEP == 0 then
    manager.machine.video:snapshot(); L.log(string.format("SNAP %04d seq f%d", ns, f)); ns = ns + 1
  end
  if copying and f - copyfr >= 2 then
    copying = false; ncopy = ncopy + 1
    local bad = check_copy()
    if wrong and ncopy > hitcopy and endf == RHIT + 20000 then
      L.log(string.format("NEXT COPY %d (graphics ROM $%04X): frames %d-%d, %d bytes differ%s", ncopy, copystart, copyf0, f, bad,
        bad == 0 and ": REPAIRING COPY" or ""))
      if bad == 0 then endf = math.min(f + 120, RHIT + 20000) end
    end
    if f == RHIT and bad > 0 then
      wrong, hitcopy = {}, ncopy
      local nc, nsp, nw = {}, {}, 0
      for i = 0, 0x2FFF do
        if not other[i] then
          local v = cram:read_u8(i)
          if v ~= gfx:read_u8((copystart + i) & 0x7FFF) then
            wrong[i] = v; nw = nw + 1
            local bank = i >= 0x1800 and 1 or 0; local r = (i % 0x1800) & 0x7FF
            nc[bank * 256 + (r >> 3)] = true; nsp[bank * 64 + (r >> 5)] = true
          end
        end
      end
      local cnt = function(t) local n = 0; for _ in pairs(t) do n = n + 1 end; return n end
      L.log(string.format("CORRUPTION: copy %d from graphics ROM $%04X ended at frame %d, %d of 12,288 bytes differ; sum reads during copies %d",
        ncopy, copystart, f, nw, sumhits))
      L.log(string.format("HIT DAMAGE: corrupted characters %d of 512, sprite patterns %d of 128", cnt(nc), cnt(nsp)))
      if REPAIR then
        local n = 0
        for i, _ in pairs(wrong) do L.mm:write_u8(0x9000 + i, gfx:read_u8((copystart + i) & 0x7FFF)); n = n + 1 end
        L.log(string.format("REPAIR (comparison side only): %d character RAM bytes rewritten from the graphics ROM", n))
      end
    elseif bad > 0 then
      L.log(string.format("copy %d ended at frame %d with %d bytes differing (not the expected hit)", ncopy, f, bad))
    end
  end
  if wrong then
    local t, s = count_damage()
    if t > pk.t then pk.t, pk.tf = t, f end
    if s > pk.s then pk.s, pk.sf = s, f end
    if t > 0 then pk.n1 = pk.n1 + 1; if pk.a < 0 then pk.a = f end; pk.z = f end
    if s >= 4 then pk.s4 = pk.s4 + 1; if pk.s4a < 0 then pk.s4a = f end; pk.s4z = f end
  end
  if f >= endf then
    if wrong then
      L.log(string.format("DAMAGE: tiles from a corrupted character on %d frames (%d-%d), peak %d at frame %d", pk.n1, pk.a, pk.z, pk.t, pk.tf))
      L.log(string.format("DAMAGE: 4 or more sprites from a corrupted pattern on %d frames (%d-%d), peak %d sprites at frame %d", pk.s4, pk.s4a, pk.s4z, pk.s, pk.sf))
    end
    manager.machine:exit()
  end
end)
L.run(2 ^ 40)
