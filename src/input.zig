const raylib = @import("raylib");
const game_state = @import("game_state.zig");

const GameState = game_state.GameState;

// =============================================================================
// Input Handling
// =============================================================================

/// Processes player input and updates paddle positions accordingly.
/// Player 1 uses W/S keys, Player 2 uses I/K keys.
/// This should be called once per frame during the update phase.
pub fn handleInput(state: *GameState) void {
    handlePlayer1Input(state);
    handlePlayer2Input(state);
}

/// Handles input for player 1 (left paddle).
/// W key moves the paddle up, S key moves it down.
fn handlePlayer1Input(state: *GameState) void {
    if (raylib.isKeyDown(raylib.KeyboardKey.w)) {
        state.paddle_p1.moveUp();
    }
    if (raylib.isKeyDown(raylib.KeyboardKey.s)) {
        state.paddle_p1.moveDown();
    }
}

/// Handles input for player 2 (right paddle).
/// I key moves the paddle up, K key moves it down.
fn handlePlayer2Input(state: *GameState) void {
    if (raylib.isKeyDown(raylib.KeyboardKey.i)) {
        state.paddle_p2.moveUp();
    }
    if (raylib.isKeyDown(raylib.KeyboardKey.k)) {
        state.paddle_p2.moveDown();
    }
}

/// Checks if the game reset key has been pressed.
/// Returns true if the R key was pressed this frame.
pub fn isResetPressed() bool {
    return raylib.isKeyPressed(raylib.KeyboardKey.r);
}

/// Checks if the pause toggle key has been pressed.
/// Returns true if the Space key was pressed this frame.
pub fn isPausePressed() bool {
    return raylib.isKeyPressed(raylib.KeyboardKey.space);
}
