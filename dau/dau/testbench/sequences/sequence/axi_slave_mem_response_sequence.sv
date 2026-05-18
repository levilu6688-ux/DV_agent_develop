
/**
 * Abstract:
 * Class axi_slave_mem_response_sequence defines a sequence class that
 * the testbench uses to provide slave response to the Slave agent present in
 * the System agent. The sequence receives a response object of type
 * svt_axi_slave_transaction from slave sequencer. The sequence class then
 * randomizes the response with constraints and provides it to the slave driver
 * within the slave agent. The sequence also instantiates the slave built-in
 * memory, and writes into or reads from the slave memory.
 *
 * Execution phase: main_phase
 * Sequencer: Slave agent sequencer
 */

`ifndef GUARD_AXI_SLAVE_MEM_RESPONSE_SEQUENCE_SV
`define GUARD_AXI_SLAVE_MEM_RESPONSE_SEQUENCE_SV

class axi_slave_mem_response_sequence extends svt_axi_slave_base_sequence;

    svt_axi_slave_transaction req_resp;
    CAxiSlaveCommonResp                  m_CAxiSlaveCommonResp                  ;
    CAxiSlaveReadFirstLongOtherZeroResp  m_CAxiSlaveReadFirstLongOtherZeroResp  ;
    CAxiSlaveReadAllLongResp             m_CAxiSlaveReadAllLongResp             ;
    CAxiSlaveReadAllZeroResp             m_CAxiSlaveReadAllZeroResp             ;
    CAxiSlaveRexceptionResp              m_CAxiSlaveRexceptionResp              ;
    CAxiSlaveWexceptionResp              m_CAxiSlaveWexceptionResp              ;
    CAxiSlaveWriteFirstLongOtherZeroResp m_CAxiSlaveWriteFirstLongOtherZeroResp ;
    CAxiSlaveWriteAllLongResp            m_CAxiSlaveWriteAllLongResp            ;
    CAxiSlaveWriteAllZeroResp            m_CAxiSlaveWriteAllZeroResp            ;
    axi_slave_bus_senario_manager        AxiSlaveBusSenarioManager;
    uvm_cmdline_processor                clp;
    string axi_bus_senario;

    /** UVM Object Utility macro */
    `uvm_object_utils(axi_slave_mem_response_sequence)

    /** Class Constructor */
    function new(string name="axi_slave_mem_response_sequence");
        super.new(name);
    endfunction

    virtual task pre_start();
        string arg;
        super.pre_start();
        clp = uvm_cmdline_processor::get_inst();
        m_CAxiSlaveCommonResp                  = new();
        m_CAxiSlaveReadFirstLongOtherZeroResp  = new();
        m_CAxiSlaveReadAllLongResp             = new();
        m_CAxiSlaveReadAllZeroResp             = new();
        m_CAxiSlaveRexceptionResp              = new();
        m_CAxiSlaveWexceptionResp              = new();
        m_CAxiSlaveWriteFirstLongOtherZeroResp = new();
        m_CAxiSlaveWriteAllLongResp            = new();
        m_CAxiSlaveWriteAllZeroResp            = new();
        AxiSlaveBusSenarioManager = new("AxiSlaveBusSenarioManager");
        AxiSlaveBusSenarioManager.add(m_CAxiSlaveCommonResp,"CAxiSlaveCommonResp");
        AxiSlaveBusSenarioManager.add(m_CAxiSlaveReadFirstLongOtherZeroResp,"CAxiSlaveReadFirstLongOtherZeroResp");
        AxiSlaveBusSenarioManager.add(m_CAxiSlaveReadAllLongResp,"CAxiSlaveReadAllLongResp");
        AxiSlaveBusSenarioManager.add(m_CAxiSlaveReadAllZeroResp,"CAxiSlaveReadAllZeroResp");
        AxiSlaveBusSenarioManager.add(m_CAxiSlaveRexceptionResp,"CAxiSlaveRexceptionResp");
        AxiSlaveBusSenarioManager.add(m_CAxiSlaveWexceptionResp,"CAxiSlaveWexceptionResp");
        AxiSlaveBusSenarioManager.add(m_CAxiSlaveWriteFirstLongOtherZeroResp,"CAxiSlaveWriteFirstLongOtherZeroResp");
        AxiSlaveBusSenarioManager.add(m_CAxiSlaveWriteAllLongResp,"CAxiSlaveWriteAllLongResp");
        AxiSlaveBusSenarioManager.add(m_CAxiSlaveWriteAllZeroResp,"CAxiSlaveWriteAllZeroResp");

        if(uvm_config_db #(string)::get(null,get_full_name(),"axi_slv_bus_senario",arg))begin
        //if(uvm_config_db #(string)::get(null,get_sequencer(),"axi_slv_bus_senario",arg))begin
               axi_bus_senario = arg;
               `uvm_info("pre_start", $sformatf("axi slave bus(config_db) : %s",arg),UVM_MEDIUM);
        end
        else begin
            //`uvm_fatal("pre_start",$sformatf("config db fatal,full name is %0s",get_full_name()))
            if(clp.get_arg_value("+AXI_SLV_BUS_SENARIO=",arg)) begin 
               axi_bus_senario = arg;
            end
            else axi_bus_senario = "none"; 
            `uvm_info("pre_start", $sformatf("axi slave bus(plus_value): %s",axi_bus_senario),UVM_MEDIUM);
        end
    endtask

    virtual task body();
        integer status;
        svt_configuration get_cfg;
        string axi_bus_senario_burst;
		string first_req;

        `uvm_info("body", "Entered ...", UVM_LOW)

        //$display("body Enterer aaaa");

        p_sequencer.get_cfg(get_cfg);
        if (!$cast(cfg, get_cfg)) begin
          `uvm_fatal("body", "Unable to $cast the configuration to a svt_axi_port_configuration class");
        end

        // consumes responses sent by driver
        sink_responses();

		if(uvm_config_db #(string)::get(m_sequencer,"","first_req",first_req))begin
    	    `uvm_info("pre_body", $sformatf("first axi slave bus(config_db) : %s",first_req),UVM_NONE);
			first_transation_delay(first_req);
    	end

        forever begin
          /**
           * Get the response request from the slave sequencer. The response request is
           * provided to the slave sequencer by the slave port monitor, through
           * TLM port.
           */
          p_sequencer.response_request_port.peek(req_resp);

          /**
           * Randomize the response and delays
           */
          status=req_resp.randomize with {
            bresp == svt_axi_slave_transaction::OKAY;
            foreach (rresp[index])  {
              rresp[index] == svt_axi_slave_transaction::OKAY;
              }
           };
           if(!status)
            `uvm_fatal("body","Unable to randomize a response")

          //$display($sformatf("axi_bus_senario : %s\n",axi_bus_senario));

          if(axi_bus_senario=="Rdma0LongRdma1Zero")begin
              if(req_resp.id[`ARID_WIDTH-1:`ARID_WIDTH-2]==0) axi_bus_senario_burst="CAxiSlaveReadAllLongResp";
              if(req_resp.id[`ARID_WIDTH-1:`ARID_WIDTH-2]==1) axi_bus_senario_burst="CAxiSlaveReadAllZeroResp";
              if(req_resp.id[`ARID_WIDTH-1:`ARID_WIDTH-2]==2) axi_bus_senario_burst="CAxiSlaveReadAllZeroResp";
              //$display("axi_bus_senario Rdma0LongRdma1Zero active");
              //$display("req_resp id %0d,axi_bus_senario %0s selected",req_resp.id[`ARID_WIDTH-1:`ARID_WIDTH-2],axi_bus_senario_burst);
          end
          else if(axi_bus_senario=="Rdma0ZeroRdma1Long")begin
              if(req_resp.id[`ARID_WIDTH-1:`ARID_WIDTH-2]==0) axi_bus_senario_burst="CAxiSlaveReadAllZeroResp";
              if(req_resp.id[`ARID_WIDTH-1:`ARID_WIDTH-2]==1) axi_bus_senario_burst="CAxiSlaveReadAllLongResp";
              if(req_resp.id[`ARID_WIDTH-1:`ARID_WIDTH-2]==2) axi_bus_senario_burst="CAxiSlaveReadAllZeroResp";
              //$display("axi_bus_senario Rdma0ZeroRdma1Long active");
              //$display("req_resp id %0d,axi_bus_senario %0s selected",req_resp.id[`ARID_WIDTH-1:`ARID_WIDTH-2],axi_bus_senario_burst);
          end
          else if(axi_bus_senario=="Rdma0ReadExceptionResp")begin
              if(req_resp.id[`ARID_WIDTH-1:`ARID_WIDTH-2]==0) axi_bus_senario_burst="CAxiSlaveRexceptionResp";
              else axi_bus_senario_burst = "none";
          end
          else if(axi_bus_senario=="Rdma1ReadExceptionResp")begin
              if(req_resp.id[`ARID_WIDTH-1:`ARID_WIDTH-2]==1) axi_bus_senario_burst="CAxiSlaveRexceptionResp";
              else axi_bus_senario_burst = "none";
          end
          else if(axi_bus_senario=="Rdma2ReadExceptionResp")begin
              if(req_resp.id[`ARID_WIDTH-1:`ARID_WIDTH-2]==2) axi_bus_senario_burst="CAxiSlaveRexceptionResp";
              else axi_bus_senario_burst = "none";
          end
          else axi_bus_senario_burst = axi_bus_senario;

          //`uvm_info("body", $sformatf("axi_bus_senario_burst : %s",axi_bus_senario_burst),UVM_MEDIUM);
          //$display($sformatf("axi_bus_senario_burst : %s\n",axi_bus_senario_burst));

          AxiSlaveBusSenarioManager.AxiSlaveBusSenarioGen(axi_bus_senario_burst,req_resp);

          /**
           * If write transaction, write data into slave built-in memory, else get
           * data from slave built-in memory
           */
          if(req_resp.get_transmitted_channel() == svt_axi_slave_transaction::WRITE) begin
            `protect      
            put_write_transaction_data_to_mem(req_resp);
            `endprotect
          end
          else if (req_resp.get_transmitted_channel() == svt_axi_slave_transaction::READ) begin
            `protect
            get_read_data_from_mem_to_transaction(req_resp);
            `endprotect
          end
        
          $cast(req,req_resp);

          /**
           * send to driver
           */
          `uvm_send(req)

        end

        `uvm_info("body", "Exiting...", UVM_LOW)
    endtask: body

    task first_transation_delay(input string delay_name);
        integer status;
        p_sequencer.response_request_port.peek(req_resp);

        AxiSlaveBusSenarioManager.AxiSlaveBusSenarioGen(delay_name,req_resp);
        if(req_resp.get_transmitted_channel() == svt_axi_slave_transaction::WRITE) begin
          `protect      
          put_write_transaction_data_to_mem(req_resp);
          `endprotect
        end
        else if (req_resp.get_transmitted_channel() == svt_axi_slave_transaction::READ) begin
          `protect
          get_read_data_from_mem_to_transaction(req_resp);
          `endprotect
        end
      
        $cast(req,req_resp);
        `uvm_send(req)

    endtask
endclass: axi_slave_mem_response_sequence

`endif // GUARD_AXI_SLAVE_MEM_RESPONSE_SEQUENCE_SV
