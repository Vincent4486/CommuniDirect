const std = @import("std");

pub const CDStorageRole = enum(i8) {
    client_long_term = 1,
    server_cache = 2,
};

pub const CDStorageHealth = struct {
    up: bool = false,
    healthy: bool = false,
    used_bytes: u64 = 0,
    capacity_bytes: u64 = 0,
    item_count: usize = 0,
};

pub fn cd_storage_initialize(storage_role: CDStorageRole) !void {
    _ = storage_role;
}

pub fn cd_storage_health() CDStorageHealth {
    return .{};
}

pub fn cd_storage_push(key: []const u8, data: []const u8) !void {
    _ = key;
    _ = data;
    return error.NotImplemented;
}

pub fn cd_storage_pop(
    allocator: std.mem.Allocator,
    key: []const u8,
) !?[]u8 {
    _ = allocator;
    _ = key;
    return error.NotImplemented;
}
