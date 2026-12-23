const std = @import("std");
const rl = @import("raylib");
const builtin = @import("builtin");

const Self = @This();
native: rl.Music,

pub fn init(
    path: [:0]const u8,
    allocator: std.mem.Allocator,
) !Self {
    const music_resource_path = "assets/sounds/music";
    const music_path = if (builtin.target.os.tag == .emscripten)
        try std.fs.path.joinZ(
            allocator,
            &.{ "/", music_resource_path, path },
        )
    else
        try std.fs.path.joinZ(
            allocator,
            &.{ rl.getApplicationDirectory(), music_resource_path, path },
        );
    defer allocator.free(music_path);

    return .{
        .native = try rl.loadMusicStream(music_path),
    };
}

pub fn deinit(self: *Self) void {
    rl.unloadMusicStream(self.native);
    self.* = undefined;
}

pub fn play(self: *const Self) void {
    rl.playMusicStream(self.native);
}

pub fn stop(self: *const Self) void {
    rl.stopMusicStream(self.native);
}

pub fn update(self: *const Self) void {
    rl.updateMusicStream(self.native);
}

