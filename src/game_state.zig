const std = @import("std");
const raylib = @import("raylib");
const raymath = raylib.math;
const constants = @import("constants.zig");

/// Score needed to win the game
pub const WinningScore: u32 = 9;

// =============================================================================
// Score
// =============================================================================

/// Represents the score for both players
pub const Score = struct {
    p1: u32 = 0,
    p2: u32 = 0,

    /// Increments player 1's score
    pub fn incrementP1(self: *Score) void {
        self.p1 += 1;
    }

    /// Increments player 2's score
    pub fn incrementP2(self: *Score) void {
        self.p2 += 1;
    }

    /// Resets both scores to zero
    pub fn reset(self: *Score) void {
        self.p1 = 0;
        self.p2 = 0;
    }

    /// Checks if player 1 has won
    pub fn hasP1Won(self: Score) bool {
        return self.p1 >= WinningScore;
    }

    /// Checks if player 2 has won
    pub fn hasP2Won(self: Score) bool {
        return self.p2 >= WinningScore;
    }

    /// Checks if either player has won
    pub fn hasWinner(self: Score) bool {
        return self.hasP1Won() or self.hasP2Won();
    }

    /// Returns the winner (1 for player 1, 2 for player 2, 0 for no winner)
    pub fn getWinner(self: Score) u8 {
        if (self.hasP1Won()) return 1;
        if (self.hasP2Won()) return 2;
        return 0;
    }
};

// =============================================================================
// Paddle
// =============================================================================

/// Represents a paddle with its full rectangle bounds
pub const Paddle = struct {
    rect: raylib.Rectangle,

    /// Creates a new paddle at the specified x position, centered vertically
    pub fn init(x: f32) Paddle {
        return .{
            .rect = .{
                .x = x,
                .y = constants.HEIGHT / 2 - constants.PaddleHeight / 2,
                .width = constants.PaddleWidth,
                .height = constants.PaddleHeight,
            },
        };
    }

    /// Moves the paddle up by the move speed, clamping to screen bounds
    pub fn moveUp(self: *Paddle) void {
        self.rect.y = @max(0, self.rect.y - constants.PaddleMoveSpeed);
    }

    /// Moves the paddle down by the move speed, clamping to screen bounds
    pub fn moveDown(self: *Paddle) void {
        self.rect.y = @min(
            constants.HEIGHT - constants.PaddleHeight,
            self.rect.y + constants.PaddleMoveSpeed,
        );
    }

    /// Returns the position vector (top-left corner) of the paddle
    pub fn getPosition(self: Paddle) raylib.Vector2 {
        return .init(self.rect.x, self.rect.y);
    }

    /// Returns the size vector of the paddle
    pub fn getSize(_: Paddle) raylib.Vector2 {
        return .init(constants.PaddleWidth, constants.PaddleHeight);
    }

    /// Resets the paddle to its initial centered position
    pub fn reset(self: *Paddle) void {
        self.rect.y = constants.HEIGHT / 2 - constants.PaddleHeight / 2;
    }
};

// =============================================================================
// Ball
// =============================================================================

/// Represents the ball state including position and movement direction
pub const Ball = struct {
    position: raylib.Vector2,
    direction: raylib.Vector2,

    /// Creates a new ball centered on the screen with a random direction.
    /// The ball launches horizontally with a random angle between -30 and +30 degrees.
    /// The horizontal direction (left or right) is also randomized.
    pub fn init(random: std.Random) Ball {
        return Ball.initWithDirection(random, random.boolean());
    }

    /// Creates a new ball with a specific horizontal direction.
    /// `go_right`: if true, ball goes towards player 2; if false, towards player 1.
    /// The vertical angle is randomized between -30 and +30 degrees.
    pub fn initWithDirection(random: std.Random, go_right: bool) Ball {
        const direction = calculateLaunchDirection(random, go_right);

        return .{
            .position = .init(constants.WIDTH / 2, constants.HEIGHT / 2),
            .direction = direction,
        };
    }

    /// Resets the ball to center with a new random direction.
    /// `go_right`: determines the horizontal direction of the ball.
    pub fn reset(self: *Ball, random: std.Random, go_right: bool) void {
        self.position = .init(constants.WIDTH / 2, constants.HEIGHT / 2);
        self.direction = calculateLaunchDirection(random, go_right);
    }

    /// Returns the bounding rectangle for collision detection
    pub fn getBounds(self: Ball) raylib.Rectangle {
        return .{
            .x = self.position.x - constants.BallRadius,
            .y = self.position.y - constants.BallRadius,
            .width = constants.BallRadius * 2,
            .height = constants.BallRadius * 2,
        };
    }
};

/// Calculates the launch direction for the ball.
/// The angle is randomized between -MaxLaunchAngle and +MaxLaunchAngle degrees.
fn calculateLaunchDirection(random: std.Random, go_right: bool) raylib.Vector2 {
    // Generate random angle between -MaxLaunchAngle and +MaxLaunchAngle degrees
    const angle_degrees = (random.float(f32) * 2.0 - 1.0) * constants.MaxLaunchAngle;
    const angle_radians = angle_degrees * (std.math.pi / 180.0);

    // Calculate direction vector from angle
    var dir_x = @cos(angle_radians);
    const dir_y = @sin(angle_radians);

    // Flip horizontal direction if going left
    if (!go_right) {
        dir_x = -dir_x;
    }

    return raymath.vector2Normalize(.init(dir_x, dir_y));
}

// =============================================================================
// GameState
// =============================================================================

/// Contains the complete game state
pub const GameState = struct {
    score: Score,
    paddle_p1: Paddle,
    paddle_p2: Paddle,
    ball: Ball,
    prng: std.Random.DefaultPrng,
    paused: bool,
    game_over: bool,

    /// Initializes a new game state with default values
    pub fn init(seed: u64) GameState {
        var prng = std.Random.DefaultPrng.init(seed);
        const random = prng.random();

        return .{
            .score = .{},
            .paddle_p1 = Paddle.init(constants.PaddleOffset),
            .paddle_p2 = Paddle.init(constants.WIDTH - constants.PaddleOffset - constants.PaddleWidth),
            .ball = Ball.init(random),
            .prng = prng,
            .paused = true,
            .game_over = false,
        };
    }

    /// Returns a random number generator from the game state
    pub fn getRandom(self: *GameState) std.Random {
        return self.prng.random();
    }

    /// Toggles the paused state of the game
    pub fn togglePause(self: *GameState) void {
        if (!self.game_over) {
            self.paused = !self.paused;
        }
    }

    /// Returns true if the game is currently paused
    pub fn isPaused(self: GameState) bool {
        return self.paused;
    }

    /// Returns true if the game is over (a player has won)
    pub fn isGameOver(self: GameState) bool {
        return self.game_over;
    }

    /// Checks if there's a winner and updates game_over state
    pub fn checkForWinner(self: *GameState) void {
        if (self.score.hasWinner()) {
            self.game_over = true;
        }
    }

    /// Resets the ball after a point is scored.
    /// The ball will launch towards the player who was scored against.
    pub fn resetBallAfterScore(self: *GameState, scored_on_p1: bool) void {
        // Ball goes towards the player who was scored on
        self.ball.reset(self.getRandom(), scored_on_p1);
    }

    /// Resets the entire game to initial state
    pub fn resetGame(self: *GameState) void {
        self.score.reset();
        self.paddle_p1.reset();
        self.paddle_p2.reset();
        self.ball.reset(self.getRandom(), self.getRandom().boolean());
        self.paused = false;
        self.game_over = false;
    }
};
