const raylib = @import("raylib");

// =============================================================================
// Window Configuration
// =============================================================================

/// Width of the game window in pixels
pub const WIDTH: f32 = 1280;

/// Height of the game window in pixels
pub const HEIGHT: f32 = 720;

/// Target frames per second
pub const TARGET_FPS: i32 = 60;

/// Window title
pub const WINDOW_TITLE = "Pong";

// =============================================================================
// Color Palette
// =============================================================================

/// Background color of the game
pub const BackgroundColor: raylib.Color = color(0x1E1E1EFF);

/// Color used for paddles
pub const PaddleColor: raylib.Color = color(0x4DB6ACFF);

/// Color used for the ball
pub const BallColor: raylib.Color = color(0x6699CCFF);

/// Color used for score text
pub const ScoreColor: raylib.Color = color(0xFFFFFFFF);

/// Color used for the center line
pub const CenterLineColor: raylib.Color = color(0x444444FF);

// =============================================================================
// Paddle Configuration
// =============================================================================

/// Width of each paddle in pixels
pub const PaddleWidth: f32 = 20.0;

/// Height of each paddle in pixels
pub const PaddleHeight: f32 = 100.0;

/// Distance from the edge of the screen to the paddle
pub const PaddleOffset: f32 = 50.0;

/// Speed at which paddles move (pixels per frame)
pub const PaddleMoveSpeed: f32 = 5.0;

// =============================================================================
// Ball Configuration
// =============================================================================

/// Radius of the ball in pixels
pub const BallRadius: f32 = 14.0;

/// Speed at which the ball moves (pixels per frame)
pub const BallSpeed: f32 = 5.0;

/// Maximum launch angle deviation from horizontal (in degrees)
/// The ball will launch between -MAX_LAUNCH_ANGLE and +MAX_LAUNCH_ANGLE
pub const MaxLaunchAngle: f32 = 30.0;

// =============================================================================
// UI Configuration
// =============================================================================

/// Font size for the score display
pub const ScoreFontSize: i32 = 48;

/// Vertical offset for score display from top of screen
pub const ScoreYOffset: i32 = 20;

/// Horizontal offset for player 1 score from center
pub const ScoreP1XOffset: i32 = 100;

/// Horizontal offset for player 2 score from center
pub const ScoreP2XOffset: i32 = 100;

// =============================================================================
// Utility Functions
// =============================================================================

/// Converts a 0xRRGGBBAA u32 value to a raylib.Color.
/// This allows for convenient hex color definitions at compile time.
pub fn color(comptime value: u32) raylib.Color {
    return .{
        .r = @as(u8, (value >> 24) & 0xFF),
        .g = @as(u8, (value >> 16) & 0xFF),
        .b = @as(u8, (value >> 8) & 0xFF),
        .a = @as(u8, value & 0xFF),
    };
}
