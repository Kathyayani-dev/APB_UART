# code for environment class
  ...
  class env extends uvm_env;
    `uvm_component_utils(env)

     env_config e_cfg;
     scoreboard scb;
     uart_agt_top uagt;
     apb_agt_top aagt;

     function new(string name="env",uvm_component parent);
           super.new(name,parent);
     endfunction

      function void build_phase(uvm_phase phase);
          super.build_phase(phase);
          if(!uvm_config_db#(env_config)::get(this,"","env_config",e_cfg))
               `uvm_fatal("IN ENV","can't get it")

           uagt = uart_agt_top::type_id::create("uagt",this);
           aagt = apb_agt_top::type_id::create("aagt",this);
           scb = scoreboard::type_id::create("scb",this);
      endfunction
endclass
...
