// Dual-port FIFO memory: synchronous write, combinational (FWFT) read
module fifo_mem #(
  parameter int WIDTH  = 8,
  parameter int ADDR_W = 3
) (
  input  logic              wr_clk,
  input  logic              wr_en,
  input  logic [ADDR_W-1:0] waddr,
  input  logic [WIDTH-1:0]  wr_data,
  input  logic [ADDR_W-1:0] raddr,
  output logic [WIDTH-1:0]  rd_data
);

  logic [WIDTH-1:0] mem [0:(1<<ADDR_W)-1];

  always_ff @(posedge wr_clk) begin
    if (wr_en) mem[waddr] <= wr_data;
  end

  assign rd_data = mem[raddr];

endmodule
