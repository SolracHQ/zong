const std = @import("std");
const raylib = @import("raylib");
const raymath = raylib.math;
const constants = @import("constants.zig");
const game_state = @import("game_state.zig");

const GameState = game_state.GameState;

// =============================================================================
// Ball Movement
// =============================================================================

/// Updates the ball position based on its current direction and speed.
/// This should be called once per frame.
pub fn updateBallPosition(state: *GameState) void {
    state.ball.position.x += state.ball.direction.x * constants.BallSpeed;
    state.ball.position.y += state.ball.direction.y * constants.BallSpeed;
}

// =============================================================================
// Collision Detection & Response
// =============================================================================

/// Result of checking for scoring (ball going off screen)
pub const ScoringResult = enum {
    none,
    player1_scored,
    player2_scored,
};

/// Handles all collision detection and response for the ball.
/// This includes collisions with screen boundaries (top/bottom) and paddles.
/// Returns whether a player has scored.
pub fn handleCollisions(state: *GameState) ScoringResult {
    // Check for scoring first (ball going past paddles)
    const scoring_result = checkScoring(state);
    if (scoring_result != .none) {
        return scoring_result;
    }

    // Ball collision with top and bottom walls
    handleWallCollisions(state);

    // Ball collision with paddles
    handlePaddleCollisions(state);

    return .none;
}

/// Checks if the ball has gone past a paddle (scoring condition).
fn checkScoring(state: *GameState) ScoringResult {
    // Ball went past left edge - Player 2 scores
    if (state.ball.position.x + constants.BallRadius < 0) {
        return .player2_scored;
    }

    // Ball went past right edge - Player 1 scores
    if (state.ball.position.x - constants.BallRadius > constants.WIDTH) {
        return .player1_scored;
    }

    return .none;
}

/// Handles ball collision with top and bottom walls.
/// Bounces the ball by inverting its vertical direction.
fn handleWallCollisions(state: *GameState) void {
    const ball_top = state.ball.position.y - constants.BallRadius;
    const ball_bottom = state.ball.position.y + constants.BallRadius;

    // Collision with top wall
    if (ball_top <= 0) {
        state.ball.direction.y = @abs(state.ball.direction.y);
        state.ball.position.y = constants.BallRadius;
    }

    // Collision with bottom wall
    if (ball_bottom >= constants.HEIGHT) {
        state.ball.direction.y = -@abs(state.ball.direction.y);
        state.ball.position.y = constants.HEIGHT - constants.BallRadius;
    }
}

/// Handles ball collision with both paddles.
/// Bounces the ball and prevents it from sticking inside the paddle.
fn handlePaddleCollisions(state: *GameState) void {
    // Collision with player 1 paddle (left side)
    if (raylib.checkCollisionCircleRec(
        state.ball.position,
        constants.BallRadius,
        state.paddle_p1.rect,
    )) {
        handlePaddle1Collision(state);
    }

    // Collision with player 2 paddle (right side)
    if (raylib.checkCollisionCircleRec(
        state.ball.position,
        constants.BallRadius,
        state.paddle_p2.rect,
    )) {
        handlePaddle2Collision(state);
    }
}

/// Handles collision response for player 1's paddle.
/// The ball bounces to the right and is repositioned to prevent sticking.
fn handlePaddle1Collision(state: *GameState) void {
    // Ensure ball moves to the right
    state.ball.direction.x = @abs(state.ball.direction.x);

    // Reposition ball to prevent sticking inside paddle
    state.ball.position.x = state.paddle_p1.rect.x +
        constants.PaddleWidth +
        constants.BallRadius;

    // Add some variation based on where the ball hit the paddle
    addPaddleHitVariation(state, state.paddle_p1.rect);
}

/// Handles collision response for player 2's paddle.
/// The ball bounces to the left and is repositioned to prevent sticking.
fn handlePaddle2Collision(state: *GameState) void {
    // Ensure ball moves to the left
    state.ball.direction.x = -@abs(state.ball.direction.x);

    // Reposition ball to prevent sticking inside paddle
    state.ball.position.x = state.paddle_p2.rect.x - constants.BallRadius;

    // Add some variation based on where the ball hit the paddle
    addPaddleHitVariation(state, state.paddle_p2.rect);
}

/// Adds variation to the ball's vertical direction based on where it hits the paddle.
/// Hitting the top of the paddle sends the ball upward, bottom sends it downward.
fn addPaddleHitVariation(state: *GameState, paddle_rect: raylib.Rectangle) void {
    const paddle_center_y = paddle_rect.y + constants.PaddleHeight / 2;
    const hit_offset = state.ball.position.y - paddle_center_y;

    // Normalize the offset to a range of -1 to 1
    const normalized_offset = hit_offset / (constants.PaddleHeight / 2);

    // Apply a portion of this offset to the ball's direction
    const max_angle_influence: f32 = 0.5;
    state.ball.direction.y += normalized_offset * max_angle_influence;

    // Re-normalize the direction vector to maintain consistent speed
    state.ball.direction = raymath.vector2Normalize(state.ball.direction);
}

/// Processes the scoring result and updates the game state accordingly.
/// Increments the appropriate player's score and resets the ball.
pub fn processScoring(state: *GameState, result: ScoringResult) void {
    switch (result) {
        .player1_scored => {
            state.score.incrementP1();
            // Ball goes towards player 2 (who was scored on)
            state.resetBallAfterScore(false);
        },
        .player2_scored => {
            state.score.incrementP2();
            // Ball goes towards player 1 (who was scored on)
            state.resetBallAfterScore(true);
        },
        .none => {},
    }
}
