const std = @import("std");
const app = @import("app");
const core = @import("core");
const common = @import("common");
const platform = @import("platform");
const settings_module = @import("settings");
const resources_module = @import("resources");
const audio = @import("audio");

const Input = core.Input;

const Random = common.Random;
const Vec2 = common.Vec2;

const AppState = app.State;
const AppCommand = app.Command;
const Gameplay = app.Gameplay;
const MainMenu = app.MainMenu;

const Settings = settings_module.Settings;

const ResourceManager = resources_module.ResourceManager;

const MusicPlayer = audio.MusicPlayer;

pub const Config = struct {
    title: [:0]const u8,
    width: i32,
    height: i32,
    resizable: bool,
};

const Self = @This();
allocator: std.mem.Allocator,
random: Random,
settings: Settings,
state: AppState,
resources: ResourceManager,
music: MusicPlayer,
exit_required: bool = false,

pub fn init(config: Config) !Self {
    const allocator = std.heap.c_allocator;

    platform.initWindow(
        config.width,
        config.height,
        config.title,
        config.resizable
    );
    errdefer platform.closeWindow();

    platform.initAudio();
    errdefer platform.closeAudio();

    var resources = ResourceManager.init(allocator);
    errdefer resources.deinit();

    // loading resources
    _ = try resources.loadShader(
        "shader/starfield",
        "starfield.fs",
    );
    _ = try resources.loadTexture(
        "texture/player",
        "star-warior-sheet-160-600.png",
    );
    _ = try resources.loadTexture(
        "texture/player_projectile",
        "bolts-64-32.png",
    );
    _ = try resources.loadTexture(
        "texture/enemy_small",
        "enemy-organic-small-160-80.png"
    );
    _ = try resources.loadTexture(
        "texture/enemy_medium",
        "enemy-organic-medium-256-128.png"
    );
    _ = try resources.loadTexture(
        "texture/enemy_big",
        "enemy-organic-big-320-160.png"
    );
    _ = try resources.loadTexture(
        "texture/explosion_organic",
        "explosion-organic.png"
    );
    _ = try resources.loadSound(
        "sound/player_shot",
        "blaster.wav"
    );
    _ = try resources.loadSound(
        "sound/explosion-organic-small",
        "organic_enemy_explosion1.wav"
    );
    _ = try resources.loadSound(
        "sound/explosion-organic-medium",
        "organic_enemy_explosion2.wav"
    );
    _ = try resources.loadSound(
        "sound/explosion-organic-big",
        "organic_enemy_explosion3.wav"
    );
    _ = try resources.loadMusic(
        "music/main-theme",
        "main_theme.ogg"
    );
    _ = try resources.loadMusic(
        "music/organic-level1",
        "organic_level1.ogg"
    );

    const main_menu = try MainMenu.init(&resources);
    var music = try MusicPlayer.init(&resources);
    music.play(&resources, .main_menu);

    return .{
        .allocator = allocator,
        .random = Random.init(),
        .settings = .{},
        .state = .{
            .main_menu = main_menu,
        },
        .resources = resources,
        .music = music,
    };
}

pub fn deinit(self: *Self) void {
    self.state.deinit();
    self.resources.deinit();
    platform.closeAudio();
    platform.closeWindow();
}

pub fn run(self: *Self) !void {
    while (!platform.shouldClose() and !self.exit_required) {
        const input = Input.poll();

        const frame_time = platform.deltaTime();
        const delta_time = @min(frame_time, 0.1);
        const command: AppCommand = switch (self.state) {
            .main_menu => |*main_menu| main_menu.update(input),
            .gameplay => |*gameplay| try gameplay.update(
                &self.resources,
                input,
                &self.settings,
                delta_time,
            ),
        };

        try self.applyCommand(command);

        if (self.exit_required)
            break;

        self.music.update(&self.resources);

        platform.beginFrame();
        defer platform.endFrame();

        const resolution: Vec2 = .{
            .x = platform.screenWidth(),
            .y = platform.screenHeight(),
        };
        switch (self.state) {
            .main_menu => |*main_menu| try main_menu.draw(
                &self.resources,
                resolution,
                @floatCast(platform.getTime()),
            ),
            .gameplay => |*gameplay| try gameplay.draw(
                &self.resources,
                &self.settings,
                resolution,
                @floatCast(platform.getTime()),
            ),
        }
    }
}

fn applyCommand(
    self: *Self,
    command: AppCommand,
) !void {
    switch (command) {
        .none => {},
        .start_game => {
            const gameplay = try Gameplay.init(
                self.allocator,
                self.random,
                &self.resources,
            );
            self.state.deinit();
            self.state = .{
                .gameplay = gameplay,
            };
            self.music.play(&self.resources, .level_1);
        },
        .return_to_menu => {
            const main_menu = try MainMenu.init(
                &self.resources
            );
            self.state.deinit();
            self.state = .{
                .main_menu = main_menu,
            };
            self.music.play(&self.resources, .main_menu);
        },
        .exit => {
            self.exit_required = true;
        },
    }
}

