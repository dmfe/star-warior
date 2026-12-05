const core = @import("core");
const resources_module = @import("resources");

const SimulationEvents = core.SimulationEvents;

const ResourceManager = resources_module.ResourceManager;
const SoundHandle = resources_module.SoundHandle;

const Self = @This();
player_shot: SoundHandle,

pub fn init(
    resources: *const ResourceManager,
) !Self {
    return .{
        .player_shot = try resources.requireSound(
            "sound/player_shot",
        ),
    };
}

pub fn handleEvents(
    self: *const Self,
    resources: *const ResourceManager,
    events: SimulationEvents,
) void {
    if (events.player_shot) {
        const sound = resources.getSoundConst(
            self.player_shot,
        ) orelse return;

        sound.play();
    }
}

