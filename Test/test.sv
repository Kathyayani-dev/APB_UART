# code for test class
  ...
  class test extends uvm_test;
    `uvm_component_utils(test)

     bit [7:0]lcr;
     env envh;
     env_config e_cfg;
     uart_config uart_cfg[];
     apb_config apb_cfg[];
     bit has_agent = 1;
     int has_no_of_agents = 1;
     bit has_scoreboard = 1;

     function new(string name = "test",uvm_component parent);
             super.new(name,parent);
      endfunction

     function void config_test();
         if(has_agent) begin
         apb_cfg = new[has_no_of_agents];
         foreach(apb_cfg[i])  begin
         // apb_cfg[i] = 1;
         apb_cfg[i] = apb_config::type_id::create($sformatf("apb_cfg[%0d]",i));
         if(!uvm_config_db#(virtual apb_iff)::get(this,"","apb_iff",apb_cfg[i].vif))
         `uvm_fatal("error","error in config")
         apb_cfg[i].is_active = UVM_ACTIVE;
         e_cfg.apb_cfg[i] = apb_cfg[i];
         end
        end

         if(has_agent)
         begin
         uart_cfg = new[has_no_of_agents];
         foreach(uart_cfg[i]) begin
          uart_cfg[i] = uart_config::type_id::create($sformatf("uart_cfg[%0d]",i));
          if(!uvm_config_db#(virtual apb_iff)::get(this,"","apb_iff",apb_cfg[i].vif))
          `uvm_fatal("error","error in config")
          uart_cfg[i].is_active = UVM_ACTIVE;
          e_cfg.uart_cfg[i] = uart_cfg[i];
       end
      end


        e_cfg.has_agent = has_agent;
          e_cfg.has_no_of_agents = has_no_of_agents;
          e_cfg.has_scoreboard = has_scoreboard;

          endfunction

         function void build_phase(uvm_phase phase);
             super.build_phase(phase);
             e_cfg = env_config::type_id::create("e_cfg");
            if(has_agent)
               begin
               e_cfg.apb_cfg = new[has_no_of_agents];
               e_cfg.uart_cfg =new[has_no_of_agents];
               config_test();
               uvm_config_db#(env_config)::set(this,"envh*","env_config",e_cfg);
               uvm_config_db#(bit [7:0])::set(this, "*", "lcr", lcr);
               envh = env::type_id::create("envh", this);
             end
          endfunction




  // END OF ELABORATION

  function void end_of_elaboration_phase(uvm_phase phase);
    uvm_top.print_topology();
  endfunction


endclass

class half_duplex_test extends test;

        half_duplex seq1;
        uart_half_duplex_seq seq2;
        //apb_read_sequence    read1;

         `uvm_component_utils(half_duplex_test)

        function new(string name="half_duplex",uvm_component parent=null);
                super.new(name,parent);
        endfunction

        task run_phase(uvm_phase phase);
                seq1=half_duplex::type_id::create("seq1");
                seq2=uart_half_duplex_seq::type_id::create("seq2");
                //read1  = apb_read_sequence::type_id::create("read1");



                phase.raise_objection(this);

                seq1.start(envh.apb_top.apb_agnth[0].apb_seqrh);
                seq2.start(envh.uart_top_h.agnth[0].seqr_h);
        //      read1.start(envh.apb_top_h.agnth[0].seqr_h);

                phase.drop_objection(this);
        endtask
endclass


class full_duplex_test extends test;

        full_duplex seq1;
        uart_full_duplex_seq seq2;
//      apb_read_sequence    read1;



        `uvm_component_utils(full_duplex_test)

        function new(string name="full_duplex_test",uvm_component parent=null);
                super.new(name,parent);
        endfunction

        task run_phase(uvm_phase phase);
               seq1=full_duplex::type_id::create("seq1");
                seq2=uart_full_duplex_seq::type_id::create("seq2");
        //      read1  = apb_read_sequence::type_id::create("read1");


                phase.raise_objection(this);
                seq1.start(envh.apb_top_h.agnth[0].seqr_h);
                seq2.start(envh.uart_top_h.agnth[0].seqr_h);
        //      read1.start(envh.apb_top_h.agnth[0].seqr_h);
                phase.drop_objection(this);
        endtask
endclass


class loopback extends test;

        loopback_mode seq1;
        uart_loopback_seq seq2;
//      apb_read_sequence    read1;



        `uvm_component_utils(loopback)

        function new(string name="loopback",uvm_component parent=null);
                super.new(name,parent);
        endfunction

        task run_phase(uvm_phase phase);
                seq1=loopback_mode::type_id::create("seq1");
                seq2=uart_loopback_seq::type_id::create("seq2");
        //      read1  = apb_read_sequence::type_id::create("read1");


                phase.raise_objection(this);
                seq1.start(envh.apb_top_h.agnth[0].seqr_h);
                seq2.start(envh.uart_top_h.agnth[0].seqr_h);
                //read1.start(envh.apb_top_h.agnth[0].seqr_h);




                 phase.drop_objection(this);
        endtask
endclass


class parity_error extends test;

         parity_check  seq1;
        uart_parity_seq seq2;
//      apb_read_sequence    read1;



        `uvm_component_utils(parity_error)

        function new(string name="parity_error",uvm_component parent=null);
                super.new(name,parent);
        endfunction

        task run_phase(uvm_phase phase);
                seq1= parity_check ::type_id::create("seq1");
                seq2=uart_parity_seq::type_id::create("seq2");
        //      read1  = apb_read_sequence::type_id::create("read1");


                phase.raise_objection(this);
                seq1.start(envh.apb_top_h.agnth[0].seqr_h);
                seq2.start(envh.uart_top_h.agnth[0].seqr_h);
        //      read1.start(envh.apb_top_h.agnth[0].seqr_h);


                phase.drop_objection(this);
        endtask
endclass



class break_error_test extends test;

   break_error seq1;
        uart_break_interrupt_seq seq2;
//      apb_read_sequence    read1;



        `uvm_component_utils(break_error_test)

        function new(string name="break_error_test",uvm_component parent=null);
                super.new(name,parent);
        endfunction

        task run_phase(uvm_phase phase);
                seq1=break_error ::type_id::create("seq1");
                seq2=uart_break_interrupt_seq::type_id::create("seq2");
        //      read1  = apb_read_sequence::type_id::create("read1");


                phase.raise_objection(this);
                seq1.start(envh.apb_top_h.agnth[0].seqr_h);
                seq2.start(envh.uart_top_h.agnth[0].seqr_h);
        //      read1.start(envh.apb_top_h.agnth[0].seqr_h);

                phase.drop_objection(this);
        endtask
endclass


class framing_error_test extends test;

        framing_error seq1;
        uart_framing_error_seq seq2;
//      apb_read_sequence    read1;

         `uvm_component_utils(framing_error_test)

        function new(string name="framing_error_test",uvm_component parent=null);
                super.new(name,parent);
        endfunction

        task run_phase(uvm_phase phase);
                seq1=framing_error::type_id::create("seq1");
                seq2=uart_framing_error_seq::type_id::create("seq2");
        //      read1  = apb_read_sequence::type_id::create("read1");


                phase.raise_objection(this);
                seq1.start(envh.apb_top_h.agnth[0].seqr_h);
                seq2.start(envh.uart_top_h.agnth[0].seqr_h);
        //      read1.start(envh.apb_top_h.agnth[0].seqr_h);
                phase.drop_objection(this);
        endtask
endclass


class overrun_error extends test;

        overrun_error_seq seq1;
        uart_overrun_seq seq2;
//      apb_read_sequence    read1;



        `uvm_component_utils(overrun_error)

        function new(string name="overrun_error",uvm_component parent=null);
                super.new(name,parent);
        endfunction

        task run_phase(uvm_phase phase);
                seq1=overrun_error_seq::type_id::create("seq1");
                seq2=uart_overrun_seq::type_id::create("seq2");
       //      read1.start(envh.apb_top_h.agnth[0].seqr_h);

                phase.drop_objection(this);
        endtask
endclass


class thr_empty extends test;

        thr_empty_seq seq1;
        uart_thr_empty_seq seq2;
//      apb_read_sequence    read1;



        `uvm_component_utils(thr_empty)

        function new(string name="thr_empty",uvm_component parent=null);
                super.new(name,parent);
        endfunction

        task run_phase(uvm_phase phase);
                seq1=thr_empty_seq::type_id::create("seq1");
                seq2=uart_thr_empty_seq::type_id::create("seq2");
        //      read1  = apb_read_sequence::type_id::create("read1");


                phase.raise_objection(this);
                seq1.start(envh.apb_top_h.agnth[0].seqr_h);
                seq2.start(envh.uart_top_h.agnth[0].seqr_h);
        //      read1.start(envh.apb_top_h.agnth[0].seqr_h);

                phase.drop_objection(this);
        endtask
endclass

class timeout_error extends test;

        timeout_error_seq seq1;
        uart_timeout_seq seq2;
//      apb_read_sequence    read1;



        `uvm_component_utils(timeout_error)

        function new(string name="timeout_error",uvm_component parent=null);
                super.new(name,parent);
        endfunction

        task run_phase(uvm_phase phase);
                seq1=timeout_error_seq::type_id::create("seq1");
                seq2=uart_timeout_seq::type_id::create("seq2");
        //      read1  = apb_read_sequence::type_id::create("read1");


                phase.raise_objection(this);
                seq1.start(envh.apb_top_h.agnth[0].seqr_h);
                seq2.start(envh.uart_top_h.agnth[0].seqr_h);
        //      read1.start(envh.apb_top_h.agnth[0].seqr_h);

                phase.drop_objection(this);
        endtask
endclass



/*class test extends uvm_test;
    `uvm_component_utils(test)

     int no_of_uart_agts=1;
     int no_of_apb_agts=1;

     int has_uart_agt=1;
      int has_apb_agt=1;

     uart_agt_config u_cfg[];
     apb_agt_config a_cfg[];
     env envh;
     env_config e_cfg;

     function new(string name="test",uvm_component parent);
           super.new(name,parent);
      endfunction

      function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            e_cfg = env_config::type_id::create("e_cfg");

            e_cfg.no_of_uart_agts = this.no_of_uart_agts;
            e_cfg.no_of_apb_agts = this.no_of_apb_agts;
            e_cfg.has_uart_agt = this.has_uart_agt;
            e_cfg.has_apb_agt = this.has_apb_agt;
            e_cfg.u_cfg = new[no_of_uart_agts];
            e_cfg.a_cfg = new[no_of_apb_agts];

            if(e_cfg.has_uart_agt)
                begin
                   u_cfg = new[no_of_uart_agts];
                   foreach(u_cfg[i])
                      begin
                         u_cfg[i] = uart_agt_config::type_id::create($sformatf("u_cfg[%0d]",i));
                        //if(!uvm_config_db#(virtual uart_if)::get(this,"","apb_if",u_cfg[i].in1))
                          // `uvm_fatal("IN TEST","unable to get config")
                         u_cfg[i].is_active = UVM_ACTIVE;
                         e_cfg.u_cfg[i] = u_cfg[i];
                       end
                 end

            if(e_cfg.has_apb_agt)
                begin
                   a_cfg = new[no_of_apb_agts];
                   foreach(a_cfg[i])
                      begin
                         a_cfg[i] = apb_agt_config::type_id::create($sformatf("a_cfg[%0d]",i));
                       if(!uvm_confiig_db#(virtual apb_if)::get(this,"","apb_if",a_cfg[i].vif))
                           `uvm_fatal("IN TEST","unable to get config")
                         a_cfg[i].is_active = UVM_ACTIVE;
                         e_cfg.a_cfg[i] = a_cfg[i];
                       end
                 end

             uvm_config_db#(env_config)::set(this,"*","env_config",e_cfg);
             envh = env::type_id::create("envh",this);
       endfunction

       function void end_of_elaboration_phase(uvm_phase phase);
              uvm_top.print_topology();
       endfunction
endclass*/
...                                                                     
