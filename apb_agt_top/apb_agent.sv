# code for Agent class
...
class apb_agent extends uvm_agent;
    `uvm_component_utils(apb_agent)

     apb_driver drvh;
     apb_monitor monh;
     apb_seqr seqh;

     apb_config a_cfg;

     function new(string name="apb_agent",uvm_component parent);
         super.new(name,parent);
     endfunction

     function void build_phase(uvm_phase phase);
         super.build_phase(phase);

         if(!uvm_config_db#(apb_config)::get(this,"","apb_config",a_cfg))
             `uvm_fatal("IN apb_AGT","can't get it")

          monh = apb_monitor::type_id::create("monh",this);
          if(a_cfg.is_active==UVM_ACTIVE)
             begin
                 drvh = apb_driver::type_id::create("drvh",this);
                 seqh = apb_seqr::type_id::create("seqh",this);
             end
        endfunction
endclass

...
