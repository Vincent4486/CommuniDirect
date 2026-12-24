const std = @import("std");
const longterm = @import("longterm");

const Message = extern struct {
    sender: [4]u8 = .{ 127, 0, 0, 1 },
    port: u16 = 8080,
    message_len: u32 = 0,
    message: [16]u8 = @splat(0),
};

pub fn main() !void {
    try longterm._cd_storage_longterm_initialize();

    const allocator = std.heap.page_allocator;
    const key = [16]u8{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16 };
    var message = Message{};
    const text = "Hola!\n";
    message.message_len = text.len;
    @memcpy(message.message[0..text.len], text);

    try longterm._cd_storage_longterm_push(std.mem.asBytes(&message), key);

    const kept = longterm._cd_storage_longterm_pop(allocator, key, false);
    defer allocator.free(kept);

    const restored = std.mem.bytesAsValue(Message, kept[0..@sizeOf(Message)]);
    std.debug.print("pop(remove=false): {s} from {d}.{d}.{d}.{d}:{d}\n", .{
        std.mem.sliceTo(restored.message[0..], 0),
        restored.sender[0],
        restored.sender[1],
        restored.sender[2],
        restored.sender[3],
        restored.port,
    });
}
