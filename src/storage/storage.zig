const std = @import("std");

const StorageItem = struct {
    type: CD_StorageType = .cache,
    category: CD_StorageCategory = .message,
    key: [16]u8 = 0,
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

// Initalizes the corresponding storage providers given the role.
// It will raise an error on failure.
pub fn CD_storage_initialize(storage_role: CD_StorageRole) !void {
    _ = storage_role;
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
    return error.NotImplemented;
}
