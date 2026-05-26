module renderer (
    output logic [2:0] vga_rgb,
    input logic [19:0][6:0] snakeArray,    // 20x7 bit array containing the on/off state of a snake block ([#][6]) and the location of that block ([#][5:0])
    input logic [5:0] apple_cell,          // 6 bit signal containing the cell number the apple is in
    input logic game_over,                 // High if collision occurs ending game, low otherwise
    input logic [5:0] head_cell,           // 6-bit value for cell number where head of snake is located        
    input logic [5:0] cell_num,            // Current cell number pixel is present in
    input logic in_grid,                   // High if pixel is in game grid, low otherwise
    input logic in_d1,                     // High if pixel is in upper level digit display
    input logic in_d0,                     // High if pixel is in lower level digit display
    input logic [9:0] hcount,
    input logic [9:0] vcount,
    input logic [4:0] score                // Score count
);

    typedef enum logic [2:0] {
        BLACK = 3'b000,
        RED =   3'b100,
        GREEN = 3'b010,
        BLUE =  3'b001,
        WHITE = 3'b111,
        LIME = 3'b110,
        CYAN = 3'b011,
        MAGENTA = 3'b101
    } rgb_t;
    rgb_t rgb;

    logic [5:0][7:0] zero_d;
    logic [5:0][7:0] one_d;
    logic [5:0][7:0] two_d;
    logic [5:0][7:0] three_d;
    logic [5:0][7:0] four_d;
    logic [5:0][7:0] five_d;
    logic [5:0][7:0] six_d;
    logic [5:0][7:0] seven_d;
    logic [5:0][7:0] eight_d;
    logic [5:0][7:0] nine_d;

    logic [2:0] row;
    logic [2:0] column;
    logic [4:0] d0_digit;
    logic [1:0] d1_digit;
    
    // Updating ROM indeces using multiply-and-shift for division by 5
    // (value * 205) >> 10 approximates value / 5 in fixed-point (more hardware-efficient than division)
    /* verilator lint_off WIDTHTRUNC */
    assign row = ((hcount - 280) * 8'd205) >> 10;
    assign column = ((vcount - 445) * 8'd205) >> 10;
    /* verilator lint_on WIDTHTRUNC */
    
    // Pixel Color Logic Block
    always_comb begin
        // RGB Color Defaults to BLACK
        rgb = WHITE;

        if(!game_over) begin
            if(in_grid) begin
                if (cell_num == head_cell) begin
                    rgb = LIME;
                end
                else begin
                    rgb = BLACK;
                    
                    if (apple_cell == cell_num) begin
                        rgb = RED;
                    end
                    else begin
                        for(int i = 0; i<20; i++) begin
                            if(snakeArray[i][6] && snakeArray[i][5:0] == cell_num) begin
                                rgb = GREEN;
                            end 
                        end
                    end
                end
            end else if (in_d1) begin
                // code for setting the current pixel rgb value in d1 display region
                case(d1_digit)
                    0: rgb = zero_d[column][3'd7 - row]  ? BLACK : WHITE;
                    1: rgb = one_d[column][3'd7 - row]   ? BLACK : WHITE;
                    2: rgb = two_d[column][3'd7 - row]   ? BLACK : WHITE;
                    default: rgb = WHITE;
                endcase
            end else if (in_d0) begin
                // code for setting the current pixel rgb value in d1 display region
                case(score)
                    0: rgb = zero_d[column][3'd7 - row]  ? BLACK : WHITE;
                    1: rgb = one_d[column][3'd7 - row]   ? BLACK : WHITE;
                    2: rgb = two_d[column][3'd7 - row]   ? BLACK : WHITE;
                    3: rgb = three_d[column][3'd7 - row] ? BLACK : WHITE;
                    4: rgb = four_d[column][3'd7 - row]  ? BLACK : WHITE;
                    5: rgb = five_d[column][3'd7 - row]  ? BLACK : WHITE;
                    6: rgb = six_d[column][3'd7 - row]   ? BLACK : WHITE;
                    7: rgb = seven_d[column][3'd7 - row] ? BLACK : WHITE;
                    8: rgb = eight_d[column][3'd7 - row] ? BLACK : WHITE;
                    9: rgb = nine_d[column][3'd7 - row]  ? BLACK : WHITE;
                    10: rgb = zero_d[column][3'd7 - row]  ? BLACK : WHITE;
                    11: rgb = one_d[column][3'd7 - row]   ? BLACK : WHITE;
                    12: rgb = two_d[column][3'd7 - row]   ? BLACK : WHITE;
                    13: rgb = three_d[column][3'd7 - row] ? BLACK : WHITE;
                    14: rgb = four_d[column][3'd7 - row]  ? BLACK : WHITE;
                    15: rgb = five_d[column][3'd7 - row]  ? BLACK : WHITE;
                    16: rgb = six_d[column][3'd7 - row]   ? BLACK : WHITE;
                    17: rgb = seven_d[column][3'd7 - row] ? BLACK : WHITE;
                    18: rgb = eight_d[column][3'd7 - row] ? BLACK : WHITE;
                    19: rgb = nine_d[column][3'd7 - row]  ? BLACK : WHITE;
                    20: rgb = zero_d[column][3'd7 - row]  ? BLACK : WHITE;
                    default: rgb = WHITE;
                endcase
            end
        end
        
        vga_rgb = rgb;

        // case (rgb)
        //     BLACK: vga_rgb = 3'b000;
        //     WHITE: vga_rgb = 3'b111;
        //     RED: vga_rgb = 3'b100;
        //     GREEN: vga_rgb = 3'b010;
        //     BLUE: vga_rgb = 3'b001;
        //     default: vga_rgb = 3'b000;
        // endcase
    end

    // D0 digit value of Score

    // D1 digit value of Score
    always_comb begin
        d1_digit = 2'd0;
        if (score > 5'd19) begin
            d1_digit = 2'd2;
        end else if (score > 5'd9) begin
            d1_digit = 2'd1;
        end
    end

    // Encoded Digit ROM
        always_comb begin 
        zero_d[0] = 8'b00111100;  // was 00011000 — top bar now matches bottom
        zero_d[1] = 8'b00100100;
        zero_d[2] = 8'b00100100;
        zero_d[3] = 8'b00100100;
        zero_d[4] = 8'b00100100;
        zero_d[5] = 8'b00111100;  // was 00111000 — aligned to top
        
        one_d[0] = 8'b00111000;
        one_d[1] = 8'b00011000;
        one_d[2] = 8'b00011000;
        one_d[3] = 8'b00011000;
        one_d[4] = 8'b00011000;
        one_d[5] = 8'b00111100;

        two_d[0] = 8'b00111100;
        two_d[1] = 8'b00000100;
        two_d[2] = 8'b00000100;  // was 00001100 — continue down right side
        two_d[3] = 8'b00111100;  // was 00110000 — clean middle bar
        two_d[4] = 8'b00100000;
        two_d[5] = 8'b00111100;

        three_d[0] = 8'b00111100;
        three_d[1] = 8'b00000100;
        three_d[2] = 8'b00111100;
        three_d[3] = 8'b00000100;  // was 00111100 — remove duplicate middle bar
        three_d[4] = 8'b00000100;
        three_d[5] = 8'b00111100;

        four_d[0] = 8'b00100100;
        four_d[1] = 8'b00100100;
        four_d[2] = 8'b00111100;
        four_d[3] = 8'b00000100;
        four_d[4] = 8'b00000100;
        four_d[5] = 8'b00000100;

        five_d[0] = 8'b00111100;
        five_d[1] = 8'b00100000;
        five_d[2] = 8'b00100000;  // was 00110000 — left side down
        five_d[3] = 8'b00111100;  // was 00001100 — clean middle bar
        five_d[4] = 8'b00000100;
        five_d[5] = 8'b00111100;

        six_d[0] = 8'b00111100;
        six_d[1] = 8'b00100000;
        six_d[2] = 8'b00100000;
        six_d[3] = 8'b00111100;
        six_d[4] = 8'b00100100;
        six_d[5] = 8'b00111100;

        seven_d[0] = 8'b00111100;  // was 01111110 — match other digits' width
        seven_d[1] = 8'b00000100;  // was 00000010
        seven_d[2] = 8'b00000100;
        seven_d[3] = 8'b00000100;
        seven_d[4] = 8'b00000100;
        seven_d[5] = 8'b00000100;

        eight_d[0] = 8'b00111100;
        eight_d[1] = 8'b00100100;
        eight_d[2] = 8'b00111100;
        eight_d[3] = 8'b00100100;  // was 00111100 — remove duplicate middle bar
        eight_d[4] = 8'b00100100;
        eight_d[5] = 8'b00111100;

        nine_d[0] = 8'b00111100;
        nine_d[1] = 8'b00100100;
        nine_d[2] = 8'b00111100;
        nine_d[3] = 8'b00000100;
        nine_d[4] = 8'b00000100;
        nine_d[5] = 8'b00000100;
    end
endmodule