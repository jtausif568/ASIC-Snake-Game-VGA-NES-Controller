module top(
  input  logic mhz25, reset,
  input  logic [20:0] pb,
  output logic [7:0] left, right,
         ss7, ss6, ss5, ss4, ss3, ss2, ss1, ss0,
  output logic red, green, blue,

  // UART ports
  output logic [7:0] txdata,
  input  logic [7:0] rxdata,
  output logic txclk, rxclk,
  input  logic txready, rxready
);
    //unused ports
    assign ss7 = '0;
    assign ss6 = '0;
    assign ss5 = '0;
    assign ss4 = '0;
    assign ss3 = '0;
    assign ss2 = '0;
    assign ss1 = '0;
    assign ss0 = '0;
    assign red   = '0;
    assign green = '0;
    assign blue  = '0;
    assign txdata = '0;
    assign txclk  = '0;
    assign rxclk  = '0;
    assign right[3] = '0;

    /*
    For testbenching:
    verilator --binary -sv <module_name>.sv <module_name>_tb.sv   --top-module <module_name>_tb --timing --trace -o <module_name>_tb   && ./obj_dir/<module_name>_tb
    */

    //internal signals
    logic nrst;
    logic clk_2_5MHz;

    assign nrst = ~reset;

    clock_divider clk_div_inst0(
        .clk_in(mhz25),
        .n_rst(nrst),
        .clk_out(clk_2_5MHz)
    ); 
    
    logic [7:0] buttons_pressed;
    logic finished;
    logic latch;
    logic pulse;

    nes_controller_reader nes_inst0(
        .clk(clk_2_5MHz), // Use the divided clock signal
        .n_rst(nrst), // Active-low reset 
        .data_in(pb[18]), // Use pb[19] as data input from NES controller
        .latch(latch),
        .pulse(pulse),
        .finished(finished), // Indicate when read cycle is complete
        .data(buttons_pressed) // Capture button data into left output
    );
    // assign left = buttons_pressed;

    logic [19:0][6:0] snakeArray;   
    logic [5:0] apple_cell;
    logic [1:0] game_state;

    logic [5:0] head_cell;
    // assign btn_start = nes_data[3];
    // assign btn_up = nes_data[4];
    // assign btn_down = nes_data[5];
    // assign btn_left = nes_data[6];
    // assign btn_right = nes_data[7];

    // logic [7:0] fpga_buttons;
    // assign fpga_buttons = ~{1'b0,1'b0,1'b0,pb[0],pb[1],pb[2],pb[3], pb[4]};
    // assign left = fpga_buttons;
    
    GameEngine game_inst0(
        // Inputs
        .clk(clk_2_5MHz), // Use the divided clock signal for game logic timing
        .n_rst(nrst),
        .nes_data(buttons_pressed), // Button states from the NES controller
        .nes_finished(finished),
        //Outputs
        .snakeArray(snakeArray),
        .apple_cell(apple_cell),
        .game_state(game_state),
        .head_cell_vga(head_cell)
    );
    


    // VGA Modules
    logic enable_V_Counter;
    logic [9:0] H_Count_Value;
    logic [9:0] V_Count_Value;

    horizontal_counter VGA_Horiz(
        .clk_25MHz(mhz25),
        .n_rst(nrst),
        .enable_V_Counter(enable_V_Counter),
        .H_Count_Value(H_Count_Value)
    );

    vertical_counter VGA_Verti(
        .clk_25MHz(mhz25),
        .n_rst(nrst),
        .enable_V_Counter(enable_V_Counter),
        .V_Count_Value(V_Count_Value)
    );
    
    logic [2:0] rgb;
    logic in_grid;
    logic [5:0] cell_num;
        
    cell_num_gen cellnumgen(.hcount(H_Count_Value), .vcount(V_Count_Value), .in_grid(in_grid), .cell_num(cell_num));
    renderer renderer(.snakeArray(snakeArray), .apple_cell(apple_cell), .head_cell(head_cell), .game_over(1'b0), .cell_num(cell_num), .in_grid(in_grid), .vga_rgb(rgb));

    assign right[4] = ~((H_Count_Value >= 656) && (H_Count_Value < 752));
    assign right[5] = ~((V_Count_Value >= 490) && (V_Count_Value < 492));

    assign right[2:0]   = (H_Count_Value < 640 && V_Count_Value < 480) ? rgb : 3'b0;
    assign right[7:6] = {latch, pulse};
    assign left = buttons_pressed;
endmodule