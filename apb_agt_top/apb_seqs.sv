# code for sequenece class
  ...
  class apb_base_seqs extends uvm_sequence #(apb_xtn);

        `uvm_object_utils(apb_base_seqs)

   function new(string name ="apb_base_seqs");
                super.new(name);
   endfunction
endclass

class half_duplex extends apb_base_seqs;
  `uvm_object_utils(half_duplex)

    function new(string name="half_duplex");
        super.new(name);
    endfunction
     bit [7:0]LCR;
 task body();
       repeat(3)
    begin
        if(!uvm_config_db #(bit[7:0])::get(null,get_full_name(),"lcr",LCR))
             `uvm_fatal("failed","fail to get lcr")


       begin
        req=apb_xtn::type_id::create("req");
          //DIV2
        start_item(req);
        assert(req.randomize() with {Paddr ==32'h20; Pwrite ==1; Pwdata ==0;});
        finish_item(req);

         //DIV1

        start_item(req);
        assert(req.randomize() with {Paddr ==32'h1c; Pwrite ==1; Pwdata ==54;});
        finish_item(req);

        //LCR
        start_item(req);
        assert(req.randomize() with {Paddr ==32'hc; Pwrite ==1; Pwdata ==LCR;});
        finish_item(req);

        //FCR
        start_item(req);
        assert(req.randomize() with {Paddr ==32'h08; Pwrite ==1; Pwdata ==6;});
        finish_item(req);

        //IER
        start_item(req);
        assert(req.randomize() with {Paddr ==32'h04; Pwrite ==1; Pwdata==5;});
        finish_item(req);

        //IIR
        start_item(req);
        assert(req.randomize() with {Pwrite==0; Paddr==32'h8;} )
        req.print();
        finish_item(req);
        get_response(req);

         // THR
      start_item(req);
      assert(req.randomize with {Paddr  == 32'h00; Pwrite == 1; Pwdata == 45;});
      finish_item(req);
        //RBR
        if(req.iir[3:0] == 4)

                begin
                        start_item(req);
                        assert(req.randomize() with {Pwrite==0; Paddr==32'h00;} )
                        req.print();
                        finish_item(req);
                end

        //LSR
        if(req.iir[3:1] == 6)
                begin
                        start_item(req);
                        assert(req.randomize() with {Pwrite==0; Paddr==32'h14;} )
                        req.print();
                        finish_item(req);
                end

   end
    end
  endtask
endclass

class full_duplex extends apb_base_seqs;
  `uvm_object_utils(full_duplex)

    function new(string name="full_duplex");
        super.new(name);
    endfunction
     bit [7:0]LCR;
 task body();

    begin
     //   if(!uvm_config_db #(bit[7:0])::get(null,get_full_name(),"lcr",LCR))
       //      `uvm_fatal(get_type_name(),"fail to get lcr")
bit [7:0] LCR = 8'h03;
   begin
   req=apb_xtn::type_id::create("req");
          // baud_rate setting MSB=0,LSB=54
          //DIV2
        start_item(req);
        assert(req.randomize() with {Paddr ==32'h20; Pwrite ==1; Pwdata ==0;});
        finish_item(req);

         //DIV1

        start_item(req);
        assert(req.randomize() with {Paddr ==32'h1c; Pwrite ==1; Pwdata ==54;});
        finish_item(req);

         //8N1 format
         //Configure UART Format (LCR = 0x03),8'b00000011
        start_item(req);
        assert(req.randomize() with {Paddr ==32'h0c; Pwrite ==1; Pwdata ==8'h03;});
        $display("SEQ LCR WRITE ADDR=%0h DATA=%0h", req.Paddr, req.Pwdata);
        finish_item(req);

        //Enable FIFO (FCR = 0x06),00000110
        start_item(req);
        assert(req.randomize() with {Paddr ==32'h08; Pwrite ==1; Pwdata ==6;});
        finish_item(req);

         //Enable Interrupts (IER = 0x05),00000101
         //Bit  Meaning
         //0    RX available interrupt
         //2    Line status interrupt
        start_item(req);
        assert(req.randomize() with {Paddr ==32'h04; Pwrite ==1; Pwdata==5;});
        finish_item(req);

        //THR(write==1),RDR(write=0)

        start_item(req);
        assert(req.randomize() with {Paddr ==32'h00; Pwrite ==1; Pwdata==121;});
        finish_item(req);

        //IIR
        start_item(req);
        assert(req.randomize() with {Pwrite==0; Paddr==32'h8;} )
        req.print();
        finish_item(req);
        get_response(req);


        //RBR
        if(req.iir[3:0] == 4)   //RX interrupt,Read RBR(When RX interrupt happens,data is waiting in receive buffer)

                begin
                        start_item(req);
                        assert(req.randomize() with {Pwrite==0; Paddr==32'h00;} )
                        req.print();
                        finish_item(req);
                end

        //LSR   ,read LSR
        if(req.iir[3:1] == 6)   //Line status interrupt,Read LSR
                   
          begin
                        start_item(req);
                        assert(req.randomize() with {Pwrite==0; Paddr==32'h14;} )
                        req.print();
                        finish_item(req);
                end
     end
    end
  endtask

endclass

class loopback_mode extends apb_base_seqs;

        `uvm_object_utils(loopback_mode)

        function new (string name = "loopback_mode");
                super.new(name);
        endfunction
                 bit [7:0]LCR;

        task body();
                        repeat(3)
                begin
                        req = apb_xtn::type_id::create("req");

                        //DIV 1 MSB
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h20; Pwdata==0;} )
                        finish_item(req);

                        //DIV 1 LSB
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h1C; Pwdata==27;} )
                        finish_item(req);

                        //LCR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'hC; Pwdata==LCR;} )
                        finish_item(req);

                         //FCR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h8; Pwdata==8'b00000110;} )
                        finish_item(req);

                        //IER
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h4; Pwdata==8'b00000101;} )
                        finish_item(req);

                        //MCR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h10; Pwdata==8'b00010000;} )
                        finish_item(req);

                        //THR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h0; Pwdata==250;} )
                        finish_item(req);

                        //IIR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==0; Paddr==32'h8;} )
                        finish_item(req);
                        get_response(req);

                        // RBR receiver buffer register
                        if(req.iir[3:0] == 4)
                                begin
                                        start_item(req);
                                        assert(req.randomize() with {Pwrite==0; Paddr==32'h00;} )
                                        finish_item(req);
                                end

                        // LSR line status register
                        if(req.iir[3:0] == 6)
                                 begin
                                        start_item(req);
                                        assert(req.randomize() with {Pwrite==0; Paddr==32'h14;} );
                                         finish_item(req);
                                end

                end
        endtask

endclass
class parity_check extends apb_base_seqs;               //Enable the third bit [LCR 3RD BIT]

        `uvm_object_utils(parity_check)

        function new (string name = "parity_check");
                super.new(name);
        endfunction

        task body();
                begin

                        //DIV 1 MSB
                        req = apb_xtn::type_id::create("req");
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h20; Pwdata==0;} )
                        finish_item(req);


                        //DIV 1 LSB
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1;Paddr==32'h1C;Pwdata==54;} )
                        finish_item(req);


                        //LCR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'hC; Pwdata==8'b00001011;} )
                        finish_item(req);


                        //FCR
                        start_item(req);
                         assert(req.randomize() with {Pwrite==1; Paddr==32'h8; Pwdata==8'b00000110;} )
                        finish_item(req);


                        //IER
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h4; Pwdata==8'b00000101;} )
                        finish_item(req);


                        //THR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h0; Pwdata==23;} )
                        finish_item(req);


                        //IIR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==0; Paddr==32'h8;} )
                        finish_item(req);
                        get_response(req);


                        //RBR
                        if(req.iir[3:0] == 4)
                                begin
                                        start_item(req);
                                        assert(req.randomize() with {Pwrite==0; Paddr==32'h0;} )
                                        finish_item(req);
                                end

                        //LSR
                        if(req.iir[3:0] == 6)
                                begin
                                        start_item(req);
                                        assert(req.randomize() with {Pwrite==0; Paddr==32'h14;} )
                                        finish_item(req);
                                end


                   end
        endtask
endclass
class framing_error extends apb_base_seqs;              //Enable the third bit [LCR 3RD BIT]

        `uvm_object_utils(framing_error)

        function new (string name = "framing_error");
                super.new(name);
        endfunction

        task body();
                begin

                        //DIV 1 MSB
                        req = apb_xtn::type_id::create("req");
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h20; Pwdata==0;} )
                        finish_item(req);


                        //DIV 1 LSB
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1;Paddr==32'h1C;Pwdata==54;} )
                        finish_item(req);


                        //LCR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'hC; Pwdata==8'b00001011;} )
                        finish_item(req);


                        //FCR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h8; Pwdata==8'b00000110;} )
                        finish_item(req);


                         //IER
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h4; Pwdata==8'b00000101;} )
                        finish_item(req);


                        //THR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h0; Pwdata==50;} )
                        finish_item(req);
  end
 endtask
endclass
 class break_error extends apb_base_seqs;
      `uvm_object_utils(break_error)
                function new(string name="break_error");
                        super.new(name);
                endfunction
        task body();
                req = apb_xtn::type_id::create("req");
                        //DIV 1 MSB
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h20; Pwdata==0;} )
                        finish_item(req);

                         //DIV 1 LSB
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h1C; Pwdata==54;} )
                        finish_item(req);

                        //LCR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'hC; Pwdata==8'b01000011;} ) //LCR[6]==1
                        finish_item(req);

                        //FCR
                         start_item(req);
                         assert(req.randomize() with {Pwrite==1; Paddr==32'h8; Pwdata==8'b00000110;} )
                        finish_item(req);

                        //IER
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h4; Pwdata==8'b00000101;} )
                        finish_item(req);

                        //THR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h0; Pwdata==111;} )
                        req.print();
                        finish_item(req);

                         //IIR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==0; Paddr==32'h8;} )
                        finish_item(req);
                        get_response(req);

                        //RBR
                        if(req.iir[3:0] == 4)
                                 begin
                         start_item(req);
                         assert(req.randomize() with {Pwrite==0; Paddr==32'h0;} )
                         finish_item(req);
                                end
                        //LSR
                         if(req.iir[3:0] == 6)
                         begin
                         start_item(req);
                         assert(req.randomize() with {Pwrite==0; Paddr==32'h14;} )
                         finish_item(req);
                         end
                endtask
endclass
 class overrun_error extends apb_base_seqs;
      `uvm_object_utils(overrun_error)
                function new(string name="overrun_error");
                        super.new(name);
                 endfunction
        task body();
                req = apb_xtn::type_id::create("req");
                        //DIV 1 MSB
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h20; Pwdata==0;} )
                        finish_item(req);

                         //DIV 1 LSB
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h1C; Pwdata==54;} )
                        finish_item(req);

                        //LCR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'hC; Pwdata==8'b00000011;} )
                        finish_item(req);

                        //FCR
                         start_item(req);
                         assert(req.randomize() with {Pwrite==1; Paddr==32'h8; Pwdata==8'b11000110;} )  //FCR[7:6]=2'b1
                         finish_item(req);

                        //IER
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h4; Pwdata==8'b00000101;} )
                        finish_item(req);

                        //THR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h0; Pwdata==111;} )
                        req.print();
                        finish_item(req);

                         //IIR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==0; Paddr==32'h8;} )
                        finish_item(req);
                        get_response(req);

                        //RBR
                        if(req.iir[3:0] == 4)
                                 begin
                         start_item(req);
                         assert(req.randomize() with {Pwrite==0; Paddr==32'h0;} )
                         finish_item(req);
                                end
                        //LSR
                         if(req.iir[3:0] == 6)
                         begin
                         start_item(req);
                         assert(req.randomize() with {Pwrite==0; Paddr==32'h14;} )
                         finish_item(req);
                         end
                endtask
endclass
 class thr_empty_error extends apb_base_seqs;
      `uvm_object_utils(thr_empty_error)
                function new(string name="thr_empty_error");
                        super.new(name);
                endfunction
        task body();
                req = apb_xtn::type_id::create("req");
                        //DIV 1 MSB
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h20; Pwdata==0;} )
                        finish_item(req);

                         //DIV 1 LSB
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h1C; Pwdata==54;} )
                        finish_item(req);

                        //LCR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'hC; Pwdata==8'b00000011;} )
                        finish_item(req);

                        //FCR
                         start_item(req);
                         assert(req.randomize() with {Pwrite==1; Paddr==32'h8; Pwdata==8'b00000110;} )
                         finish_item(req);

                        //IER
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h4; Pwdata==8'b00000010;} ) //IER[6]=1
                        finish_item(req);

                        //THR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h0; Pwdata==113;} )
                        req.print();
                        finish_item(req);

                         //IIR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==0; Paddr==32'h8;} )
                        finish_item(req);
                        get_response(req);

                        //RBR
                        if(req.iir[3:0] == 4)
                                 begin
                         start_item(req);
                         assert(req.randomize() with {Pwrite==0; Paddr==32'h0;} )
                         finish_item(req);
                                end
                        //LSR
                         if(req.iir[3:0] == 6)
                         begin
                         start_item(req);
                         assert(req.randomize() with {Pwrite==0; Paddr==32'h14;} )
                         finish_item(req);
                         end
                endtask
endclass
 class timeout_error extends apb_base_seqs;
        `uvm_object_utils(timeout_error)
                function new(string name="timeout_error");
                        super.new(name);
                endfunction
        task body();
                req = apb_xtn::type_id::create("req");
                        //DIV 1 MSB
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h20; Pwdata==0;} )
                        finish_item(req);

                         //DIV 1 LSB
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h1C; Pwdata==54;} )
                        finish_item(req);

                        //LCR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'hC; Pwdata==8'b00000011;} )
                        finish_item(req);

                        //FCR
                         start_item(req);
                         assert(req.randomize() with {Pwrite==1; Paddr==32'h8; Pwdata==8'b00000110;} )
                         finish_item(req);

                        //IER
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h4; Pwdata==8'b00000000;} ) //IER=0
                        finish_item(req);

                        //THR
                        start_item(req);
                        assert(req.randomize() with {Pwrite==1; Paddr==32'h0; Pwdata==105;} )
                        req.print();
                        finish_item(req);

                         //IIR
                        start_item(req);
                         assert(req.randomize() with {Pwrite==0; Paddr==32'h8;} )
                        finish_item(req);
                        get_response(req);

                        //RBR
                        if(req.iir[3:0] == 4)
                                 begin
                         start_item(req);
                         assert(req.randomize() with {Pwrite==0; Paddr==32'h0;} )
                         finish_item(req);
                                end
                        //LSR
                         if(req.iir[3:0] == 6)
                         begin
                         start_item(req);
                         assert(req.randomize() with {Pwrite==0; Paddr==32'h14;} )
                         finish_item(req);
                         end
                endtask

endclass
...
                           

