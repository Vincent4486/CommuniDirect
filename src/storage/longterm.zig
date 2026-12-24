const std = @import("std");

const path_separator = std.Io.Dir.path.sep_str;

var s_StorageDirectory: [std.Io.Dir.max_path_bytes]u8 = undefined;
var s_StorageDirectoryLen: usize = 0;

fn get_storage_directory() ![]const u8 {
    if (s_StorageDirectoryLen != 0) return s_StorageDirectory[0..s_StorageDirectoryLen];

    const home_directory = std.process.Environ.getAlloc(
        std.Io.Threaded.global_single_threaded.environ.process_environ,
        std.heap.page_allocator,
        "HOME",
    ) catch return error.HomeNotFound;
    defer std.heap.page_allocator.free(home_directory);

    const path = try std.fmt.bufPrint(
        &s_StorageDirectory,
        "{s}{s}.communidirect{s}longterm",
        .{ home_directory, path_separator, path_separator },
    );
    s_StorageDirectoryLen = path.len;
    return s_StorageDirectory[0..s_StorageDirectoryLen];
}

fn get_item_path(buffer: *[std.Io.Dir.max_path_bytes]u8, key: [16]u8) ![]const u8 {
    const directory = try get_storage_directory();
    const key_hex = std.fmt.bytesToHex(key, .lower);
    return std.fmt.bufPrint(buffer, "{s}{s}{s}.dat", .{ directory, path_separator, key_hex });
}

pub fn _cd_storage_longterm_initialize() !void {
    const io = std.Io.Threaded.global_single_threaded.io();
    const directory = try get_storage_directory();
    try std.Io.Dir.cwd().createDirPath(io, directory);
}

pub fn _cd_storage_longterm_push(data: []const u8, key: [16]u8) !void {
    const io = std.Io.Threaded.global_single_threaded.io();
    var path_buffer: [std.Io.Dir.max_path_bytes]u8 = undefined;
    const path = try get_item_path(&path_buffer, key);

    var atomic = try std.Io.Dir.cwd().createFileAtomic(io, path, .{ .replace = true });
    defer atomic.deinit(io);

    try atomic.file.writeStreamingAll(io, data);
    try atomic.file.sync(io);
    try atomic.replace(io);
}

pub fn _cd_storage_longterm_pop(allocator: std.mem.Allocator, key: [16]u8, remove: bool) []const u8 {
    const io = std.Io.Threaded.global_single_threaded.io();
    var path_buffer: [std.Io.Dir.max_path_bytes]u8 = undefined;
    const path = get_item_path(&path_buffer, key) catch @panic("LongtermStoragePopFailed");

    const data = std.Io.Dir.cwd().readFileAlloc(io, path, allocator, .unlimited) catch @panic("LongtermStoragePopFailed");
    if (remove) {
        std.Io.Dir.cwd().deleteFile(io, path) catch @panic("LongtermStorageDeleteFailed");
    }
    return data;
}
