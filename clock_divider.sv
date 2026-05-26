module clock_divider(
    input logic clk_in,
    input logic n_rst,
    output logic clk_out
);
    parameter int DIVIDE_BY = 10; // 25MHz / 2.5MHz = 10

    // Counter — counts from 0 to DIVIDE_BY-1 then resets
    
    // Automatically size the counter based on the divide parameter.
    localparam int CTR_BITS = $clog2(DIVIDE_BY);

    // Compare using a constant that matches the counter width.
    // These initial values are derived from a 32-bit parameter, so Verilator warns about truncation.
    // The truncation is intentional and safe because the counter is sized to fit DIVIDE_BY.
    // verilator lint_off WIDTHTRUNC
    localparam logic [CTR_BITS-1:0] MAX_COUNT = DIVIDE_BY - 1;
    localparam logic [CTR_BITS-1:0] HALF_DIV  = DIVIDE_BY / 2;
    // verilator lint_on WIDTHTRUNC

    logic [CTR_BITS - 1:0] count;

    always_ff @(posedge clk_in or negedge n_rst) begin
        if (!n_rst) begin
            count <= '0;
        end else if (count == MAX_COUNT) begin
            count <= '0;
        end else begin
            count <= count + 1;
        end
    end

    // -------------------------------------------------------------------------
    // Clock output — toggle at half-period for 50% duty cycle
    // Registered to avoid glitches on clk_out
    // -------------------------------------------------------------------------
    always_ff @(posedge clk_in or negedge n_rst) begin
        if (!n_rst) begin
            clk_out <= 1'b0;
        end else if (count == 0) begin
            clk_out <= 1'b1;         // Rising edge of divided clock
        end else if (count == HALF_DIV) begin
            clk_out <= 1'b0;         // Falling edge of divided clock
        end
    end
endmodule