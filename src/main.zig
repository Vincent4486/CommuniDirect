const std = @import("std");
const build_options = @import("build_options");

const ModuleInit = *const fn () callconv(.c) c_int;

// The executable only has a small piece of code that calls the init function of the
// shared library.
pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    const exe_dir = try std.process.executableDirPathAlloc(init.io, allocator);
    defer allocator.free(exe_dir);
    const lib_dir = try std.fs.path.resolve(allocator, &.{ exe_dir, "..", "lib" });
    defer allocator.free(lib_dir);

    const file_name = try std.fmt.allocPrint(allocator, "{s}{s}{s}", .{
        build_options.lib_prefix,
        build_options.library_name,
        build_options.lib_suffix,
    });
    defer allocator.free(file_name);
    const path = try std.fs.path.join(allocator, &.{ lib_dir, file_name });
    defer allocator.free(path);

    var lib = try std.DynLib.open(path);
    defer lib.close();

    const module_init = lib.lookup(ModuleInit, "cd_module_init") orelse
        return error.MissingModuleInit;
    if (module_init() != 0) return error.ModuleInitFailed;
}
