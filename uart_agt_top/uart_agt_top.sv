# code for Agent top class
  ...
  class uart_agt_top extends uvm_env;
     `uvm_component_utils(uart_agt_top)

      env_config e_cfg;
      uart_config u_cfg;
      uart_agent agt[];

      function new(string name="uart_agt_top",uvm_component parent);
           super.new(name,parent);
       endfunction

      function void build_phase(uvm_phase phase);
           super.build_phase(phase);
           if(!uvm_config_db#(env_config)::get(this,"","env_config",e_cfg))
               `uvm_fatal("IN UART_AGT_TOP","can't get it")

           if(e_cfg.has_uart_agt)
              begin
                  agt = new[e_cfg.no_of_uart_agts];
                  foreach(agt[i])
                     begin
                         agt[i] = uart_agent::type_id::create($sformatf("agt[%0d]",i),this);
                         uvm_config_db#(uart_config)::set(this,$sformatf("agt[%0d]*",i),"uart_config",e_cfg.u_cfg[i]);
                     end
               end
      endfunction
endclass
...
