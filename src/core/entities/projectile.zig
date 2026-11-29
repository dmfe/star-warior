const Body = @import("body.zig");

const Self = @This();
body: Body,
damage: u32 = 1,
destroyed: bool = false,
age: f32 = 0.0,

pub fn update(
    self: *Self,
    delta_time: f32,
) void {
    self.age += delta_time;
    self.body.position.y -= self.body.speed * delta_time;
}

