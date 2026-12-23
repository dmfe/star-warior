const rendering = @import("rendering");

pub fn draw(time: f32) !void {
    const dot_count: u32 =
        @as(u32, @intFromFloat(@max(time, 0.0) * 3.0)) % 3 + 1;

    const text: [:0]const u8 = switch (dot_count) {
        1 => "Loading.",
        2 => "Loading..",
        else => "Loading...",
    };

    try rendering.drawCenteredText(
        text,
        30.0,
        1.0,
        .white,
    );
}

pub fn drawPressToStart() !void {
    try rendering.drawCenteredText(
        "PRESS TO START",
        40.0,
        1.0,
        .white,
    );
}
