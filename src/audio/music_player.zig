const resources_module = @import("resources");

const ResourceManager = resources_module.ResourceManager;
const MusicHandle = resources_module.MusicHandle;

pub const Track = enum {
    main_menu,
    level_1,
};

const Self = @This();
main_menu: MusicHandle,
level_1: MusicHandle,
current_track: ?Track = null,

pub fn init(
    resources: *const ResourceManager,
) !Self {
    return .{
        .main_menu = try resources.requireMusic("music/main-theme"),
        .level_1 = try resources.requireMusic("music/organic-level1"),
    };
}

pub fn play(
    self: *Self,
    resources: *const ResourceManager,
    track: Track,
) void {
    if (self.current_track == track)
        return;

    const next = resources.getMusicConst(self.handle(track)) orelse
        return;

    if (self.current_track) |current| {
        if (resources.getMusicConst(self.handle(current))) |music|
            music.stop();
    }

    next.play();
    self.current_track = track;
}

pub fn update(
    self: *const Self,
    resources: *const ResourceManager,
) void {
    const track = self.current_track orelse return;
    const music = resources.getMusicConst(self.handle(track)) orelse
        return;
    music.update();
}

fn handle(
    self: *const Self,
    track: Track,
) MusicHandle {
    return switch (track) {
        .main_menu => self.main_menu,
        .level_1 => self.level_1,
    };
}

