# code for Driver class
...
class apb_driver extends uvm_driver #(apb_xtn);
    `uvm_component_utils(apb_driver)

      virtual apb_if.DRV_MP vif;
      apb_config  a_cfg;

     function new(string name="apb_driver",uvm_component parent);
         super.new(name,parent);
     endfunction

      function void build_phase(uvm_phase phase);
           super.build_phase(phase);
           if(!uvm_config_db#(apb_config)::get(this,"","apb_config",a_cfg))
            `uvm_fatal("IN APB_DRV","unable to get config")
       endfunction

       function void connect_phase(uvm_phase phase);
             super.connect_phase(phase);
             vif = a_cfg.vif;
        endfunction

        task run_phase(uvm_phase phase);
           @(vif.drv_cb);
              vif.drv_cb.Presetn <=1'b0;
           @(vif.drv_cb);
               vif.drv_cb.Presetn <=1'b1;

                forever
                   begin
                       seq_item_port.get_next_item(req);
                      //`uvm_info("SEQUENCE","printing from sequence",UVM_LOW)

                       send_to_dut(req);

                       req.print();

                       seq_item_port.item_done();
                    end
        endtask

         task send_to_dut (apb_xtn req);
              @(vif.drv_cb);
               vif.drv_cb.Paddr <= req.Paddr;
               vif.drv_cb.Pwdata <=req.Pwdata;
               vif.drv_cb.Pwrite <= req.Pwrite;
               vif.drv_cb.Psel <= 1'b1;
               vif.drv_cb.Penable <= 1'b0;

              @(vif.drv_cb);
                vif.drv_cb.Penable <=1'b1;

            while(!vif.drv_cb.Pready)
              @(vif.drv_cb);
              if(req.Paddr == 32'h8 && req.Pwrite ===0)
                begin
                while(vif.drv_cb.IRQ ===0)
                   @(vif.drv_cb);

                   req.iir = vif.drv_cb.Prdata;
                   seq_item_port.put_response(req);
                end
                   @(vif.drv_cb);
                     vif.drv_cb.Psel<= 1'b0;
                     vif.drv_cb.Penable <=1'b0;
           endtask

endclass
...
