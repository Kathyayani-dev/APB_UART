# code for Agent top class
...
class apb_agt_top extends uvm_env;
     `uvm_component_utils(apb_agt_top)

      env_config e_cfg;
      apb_config a_cfg;
      apb_agent agt[];

      function new(string name="apb_agt_top",uvm_component parent);
           super.new(name,parent);
       endfunction

      function void build_phase(uvm_phase phase);
           super.build_phase(phase);
           if(!uvm_config_db#(env_config)::get(this,"","env_config",e_cfg))
               `uvm_fatal("IN apb_AGT_TOP","can't get it")

           if(e_cfg.has_apb_agt)
              begin
                  agt = new[e_cfg.no_of_apb_agts];
                  foreach(agt[i])
                     begin
                         uvm_config_db#(apb_config)::set(this,$sformatf("agt[%0d]*",i),"apb_config",e_cfg.a_cfg[i]);
                         agt[i] = apb_agent::type_id::create($sformatf("agt[%0d]",i),this);

                     end
               end
      endfunction
endclass
...
