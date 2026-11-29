-- MAME 0.285, dphl, fresh NVRAM and default switches.
-- Inputs only. All game state natural. Playback mode only observes and snapshots.
local machine = manager.machine
local cpu = machine.devices[":maincpu"]
local memory = cpu.spaces["program"]
local recording = os.getenv("KRAMER_MODE") == "record"
local frame = 0

-- Log loaded bytes from the reader's ROMs.
print("KRAMER set=" .. machine.system.name .. " mode=" .. os.getenv("KRAMER_MODE"))
for _, address in ipairs({0x0423, 0x0450}) do
    print(string.format("KRAMER loaded $%04x: %02x %02x %02x", address,
        memory:read_u8(address), memory:read_u8(address + 1), memory:read_u8(address + 2)))
end
assert(machine.system.name == "dphl", "This script expects genuine dphl")

local function press(port, button, first, last)
    local down = frame >= first and frame <= last
    machine.ioport.ports[port].fields[button]:set_value(down and 1 or 0)
end

frame_subscription = emu.add_machine_frame_notifier(function()
    frame = frame + 1
    if recording then
        press(":IN0", "Coin 1", 30, 34)
        press(":IN0", "Deal", 45, 55)
        press(":IN1", "Hold 3", 260, 270)
        press(":IN1", "Draw", 300, 309)
        press(":IN1", "Stand", 312, 580)
        press(":IN1", "Cancel", 312, 580)
    end
    if frame == 545 then
        local rank = memory:read_u8(0xd032) & 0x0f
        assert(rank == 2, "Expected the recorded two-pair hand at frame 545")
        print(string.format("KRAMER frame=%d rank=%d game state natural", frame, rank))
        machine.video:snapshot()
    end
end)
