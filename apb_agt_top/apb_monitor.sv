# code for Monitor class
  ...
  class apb_monitor extends uvm_monitor;
    `uvm_component_utils(apb_monitor)

     apb_config a_cfg;
     virtual apb_if.MON_MP vif;
     uvm_analysis_port #(apb_xtn)apb_fifo;

     function new(string name="apb_monitor",uvm_component parent);
         super.new(name,parent);
     endfunction

      function void build_phase(uvm_phase phase);
          super.build_phase(phase);
          if(!uvm_config_db#(apb_config)::get(this,"","apb_config",a_cfg))
           `uvm_fatal("IN APB_MON","unable to get apb config")
      endfunction

      function void connect_phase(uvm_phase phase);
           super.connect_phase(phase);
           vif = a_cfg.vif;
       endfunction

       task run_phase(uvm_phase phase);
           super.run_phase(phase);
           forever
             begin
               receive_data();
             end
        endtask

        task receive_data();
           apb_xtn xtn;
           xtn = apb_xtn::type_id::create("xtn");
           @(vif.mon_cb);

           while(vif.mon_cb.Psel !== 1)
             @(vif.mon_cb);
             while(vif.mon_cb.Penable !== 1)
               @(vif.mon_cb);

                   xtn.Paddr = vif.mon_cb.Paddr;
                   xtn.Pwrite = vif.mon_cb.Pwrite;
                   xtn.Pwdata = vif.mon_cb.Pwdata;
                   xtn.Presetn = vif.mon_cb.Presetn;
                   xtn.Prdata = vif.mon_cb.Prdata;
                   xtn.Psel = vif.mon_cb.Psel;
                   xtn.Penable = vif.mon_cb.Penable;
                   xtn.Pready = vif.mon_cb.Pready;
                   xtn.Pslverr = vif.mon_cb.Pslverr;
                   xtn.IRQ = vif.mon_cb.IRQ;

                  if(xtn.Pwrite)
                    xtn.Pwdata = vif.mon_cb.Pwdata;
                  else
                    xtn.Prdata = vif.mon_cb.Prdata;

                   //div1
                    if(xtn.Paddr == 32'h1c && xtn.Pwrite == 1)
                       begin
                        xtn.divisor[15:0] = xtn.Pwdata;
                      //  xtn.dl_access = 1'b1;
                       end

                    //div2
                      if(xtn.Paddr == 32'h20 && xtn.Pwrite == 1)
                        begin
                          xtn.divisor[25:16] = xtn.Pwdata;
                          //xtn.dl_access = 1'b1;
                         end

                    //Lcr
                      if(xtn.Paddr == 32'hc && xtn.Pwrite == 1)
                        begin
                           xtn.lcr = vif.mon_cb.Pwdata;
                        end

                    //IER
                       if(xtn.Paddr == 32'h04 && xtn.Pwrite == 1)
                         begin
                           xtn.ier = vif.mon_cb.Pwdata;
                          end

                     //LSR
                        if(xtn.Paddr == 32'h14 && xtn.Pwrite == 0)
                           begin
                              xtn.lsr = vif.mon_cb.Prdata;
                           end

                      //FCR
                         if(xtn.Paddr == 32'h8 && xtn.Pwrite == 1)
                            begin
                               xtn.fcr = vif.mon_cb.Pwdata;
                             end

                       //MCR
                         if(xtn.Paddr == 32'h10 && xtn.Pwrite == 1)
                            begin
                               xtn.mcr = vif.mon_cb.Pwdata;
                            end

                        //IIR
                          if(xtn.Paddr == 32'h8 && xtn.Pwrite == 0)
                             begin
                             while(vif.mon_cb.IRQ !== 0)
                              @(vif.mon_cb);
                                xtn.iir = vif.mon_cb.Prdata;
                             end

                        //THR
                          if(xtn.Paddr == 32'h00 && xtn.Pwrite == 1)
                            begin
                              xtn.data_in_thr =  1'b1;
                              xtn.thr.push_back(xtn.Pwdata);
                            end

                        //RBR
                           if(xtn.Paddr == 32'h00 && xtn.Pwrite ==0)
                              begin
                                xtn.data_in_rbr = 1'b1;
                                xtn.rbr.push_back(xtn.Prdata);
                               end
        endtask

endclass
...                                      
                    
