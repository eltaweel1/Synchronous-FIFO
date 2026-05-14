module top();
bit clk;
initial begin
    clk = 0;
    forever #1 clk = ~clk;
end 
fifo_if fifoif(clk);
fifo_tb tb(fifoif);
FIFO DUT(fifoif);
fifo_monitor mon(fifoif);
endmodule 