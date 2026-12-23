const ResourceManager = @import("resource_manager.zig");

pub const ResourceLoader = struct {
    next_asset: usize = 0,

    pub fn init() ResourceLoader {
        return .{};
    }

    pub fn isComplete(self: *const ResourceLoader) bool {
        return self.next_asset >= assets.len;
    }

    pub fn loadNext(self: *ResourceLoader, resources: *ResourceManager) !void {
        if (self.next_asset >= assets.len)
            return;

        const asset = assets[self.next_asset];

        switch (asset.kind) {
            .shader => _ = try resources.loadShader(asset.id, asset.path),
            .texture => _ = try resources.loadTexture(asset.id, asset.path),
            .sound => _ = try resources.loadSound(asset.id, asset.path),
            .music => _ = try resources.loadMusic(asset.id, asset.path),
        }

        self.next_asset += 1;
    }
};

const Kind = enum {
    shader,
    texture,
    sound,
    music,
};

const Asset = struct {
    kind: Kind,
    id: []const u8,
    path: [:0]const u8,
};

const assets = [_]Asset{
    .{
        .kind = .shader,
        .id = "shader/starfield",
        .path = "starfield.fs",
    },
    .{
        .kind = .texture,
        .id = "texture/player",
        .path = "star-warior-sheet-160-600.png",
    },
    .{
        .kind = .texture,
        .id = "texture/player_projectile",
        .path = "bolts-64-32.png",
    },
    .{
        .kind = .texture,
        .id = "texture/enemy_small",
        .path = "enemy-organic-small-160-80.png",
    },
    .{
        .kind = .texture,
        .id = "texture/enemy_medium",
        .path = "enemy-organic-medium-256-128.png",
    },
    .{
        .kind = .texture,
        .id = "texture/enemy_big",
        .path = "enemy-organic-big-320-160.png",
    },
    .{
        .kind = .texture,
        .id = "texture/explosion_organic",
        .path = "explosion-organic.png",
    },
    .{
        .kind = .sound,
        .id = "sound/player_shot",
        .path = "blaster.wav",
    },
    .{
        .kind = .sound,
        .id = "sound/explosion-organic-small",
        .path = "organic_enemy_explosion1.wav",
    },
    .{
        .kind = .sound,
        .id = "sound/explosion-organic-medium",
        .path = "organic_enemy_explosion2.wav",
    },
    .{
        .kind = .sound,
        .id = "sound/explosion-organic-big",
        .path = "organic_enemy_explosion3.wav",
    },
    .{
        .kind = .music,
        .id = "music/main-theme",
        .path = "main_theme.ogg",
    },
    .{
        .kind = .music,
        .id = "music/organic-level1",
        .path = "organic_level1.ogg",
    },
};
