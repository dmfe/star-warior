const Body = @import("body.zig");

pub const Kind = enum {
    small,
    medium,
    big,
};

const Self = @This();
body: Body,
kind: Kind,
score_value: u32 = 1,
destroyed: bool = false,
age: f32 = 0.0,

pub fn update(
    self: *Self,
    delta_time: f32
) void {
    self.age += delta_time;
    self.body.position.y += self.body.speed * delta_time;
}

