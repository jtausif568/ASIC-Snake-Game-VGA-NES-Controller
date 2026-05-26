//clock divider / pulse generator
module move_tick_gen #(                     //#tells that the definitions are parameters, changeable
    parameter int TICK_DIVIDER = 400000 
) (
    input  logic clk,
    input  logic n_rst,
    output logic move_tick
);
    logic [$clog2(TICK_DIVIDER)-1:0] count; //bits to hold the tick divider parameter

    always_ff @(posedge clk or negedge n_rst) begin
        if (!n_rst) begin
            //set to 0 if reset
            count     <= '0; 
            move_tick <= 1'b0;
        end else if (count == ($clog2(TICK_DIVIDER))'(TICK_DIVIDER - 1)) begin
            //if the end of the tick divider has been reached, set count to 0 but initialize the move tick parameter
            count     <= '0;
            move_tick <= 1'b1;
        end else begin
            //if end has not been reached, increment the tick but do not initialize it
            count     <= count + 1;
            move_tick <= 1'b0;
        end
    end
endmodule