-- Replay the same dphl INP on both sides. On the left only, suppress
-- Cancel at the input port read. RAM and ROM are never written.
local machine = manager.machine
local cpu = machine.devices[":maincpu"]
local side = assert(os.getenv("KRAMER_SIDE"))
local frame, snapshot = 0, 0
local memory = cpu.spaces["program"]
for _, address in ipairs({0x0423, 0x0450}) do
    print(string.format("KRAMER loaded $%04x: %02x %02x %02x", address,
        memory:read_u8(address), memory:read_u8(address + 1), memory:read_u8(address + 2)))
end
if side == "stand" then
    cancel_filter = cpu.spaces["io"]:install_read_tap(0xbd, 0xbd, "cancel_released",
        function(offset, data, mask) return data | 0x80 end)
end
print("KRAMER pair side=" .. side .. ", source=dphl.inp, game state natural")
frame_subscription = emu.add_machine_frame_notifier(function()
    frame = frame + 1
    if frame >= 300 and frame <= 702 and frame % 6 == 0 then
        machine.video:snapshot()
        print(string.format("SNAP %04d seq f%d", snapshot, frame))
        snapshot = snapshot + 1
    end
    if frame == 702 then print("KRAMER capture complete") end
end)
