import FIFO_transaction_pkg::*;
import FIFO_coverage_pkg::*;
import FIFO_scoreboard_pkg::*;
import shared_pkg::*;

module fifo_monitor(fifo_if.MONITOR fifoif);
FIFO_transaction txn;
FIFO_scoreboard sb;
FIFO_coverage cvg;

initial begin 
    txn = new();
    sb = new();
    cvg = new();
    forever begin 
        wait(sample_ev.triggered);
        @(negedge fifoif.clk);
        txn.data_in = fifoif.data_in;
        txn.data_out = fifoif.data_out;
        txn.rst_n = fifoif.rst_n;
        txn.wr_en = fifoif.wr_en;
        txn.rd_en = fifoif.rd_en;
        txn.wr_ack = fifoif.wr_ack;
        txn.overflow = fifoif.overflow;
        txn.full = fifoif.full;
        txn.empty = fifoif.empty;
        txn.almostfull = fifoif.almostfull;
        txn.almostempty = fifoif.almostempty;
        txn.underflow = fifoif.underflow;
        fork
            begin
                cvg.sample_data(txn); 
            end 
            begin
                sb.check_data(txn); 
            end 
        join
        if(test_finished) begin 
            $display("Simulation finished: correct=%0d, errors=%0d", correct_count, error_count);
            $stop;
        end 
    end 
end 
endmodule 