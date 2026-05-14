module FIFO(fifo_if.DUT fifoif); 
    localparam max_fifo_addr = $clog2(fifoif.FIFO_DEPTH);

    reg [fifoif.FIFO_WIDTH-1:0] mem [fifoif.FIFO_DEPTH-1:0];
    reg [max_fifo_addr-1:0] wr_ptr, rd_ptr;
    reg [max_fifo_addr:0] count;

    always @(posedge fifoif.clk or negedge fifoif.rst_n) begin
        if (!fifoif.rst_n) begin
            wr_ptr <= 0;
            fifoif.wr_ack   <= 0;
            fifoif.overflow <= 0;
        end
        else if (fifoif.wr_en && count < fifoif.FIFO_DEPTH) begin
            mem[wr_ptr] <= fifoif.data_in;
            fifoif.wr_ack <= 1;
            wr_ptr <= (wr_ptr == fifoif.FIFO_DEPTH-1) ? 0 : wr_ptr + 1; // wraparound
            fifoif.overflow <= 0;
        end
        else begin 
            fifoif.wr_ack <= 0; 
            if (fifoif.full & fifoif.wr_en)
                fifoif.overflow <= 1;
            else
                fifoif.overflow <= 0;
        end
    end

    always @(posedge fifoif.clk or negedge fifoif.rst_n) begin
        if (!fifoif.rst_n) begin
            rd_ptr <= 0;
            fifoif.data_out  <= 0;
            fifoif.underflow <= 0;
        end
        else if (fifoif.rd_en && count != 0) begin
            fifoif.data_out <= mem[rd_ptr];
            rd_ptr <= (rd_ptr == fifoif.FIFO_DEPTH-1) ? 0 : rd_ptr + 1; // wraparound
            fifoif.underflow <= 0;
        end
        else if (fifoif.rd_en && fifoif.empty) begin
            fifoif.underflow <= 1;
        end
        else begin
            fifoif.underflow <= 0;
        end
    end

    always @(posedge fifoif.clk or negedge fifoif.rst_n) begin
        if (!fifoif.rst_n) begin
            count <= 0;
        end
        else begin
            if ( (({fifoif.wr_en, fifoif.rd_en} == 2'b10) && !fifoif.full) ||
                 (({fifoif.wr_en, fifoif.rd_en} == 2'b11) && fifoif.empty) )
                count <= count + 1;
            else if ( (({fifoif.wr_en, fifoif.rd_en} == 2'b01) && !fifoif.empty) ||
                      (({fifoif.wr_en, fifoif.rd_en} == 2'b11) && fifoif.full) )
                count <= count - 1;
        end
    end

    assign fifoif.full        = (count == fifoif.FIFO_DEPTH);
    assign fifoif.empty       = (count == 0);
    assign fifoif.almostfull  = (count == fifoif.FIFO_DEPTH-1);
    assign fifoif.almostempty = (count == 1);

    //! Assertions & Covers (Simulation Only)
`ifdef SIM
    property Reset_Behavior;
        @(posedge fifoif.clk) (!fifoif.rst_n) |=> ((!wr_ptr) && (!rd_ptr) && (!count));
    endproperty

    property wr_ack_assertion;
        @(posedge fifoif.clk) disable iff(!fifoif.rst_n)
        (fifoif.wr_en && !fifoif.full) |=> fifoif.wr_ack;
    endproperty

    property overflow_assertion;
        @(posedge fifoif.clk) disable iff(!fifoif.rst_n)
        (fifoif.wr_en && fifoif.full) |=> fifoif.overflow;
    endproperty

    property underflow_assertion;
        @(posedge fifoif.clk) disable iff(!fifoif.rst_n)
        (fifoif.rd_en && fifoif.empty) |=> fifoif.underflow;
    endproperty

    property empty_assertion;
        @(posedge fifoif.clk) disable iff(!fifoif.rst_n)
        (count == 0) |-> fifoif.empty;
    endproperty

    property full_assertion;
        @(posedge fifoif.clk) disable iff(!fifoif.rst_n)
        (count == fifoif.FIFO_DEPTH) |-> fifoif.full;
    endproperty

    property almostfull_assertion;
        @(posedge fifoif.clk) disable iff(!fifoif.rst_n)
        (count == fifoif.FIFO_DEPTH-1) |-> fifoif.almostfull;
    endproperty

    property almostempty_assertion;
        @(posedge fifoif.clk) disable iff(!fifoif.rst_n)
        (count == 1) |-> fifoif.almostempty;
    endproperty

    property wr_ptr_wraparound;
        @(posedge fifoif.clk) disable iff(!fifoif.rst_n)
        (wr_ptr == fifoif.FIFO_DEPTH-1 && fifoif.wr_en && !fifoif.full) |=> (wr_ptr == 0);
    endproperty

    property rd_ptr_wraparound;
        @(posedge fifoif.clk) disable iff(!fifoif.rst_n)
        (rd_ptr == fifoif.FIFO_DEPTH-1 && fifoif.rd_en && !fifoif.empty) |=> (rd_ptr == 0);
    endproperty

    property count_wraparound;
        @(posedge fifoif.clk) disable iff(!fifoif.rst_n)
        (count == 8) |=> (count == 0);
    endproperty
    
    property wr_ptr_threshold;
        @(posedge fifoif.clk) wr_ptr inside {[0 : fifoif.FIFO_DEPTH-1]};
    endproperty

    property rd_ptr_threshold;
        @(posedge fifoif.clk) rd_ptr inside {[0 : fifoif.FIFO_DEPTH-1]};
    endproperty

    property count_threshold;
        @(posedge fifoif.clk) count inside {[0 : fifoif.FIFO_DEPTH]};
    endproperty

    // Assertions & Covers
    assert_1 : assert property(Reset_Behavior);
    cover_1  : cover  property(Reset_Behavior);
 
    assert_2 : assert property(wr_ack_assertion);
    cover_2  : cover  property(wr_ack_assertion);
 
    assert_3 : assert property(overflow_assertion);
    cover_3  : cover  property(overflow_assertion);
 
    assert_4 : assert property(underflow_assertion);
    cover_4  : cover  property(underflow_assertion);
 
    assert_5 : assert property(empty_assertion);
    cover_5  : cover  property(empty_assertion);
 
    assert_6 : assert property(full_assertion);
    cover_6  : cover  property(full_assertion);
 
    assert_7 : assert property(almostempty_assertion);
    cover_7  : cover  property(almostempty_assertion);
 
    assert_8 : assert property(almostfull_assertion);
    cover_8  : cover  property(almostfull_assertion);
 
    assert_9 : assert property(wr_ptr_wraparound);
    cover_9  : cover  property(wr_ptr_wraparound);

    assert_10: assert property(rd_ptr_wraparound);
    cover_10 : cover  property(rd_ptr_wraparound);

    assert_11: assert property(wr_ptr_threshold);
    cover_11 : cover  property(wr_ptr_threshold);

    assert_12: assert property(rd_ptr_threshold);
    cover_12 : cover  property(rd_ptr_threshold);

    assert_13: assert property(count_threshold);
    cover_13 : cover  property(count_threshold);

`endif

endmodule
