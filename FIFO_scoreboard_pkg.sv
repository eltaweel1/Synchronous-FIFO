package FIFO_scoreboard_pkg;
    import FIFO_transaction_pkg::*;
    import shared_pkg::*;

    parameter FIFO_WIDTH = 16;
    parameter FIFO_DEPTH = 8;
    logic [FIFO_WIDTH-1:0] mem [FIFO_DEPTH-1:0];
    int wr_ptr_ref, rd_ptr_ref, count_ref;
    logic [FIFO_WIDTH-1:0] data_out_ref;

    class FIFO_scoreboard;
        function new();
            error_count   = 0;
            correct_count = 0;
            wr_ptr_ref    = 0;
            rd_ptr_ref    = 0;
            count_ref     = 0;
            data_out_ref  = 0;
        endfunction 

        task check_data(FIFO_transaction in);
            reference_model(in);

            // Only check when a valid read happens
            if (in.rd_en && !in.empty) begin
                if (data_out_ref === in.data_out) begin
                    correct_count++;
                end else begin
                    error_count++;
                    $display("SCOREBOARD ERROR @%0t", $time);
                    $display(" Expected dout=%0h", data_out_ref);
                    $display(" Got      dout=%0h", in.data_out);
                end
            end
        endtask

        task reference_model(FIFO_transaction in);
            // Reset
            if (!in.rst_n) begin
                wr_ptr_ref   = 0;
                rd_ptr_ref   = 0;
                count_ref    = 0;
                data_out_ref = 0;
                return;
            end
            // Simulate Write & Read with wraparound
            if (in.wr_en && in.rd_en) begin
                if (count_ref == 0) begin
                    // FIFO empty write only
                    mem[wr_ptr_ref] = in.data_in;
                    wr_ptr_ref = (wr_ptr_ref == FIFO_DEPTH-1) ? 0 : wr_ptr_ref + 1;
                    count_ref++;
                end
                else if (count_ref == FIFO_DEPTH) begin
                    // FIFO full read only
                    data_out_ref = mem[rd_ptr_ref];
                    rd_ptr_ref = (rd_ptr_ref == FIFO_DEPTH-1) ? 0 : rd_ptr_ref + 1;
                    count_ref--;
                end
                else begin
                    // Normal case read + write
                    data_out_ref = mem[rd_ptr_ref];
                    rd_ptr_ref = (rd_ptr_ref == FIFO_DEPTH-1) ? 0 : rd_ptr_ref + 1;

                    mem[wr_ptr_ref] = in.data_in;
                    wr_ptr_ref = (wr_ptr_ref == FIFO_DEPTH-1) ? 0 : wr_ptr_ref + 1;
                end
            end
            else if (in.wr_en && count_ref < FIFO_DEPTH) begin
                // Write only
                mem[wr_ptr_ref] = in.data_in;
                wr_ptr_ref = (wr_ptr_ref == FIFO_DEPTH-1) ? 0 : wr_ptr_ref + 1;
                count_ref++;
            end
            else if (in.rd_en && count_ref > 0) begin
                // Read only
                data_out_ref = mem[rd_ptr_ref];
                rd_ptr_ref = (rd_ptr_ref == FIFO_DEPTH-1) ? 0 : rd_ptr_ref + 1;
                count_ref--;
            end
        endtask

    endclass
endpackage

