// TODO FIXES: 
//              - Snake Starts with 5 cells? why?


module GameEngine #(
    parameter int GRID_COLS = 8,
    parameter int GRID_ROWS = 8,
    parameter int GRID_CELLS = 64,
    parameter int SNAKE_LEN = 20,
    parameter int CELL_BITS = 6     // $clog2(64) = 6
) (
    input  logic clk,
    input  logic n_rst,
    input  logic [7:0] nes_data,
    input  logic nes_finished,
    // Move tick: 1-cycle pulse at game speed [10 Hz]
    output logic [19:0][6:0] snakeArray, // Snake body array: [6]=valid, [5:0]=cell index (0-63)
    output logic [CELL_BITS-1:0] apple_cell, // 6 bits pos
    output logic [1:0] game_state,
    output logic [5:0] head_cell_vga,
    output logic [4:0] score
);
    logic btn_start, btn_up, btn_down, btn_left, btn_right; // NES Buttons
    logic apple_eaten;
    logic move_tick;

    // https://tresi.github.io/nes/nes-data.gif
    assign btn_start = nes_data[4];
    assign btn_up = nes_data[3];
    assign btn_down = nes_data[2];
    assign btn_left = nes_data[1];
    assign btn_right = nes_data[0];

    // Direction FSM
    typedef enum logic [1:0] {
        DIR_UP = 2'b00,
        DIR_DOWN = 2'b01,
        DIR_LEFT = 2'b10,
        DIR_RIGHT = 2'b11
    } dir_t;

    dir_t current_dir, next_dir;

    // Buffer next direction on button press (any time).
    // Block 180-degree reversal based on current_dir.
    // NOTE: current_dir is only committed on move_tick — so rapid double-taps
    // between ticks will only register the last valid press.

    // Defining Game FSM States
    typedef enum logic [1:0] {
        S_IDLE = 2'd0,
        S_SPAWN = 2'd1,
        S_MOVING = 2'd2,
        S_GAME_OVER = 2'd3
    } state_t;

    state_t state;    
    always_ff @(posedge clk or negedge n_rst) begin
        if (!n_rst) begin
            next_dir <= DIR_RIGHT;
        end
        else if (state == S_IDLE) begin
            next_dir <= DIR_RIGHT;
        end
        else if (nes_finished) begin
            if (btn_up && current_dir != DIR_DOWN) begin
                next_dir <= DIR_UP;
            end
            else if (btn_down && current_dir != DIR_UP) begin
                next_dir <= DIR_DOWN;
            end
            else if (btn_left && current_dir != DIR_RIGHT) begin
                next_dir <= DIR_LEFT;
            end
            else if (btn_right && current_dir != DIR_LEFT) begin
                next_dir <= DIR_RIGHT;
            end
        end
    end


    logic [CELL_BITS-1:0] head_cell;
    assign head_cell = snakeArray[0][CELL_BITS-1:0];

    // MOVEMENT LOGIC:
    //   UP    = cell - 8   (previous row, same col)
    //   DOWN  = cell + 8   (next row, same col)
    //   LEFT  = cell - 1
    //   RIGHT = cell + 1

    logic [CELL_BITS-1:0] new_head_cell;
    //head_cell - CELL_BITS'(GRID_COLS);
    // always_comb begin
    //     case (current_dir)
    //         DIR_UP:    new_head_cell = head_cell - 6'd8;
    //         DIR_DOWN:  new_head_cell = head_cell + 6'd8;
    //         DIR_LEFT:  new_head_cell = head_cell - 1;
    //         DIR_RIGHT: new_head_cell = head_cell + 1;
    //         default:   new_head_cell = head_cell;
    //     endcase
    // end

    logic [2:0] head_col;
    assign head_col = head_cell[2:0]; // col = cell % 8 (low 3 bits for 8-wide grid)
    logic wall_hit, self_hit;

    always_comb begin
        // Top wall: already in row 0, trying to go up
        // Bottom wall: already in row 7, trying to go down
        // Left wall: already in col 0, trying to go left
        // Right wall: already in col 7, trying to go right
        wall_hit = (current_dir == DIR_UP && head_cell < CELL_BITS'(GRID_COLS)) || 
        (current_dir == DIR_DOWN && head_cell >= CELL_BITS'(GRID_CELLS - GRID_COLS)) ||
        (current_dir == DIR_LEFT && head_col == 3'b000) ||
        (current_dir == DIR_RIGHT && head_col == 3'b111);

        if (wall_hit) begin
            new_head_cell = head_cell;
        end
        else begin
        case (current_dir)
            DIR_UP:    new_head_cell = head_cell - 6'd8;
            DIR_DOWN:  new_head_cell = head_cell + 6'd8;
            DIR_LEFT:  new_head_cell = head_cell - 1;
            DIR_RIGHT: new_head_cell = head_cell + 1;
            default:   new_head_cell = head_cell;
        endcase       
        end
        head_cell_vga = new_head_cell;
    end

    always_comb begin
        self_hit = 1'b0;
        for (int i = 1; i < SNAKE_LEN; i++) begin
            if (snakeArray[i][6] && (snakeArray[i][5:0] == new_head_cell)) begin
                self_hit = 1'b1;
            end
        end
    end

    assign apple_eaten = snakeArray[0][6] && (new_head_cell == apple_cell); // Apple eaten: head is about to move onto apple cell

    logic [$clog2(SNAKE_LEN) - 1:0] snake_length;  // Snake Length

    logic [7:0] lfsr; // LFSR 8 bit num

    always_ff @(posedge clk or negedge n_rst) begin
        if (!n_rst) begin
        lfsr <= 8'hAC; // Non-zero seed
        end
        else begin
        lfsr <= {lfsr[6:0], lfsr[7] ^ lfsr[5] ^ lfsr[4] ^ lfsr[3]};
        end
    end

    logic [CELL_BITS-1:0] rand_cell;
    assign rand_cell = lfsr[5:0]; // 0–63 direct truncation

    // Finite State Machine Implementation
    always_ff @(posedge clk or negedge n_rst) begin
        if (!n_rst) begin
            state <= S_IDLE;
            current_dir <= DIR_RIGHT;
            snake_length <= 'd1;
            apple_cell <= 6'd2;

            for (int i = 0; i < SNAKE_LEN; i++) begin
                snakeArray[i] <= 7'd0;
            end
            // Set Initial snake position here
            snakeArray[0] <= {1'b1, 6'd0};
            // snakeArray[1] <= {1'b1, 6'd0};
            // snakeArray[2] <= {1'b1, 6'd0};

        end
        else begin
            case (state)

                S_IDLE: begin
                    if (nes_finished && btn_start && state == S_IDLE) begin
                        state <= S_SPAWN;
                    end
                end

                // SPAWN APPLE: Keep spawning until it lands on an unblocked cell.
                S_SPAWN: begin
                    begin : spawn_block
                        logic apple_blocked;
                        apple_blocked = 1'b0;
                        for (int i = 0; i < SNAKE_LEN; i++) begin
                            if (snakeArray[i][6] && snakeArray[i][5:0] == rand_cell) begin
                                apple_blocked = 1'b1;
                            end
                        end
                        if (!apple_blocked) begin
                            apple_cell <= rand_cell;
                            state      <= S_MOVING;
                        end
                        // else: LFSR keeps running, retry next cycle
                    end
                end

                S_MOVING: begin
                    if (move_tick) begin

                        current_dir <= next_dir; // Update current direction

                        if (wall_hit || self_hit) begin // Collision logic
                            state <= S_GAME_OVER;

                        end 
                        else begin   // Update snake body
                            for (int i = SNAKE_LEN - 1; i > 0; i--) begin
                                if (i <= int'(snake_length)) begin
                                    snakeArray[i] <= snakeArray[i - 1];
                                end
                                else begin
                                    snakeArray[i] <= 7'd0000000;
                                end
                            end

                            snakeArray[0] <= {1'b1, new_head_cell}; // new head cell spawn

                            // Apple eaten: grow snake and respawn apple
                            if (apple_eaten) begin
                                if (snake_length < 5'd20) begin
                                    snake_length <= snake_length + 1;
                                end
                                state <= S_SPAWN;
                            end
                        end
                    end
                end

                S_GAME_OVER: begin
                    // Hold until Start is pressed, then fully reset
                    if (nes_finished && btn_start) begin
                        state <= S_IDLE;
                        current_dir <= DIR_RIGHT;
                        snake_length <= 'd1;
                        for (int i = 0; i < SNAKE_LEN; i++) begin
                            snakeArray[i] <= 7'd0;
                        end

                        snakeArray[0] <= {1'b1, 6'd0};
                        // snakeArray[1] <= {1'b1, 6'd0};
                        // snakeArray[2] <= {1'b1, 6'd0};
                    end
                end

                default: state <= S_IDLE;

            endcase
        end
    end

    always_comb begin
        case (state)
            S_IDLE: game_state = 2'd0;
            S_SPAWN: game_state = 2'd1;
            S_MOVING: game_state = 2'd2;
            S_GAME_OVER: game_state = 2'd3;
            default: game_state = 2'd0;
        endcase
    end

    move_tick_gen u_move(.clk(clk), .n_rst(n_rst), .move_tick(move_tick));

    always_comb begin
        score = snake_length;
    end

endmodule