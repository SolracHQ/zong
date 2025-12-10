const std = @import("std");
const raylib = @import("raylib");
const constants = @import("constants.zig");
const game_state = @import("game_state.zig");

const GameState = game_state.GameState;
const Paddle = game_state.Paddle;
const Ball = game_state.Ball;
const Score = game_state.Score;

// =============================================================================
// Main Render Function
// =============================================================================

/// Renders the current game state to the screen.
/// This is the main entry point for all rendering operations.
/// Draws the background, center line, paddles, ball, and score.
pub fn render(state: *const GameState) void {
    raylib.beginDrawing();
    defer raylib.endDrawing();

    // Clear background
    raylib.clearBackground(constants.BackgroundColor);

    // Draw court elements
    drawCenterLine();

    // Draw game objects
    drawPaddle(&state.paddle_p1);
    drawPaddle(&state.paddle_p2);
    drawBall(&state.ball);

    // Draw UI
    drawScore(&state.score);

    // Draw overlay messages
    if (state.isGameOver()) {
        drawGameOverOverlay(state);
    } else if (state.isPaused()) {
        drawPauseOverlay();
    }
}

// =============================================================================
// Court Drawing Functions
// =============================================================================

/// Draws the dashed center line that divides the court.
/// This is a visual element that helps players orient themselves.
fn drawCenterLine() void {
    const center_x: i32 = @intFromFloat(constants.WIDTH / 2);
    const dash_height: i32 = 20;
    const gap_height: i32 = 10;
    const dash_width: i32 = 4;
    const total_height: i32 = @intFromFloat(constants.HEIGHT);

    var y: i32 = 0;
    while (y < total_height) {
        raylib.drawRectangle(
            center_x - dash_width / 2,
            y,
            dash_width,
            dash_height,
            constants.CenterLineColor,
        );
        y += dash_height + gap_height;
    }
}

// =============================================================================
// Game Object Drawing Functions
// =============================================================================

/// Draws a single paddle to the screen.
/// Uses the paddle's position and size from its rectangle.
fn drawPaddle(paddle: *const Paddle) void {
    raylib.drawRectangleV(
        paddle.getPosition(),
        paddle.getSize(),
        constants.PaddleColor,
    );
}

/// Draws the ball to the screen as a filled circle.
fn drawBall(ball: *const Ball) void {
    raylib.drawCircleV(
        ball.position,
        constants.BallRadius,
        constants.BallColor,
    );
}

// =============================================================================
// UI Drawing Functions
// =============================================================================

/// Draws the current score for both players.
/// Player 1's score is displayed on the left side, player 2's on the right.
fn drawScore(score: *const Score) void {
    const center_x: i32 = @intFromFloat(constants.WIDTH / 2);

    // Format score strings
    var p1_score_buf: [16]u8 = undefined;
    var p2_score_buf: [16]u8 = undefined;

    const p1_score_str = std.fmt.bufPrint(&p1_score_buf, "{d}", .{score.p1}) catch "?";
    const p2_score_str = std.fmt.bufPrint(&p2_score_buf, "{d}", .{score.p2}) catch "?";

    // Player 1 score (left side)
    drawText(
        p1_score_str,
        center_x - constants.ScoreP1XOffset,
        constants.ScoreYOffset,
        constants.ScoreFontSize,
        constants.ScoreColor,
    );

    // Player 2 score (right side)
    drawText(
        p2_score_str,
        center_x + constants.ScoreP2XOffset,
        constants.ScoreYOffset,
        constants.ScoreFontSize,
        constants.ScoreColor,
    );
}

// =============================================================================
// Text Drawing Utilities
// =============================================================================

/// Draws text at the specified position.
/// This is a wrapper around raylib's drawText that handles slice to pointer conversion.
fn drawText(
    text: []const u8,
    x: i32,
    y: i32,
    font_size: i32,
    text_color: raylib.Color,
) void {
    // We need a null-terminated string for raylib
    // Since we're using small score strings, we can use a stack buffer
    var buf: [17]u8 = undefined;
    if (text.len < buf.len) {
        @memcpy(buf[0..text.len], text);
        buf[text.len] = 0;
        raylib.drawText(
            @ptrCast(&buf),
            x,
            y,
            font_size,
            text_color,
        );
    }
}

// =============================================================================
// Overlay Drawing Functions
// =============================================================================

/// Draws a semi-transparent overlay when the game is paused.
fn drawPauseOverlay() void {
    const center_x: i32 = @intFromFloat(constants.WIDTH / 2);
    const center_y: i32 = @intFromFloat(constants.HEIGHT / 2);

    // Draw semi-transparent background
    raylib.drawRectangle(
        0,
        0,
        @intFromFloat(constants.WIDTH),
        @intFromFloat(constants.HEIGHT),
        raylib.Color{ .r = 0, .g = 0, .b = 0, .a = 150 },
    );

    // Draw "PAUSED" text
    drawTextCentered("PAUSED", center_x, center_y - 40, 64, constants.ScoreColor);
    drawTextCentered("Press SPACE to resume", center_x, center_y + 30, 24, constants.ScoreColor);
    drawTextCentered("Press R to restart", center_x, center_y + 60, 24, constants.ScoreColor);
}

/// Draws the game over overlay showing the winner.
fn drawGameOverOverlay(state: *const GameState) void {
    const center_x: i32 = @intFromFloat(constants.WIDTH / 2);
    const center_y: i32 = @intFromFloat(constants.HEIGHT / 2);

    // Draw semi-transparent background
    raylib.drawRectangle(
        0,
        0,
        @intFromFloat(constants.WIDTH),
        @intFromFloat(constants.HEIGHT),
        raylib.Color{ .r = 0, .g = 0, .b = 0, .a = 150 },
    );

    // Determine winner text
    const winner = state.score.getWinner();
    if (winner == 1) {
        drawTextCentered("PLAYER 1 WINS!", center_x, center_y - 40, 64, constants.PaddleColor);
    } else {
        drawTextCentered("PLAYER 2 WINS!", center_x, center_y - 40, 64, constants.BallColor);
    }

    drawTextCentered("Press R to play again", center_x, center_y + 30, 24, constants.ScoreColor);
}

/// Draws text centered at the specified position.
/// Useful for displaying messages like "GAME OVER" or "PAUSED".
fn drawTextCentered(
    text: []const u8,
    center_x: i32,
    y: i32,
    font_size: i32,
    text_color: raylib.Color,
) void {
    var buf: [64]u8 = undefined;
    if (text.len < buf.len) {
        @memcpy(buf[0..text.len], text);
        buf[text.len] = 0;

        const text_width = raylib.measureText(@ptrCast(&buf), font_size);
        raylib.drawText(
            @ptrCast(&buf),
            center_x - @divTrunc(text_width, 2),
            y,
            font_size,
            text_color,
        );
    }
}
