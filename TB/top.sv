# code for Top Module
  ...
  /*module top;
   import uvm_pkg::*;
   import uart_pkg::*;
   `include "uvm_macros.svh"

   bit clk1 = 0;
   bit clk2 = 0;
   always #5 clk1 = ~clk1; //100MHZ
   always #10 clk2 = ~clk2; //50MHz

   apb_if vif(clk);

   initial begin
       uvm_config_db#(virtual apb_if)::set(null,"*","apb_if",vif);
         run_test("test");
   end
endmodule*/

module top;
  import uart_pkg::*;
  import uvm_pkg::*;
  `include "uvm_macros.svh"


  bit clk1;        // 100 MHz -> APB + UART RTL
  bit clk2;        // 50  MHz -> UART VIP
  bit PRESETn;


  // clk1 = 100 MHz
  always #5 clk1 = ~clk1;

  // clk2 = 50 MHz
  always #10 clk2 = ~clk2;


  initial begin
    clk1    = 0;
    clk2    = 0;
    PRESETn = 0;
    #100;
     PRESETn = 1;
  end



  // Interface Instantiation

  apb_if  vif(clk1);
  uart_if in1 ();

  // Baud Generator


  localparam int clk_freq  = 50_000_000;
  localparam int BAUD_RATE = 115200;
    localparam int SAMPLE    = 16;

  localparam int DIVISOR =
      clk_freq / (BAUD_RATE * SAMPLE);

  int baud_cnt;

  always_ff @(posedge clk2 or negedge PRESETn) begin
    if (!PRESETn) begin
      baud_cnt   <= 0;
     // in1.baud_o <= 1'b0;
    end
    else if (baud_cnt == DIVISOR-1) begin
      baud_cnt   <= 0;
     // in1.baud_o <= 1'b1;   // 1-cycle tick
    end
    else begin
      baud_cnt   <= baud_cnt + 1;
     // in1.baud_o <= 1'b0;
    end
  end

 uart_16550 dut1 (
      .PCLK     (clk1),
      .PRESETn  (vif.Presetn),
        .PADDR    (vif.Paddr),
      .PWDATA   (vif.Pwdata),
      .PRDATA   (vif.Prdata),
      .PWRITE   (vif.Pwrite),
      .PENABLE  (vif.Penable),
      .PSEL     (vif.Psel),
      .PREADY   (vif.Pready),
      .PSLVERR  (vif.Pslverr),
      .IRQ      (vif.IRQ),
      .TXD      (in1.tx),
      .RXD      (in1.rx),
      .baud_o (in1.baud_o)
  );

 initial begin
    uvm_config_db#(virtual apb_if)::set(null,"*","apb_if",vif);
      run_test();
  end
endmodule
...
