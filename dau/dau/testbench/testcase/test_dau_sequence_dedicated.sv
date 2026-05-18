`ifndef __test_dau_sequence_dedicated__
`define __test_dau_sequence_dedicated__

class test_dau_sequence_dedicated extends test_dau_base;

    uvm_cmdline_processor clp;
    string sequence_name;
    string policy_location;
    dau_vsequence_base seq;
    string delay_type;
    string DlyNameQuene[$];

    `uvm_component_utils(test_dau_sequence_dedicated)

    function new(string name = "test_dau_sequence_dedicated", uvm_component parent=null);
    	super.new(name,parent);
    endfunction: new

    virtual function void sequence_init();
    	string ss_q[$];
    	string s_q[$];
		string rand_mode;
    	clp = uvm_cmdline_processor::get_inst();

    	if(clp.get_arg_value("+SEQ=",sequence_name) == 0)begin
    	    `uvm_fatal("test_dau_sequence_dedicated","sequence name not specified")
    	end
    	else begin
    	    ss_q=cl::text::split(sequence_name,"-");
    	    sequence_name = ss_q[0];

    	    s_q=cl::text::split(sequence_name,"_");
    	    `uvm_info("BUILD_PHASE",$sformatf(" %p ",s_q),UVM_MEDIUM)
    	    repeat(2)s_q.delete(0);
    	    sequence_name=cl::text::join_str(s_q[0:3],"_");
    	    repeat(4)s_q.delete(0);
    	    if(s_q.size()) policy_location=cl::text::join_str(s_q,"_");
    	    else policy_location= "0";
    	    `uvm_info("BUILD_PHASE",$sformatf("dedicated sequence name %0s",sequence_name),UVM_MEDIUM)
    	    `uvm_info("BUILD_PHASE",$sformatf("dedicated policy location %0s",policy_location),UVM_MEDIUM)
    	end
    endfunction

    virtual function void bus_senario_init();
	    clp = uvm_cmdline_processor::get_inst();
	    if(clp.get_arg_value("+IC_DELAY=",delay_type))begin
	        `uvm_info("test_dau_sequence_dedicated",$sformatf("axi delay type is %0s",delay_type),UVM_MEDIUM)            
	    end
	    else delay_type = "rand";
	
		DlyNameQuene.push_back("wflong");
		DlyNameQuene.push_back("walong");
		DlyNameQuene.push_back("wazero");
		DlyNameQuene.push_back("rflong");
		DlyNameQuene.push_back("ralong");
		DlyNameQuene.push_back("razero");
		DlyNameQuene.push_back("razerowalong");
		DlyNameQuene.push_back("ralongwazero");
		DlyNameQuene.push_back("azero");
		DlyNameQuene.push_back("none");
		DlyNameQuene.shuffle();
		if(delay_type == "rand") delay_type = DlyNameQuene.pop_front();
	
	`ifdef CYCLE_CHECK
	    delay_type = "azero";
	`endif
	
	    case(delay_type)
	        "wflong": set_type_override_by_type(svt_axi_slave_transaction::get_type(),CIcSlaveTransactionWriteFirstLongDelay::get_type());
	        "walong": set_type_override_by_type(svt_axi_slave_transaction::get_type(),CIcSlaveTransactionWriteAllLongDelay::get_type());
	        "wazero": set_type_override_by_type(svt_axi_slave_transaction::get_type(),CIcSlaveTransactionWriteAllZeroDelay::get_type());
	        "rflong": set_type_override_by_type(svt_axi_slave_transaction::get_type(),CIcSlaveTransactionReadFirstLongDelay::get_type());
	        "ralong": set_type_override_by_type(svt_axi_slave_transaction::get_type(),CIcSlaveTransactionReadAllLongDelay::get_type());
	        "razero": set_type_override_by_type(svt_axi_slave_transaction::get_type(),CIcSlaveTransactionReadAllZeroDelay::get_type());
	        "razerowalong": set_type_override_by_type(svt_axi_slave_transaction::get_type(),CIcSlaveTransactionReadAllZeroWriteAllLongDelay::get_type());
	        "ralongwazero": set_type_override_by_type(svt_axi_slave_transaction::get_type(),CIcSlaveTransactionReadAllLongWriteAllZeroDelay::get_type()); //
	        "azero":        begin 
	                  set_type_override_by_type(cust_svt_amba_system_configuration::get_type(),
	                                                            cust_svt_amba_system_zero_delay_enable_configuration::get_type()
	                                                           );
	        end
	        "rdma0longrdma1zero": begin
	            uvm_config_db #(string)::set(null,
	                                         {get_full_name(),".","m_env.amba_system_env.axi_system[0].slave[0].sequencer*"},
	                                          "axi_slv_bus_senario",
	                                          "Rdma0LongRdma1Zero"
	                                        );
	        end
	        "rdma0zerordma1long": begin
	            uvm_config_db #(string)::set(null,
	                                         {get_full_name(),".","m_env.amba_system_env.axi_system[0].slave[0].sequencer*"},
	                                          "axi_slv_bus_senario",
	                                          "Rdma0ZeroRdma1Long"
	                                        );
	        end
	        "none": `uvm_info("bus_senario_init","random axi delay active",UVM_MEDIUM)
	        default:`uvm_fatal("bus_senario_init","Illegal axi delay type !")
	    endcase
    endfunction

    function void dau_cfg_override();
        super.dau_cfg_override();
        bus_senario_init();
    endfunction

    virtual function void build_phase(uvm_phase phase);
    	super.build_phase(phase);
    	sequence_init();
    endfunction

    virtual task run_phase(uvm_phase phase);
    	super.run_phase(phase);
    	$cast(seq,factory.create_object_by_name(sequence_name));
    	seq.randomize;
    	seq.policy_location = this.policy_location;
    	seq.set_starting_phase(phase);
    	seq.start(m_env.m_seqr);
    endtask : run_phase

    virtual function void report_phase(uvm_phase phase);
    	super.report_phase(phase);
    endfunction
endclass:test_dau_sequence_dedicated 

`endif//__test_dau_sequence_dedicated__
