-- elevator_trap.lua: Elevator Action's running-sum trap and power-on checks, for taito/demo_elevator.sh.
-- Runs `elevator` (genuine, or an edited copy built from your own zip) with the same play on every set: coin and
-- 1P start whenever the game is in attract (state $01 at $80AC) on a 600-frame boundary, then a fixed stick and fire
-- pattern from an LCG. Frames are boot frames (since the last reset: `elevator` takes one watchdog reset at start-up
-- in MAME, MAME Testers 07399).
-- Logs: the running sum ($85C1 pointer) each time its pointer wraps; every byte the Z80 sends the MCU that does not
-- decode to a valid command after the power-on handshake (boot frame 10 on), with what the MCU decodes (Z80 $8800
-- write plus the key the Z80 keeps at $8647); the MCU
-- flags at its RAM $20 (bit 3 missed heartbeat, bit 5 bad command) when they change; and the MCU's own writes into
-- Z80 memory, decoded from its port A/B bus strobes (address and value; first one, then every 1,000th, and a total).
-- EA_SNAPFROM, EA_SNAPTO, EA_SNAPSTEP: "SNAP nnnn seq fF" snapshots (boot frames) for scripts/gif_pair.py.
-- EA_FRAMES: frames to run (from power-on).
package.path = "taito/?.lua;" .. package.path
local L = require("elevator_lib")
if L.rerun() then return end
local env = function(k, d) return tonumber(os.getenv(k) or "") or d end
local SF, ST, SS = env("EA_SNAPFROM", -1), env("EA_SNAPTO", -1), env("EA_SNAPSTEP", 1)
local pa, pb, addr, nmcu, nc790 = 0xFF, 0xFF, 0, 0, 0
if L.um then
  L.KEEP.mp = L.um:install_write_tap(0x0000, 0x0001, "mcuport", function(off, data)
    if off == 0 then pa = data; return end
    local fall4 = (pb & 0x10) ~= 0 and (data & 0x10) == 0          -- 68WRITE strobe (PB4 falling)
    if (data & 0x80) == 0 then addr = (addr & 0x00FF) | (pa << 8) end  -- UAL (PB7 low)
    if (data & 0x40) == 0 then addr = (addr & 0xFF00) | pa end         -- LAL (PB6 low)
    if fall4 then
      nmcu = nmcu + 1
      if addr == 0xC790 then
        nc790 = nc790 + 1
        if nc790 == 1 or nc790 % 1000 == 0 then L.log(string.format("MCU WRITES Z80 $C790 := %02X (bottom text row; write #%d)", pa, nc790)) end
      elseif nmcu <= 200 then
        L.log(string.format("MCU WRITES Z80 $%04X := %02X", addr, pa))
      end
    end
    pb = data
  end)
end
L.KEEP.cmd = L.mm:install_write_tap(0x8800, 0x8800, "cmd", function(off, data)
  local dec = (data + L.mm:read_u8(0x8647)) & 0xFF
  local ok = (dec & 0x81) == 0x81 or dec <= 0x1F or (dec >= 0x40 and dec <= 0x4A) or (dec & 0xA5) == 0x84
  if not ok and L.bf > 10 then L.log(string.format("Z80 sends a BAD COMMAND: MCU decodes $%02X (PC %04X)", dec, L.main.state["PC"].value)) end
end)
local last20, lastp, ns, rng, cur, lastg = -1, -1, 0, 12345, 0, -1
L.every_frame(function()
  local b = L.bf
  local g = L.mm:read_u8(0x80AC)
  if g ~= lastg then lastg = g end
  L.set_input(":IN2", "Coin 1", g == 0x01 and b % 600 < 6)
  L.set_input(":IN2", "1 Player Start", g ~= 0x05 and b % 600 >= 60 and b % 600 < 66)
  if b % 8 == 0 then rng = (rng * 1103515245 + 12345) & 0x7FFFFFFF; cur = (rng >> 16) & 0xFF end
  local on = g == 0x05
  L.set_input(":IN0", "P1 Left", on and (cur & 7) == 1)
  L.set_input(":IN0", "P1 Right", on and ((cur & 7) == 2 or (cur & 7) == 5))
  L.set_input(":IN0", "P1 Up", on and (cur & 7) == 3)
  L.set_input(":IN0", "P1 Down", on and (cur & 7) == 4)
  L.set_input(":IN0", "P1 Button 1", on and (cur & 0x18) == 0x08 and b % 8 < 4)
  local p = L.mm:read_u16(0x85C1)
  if p < lastp and L.bf > 10 then L.log(string.format("running sum: pass complete at boot frame %d", b)) end
  lastp = p
  if L.um then
    local f = L.um:read_u8(0x20) & 0x28
    if f ~= last20 then L.log(string.format("MCU flags (bit 3 missed heartbeat, bit 5 bad command) = %02X at boot frame %d", f, b)); last20 = f end
  end
  if b >= SF and b <= ST and (b - SF) % SS == 0 then
    manager.machine.video:snapshot(); L.log(string.format("SNAP %04d seq f%d", ns, b)); ns = ns + 1
  end
end)
L.run(env("EA_FRAMES", 25000), function()
  L.log(string.format("MCU writes into Z80 memory: %d (of which $C790: %d)", nmcu, nc790))
end)
