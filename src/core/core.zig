const std = @import("std");

pub fn initialize() void {}

pub export fn cd_module_init() callconv(.c) c_int {
    initialize();
    return 0;
}