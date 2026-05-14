package FIFO_coverage_pkg;
    import FIFO_transaction_pkg::*;

    class FIFO_coverage;
        FIFO_transaction F_cvg_txn;

        covergroup cg;
            wr_en_cp:      coverpoint F_cvg_txn.wr_en;
            rd_en_cp:      coverpoint F_cvg_txn.rd_en;
            wr_ack_cp:     coverpoint F_cvg_txn.wr_ack;
            overflow_cp:   coverpoint F_cvg_txn.overflow;
            full_cp:       coverpoint F_cvg_txn.full;
            empty_cp:      coverpoint F_cvg_txn.empty;
            almostfull_cp: coverpoint F_cvg_txn.almostfull;
            almostempty_cp:coverpoint F_cvg_txn.almostempty;
            underflow_cp:  coverpoint F_cvg_txn.underflow;

            // 1. wr_en, rd_en, full
            cross_1: cross wr_en_cp, rd_en_cp, full_cp {
                option.cross_auto_bin_max = 0;
                bins write_ok       = binsof(wr_en_cp) intersect {1} &&
                                      binsof(rd_en_cp) intersect {0} &&
                                      binsof(full_cp)  intersect {0};
                bins write_blocked  = binsof(wr_en_cp) intersect {1} &&
                                      binsof(rd_en_cp) intersect {0} &&
                                      binsof(full_cp)  intersect {1}; 
            }

            // 2. wr_en, rd_en, almostfull
            cross_2: cross wr_en_cp, rd_en_cp, almostfull_cp {
                option.cross_auto_bin_max = 0;
                bins pre_full_write   = binsof(wr_en_cp) intersect {1} &&
                                        binsof(rd_en_cp) intersect {0} &&
                                        binsof(almostfull_cp) intersect {1};
            }

            // 3. wr_en, rd_en, overflow
            cross_3: cross wr_en_cp, rd_en_cp, overflow_cp {
                option.cross_auto_bin_max = 0;
                bins overflow_case = binsof(wr_en_cp) intersect {1} &&
                                     binsof(rd_en_cp) intersect {0} &&
                                     binsof(overflow_cp) intersect {1};
            }

            // 4. wr_en, rd_en, wr_ack
            cross_4: cross wr_en_cp, rd_en_cp, wr_ack_cp {
                option.cross_auto_bin_max = 0;
                bins ack_write = binsof(wr_en_cp) intersect {1} &&
                                 binsof(rd_en_cp) intersect {0} &&
                                 binsof(wr_ack_cp) intersect {1};
            }

            // 5. wr_en, rd_en, empty
            cross_5: cross wr_en_cp, rd_en_cp, empty_cp {
                option.cross_auto_bin_max = 0;
                bins read_ok      = binsof(wr_en_cp) intersect {0} &&
                                    binsof(rd_en_cp) intersect {1} &&
                                    binsof(empty_cp) intersect {0};
                bins read_blocked = binsof(wr_en_cp) intersect {0} &&
                                    binsof(rd_en_cp) intersect {1} &&
                                    binsof(empty_cp) intersect {1}; 
            }

            // 6. wr_en, rd_en, almostempty
            cross_6: cross wr_en_cp, rd_en_cp, almostempty_cp {
                option.cross_auto_bin_max = 0;
                bins pre_empty_read = binsof(wr_en_cp) intersect {0} &&
                                      binsof(rd_en_cp) intersect {1} &&
                                      binsof(almostempty_cp) intersect {1};
            }

            // 7. wr_en, rd_en, underflow
            cross_7: cross wr_en_cp, rd_en_cp, underflow_cp {
                option.cross_auto_bin_max = 0;
                bins underflow_case = binsof(wr_en_cp) intersect {0} &&
                                      binsof(rd_en_cp) intersect {1} &&
                                      binsof(underflow_cp) intersect {1};
            }
        endgroup

        function new();
            F_cvg_txn = new();
            cg = new();
        endfunction

        function void sample_data(FIFO_transaction F_txn);
            F_cvg_txn = F_txn;
            cg.sample();
        endfunction

    endclass
endpackage
