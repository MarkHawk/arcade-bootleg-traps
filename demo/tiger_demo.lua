-- demo/tiger_demo.lua: Tiger Heli demos for demo/tigerhb1_pair.sh and demo/tigerh_pair.sh. Holds addresses and
-- scripted inputs only, no ROM bytes. Run through scripts/mame.sh; each run is one side of a pair, with identical
-- scripted inputs on both sides.
--   TD_MODE  b1dev    tigerhb1 with a read tap that models the device the routine at $0F9C seems to want
--                     (INFERRED from the code, not from a real board; see below)
--            b1stub   tigerhb1 as MAME has it (the driver's own stub answers $E803)
--            natural  tigerhj, MCU replies as MAME's MCU gives them
--            forcedc  tigerhj, the three data replies of the start-of-game round trip XOR 1 (FORCED, read tap)
--   TD_LIVES=1  lives poked to 3 whenever below 2 (POKED; used in the tigerhb1 pair so play lasts long enough to
--               reach 16 life starts; the rest is natural)
--   TD_SNAPS  "from-to/step,..." frames (since boot) at which to snapshot; each is logged as
--             "SNAP nnnn seq fFRAME t=EMU_SECONDS c1ea=XX c22b=XX" (the format konami/gif_pair.py reads)
--   TD_FRAMES frames to run, TD_LOG log file path
-- Inputs are timed from the boot frame: coin at 600, 1P start at 660, then fire, left, right, up on fixed cycles.
-- The device tap (b1dev): $E803 reads back the last byte written, XOR 1 while "flip" is set; flip starts set and
-- toggles on every second write to I/O port $0E. It applies only while the Z80 is inside the routine ($0F9C-$0FD0).
-- Nothing else about the real board is claimed.
if TD then TD.bf = 0; return end   -- MAME re-runs this script on a soft reset: keep the first copy's state
TD = {frame = 0, bf = 0, nsnap = 0, KEEP = {}}   -- global, so MAME's Lua does not collect the taps and frame hook
local mode = os.getenv("TD_MODE") or "natural"
local main = manager.machine.devices[":maincpu"]
local mm = main.spaces["program"]
local logf = io.open(os.getenv("TD_LOG") or "demo/out/tiger.log", "w")
local function log(s) logf:write(string.format("[f%06d] %s\n", TD.frame, s)); logf:flush() end
local function pc() return main.state["PC"].value end
local KEEP = TD.KEEP

-- which ROM set loaded (CRC32 only, no bytes), so a fallback or wrong set shows in the log
local crctab = {}
for i = 0, 255 do local c = i; for _ = 1, 8 do c = (c & 1) ~= 0 and (0xEDB88320 ~ (c >> 1)) or (c >> 1) end; crctab[i] = c end
local function crc(region, a, n)
  local c = 0xFFFFFFFF
  for i = a, a + n - 1 do c = crctab[(c ~ region:read_u8(i)) & 0xFF] ~ (c >> 8) end
  return c ~ 0xFFFFFFFF
end

if mode == "b1dev" then
  local lastw, flip, strobes = 0, 1, 0
  KEEP.io = main.spaces["io"]:install_write_tap(0x0E, 0x0E, "q7lo", function() strobes = strobes + 1; if strobes % 2 == 0 then flip = flip ~ 1 end end)
  KEEP.lw = mm:install_write_tap(0xE803, 0xE803, "lw", function(o, d) lastw = d end)
  KEEP.lr = mm:install_read_tap(0xE803, 0xE803, "lr", function(o, d)
    local p = pc(); if p >= 0x0F9C and p <= 0x0FD0 then return lastw ~ flip end end)
elseif mode == "forcedc" then
  local nread = 0
  KEEP.r = mm:install_read_tap(0xE803, 0xE803, "fc", function(o, d)
    if pc() == 0x10F2 then
      nread = nread + 1
      if nread >= 3 and nread <= 5 then log(string.format("E803 read #%d natural %02X FORCED %02X", nread, d, d ~ 1)); return d ~ 1 end
    end
  end)
end

local want = {}
for spec in string.gmatch(os.getenv("TD_SNAPS") or "", "[^,]+") do
  local a, b, s = spec:match("(%d+)-(%d+)/(%d+)")
  for f = tonumber(a), tonumber(b), tonumber(s) do want[f] = true end
end
local held = {}
local function set(port, field, on)
  local k = port .. "/" .. field
  if held[k] ~= on then manager.machine.ioport.ports[port].fields[field]:set_value(on and 1 or 0); held[k] = on end
end
local lastc1ea = -1
local nframes = tonumber(os.getenv("TD_FRAMES") or "1000")
KEEP.fn = emu.add_machine_frame_notifier(function()
  TD.frame = TD.frame + 1; TD.bf = TD.bf + 1
  local f = TD.bf
  if TD.frame == 1 then
    local m = manager.machine.memory.regions[":maincpu"]
    log(string.format("set %s mode %s CRC32 of main CPU region: %08x %08x %08x", emu.romname(), mode, crc(m, 0, 0x4000), crc(m, 0x4000, 0x4000), crc(m, 0x8000, 0x4000)))
  end
  set(":IN1", "Coin 1", f % 3000 >= 600 and f % 3000 < 606)
  set(":IN1", "1 Player Start", f % 3000 >= 660 and f % 3000 < 666)
  if f > 700 then
    set(":IN1", "P1 Button 1", (f // 7) % 2 == 0)
    set(":IN0", "P1 Left", (f // 90) % 4 == 1)
    set(":IN0", "P1 Right", (f // 90) % 4 == 3)
    set(":IN0", "P1 Up", (f // 50) % 3 == 0)
  end
  if os.getenv("TD_LIVES") == "1" and mm:read_u8(0xC22A) < 2 then mm:write_u8(0xC22A, 3) end   -- POKED
  local c1ea = mm:read_u8(0xC1EA)
  if c1ea ~= lastc1ea then lastc1ea = c1ea; log(string.format("C1EA (tigerhb1 failure count x2) = %02X, pc=%04X", c1ea, pc())) end
  if want[TD.frame] then
    log(string.format("SNAP %04d seq f%d t=%.2f c1ea=%02X c22b=%02X", TD.nsnap, TD.frame, manager.machine.time:as_double(), c1ea, mm:read_u8(0xC22B)))
    TD.nsnap = TD.nsnap + 1
    manager.machine.video:snapshot()
  end
  if TD.frame >= nframes then log(string.format("end, final pc=%04X", pc())); manager.machine:exit() end
end)
