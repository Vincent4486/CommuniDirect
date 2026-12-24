const std = @import("std");

pub fn _cd_storage_large_file_initialize() !void {}

pub fn _cd_storage_large_file_push(data: []const u8, key: [16]u8) !void {
    _ = data;
    _ = key;
    return error.NotImplemented;
}

pub fn _cd_storage_large_file_pop(allocator: std.mem.Allocator, key: [16]u8, remove: bool) []const u8 {
    _ = allocator;
    _ = key;
    _ = remove;
    @panic("NotImplemented");
}
