# code for UART Packages 
...
package uart_pkg;
       import uvm_pkg::*;

       `include "uvm_macros.svh"

        `include "uart_agt_config.sv"
        `include "apb_agt_config.sv"
        `include "env_config.sv"

        `include "uart_xtn.sv"

        `include "apb_xtn.sv"

        `include "uart_seqs.sv"
        `include "uart_seqr.sv"
        `include "uart_driver.sv"
        `include "uart_monitor.sv"
        `include "uart_agent.sv"
        `include "uart_agt_top.sv"

        `include "apb_seqs.sv"
        `include "apb_seqr.sv"
        `include "apb_driver.sv"
        `include "apb_monitor.sv"
        `include "apb_agent.sv"
        `include "apb_agt_top.sv"

        `include "scoreboard.sv"

        `include "env.sv"
        `include "test.sv"

endpackage
...
