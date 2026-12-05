const core = @import("core");
const platform = @import("platform");
const resources_module = @import("resources");

const SimulationView = core.SimulationView;
const Enemy = core.Enemy;
const Explosion = core.Explosion;

const ResourceManager = resources_module.ResourceManager;

const PlayerRenderer = @import("player_renderer.zig");
const EnemyRenderer = @import("enemy_renderer.zig");
const ProjectileRenderer = @import("projectile_renderer.zig");
const ExplosionRenderer = @import("explosion_renderer.zig");

const Self = @This();
player_renderer: PlayerRenderer,
enemy_renderer: EnemyRenderer,
projectile_renderer: ProjectileRenderer,
explosion_renderer: ExplosionRenderer,

pub fn init(
    resources: *const ResourceManager,
) !Self {
    return .{
        .player_renderer = try PlayerRenderer.init(resources),
        .enemy_renderer = try EnemyRenderer.init(resources),
        .projectile_renderer = try ProjectileRenderer.init(resources),
        .explosion_renderer = try ExplosionRenderer.init(resources),
    };
}

pub fn update(
    self: *Self,
    delta_time: f32
) void {
    self.player_renderer.update(delta_time);
}

pub fn draw(
    self: *const Self,
    resources: *const ResourceManager,
    view: SimulationView,
) void {
    self.player_renderer.draw(
        resources,
        view.player,
    );

    self.enemy_renderer.draw(
        resources,
        view.enemies
    );

    self.projectile_renderer.draw(
        resources,
        view.projectiles,
    );

    self.explosion_renderer.draw(
        resources,
        view.explosions
    );
}

