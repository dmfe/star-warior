const std = @import("std");

const Self = @This();
frame: u32 = 0,
elapsed: f32 = 0.0,
frame_duration: f32 = 0.12,

pub fn update(
    self: *Self,
    delta_time: f32,
    frame_count: u32,
) void {
    std.debug.assert(frame_count > 0);
    std.debug.assert(self.frame_duration > 0.0);

    self.elapsed += delta_time;
    while (self.elapsed >= self.frame_duration) {
        self.elapsed -= self.frame_duration;
        self.frame = (self.frame + 1) % frame_count;
    }
}

pub fn frameAtTime(
    age: f32,
    frame_duration: f32,
    frame_count: u32,
) u32 {
    std.debug.assert(age >= 0.0);
    std.debug.assert(frame_duration > 0.0);
    std.debug.assert(frame_count > 0);

    const absolute_frame: u64 = @intFromFloat(
        @floor(age / frame_duration),
    );

    return @intCast(absolute_frame % frame_count);
}

pub fn frameAtProgress(
    progress: f32,
    frame_count: u32,
) u32 {
    std.debug.assert(frame_count > 0);

    const clamped = std.math.clamp(
        progress,
        0.0,
        1.0,
    );

    const frame: u32 = @intFromFloat(
        @floor(
            clamped * @as(f32, @floatFromInt(frame_count)),
        ),
    );

    return @min(frame, frame_count - 1);
}

