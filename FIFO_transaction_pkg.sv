package FIFO_transaction_pkg;
    parameter FIFO_WIDTH = 16;

    class FIFO_transaction;
        rand logic [FIFO_WIDTH-1:0] data_in;
        rand logic rst_n, wr_en, rd_en;
        logic wr_ack, overflow, full, empty, almostfull, almostempty, underflow;
        logic [FIFO_WIDTH-1:0]data_out;

        int RD_EN_ON_DIST, WR_EN_ON_DIST;

        function new(int rd_dist = 30, int wr_dist = 70);
            RD_EN_ON_DIST = rd_dist;
            WR_EN_ON_DIST = wr_dist;
        endfunction

        constraint c_rst {
            rst_n dist{1 := 95, 0:= 5};
        }
        constraint c_wr_en {
            wr_en dist{1 := WR_EN_ON_DIST, 0:= 100-WR_EN_ON_DIST};
        }
        constraint c_rd_en {
            rd_en dist{1 := RD_EN_ON_DIST, 0:= 100-RD_EN_ON_DIST};
        }
    endclass
endpackage