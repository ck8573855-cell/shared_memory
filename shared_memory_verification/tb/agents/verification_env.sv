// Verification Environment — connects all agents to the VIP

`timescale 1ns / 1ps

import shared_memory_pkg::*;
import agent_pkg::*;

class verification_env;
    virtual shared_memory_vip vif;

    fac_agent  fac;
    wifi_agent wifi;
    bt_agent   bt;
    read_agent reader;

    function new(virtual shared_memory_vip vif);
        this.vif = vif;
        fac    = new(vif);
        wifi   = new(vif);
        bt     = new(vif);
        reader = new(vif);
    endfunction

    task select_interface(input sel_e sel);
        @(posedge vif.mem_clk);
        vif.interface_select <= sel;
        repeat (4) @(posedge vif.mem_clk);
        $display("[ENV] interface_select = %s", sel.name());
    endtask

    task wait_idle(input int timeout = 500);
        int count = 0;
        while (mem_status_e'(vif.memory_status) != STATUS_IDLE) begin
            @(posedge vif.mem_clk);
            count++;
            if (count >= timeout)
                $error("[ENV] Timeout waiting for IDLE");
        end
    endtask

    task run_monitors();
        fork
            fac.monitor_ready();
            reader.monitor_status();
        join_none
    endtask

endclass
