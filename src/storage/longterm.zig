const std = @import("std");

fn get_storage_directory() !*const [std.fs.max_path_bytes:0]u8 {
    return error.NotImplemented;
}

pub fn _cd_storage_longterm_initialize() !void {}

pub fn _cd_storage_longterm_push(data: []const u8, key: [16]u8) !void {
    _ = data;
    _ = key;
    return error.NotImplemented;
}

pub fn _cd_storage_longterm_pop(allocator: std.mem.Allocator, key: [16]u8, remove: bool) []const u8 {
    _ = allocator;
    _ = key;
    _ = remove;
    @panic("NotImplemented");
}
