module uart_tx #(parameter CLKS_PER_BIT = 16)(
  input        clk,
  input        rst_n,
  input        send,
  input  [7:0] data_in,
  output reg   tx,
  output       busy
);
  localparam IDLE = 2'd0, START = 2'd1, DATA = 2'd2, STOP = 2'd3;

  reg [1:0]  state;
  reg [15:0] clk_cnt;
  reg [2:0]  bit_idx;
  reg [7:0]  shreg;

  assign busy = (state != IDLE);

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      state   <= IDLE;
      tx      <= 1'b1;
      clk_cnt <= 0;
      bit_idx <= 0;
      shreg   <= 0;
    end else begin
      case (state)
        IDLE: begin
          tx      <= 1'b1;
          clk_cnt <= 0;
          bit_idx <= 0;
          if (send) begin
            shreg <= data_in;
            state <= START;
          end
        end

        START: begin
          tx <= 1'b0;
          if (clk_cnt == CLKS_PER_BIT - 1) begin
            clk_cnt <= 0;
            state   <= DATA;
          end else
            clk_cnt <= clk_cnt + 1;
        end

        DATA: begin
          tx <= shreg[0];
          if (clk_cnt == CLKS_PER_BIT - 1) begin
            clk_cnt <= 0;
            shreg   <= {1'b0, shreg[7:1]};
            if (bit_idx == 7) state <= STOP;
            else              bit_idx <= bit_idx + 1;
          end else
            clk_cnt <= clk_cnt + 1;
        end

        STOP: begin
          tx <= 1'b1;
          if (clk_cnt == CLKS_PER_BIT - 1) begin
            clk_cnt <= 0;
            state   <= IDLE;
          end else
            clk_cnt <= clk_cnt + 1;
        end
      endcase
    end
  end
endmodule