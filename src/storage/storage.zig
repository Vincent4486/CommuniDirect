const std = @import("std");

pub const CDStorageRole = enum(i8) {
    client_long_term = 1,
    server_cache = 2,
};

pub const CDStorageCategory = enum(i8) {
    message = 1,
    file = 2,
    large_file = 3,
};

pub const CDStorageType = enum(i8) {
    cache = 1,
    long_term = 2,
};

pub const CDStorageHealth = struct {
    up: bool = false,
    healthy: bool = false,
    used_bytes: u64 = 0,
    capacity_bytes: u64 = 0,
    item_count: usize = 0,
};

pub const CDStorageItem = struct {
    type: CDStorageType = .cache,
    category: CDStorageCategory = .message,
    data: []const u8 = &.{},

    pub fn deinit(self: *CDStorageItem, allocator: std.mem.Allocator) void {
        allocator.free(self.data);
        self.* = .{};
    }
};

pub fn cd_storage_initialize(storage_role: CDStorageRole) !void {
    _ = storage_role;
}

pub fn cd_storage_health() CDStorageHealth {
    return .{};
}

pub fn cd_storage_push(key: [16]u8, item: CDStorageItem) !void {
    _ = key;
    _ = item;
    return error.NotImplemented;
}

pub fn cd_storage_pop(
    allocator: std.mem.Allocator,
    key: [16]u8,
) !?CDStorageItem {
    _ = allocator;
    _ = key;
    return error.NotImplemented;
}
