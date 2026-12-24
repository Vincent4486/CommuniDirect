const std = @import("std");

const cache = @import("cache.zig");
const file = @import("file.zig");
const large_file = @import("large_file.zig");
const longterm = @import("longterm.zig");

const STORAGE_CAPACITY: usize = 1024;

const StorageItem = struct {
    type: CD_StorageType = .cache,
    category: CD_StorageCategory = .message,
    key: [16]u8 = @splat(0),
};

pub const CD_StorageRole = enum(i8) {
    client_long_term = 1,
    server_cache = 2,
};

pub const CD_StorageCategory = enum(i8) {
    message = 1,
    file = 2,
    large_file = 3,
};

pub const CD_StorageType = enum(i8) {
    cache = 1,
    long_term = 2,
};

var s_StorageItems: []StorageItem = &.{};

// Initalizes the corresponding storage providers given the role.
// It will raise an error on failure.
pub fn CD_storage_initialize(storage_role: CD_StorageRole) !void {
    _ = storage_role;

    if (s_StorageItems.len == 0) {
        s_StorageItems = try std.heap.page_allocator.alloc(StorageItem, STORAGE_CAPACITY);
        @memset(s_StorageItems, .{});
    }

    try cache._cd_storage_cache_initialize();
    try file._cd_storage_file_initialize();
    try large_file._cd_storage_large_file_initialize();
    try longterm._cd_storage_longterm_initialize();
}

// Receives the type, category and data it wants to store and returns the key
// to fetch data.
//
// It will package stuff into a CDStorageItem and put into array, data will be
// passed to the specific storage handler to store with the key.
pub fn cd_storage_push(storage_type: CD_StorageType, storage_category: CD_StorageCategory, data: []const u8) ![16]u8 {
    _ = storage_type;
    _ = storage_category;
    _ = data;
    return error.NotImplemented;
}

// Receives the allocator and the key to retrieve the data and whether to remove
// the data from the array and returns a pointer to the data.
//
// Goes to the array to find the key and fetches the data from the specific
// storage provider.
pub fn cd_storage_pop(
    allocator: std.mem.Allocator,
    key: [16]u8,
    remove: bool,
) []const u8 {
    _ = allocator;
    _ = key;
    _ = remove;
    @panic("NotImplemented");
}
