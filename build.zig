const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const library_name = "communidirect";

    const lib_root = b.createModule(.{
        .root_source_file = b.path("src/lib.zig"),
        .target = target,
        .optimize = optimize,
    });
    const lib = b.addLibrary(.{
        .name = library_name,
        .root_module = lib_root,
        .linkage = .dynamic,
    });
    const install_lib = b.addInstallArtifact(lib, .{
        .dest_dir = .{ .override = .lib },
    });
    b.getInstallStep().dependOn(&install_lib.step);

    const build_options = b.addOptions();
    build_options.addOption([]const u8, "library_name", library_name);
    build_options.addOption([]const u8, "lib_prefix", target.result.libPrefix());
    build_options.addOption([]const u8, "lib_suffix", target.result.dynamicLibSuffix());

    const exe = b.addExecutable(.{
        .name = "communidirect",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });
    exe.root_module.addOptions("build_options", build_options);
    const install_exe = b.addInstallArtifact(exe, .{
        .dest_dir = .{ .override = .bin },
    });
    b.getInstallStep().dependOn(&install_exe.step);

    b.installFile("include/communidirect/module.h", "include/communidirect/module.h");
    b.installFile("LICENSE", "share/doc/CommuniDirect/LICENSE");
    b.installFile("README.MD", "share/doc/CommuniDirect/README.MD");

    const test_step = b.step("test", "Run tests");
    const lib_tests = b.addTest(.{ .root_module = lib_root });
    const run_lib_tests = b.addRunArtifact(lib_tests);
    test_step.dependOn(&run_lib_tests.step);

    const exe_tests = b.addTest(.{ .root_module = exe.root_module });
    const run_exe_tests = b.addRunArtifact(exe_tests);
    test_step.dependOn(&run_exe_tests.step);

    const run_step = b.step("run", "Run the app");
    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();
    run_step.dependOn(&run_cmd.step);
}
