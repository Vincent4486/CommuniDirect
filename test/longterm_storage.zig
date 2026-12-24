const std = @import("std");
const longterm = @import("longterm");

const Message = struct {
    sender: std.Io.net.IpAddress = .{ .ip4 = .loopback(8080) },
    message: []const u8 = "str",
};

pub fn main() !void {
    try longterm._cd_storage_longterm_initialize();

    const allocator = std.heap.page_allocator;
    const key = [16]u8{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16 };
    const data = "Hola!\n";

    try longterm._cd_storage_longterm_push(data, key);

    const kept = longterm._cd_storage_longterm_pop(allocator, key, false);
    defer allocator.free(kept);
    std.debug.print("pop(remove=false): {s}\n", .{kept});
}
