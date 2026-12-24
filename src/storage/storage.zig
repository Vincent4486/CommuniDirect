const std = @import("std");

const cache = @import("cache.zig");
const file = @import("file.zig");
const large_file = @import("large_file.zig");
const longterm = @import("longterm.zig");

const STORAGE_CAPACITY: usize = 1024;
const path_separator = std.Io.Dir.path.sep_str;
const STORAGE_MANIFEST_FILENAME = "storage-manifest.json";

const StorageItem = struct {
    type: CD_StorageType = .cache,
    category: CD_StorageCategory = .message,
    key: [16]u8 = @splat(0),
    used: bool = false,
};

const ManifestItem = struct {
    key: []const u8,
    type: i8,
    category: i8,
};

const StorageManifest = struct {
    items: []const ManifestItem,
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
var s_ManifestPath: [std.Io.Dir.max_path_bytes]u8 = undefined;
var s_ManifestPathLen: usize = 0;

fn get_storage_manifest_path() ![]const u8 {
    if (s_ManifestPathLen != 0) return s_ManifestPath[0..s_ManifestPathLen];

    const home_directory = std.process.Environ.getAlloc(
        std.Io.Threaded.global_single_threaded.environ.process_environ,
        std.heap.page_allocator,
        "HOME",
    ) catch return error.HomeNotFound;
    defer std.heap.page_allocator.free(home_directory);

    const path = try std.fmt.bufPrint(
        &s_ManifestPath,
        "{s}{s}.communidirect{s}{s}",
        .{ home_directory, path_separator, path_separator, STORAGE_MANIFEST_FILENAME },
    );
    s_ManifestPathLen = path.len;
    return s_ManifestPath[0..s_ManifestPathLen];
}

fn load_storage_manifest() !void {
    const io = std.Io.Threaded.global_single_threaded.io();
    const path = try get_storage_manifest_path();

    const contents = std.Io.Dir.cwd().readFileAlloc(
        io,
        path,
        std.heap.page_allocator,
        .unlimited,
    ) catch |err| switch (err) {
        error.FileNotFound => return,
        else => return err,
    };
    defer std.heap.page_allocator.free(contents);

    var parsed = try std.json.parseFromSlice(
        StorageManifest,
        std.heap.page_allocator,
        contents,
        .{},
    );
    defer parsed.deinit();

    if (parsed.value.items.len > s_StorageItems.len) return error.StorageManifestFull;
    @memset(s_StorageItems, .{});

    for (parsed.value.items, 0..) |manifest_item, i| {
        if (manifest_item.key.len != 32) return error.InvalidStorageManifest;

        var key: [16]u8 = undefined;
        const decoded = try std.fmt.hexToBytes(&key, manifest_item.key);
        if (decoded.len != key.len) return error.InvalidStorageManifest;

        const item_type = std.enums.fromInt(CD_StorageType, manifest_item.type) orelse
            return error.InvalidStorageManifest;
        const item_category = std.enums.fromInt(CD_StorageCategory, manifest_item.category) orelse
            return error.InvalidStorageManifest;

        s_StorageItems[i] = .{
            .type = item_type,
            .category = item_category,
            .key = key,
            .used = true,
        };
    }
}

fn save_storage_manifest() !void {
    const io = std.Io.Threaded.global_single_threaded.io();
    const path = try get_storage_manifest_path();

    var output: std.Io.Writer.Allocating = .init(std.heap.page_allocator);
    defer output.deinit();

    var json: std.json.Stringify = .{
        .writer = &output.writer,
        .options = .{ .whitespace = .indent_2 },
    };

    try json.beginObject();
    try json.objectField("items");
    try json.beginArray();
    for (s_StorageItems) |item| {
        if (!item.used) continue;

        const key_hex = std.fmt.bytesToHex(item.key, .lower);
        try json.beginObject();
        try json.objectField("key");
        try json.write(key_hex[0..]);
        try json.objectField("type");
        try json.write(@intFromEnum(item.type));
        try json.objectField("category");
        try json.write(@intFromEnum(item.category));
        try json.endObject();
    }
    try json.endArray();
    try json.endObject();

    var atomic = try std.Io.Dir.cwd().createFileAtomic(io, path, .{
        .replace = true,
        .make_path = true,
    });
    defer atomic.deinit(io);

    try atomic.file.writeStreamingAll(io, output.written());
    try atomic.file.sync(io);
    try atomic.replace(io);
}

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

    try load_storage_manifest();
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
