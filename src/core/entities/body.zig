const common = @import("common");
const Vec2 = common.Vec2;
const Color = common.Color;

const Hitbox = @import("hitbox.zig");

const Self = @This();
position: Vec2,
bounds: Vec2,
hitbox: Hitbox,
speed: f32,
color: Color,

pub fn is_collided(
    self: *const Self,
    other: *const Self
) bool {
    const self_size = self.hitbox.size(self.bounds);
    const other_size = self.hitbox.size(other.bounds);
    const self_center: Vec2 = .{
        .x = self.position.x + self.hitbox.offset.x,
        .y = self.position.y + self.hitbox.offset.y,
    };
    const other_center: Vec2 = .{
        .x = other.position.x + other.hitbox.offset.x,
        .y = other.position.y + other.hitbox.offset.y,
    };

    const x_collided =
        @abs(self_center.x - other_center.x) <=
        (self_size.x + other_size.x) / 2.0;
    const y_collided =
        @abs(self_center.y - other_center.y) <=
        (self_size.y + other_size.y) / 2.0;

    return x_collided and y_collided;
}

