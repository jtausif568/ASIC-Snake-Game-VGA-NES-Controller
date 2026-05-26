`default_nettype none

module SnakeGame (
`ifdef USE_POWER_PINS
    inout VPWR,
    inout VGND,
`endif
    input  wire [7:0] ui_in,    // ui_in[0] = NES data_in
    output wire [7:0] uo_out,   // [0]=latch [1]=pulse [2]=hsync [3]=vsync [4]=r [5]=g [6]=b
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

  wire [7:0] left_w, right_w;

  top top_inst (
    .mhz25   (clk),
    .reset   (~rst_n),
    .pb      ({2'b0, ui_in[0], 18'b0}),  // pb[18] = NES data_in
    .left    (left_w),
    .right   (right_w),
    .ss7(), .ss6(), .ss5(), .ss4(),
    .ss3(), .ss2(), .ss1(), .ss0(),
    .red(), .green(), .blue(),
    .txdata(), .rxdata(8'b0),
    .txclk(), .rxclk(),
    .txready(1'b0), .rxready(1'b0)
  );

  // right[7] = latch, right[6] = pulse
  // right[5] = vsync, right[4] = hsync
  // right[2:0] = r, g, b
  assign uo_out[0] = right_w[7];  // latch
  assign uo_out[1] = right_w[6];  // pulse
  assign uo_out[2] = right_w[4];  // hsync
  assign uo_out[3] = right_w[5];  // vsync
  assign uo_out[4] = right_w[0];  // r
  assign uo_out[5] = right_w[1];  // g
  assign uo_out[6] = right_w[2];  // b
  assign uo_out[7] = 1'b0;

  assign uio_out = 8'b0;
  assign uio_oe  = 8'b0;

  wire _unused = &{ena, left_w, uio_in, right_w[3], 1'b0};

endmodule