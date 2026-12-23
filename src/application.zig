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
const loadingScreen = app.loadingScreen;

const Settings = settings_module.Settings;

const ResourceManager = resources_module.ResourceManager;
const ResourceLoader = resources_module.ResourceLoader;

const MusicPlayer = audio.MusicPlayer;

pub const Config = struct {
    title: [:0]const u8,
    width: i32,
    height: i32,
    resizable: bool,
};

const Session = struct {
    state: AppState,
    music: MusicPlayer,

    fn deinit(self: *Session) void {
        self.state.deinit();
    }
};

const Self = @This();
allocator: std.mem.Allocator,
random: Random,
settings: Settings,
resources: ResourceManager,
loader: ResourceLoader,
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

    const resources = ResourceManager.init(allocator);

    return .{
        .allocator = allocator,
        .random = Random.init(),
        .settings = .{},
        .resources = resources,
        .loader = ResourceLoader.init(),
    };
}

pub fn deinit(self: *Self) void {
    self.resources.deinit();
    platform.closeAudio();
    platform.closeWindow();
}

pub fn run(self: *Self) !void {
    try self.loadResources();

    if (platform.shouldClose() or self.exit_required)
        return;

    try self.waitForStart();

    if (platform.shouldClose() or self.exit_required)
        return;

    const main_menu = try MainMenu.init(&self.resources);

    var music = try MusicPlayer.init(&self.resources);
    music.play(&self.resources, .main_menu);

    var session: Session = .{
        .state = .{
            .main_menu = main_menu,
        },
        .music = music,
    };
    defer session.deinit();

    try self.runSession(&session);
}

fn loadResources(self: *Self) !void {
    var elapsed: f32 = 0.0;

    while (
        !self.loader.isComplete() and
        !platform.shouldClose() and
        !self.exit_required
    ) {
        try self.loader.loadNext(&self.resources);

        elapsed += @min(platform.deltaTime(), 0.1);

        platform.beginFrame();
        defer platform.endFrame();

        try loadingScreen.draw(elapsed);
    }
}

fn waitForStart(self: *Self) !void {
    _ = platform.consumeAnyKeyPress();

    var first_frame = true;

    while (!platform.shouldClose() and !self.exit_required) {
        platform.beginFrame();
        defer platform.endFrame();

        try loadingScreen.drawPressToStart();

        if (
            !first_frame and
            (platform.consumeAnyKeyPress() or
                platform.isMouseLeftButtonPressed())
        ) {
            return;
        }

        first_frame = false;
    }
}

fn runSession(self: *Self, session: *Session) !void {
    while (!platform.shouldClose() and !self.exit_required) {
        const input = Input.poll();

        const frame_time = platform.deltaTime();
        const delta_time = @min(frame_time, 0.1);
        const command: AppCommand = switch (session.state) {
            .main_menu => |*main_menu| main_menu.update(input),
            .gameplay => |*gameplay| try gameplay.update(
                &self.resources,
                input,
                &self.settings,
                delta_time,
            ),
        };

        try self.applyCommand(session, command);

        if (self.exit_required)
            break;

        session.music.update(&self.resources);

        platform.beginFrame();
        defer platform.endFrame();

        const resolution: Vec2 = .{
            .x = platform.screenWidth(),
            .y = platform.screenHeight(),
        };
        switch (session.state) {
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
    session: *Session,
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
            session.state.deinit();
            session.state = .{
                .gameplay = gameplay,
            };
            session.music.play(&self.resources, .level_1);
        },
        .return_to_menu => {
            const main_menu = try MainMenu.init(
                &self.resources
            );
            session.state.deinit();
            session.state = .{
                .main_menu = main_menu,
            };
            session.music.play(&self.resources, .main_menu);
        },
        .exit => {
            self.exit_required = true;
        },
    }
}
