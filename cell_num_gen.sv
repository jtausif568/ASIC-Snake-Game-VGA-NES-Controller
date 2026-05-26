module cell_num_gen(
    input logic [9:0] hcount,
    input logic [9:0] vcount,

    output logic in_grid,
    output logic in_d1,
    output logic in_d0,
    output logic [5:0] cell_num
);
    // Defining Intermediate Signals
    logic [2:0] cell_x, cell_y;
    

    // Determing the x and y cell indices pixel coord is located in
    always_comb begin
        // Default Values
        cell_x  = 3'd0;
        cell_y  = 3'd0;
        in_grid = 1'b0;
        in_d1 = 1'b0;
        in_d0 = 1'b0;
        cell_num = 6'd0;

        if ((hcount >= 10'd120) && (hcount < 10'd520) &&
            (vcount >= 10'd40)  && (vcount < 10'd440)) begin

            // Pixel Coord Falls in Game Grid
            in_grid = 1'b1;

            // Determining Horizontal cell
            if      (hcount < 10'd170) cell_x = 3'd0;
            else if (hcount < 10'd220) cell_x = 3'd1;
            else if (hcount < 10'd270) cell_x = 3'd2;
            else if (hcount < 10'd320) cell_x = 3'd3;
            else if (hcount < 10'd370) cell_x = 3'd4;
            else if (hcount < 10'd420) cell_x = 3'd5;
            else if (hcount < 10'd470) cell_x = 3'd6;
            else                        cell_x = 3'd7;

            //  Determining Vertical Cell
            if      (vcount < 10'd90)  cell_y = 3'd0;
            else if (vcount < 10'd140) cell_y = 3'd1;
            else if (vcount < 10'd190) cell_y = 3'd2;
            else if (vcount < 10'd240) cell_y = 3'd3;
            else if (vcount < 10'd290) cell_y = 3'd4;
            else if (vcount < 10'd340) cell_y = 3'd5;
            else if (vcount < 10'd390) cell_y = 3'd6;
            else                        cell_y = 3'd7;
        end else if ((hcount >= 10'd280) && (hcount < 10'd320) && 
            (vcount >= 10'd445) && (vcount <= 10'd474)) begin
                in_d1 = 1'b1;
        end else if ((hcount >= 10'd320) && (hcount < 10'd360) && 
            (vcount >= 10'd445) && (vcount <= 10'd474)) begin
                in_d0 = 1'b1;
        end

        // Determining cell_num based on cell_x and cell_y
        cell_num = (cell_y << 3) + {3'd0, cell_x};
    end
endmodule 