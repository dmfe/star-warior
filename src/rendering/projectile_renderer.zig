const core = @import("core");
const resource_module = @import("resources");

const Projectile = core.Projectile;

const ResourceManager = resource_module.ResourceManager;
const TextureHandle = resource_module.TextureHandle;

const SpriteSheet = @import("sprite_sheet.zig");
const SpriteAnimation = @import("sprite_animation.zig");

const Self = @This();
texture: TextureHandle,
sheet: SpriteSheet,
frame_duration: f32,

pub fn init(
    resources: *const ResourceManager,
) !Self {
    return .{
        .texture = try resources.requireTexture(
            "texture/player_projectile",
        ),
        .sheet = .{
            .rows = 1,
            .columns = 2,
        },
        .frame_duration = 0.08,
    };
}

pub fn draw(
    self: *const Self,
    resources: *const ResourceManager,
    projectiles: []const Projectile,
) void {
    const texture = resources.getTextureConst(
        self.texture,
    ) orelse return;

    for (projectiles) |projectile| {
        const frame = SpriteAnimation.frameAtTime(
            projectile.age,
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
            projectile.body.position,
            .{
                .x = source.width,
                .y = source.height,
            },
            .white,
        );
    }
}

