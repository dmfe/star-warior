const std = @import("std");
const core = @import("core");
const resources_module = @import("resources");

const SimulationEvents = core.SimulationEvents;
const Enemy = core.Enemy;

const ResourceManager = resources_module.ResourceManager;
const SoundHandle = resources_module.SoundHandle;

const Self = @This();
player_shot: SoundHandle,
enemy_explosions: std.EnumArray(Enemy.Kind, SoundHandle),

pub fn init(
    resources: *const ResourceManager,
) !Self {
    return .{
        .player_shot = try resources.requireSound(
            "sound/player_shot",
        ),
        .enemy_explosions = .init(.{
            .small = try resources.requireSound(
                "sound/explosion-organic-small",
            ),
            .medium = try resources.requireSound(
                "sound/explosion-organic-medium",
            ),
            .big = try resources.requireSound(
                "sound/explosion-organic-big",
            ),
        }),
    };
}

pub fn handleEvents(
    self: *const Self,
    resources: *const ResourceManager,
    events: SimulationEvents,
) void {
    if (events.player_shot) {
        playSound(resources, self.player_shot);
    }

    for (std.enums.values(Enemy.Kind)) |kind| {
        const count = events.enemy_explosions.get(kind);
        const handle = self.enemy_explosions.get(kind);

        var remaining = count;
        while (remaining > 0) : (remaining -= 1) {
            playSound(resources, handle);
        }

    }
}

fn playSound(
    resources: *const ResourceManager,
    handle: SoundHandle,
) void {
    const sound = resources.getSoundConst(handle) orelse return;
    sound.play();
}

