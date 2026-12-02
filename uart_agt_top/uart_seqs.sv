# code for Sequence class
  ...
  class uart_base_seqs extends uvm_sequence #(uart_xtn);
  `uvm_object_utils(uart_base_seqs)

  bit [7:0] LCR;

  function new(string name = "uart_base_seqs");
    super.new(name);
  endfunction: new

  task body();
    if (!uvm_config_db #(bit [7:0])::get(null, get_full_name(), "lcr", LCR))
      `uvm_fatal(get_full_name(), "Cannot get LCR in sequence")
  endtask: body

endclass: uart_base_seqs

//HD

class uart_half_duplex_seq extends uart_base_seqs;
  `uvm_object_utils(uart_half_duplex_seq)

  function new(string name = "uart_half_duplex_seq");
    super.new(name);
  endfunction: new

  task body();
    super.body();

    req = uart_xtn::type_id::create("req");
    req.LCR = LCR;
    start_item(req);
    req.randomize() with {stop_bit == 1;};
    finish_item(req);
  endtask: body

endclass: uart_half_duplex_seq

//FD

class uart_full_duplex_seq extends uart_base_seqs;
  `uvm_object_utils(uart_full_duplex_seq)

   function new(string name = "uart_full_duplex_seq");
    super.new(name);
  endfunction: new

  task body();
    super.body();

    req = uart_xtn::type_id::create("req");
    req.LCR = LCR;
    start_item(req);
    req.randomize with {stop_bit == 1;};
    finish_item(req);
  endtask: body

endclass: uart_full_duplex_seq

//LOOPBACK

class uart_loopback_seq extends uart_base_seqs;
  `uvm_object_utils(uart_loopback_seq)

  function new(string name = "uart_loopback_seq");
    super.new(name);
  endfunction: new

  task body();
    super.body();

    req = uart_xtn::type_id::create("req");
    req.LCR = LCR;
    start_item(req);
    req.randomize with {stop_bit == 1;};
    finish_item(req);
  endtask: body

endclass: uart_loopback_seq

//PARITY

class uart_parity_seq extends uart_base_seqs;
  `uvm_object_utils(uart_parity_seq)

  function new(string name = "uart_parity_seq");
    super.new(name);
  endfunction: new

  task body();
    super.body();

    req = uart_xtn::type_id::create("req");
    req.LCR = LCR;
    req.bad_parity = 1;
    start_item(req);
    req.randomize with {stop_bit == 1;};
    finish_item(req);
  endtask: body

endclass: uart_parity_seq

//Break Interrupt

class uart_break_interrupt_seq extends uart_base_seqs;
  `uvm_object_utils(uart_break_interrupt_seq)

  function new(string name = "uart_break_interrupt_seq");
    super.new(name);
  endfunction: new

  task body();
    super.body();

    req = uart_xtn::type_id::create("req");
    req.LCR = LCR;
    start_item(req);
    req.randomize with {tx == 0; stop_bit == 0;};
    finish_item(req);
  endtask: body

endclass: uart_break_interrupt_seq

//Framing Error

class uart_framing_error_seq extends uart_base_seqs;
  `uvm_object_utils(uart_framing_error_seq)

  function new(string name = "uart_framing_error_seq");
    super.new(name);
  endfunction: new

  task body();
    super.body();

    req = uart_xtn::type_id::create("req");
    req.LCR = LCR;
    repeat (4) begin
      start_item(req);
      req.randomize with {stop_bit == 0;};
      finish_item(req);
    end
  endtask: body

endclass: uart_framing_error_seq


//Overrun

class uart_overrun_seq extends uart_base_seqs;
  `uvm_object_utils(uart_overrun_seq)

  function new(string name = "uart_overrun_seq");
    super.new(name);
  endfunction: new

  task body();
    super.body();

    req = uart_xtn::type_id::create("req");
    req.LCR = LCR;
    repeat (18) begin
      start_item(req);
      req.randomize() with {stop_bit == 1;};
      req.LCR = LCR;
    repeat (18) begin
      start_item(req);
      req.randomize() with {stop_bit == 1;};
      finish_item(req);
    end
  endtask: body

endclass: uart_overrun_seq

//THR EMPTY

class uart_thr_empty_seq extends uart_base_seqs;
  `uvm_object_utils(uart_thr_empty_seq)

  function new(string name = "uart_thr_empty_seq");
    super.new(name);
  endfunction: new

  task body();
    super.body();

    req = uart_xtn::type_id::create("req");
    req.LCR = LCR;
    start_item(req);
    req.randomize with {tx == 0; stop_bit == 0;};
    finish_item(req);
  endtask: body

endclass: uart_thr_empty_seq


//TIMEOUT

class uart_timeout_seq extends uart_base_seqs;
  `uvm_object_utils(uart_timeout_seq)

  function new(string name = "uart_timeout_seq");
    super.new(name);
  endfunction: new

   task body();
    super.body();

    req = uart_xtn::type_id::create("req");
    req.LCR = LCR;
    repeat (4) begin
      start_item(req);
      req.randomize() with {stop_bit == 1;};
      finish_item(req);
    end
  endtask: body

endclass: uart_timeout_seq

...
