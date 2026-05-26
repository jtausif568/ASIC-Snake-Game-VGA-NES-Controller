module horizontal_counter(
    input clk_25MHz, //clock divider to drive pixel count
    input n_rst, // acrive LOW reset
    output reg enable_V_Counter, //pulse to increment vertical counter
    output reg [9:0] H_Count_Value //current horizontal pixel position
    );
    
    always @(posedge clk_25MHz or negedge n_rst) begin
        if (!n_rst) begin //System is forced into a known starting state
            H_Count_Value    <= 0;
            enable_V_Counter <= 0;
        end
        else begin
            if (H_Count_Value < 799) begin //This module counts up to 800 
                H_Count_Value    <= H_Count_Value + 1;
                enable_V_Counter <= 0;
            end
            else begin
                H_Count_Value    <= 0;
                enable_V_Counter <= 1;
            end
        end
    end
    
endmodule