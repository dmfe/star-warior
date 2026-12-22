const std = @import("std");
const common = @import("common");

const Random = common.Random;
const Player = @import("../entities/player.zig");
const Enemy = @import("../entities/enemy.zig");
const Explosion = @import("../entities/explosion.zig");
const Projectile = @import("../entities/projectile.zig");
const Statistics = @import("../statistics.zig");
const EnemyExplosionCount = @import("../simulation_events.zig").EnemyExplosionCount;

pub const Result = struct {
    player_died: bool = false,
    enemy_explosions: EnemyExplosionCount = EnemyExplosionCount.initFill(0),
};

pub fn update(
    allocator: std.mem.Allocator,
    random: *Random,
    player: *Player,
    enemies: []Enemy,
    projectiles: []Projectile,
    explosions: *std.ArrayList(Explosion),
    statistics: *Statistics,
) !Result {
    var result: Result = .{};

    for (enemies) |e|
        if (player.body.is_collided(&e.body)) {
            result.player_died = true;
            break;
        };

    for (enemies) |*e| {
        for (projectiles) |*p| {
            if (
                !p.destroyed and
                !e.destroyed and
                p.body.is_collided(&e.body)
            ) {
                try explosions.append(
                    allocator,
                    Explosion.init(
                        random,
                        e.body.position,
                        @max(
                            e.body.bounds.x,
                            e.body.bounds.y
                        ),
                    ),
                );

                p.destroyed = true;
                e.destroyed = true;
                statistics.addScore(e.score_value);
                result.enemy_explosions.getPtr(e.kind).* += 1;
            }
        }
    }

    return result;
}

