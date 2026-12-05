const std = @import("std");
const common = @import("common");
const Random = common.Random;
const Vec2 = common.Vec2;
const Enemy = @import("../entities/enemy.zig");
const Hitbox = @import("../entities/hitbox.zig");
const EnemyParams = @import("enemy_params.zig");

const Self = @This();
enemy_params: EnemyParams,
next_generation_time: f64,

pub fn init(
    params: EnemyParams,
    current_time: f64,
) !Self {
    return .{
        .enemy_params = params,
        .next_generation_time = current_time - 0.1,
    };
}

pub fn spawn(
    self: *Self,
    allocator: std.mem.Allocator,
    random: *Random,
    enemies: *std.ArrayList(Enemy),
    screen_size: Vec2,
    current_time: f64,
) !void {
    if (current_time < self.next_generation_time)
        return;

    const params = self.enemy_params;
    self.next_generation_time = current_time + params.generation_cooldown;

    if (random.intRangeAtMost(0, 99) < 100 - params.generation_chance)
        return;

    const kind = randomEnemyKind(random);
    const bounds = enemyBounds(kind);
    const enemy: Enemy = .{
        .body = .{
            .position = .{
                .x = random.genFloatRange(bounds.x / 2.0, screen_size.x - bounds.x / 2.0),
                .y = -bounds.y / 2.0,
            },
            .bounds = bounds,
            .hitbox = enemyHitbox(kind),
            .speed = random.genFloatRange(params.min_speed, params.max_speed),
        },
        .kind = kind,
        .score_value = enemyScore(kind),
    };
    try enemies.append(allocator, enemy);
}

fn randomEnemyKind(random: *Random) Enemy.Kind {
    return @fromBackingInt(@intCast(
        random.intRangeAtMost(0, 2),
    ));
}

fn enemyBounds(kind: Enemy.Kind) Vec2 {
    return switch (kind) {
        .small => .{
            .x = 80.0,
            .y = 80.0,
        },
        .medium => .{
            .x = 128.0,
            .y = 128.0,
        },
        .big => .{
            .x = 160.0,
            .y = 160.0,
        },
    };
}

fn enemyHitbox(kind: Enemy.Kind) Hitbox {
    return switch (kind) {
        .small => .{
            .scale = .{
                .x = 0.55,
                .y = 0.7,
            },
            .offset = .{
                .x = 0.0,
                .y = 2.0,
            },
        },
        .medium => .{
            .scale = .{
                .x = 0.6,
                .y = 0.72,
            },
            .offset = .{
                .x = 0.0,
                .y = 3.0,
            },
        },
        .big => .{
            .scale = .{
                .x = 0.7,
                .y = 0.75,
            },
            .offset = .{
                .x = 0.0,
                .y = 4.0,
            },
        },
    };
}

fn enemyScore(kind: Enemy.Kind) u32 {
    return switch (kind) {
        .small => 80,
        .medium => 128,
        .big => 160,
    };
}

