const rl = @import("raylib");
const common = @import("common");
const Color = common.Color;
const Button = common.Button;
const Vec2 = common.Vec2;

// Window
pub fn initWindow(width: i32, height: i32, title: [:0]const u8, resizable: bool) void {
    rl.setConfigFlags(.{ .window_resizable = resizable });
    rl.initWindow(width, height, title);
    rl.setTargetFPS(60);
    rl.setExitKey(.null);
}

pub fn closeWindow() void {
    rl.closeWindow();
}

pub fn shouldClose() bool {
    return rl.windowShouldClose();
}

// Sound
pub fn initAudio() void {
    rl.initAudioDevice();
}

pub fn closeAudio() void {
    rl.closeAudioDevice();
}

// Time / size / frame
pub fn getTime() f64 {
    return rl.getTime();
}

pub fn deltaTime() f32 {
    return rl.getFrameTime();
}

pub fn getFPS() i32 {
    return rl.getFPS();
}

pub fn screenWidth() f32 {
    return @floatFromInt(rl.getScreenWidth());
}

pub fn screenHeight() f32 {
    return @floatFromInt(rl.getScreenHeight());
}

// Input
pub fn isKeyDown(button: Button) bool {
    return rl.isKeyDown(toRaylibKey(button));
}

pub fn isKeyPressed(button: Button) bool {
    return rl.isKeyPressed(toRaylibKey(button));
}

pub fn consumeAnyKeyPress() bool {
    var pressed = false;

    while (rl.getKeyPressed() != .null) {
        pressed = true;
    }

    return pressed;
}

pub fn isMouseLeftButtonPressed() bool {
    return rl.isMouseButtonPressed(.left);
}

// Frame
pub fn beginFrame() void {
    rl.beginDrawing();
    rl.clearBackground(.black);
}

pub fn endFrame() void {
    rl.endDrawing();
}

// Primitive drawing
pub fn drawRect(x: f32, y: f32, w: f32, h: f32, color: Color) void {
    rl.drawRectangleRec(.{
        .x = x,
        .y = y,
        .width = w,
        .height = h,
    },
    .{
        .r = color.r,
        .g = color.g,
        .b = color.b,
        .a = color.a,
    });
}

pub fn drawCircle(x: f32, y: f32, radius: f32, color: Color) void {
    rl.drawCircleV(.{ .x = x, .y = y }, radius, .{
        .r = color.r,
        .g = color.g,
        .b = color.b,
        .a = color.a,
    });
}

pub fn drawText(text: [:0]const u8, x: i32, y: i32, size: i32, color: Color) void {
    rl.drawText(text, x, y, size, .{
        .r = color.r,
        .g = color.g,
        .b = color.b,
        .a = color.a,
    });
}


pub fn measureText(text: [:0]const u8, font_size: f32) !Vec2 {
    const font = try rl.getFontDefault();
    const size = rl.measureTextEx(font, text, font_size, 1.0);
    return .{
        .x = size.x,
        .y = size.y,
    };
}

fn toRaylibKey(button: Button) rl.KeyboardKey {
    return switch (button) {
        .left => .left,
        .right => .right,
        .up => .up,
        .down => .down,
        .space => .space,
        .escape => .escape,
        .i => .i,
    };
}
