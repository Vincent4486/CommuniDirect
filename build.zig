const std = @import("std");

const modules = [_][]const u8{
    "core",
    "identity",
    "crypto",
    "storage",
    "transport",
    "server",
    "voice",
    "interface",
};

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const test_step = b.step("test", "Run tests");

    for (modules) |name| {
        const root_module = b.createModule(.{
            .root_source_file = b.path(b.fmt("src/{s}/{s}.zig", .{ name, name })),
            .target = target,
            .optimize = optimize,
        });
        const lib = b.addLibrary(.{
            .name = name,
            .root_module = root_module,
            .linkage = .dynamic,
        });
        b.installArtifact(lib);

        const lib_tests = b.addTest(.{ .root_module = root_module });
        const run_lib_tests = b.addRunArtifact(lib_tests);
        test_step.dependOn(&run_lib_tests.step);
    }

    const build_options = b.addOptions();
    build_options.addOption([]const []const u8, "module_names", &modules);
    build_options.addOption([]const u8, "lib_prefix", target.result.libPrefix());
    build_options.addOption([]const u8, "lib_suffix", target.result.dynamicLibSuffix());

    const exe = b.addExecutable(.{
        .name = "CommuniDirect",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    exe.root_module.addOptions("build_options", build_options);
    b.installArtifact(exe);

    const exe_tests = b.addTest(.{ .root_module = exe.root_module });
    const run_exe_tests = b.addRunArtifact(exe_tests);
    test_step.dependOn(&run_exe_tests.step);

    const run_step = b.step("run", "Run the app");
    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();
    run_step.dependOn(&run_cmd.step);
}
