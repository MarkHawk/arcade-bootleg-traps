-- elevator_lib.lua: shared by taito/elevator_trap.lua and taito/elevatorb_replay.lua (taito/demo_elevator.sh).
--   package.path = "taito/?.lua;" .. package.path; local L = require("elevator_lib")
-- MAME runs the autoboot script again on every soft reset, in the same Lua state (require returns this cached table),
-- and the genuine `elevator` takes one watchdog reset at start-up in MAME (MAME Testers 07399). So each script starts
--   if L.rerun() then return end
-- which logs the reset and lets the first copy carry on. Inputs in elevator_trap.lua are timed on L.bf, the frames
-- since the last reset; L.frame counts from power-on. Every log line is printed with "[lua]" (the demo keeps those),
-- and at frame 1 the CRC of each loaded 4 KB of the main CPU region is logged, so an edited or wrong ROM is visible.
local L = {}
L.runs, L.resets, L.frame, L.bf, L.KEEP = 0, 0, 0, 0, {}
function L.log(msg)
  print(string.format("[lua] [f%06d] %s", L.frame, msg))
end
function L.rerun()
  L.runs = L.runs + 1
  if L.runs > 1 then
    L.bf = 0; L.resets = L.resets + 1
    L.log(string.format("SOFT RESET seen (script start #%d) at emu time %.3f", L.runs, manager.machine.time:as_double()))
    return true
  end
  return false
end
L.main = manager.machine.devices[":maincpu"]
L.mm = L.main.spaces["program"]
L.mcu = manager.machine.devices[":bmcu:mcu"]          -- nil on the bootleg (no MCU device)
L.um = L.mcu and L.mcu.spaces["program"] or nil
local crctab = {}
for i = 0, 255 do local c = i; for _ = 1, 8 do c = (c & 1) ~= 0 and (0xEDB88320 ~ (c >> 1)) or (c >> 1) end; crctab[i] = c end
local function crc32(region, a, n)
  local c = 0xFFFFFFFF
  for i = a, a + n - 1 do c = crctab[(c ~ region:read_u8(i)) & 0xFF] ~ (c >> 8) end
  return c ~ 0xFFFFFFFF
end
local function log_loaded()
  local m = manager.machine.memory.regions[":maincpu"]
  local parts = {}
  for a = 0, 0x7000, 0x1000 do parts[#parts + 1] = string.format("%04X:%08x", a, crc32(m, a, 0x1000)) end
  if m.size > 0x11000 then parts[#parts + 1] = string.format("bank11000:%08x", crc32(m, 0x11000, 0x1000)) end
  L.log("set " .. emu.romname() .. " mcu=" .. tostring(L.mcu ~= nil) .. " loaded CRC32 per 4 KB " .. table.concat(parts, " "))
end
local per_frame, held = {}, {}
function L.every_frame(fn) table.insert(per_frame, fn) end
function L.set_input(port, field, on)
  local k = port .. "/" .. field
  if held[k] ~= on then manager.machine.ioport.ports[port].fields[field]:set_value(on and 1 or 0); held[k] = on end
end
function L.run(frames, on_end)
  L.KEEP.fn = emu.add_machine_frame_notifier(function()
    L.frame = L.frame + 1; L.bf = L.bf + 1
    if L.frame == 1 then log_loaded() end
    for _, fn in ipairs(per_frame) do fn() end
    if L.frame >= frames then if on_end then on_end() end; L.log("end"); manager.machine:exit() end
  end)
end
return L
