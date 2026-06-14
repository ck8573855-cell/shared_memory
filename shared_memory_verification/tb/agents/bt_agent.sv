// BT Write Agent — driver + monitor for Interface 3 @ 28MHz (96-bit split)

`timescale 1ns / 1ps

import shared_memory_pkg::*;
import agent_pkg::*;

class bt_agent;
    virtual shared_memory_vip vif;
    int txn_count;

    function new(virtual shared_memory_vip vif);
        this.vif = vif;
        this.txn_count = 0;
    endfunction

    task write_word(input logic [31:0] addr, input logic [95:0] data);
        bt_txn_t txn;
        txn.addr = addr;
        txn.data = data;

        @(posedge vif.bt_clk);
        wait (vif.bt_ready);
        vif.bt_wr_en      <= 1'b1;
        vif.bt_data_valid <= 1'b1;
        vif.bt_start_addr <= addr;
        vif.bt_data       <= data;
        @(posedge vif.bt_clk);
        vif.bt_wr_en      <= 1'b0;
        vif.bt_data_valid <= 1'b0;

        txn_count++;
        $display("[BT_AGENT] TX #%0d: addr=%0h data=%0h (expect 3 LE beats)", txn_count, addr, data);
        repeat (40) @(posedge vif.mem_clk);
    endtask

    task monitor_split(input logic [31:0] addr, input logic [95:0] data);
        $display("[BT_AGENT] Split check: [%0h]=%0h [%0h]=%0h [%0h]=%0h",
                 addr, data[31:0], addr + 1, data[63:32], addr + 2, data[95:64]);
    endtask

endclass
