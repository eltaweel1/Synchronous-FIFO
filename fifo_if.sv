interface fifo_if(clk);
    parameter FIFO_WIDTH = 16;
    parameter FIFO_DEPTH = 8;
    input logic clk;
    logic [FIFO_WIDTH-1:0] data_in, data_out;
    logic rst_n, wr_en, rd_en, wr_ack, overflow, full, empty, almostfull, almostempty, underflow;

    modport DUT(input data_in, clk, rst_n, wr_en, rd_en, 
                output data_out, wr_ack, overflow, full, empty, almostfull, almostempty, underflow);

    modport TEST(output data_in, rst_n, wr_en, rd_en, 
                input clk, data_out, wr_ack, overflow, full, empty, almostfull, almostempty, underflow);

    modport MONITOR(input data_in, clk, rst_n, wr_en, rd_en, 
                    data_out, wr_ack, overflow, full, empty, almostfull, almostempty, underflow);
endinterface
