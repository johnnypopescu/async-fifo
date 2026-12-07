// Parameterizable asynchronous FIFO (DEPTH must be a power of 2).
module async_fifo #(
  parameter int WIDTH = 8,
  parameter int DEPTH = 8
) (
  // Write domain
  input  logic             wr_clk,
  input  logic             wr_rst_n,
  input  logic             wr_en,
  input  logic [WIDTH-1:0] wr_data,
  output logic             full,
  // Read domain
  input  logic             rd_clk,
  input  logic             rd_rst_n,
  input  logic             rd_en,
  output logic [WIDTH-1:0] rd_data,
  output logic             empty
);

  localparam int ADDR_W = $clog2(DEPTH);

  logic [ADDR_W-1:0] waddr, raddr;
  logic [ADDR_W:0]   wptr_gray, rptr_gray;
  logic [ADDR_W:0]   wq2_rptr_gray, rq2_wptr_gray;

  fifo_mem #(.WIDTH(WIDTH), .ADDR_W(ADDR_W)) u_mem (
    .wr_clk  (wr_clk),
    .wr_en   (wr_en && !full),
    .waddr   (waddr),
    .wr_data (wr_data),
    .raddr   (raddr),
    .rd_data (rd_data)
  );

  wr_ptr_full #(.ADDR_W(ADDR_W)) u_wr_ptr (
    .wr_clk        (wr_clk),
    .wr_rst_n      (wr_rst_n),
    .wr_en         (wr_en),
    .wq2_rptr_gray (wq2_rptr_gray),
    .waddr         (waddr),
    .wptr_gray     (wptr_gray),
    .full          (full)
  );

  rd_ptr_empty #(.ADDR_W(ADDR_W)) u_rd_ptr (
    .rd_clk        (rd_clk),
    .rd_rst_n      (rd_rst_n),
    .rd_en         (rd_en),
    .rq2_wptr_gray (rq2_wptr_gray),
    .raddr         (raddr),
    .rptr_gray     (rptr_gray),
    .empty         (empty)
  );

  // Sync read pointer into write clock domain
  sync_2ff #(.WIDTH(ADDR_W+1)) u_sync_r2w (
    .clk   (wr_clk),
    .rst_n (wr_rst_n),
    .d     (rptr_gray),
    .q     (wq2_rptr_gray)
  );

  // Sync write pointer into read clock domain
  sync_2ff #(.WIDTH(ADDR_W+1)) u_sync_w2r (
    .clk   (rd_clk),
    .rst_n (rd_rst_n),
    .d     (wptr_gray),
    .q     (rq2_wptr_gray)
  );

endmodule
