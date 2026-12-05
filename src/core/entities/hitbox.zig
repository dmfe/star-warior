const Vec2 = @import("common").Vec2;

const Self = @This();
scale: Vec2 = .{
    .x = 1.0,
    .y = 1.0,
},
offset: Vec2 = .{
    .x = 0.0,
    .y = 0.0,
},

pub fn size(
    self: *const Self,
    bounds: Vec2,
) Vec2 {
    return .{
        .x = bounds.x * self.scale.x,
        .y = bounds.y * self.scale.y,
    };
}

