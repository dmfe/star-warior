const core = @import("core");
const resources_module = @import("resources");

const Enemy = core.Enemy;

const ResourceManager = resources_module.ResourceManager;
const TextureHandle = resources_module.TextureHandle;

const SpriteAnimation = @import("sprite_animation.zig");
const SpriteSheet = @import("sprite_sheet.zig");

const Self = @This();
small_texture: TextureHandle,
medium_texture: TextureHandle,
big_texture: TextureHandle,
sheet: SpriteSheet = .{
    .rows = 1,
    .columns = 2,
},
frame_duration: f32 = 0.12,

pub fn init(
    resources: *const ResourceManager,
) !Self {
    return .{
        .small_texture = try resources.requireTexture(
            "texture/enemy_small",
        ),
        .medium_texture = try resources.requireTexture(
            "texture/enemy_medium",
        ),
        .big_texture = try resources.requireTexture(
            "texture/enemy_big",
        ),
    };
}

pub fn draw(
    self: *const Self,
    resources: *const ResourceManager,
    enemies: []const Enemy,
) void {
    for (enemies) |enemy| {
        const texture = resources.getTextureConst(
            self.textureHandle(enemy.kind)
        ) orelse continue;
        const frame = SpriteAnimation.frameAtTime(
            enemy.age,
            self.frame_duration,
            self.sheet.columns,
        );
        const source = self.sheet.frameRegion(
            texture.width(),
            texture.height(),
            0,
            frame,
        );

        texture.drawRegion(
            source,
            enemy.body.position,
            .{
                .x = source.width,
                .y = source.height,
            },
            .white,
        );
    }
}

fn textureHandle(
    self: *const Self,
    kind: Enemy.Kind,
) TextureHandle {
    return switch (kind) {
        .small => self.small_texture,
        .medium => self.medium_texture,
        .big => self.big_texture,
    };
}

