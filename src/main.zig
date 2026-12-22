const std = @import("std");
const build_options = @import("build_options");

const ModuleInit = *const fn () callconv(.c) c_int;

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    const exe_dir = try std.process.executableDirPathAlloc(init.io, allocator);
    defer allocator.free(exe_dir);
    const lib_dir = try std.fs.path.resolve(allocator, &.{ exe_dir, "..", "lib" });
    defer allocator.free(lib_dir);

    var loaded: [build_options.module_names.len]std.DynLib = undefined;
    var loaded_count: usize = 0;
    defer for (loaded[0..loaded_count]) |*lib| lib.close();

    for (build_options.module_names) |name| {
        const file_name = try std.fmt.allocPrint(allocator, "{s}{s}{s}", .{
            build_options.lib_prefix,
            name,
            build_options.lib_suffix,
        });
        defer allocator.free(file_name);
        const path = try std.fs.path.join(allocator, &.{ lib_dir, file_name });
        defer allocator.free(path);

        loaded[loaded_count] = try std.DynLib.open(path);
        loaded_count += 1;

        const module_init = loaded[loaded_count - 1].lookup(ModuleInit, "cd_module_init") orelse
            return error.MissingModuleInit;
        if (module_init() != 0) return error.ModuleInitFailed;
    }
}
