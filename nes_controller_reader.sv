module nes_controller_reader(
    input  logic clk,           // 2.5 MHz input clock
    input  logic n_rst,         // Active-low reset
    input  logic data_in,       // NES controller serial data line
    output logic pulse,         // Pulse Output to the NES Controller
    output logic latch,         // Latch signal to the NES Controller
    output logic [7:0] data,   // Captured 8-bit button data
    output logic finished    // Asserted when read cycle is complete
);

    localparam logic [8:0] ROLLOVER_COUNT_NARROW = 285;     // 114 us * 2.5 MHz
    localparam logic [8:0] LATCH_END_NARROW = 30;           // 12 us  * 2.5 MHz 
    localparam logic [8:0] PULSE_START_NARROW = 45;         // 18 us  * 2.5 MHz
    localparam logic [8:0] PULSE_PERIOD_NARROW = 30;        // 12 us  * 2.5 MHz
    localparam logic [8:0] PULSE_HIGH_NARROW = 15;          // 6 us   * 2.5 MHz
    localparam logic [8:0] FINISHED_THRES_NARROW = 270;     // 108 us * 2.5 MHz
    localparam logic [8:0] ENABLE_TRUE = 30;                // 12 us  * 2.5 MHz
    
    // data = 8'h00; // Initialize data to zero

    logic [8:0] count; // Count variable [9 bits to hold up to 285]

    always_ff @(posedge clk or negedge n_rst) begin
        if (!n_rst) begin
            count <= '0;
        end
        else if (count >= ROLLOVER_COUNT_NARROW - 1) begin
            count <= '0;
        end 
        else begin
            count <= count + 1;
        end
    end

    // Latch signal [OUTPUT]
    // Asserted HIGH when count <= 30us (75), LOW otherwise

    always_comb begin
        if (count <= LATCH_END_NARROW)
            latch = 1'b1;
        else
            latch = 1'b0;
    end

    // Pulse signal, active between  18us < count < 114us [OUTPUT]
    // high for first 6us of each 12us period
    always_comb begin
        if ((count > PULSE_START_NARROW) && (count < ROLLOVER_COUNT_NARROW)) begin
            if ((count - PULSE_START_NARROW) % PULSE_PERIOD_NARROW <= PULSE_HIGH_NARROW)
                pulse = 1'b1;
            else
                pulse = 1'b0;
        end 
        else begin
            pulse = 1'b0;
        end
    end
    
    // Enable signal [INTERNAL WIRE]
    // Asserted at the start of each 12us (30 count) sub-period
    logic enable;
    always_comb begin
        case (count)
            30:  enable = 1'b1; // 1
            60:  enable = 1'b1; // 2
            90:  enable = 1'b1; // 3
            120: enable = 1'b1; // 4
            150: enable = 1'b1; // 5
            180: enable = 1'b1; // 6
            210: enable = 1'b1; // 7
            240: enable = 1'b1; // 8
                 default: enable = 1'b0; // else zero
        endcase
    end

    logic [7:0] shift_reg;

    always_ff @(posedge clk or negedge n_rst) begin
        if (!n_rst) begin
            shift_reg  <= 8'b0;
        end 
        else if(enable) begin
            shift_reg  <= {shift_reg[6:0], data_in};
        end
    end
  
    // Finished signal [OUTPUT]
    // Asserted when count > 108us (270)
    always_comb begin
        finished = (count > FINISHED_THRES_NARROW) ? 1'b1 : 1'b0;
    end

    // 8-bit Shift Register Output
    // assign data = ~shift_reg; // Inverted cuz active-low
    always_ff @(posedge clk or negedge n_rst) begin
        if (!n_rst)
            data <= 8'h00;  
        else if (finished)
            data <= ~shift_reg; // Inverting output data to give to the main game controller.
    end

endmodule