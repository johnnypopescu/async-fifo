// Write pointer and full flag generation (wr_clk domain)
module wr_ptr_full #(
  parameter int ADDR_W = 3
) (
  input  logic              wr_clk,
  input  logic              wr_rst_n,
  input  logic              wr_en,
  input  logic [ADDR_W:0]   wq2_rptr_gray,
  output logic [ADDR_W-1:0] waddr,
  output logic [ADDR_W:0]   wptr_gray,
  output logic              full
);

  // Invert top two Gray bits for full comparison (e.g. ADDR_W=3 -> 4'b1100)
  localparam logic [ADDR_W:0] TOP2 = 3 << (ADDR_W - 1);

  logic [ADDR_W:0] wbin, wbin_next, wgray_next;

  assign wbin_next  = wbin + (wr_en && !full);
  assign wgray_next = (wbin_next >> 1) ^ wbin_next;
  assign waddr      = wbin[ADDR_W-1:0];

  always_ff @(posedge wr_clk or negedge wr_rst_n) begin
    if (!wr_rst_n) begin
      wbin      <= '0;
      wptr_gray <= '0;
      full      <= 1'b0;
    end else begin
      wbin      <= wbin_next;
      wptr_gray <= wgray_next; // Register Gray pointer before crossing domains
      full      <= (wgray_next == (wq2_rptr_gray ^ TOP2));
    end
  end

endmodule
