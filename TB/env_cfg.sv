# code for environment configuaration class
...
class env_config extends uvm_object;
    `uvm_object_utils(env_config)

     uart_config u_cfg[];
     apb_config a_cfg[];

     bit has_agent        = 1;
     int has_no_of_agent = 1;
     bit has_scoreboard   = 1;



     function new(string name="env_config");
         super.new(name);
     endfunction

endclass
...
