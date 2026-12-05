const core = @import("core");
const common = @import("common");
const resource_module = @import("resources");

const Color = common.Color;

const Explosion = core.Explosion;

const ResourceManager = resource_module.ResourceManager;
const TextureHandle = resource_module.TextureHandle;

const SpriteAnimation = @import("sprite_animation.zig");
const SpriteSheet = @import("sprite_sheet.zig");

const Self = @This();
texture: TextureHandle,
sheet: SpriteSheet = .{
    .rows = 1,
    .columns = 5,
},

pub fn init(
    resources: *const ResourceManager,
) !Self {
    return .{
        .texture = try resources.requireTexture(
            "texture/explosion_organic"
        ),
    };
}

pub fn draw(
    self: *const Self,
    resources: *const ResourceManager,
    explosions: []const Explosion,
) void {
    const texture = resources.getTextureConst(
        self.texture,
    ) orelse return;

    for (explosions) |explosion| {
        for (explosion.particles[0..explosion.particle_count]) |particle| {
            if (particle.expired())
                continue;

            const frame = SpriteAnimation.frameAtProgress(
                particle.progress(),
                self.sheet.columns,
            );

            const source = self.sheet.frameRegion(
                texture.width(),
                texture.height(),
                0,
                frame,
            );

            var tint = Color.white;
            const remaining = 1.0 - particle.progress();
            tint.a = @intFromFloat(255.0 * remaining);

            const diameter = particle.radius * 2.0;

            texture.drawRegion(
                source,
                particle.position,
                .{
                    .x = diameter,
                    .y = diameter,
                },
                tint,
            );
        }
    }
}

