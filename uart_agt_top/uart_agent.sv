# code for Agent class
  ...
  lass uart_agent extends uvm_agent;
    `uvm_component_utils(uart_agent)

     uart_driver drvh;
     uart_monitor monh;
     uart_seqr seqh;

     uart_config u_cfg;

     function new(string name="uart_agent",uvm_component parent);
         super.new(name,parent);
     endfunction

     function void build_phase(uvm_phase phase);
         super.build_phase(phase);

         if(!uvm_config_db#(uart_config)::get(this,"","uart_config",u_cfg))
             `uvm_fatal("IN UART_AGT","can't get it")

          monh = uart_monitor::type_id::create("monh",this);
          if(u_cfg.is_active==UVM_ACTIVE)
             begin
                 drvh = uart_driver::type_id::create("drvh",this);
                 seqh = uart_seqr::type_id::create("seqh",this);
             end
        endfunction
endclass
...
