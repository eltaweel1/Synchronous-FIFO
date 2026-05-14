import FIFO_transaction_pkg::*;
import shared_pkg::*;

module fifo_tb(fifo_if.TEST fifoif);
FIFO_transaction txn;

initial begin
    txn = new();
    test_finished = 0;
    // Apply reset
    fifoif.rst_n = 0;
    @(negedge fifoif.clk);
    fifoif.rst_n = 1;

    repeat (10000) begin
        assert(txn.randomize()) else $error("Randomization failed");
        fifoif.wr_en   = txn.wr_en;
        fifoif.rd_en   = txn.rd_en;
        fifoif.data_in = txn.data_in;
        fifoif.rst_n   = txn.rst_n;
        @(negedge fifoif.clk);
        -> sample_ev;
    end
    test_finished = 1;
end
endmodule
