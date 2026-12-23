module tb;
  reg        clk = 0, rst_n = 0, send = 0;
  reg  [7:0] data_in = 0;
  wire       tx, busy;

  uart_tx #(.CLKS_PER_BIT(16)) dut (
    .clk(clk), .rst_n(rst_n), .send(send),
    .data_in(data_in), .tx(tx), .busy(busy)
  );

  always #5 clk = ~clk;

  task send_byte(input [7:0] b);
    begin
      @(negedge clk);
      data_in = b; send = 1;
      @(negedge clk);
      send = 0;
      wait (busy == 0);
      repeat (20) @(negedge clk);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb);
    #30 rst_n = 1;
    send_byte(8'h41);
    send_byte(8'h55);
    #100 $finish;
  end
endmodule