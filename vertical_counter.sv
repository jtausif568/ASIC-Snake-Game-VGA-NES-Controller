
module vertical_counter(
    input clk_25MHz,
    input n_rst,
    input enable_V_Counter,
    output reg [9:0] V_Count_Value
    );
    
    always @(posedge clk_25MHz or negedge n_rst) begin
        if (!n_rst) begin
            V_Count_Value <= 0;
        end
        else begin
            if (enable_V_Counter) begin
                if (V_Count_Value < 524)
                    V_Count_Value <= V_Count_Value + 1;
                else 
                    V_Count_Value <= 0;
            end
        end
    end
endmodule