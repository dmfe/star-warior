const std = @import("std");
const Enemy = @import("entities/enemy.zig");

pub const EnemyExplosionCount = std.EnumArray(Enemy.Kind, u32);

pub const Events = struct {
    player_shot: bool = false,
    player_died: bool = false,
    enemy_explosions: EnemyExplosionCount = EnemyExplosionCount.initFill(0),
};

