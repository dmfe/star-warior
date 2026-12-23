const std = @import("std");
const rl = @import("raylib");
const builtin = @import("builtin");

const Self = @This();
native: rl.Sound,

pub fn init(
    path: [:0]const u8,
    allocator: std.mem.Allocator,
) !Self {
    const sound_resource_path = "assets/sounds/sfx";
    const sound_path = if (builtin.target.os.tag == .emscripten)
        try std.fs.path.joinZ(
            allocator,
            &.{ "/", sound_resource_path, path },
        )
    else
        try std.fs.path.joinZ(
            allocator,
            &.{ rl.getApplicationDirectory(), sound_resource_path, path },
        );
    defer allocator.free(sound_path);

    return .{
        .native = try rl.loadSound(sound_path),
    };
}

pub fn deinit(self: *Self) void {
    rl.unloadSound(self.native);
    self.* = undefined;
}

pub fn play(self: *const Self) void {
    rl.playSound(self.native);
}

