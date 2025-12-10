const std = @import("std");
const raylib = @import("raylib");

const constants = @import("constants.zig");
const game_state = @import("game_state.zig");
const physics = @import("physics.zig");
const render = @import("render.zig");
const input = @import("input.zig");

const GameState = game_state.GameState;

// =============================================================================
// Main Entry Point
// =============================================================================

/// Entry point for the Pong game.
/// Initializes the window, game state, and runs the main game loop.
pub fn main() !void {
    // Initialize random number generator using current time
    const nano: i64 = @truncate(std.time.nanoTimestamp());
    const seed: u64 = @intCast(if (nano < 0) -nano else nano);

    // Initialize raylib window
    raylib.initWindow(
        @intFromFloat(constants.WIDTH),
        @intFromFloat(constants.HEIGHT),
        constants.WINDOW_TITLE,
    );
    defer raylib.closeWindow();

    raylib.setTargetFPS(constants.TARGET_FPS);

    // Initialize game state
    var state = GameState.init(seed);

    // Main game loop
    while (!raylib.windowShouldClose()) {
        update(&state);
        render.render(&state);
    }
}

// =============================================================================
// Game Update
// =============================================================================

/// Updates the game state for one frame.
/// Handles input, physics, and scoring.
fn update(state: *GameState) void {
    // Handle game reset (works anytime)
    if (input.isResetPressed()) {
        state.resetGame();
        return;
    }

    // Handle pause toggle
    if (input.isPausePressed()) {
        state.togglePause();
    }

    // Don't update game logic if paused or game over
    if (state.isPaused() or state.isGameOver()) {
        return;
    }

    // Handle player input
    input.handleInput(state);

    // Update ball position
    physics.updateBallPosition(state);

    // Handle collisions and check for scoring
    const scoring_result = physics.handleCollisions(state);

    // Process scoring if a player scored
    physics.processScoring(state, scoring_result);

    // Check for winner
    state.checkForWinner();
}
