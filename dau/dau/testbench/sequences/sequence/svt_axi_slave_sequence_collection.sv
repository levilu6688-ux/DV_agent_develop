`ifndef GUARD_SVT_AXI_SLAVE_SEQUENCE_COLLECTION_SV
`define GUARD_SVT_AXI_SLAVE_SEQUENCE_COLLECTION_SV

typedef class `SVT_AXI_SLAVE_TRANSACTION_TYPE;
typedef class svt_axi_slave_agent;
`ifdef SVT_AXI_INCLUDE_IC_SLAVE_AGENT
typedef class svt_axi_ic_slave_agent;
`endif
// =============================================================================
/**
 * This sequence raises/drops objections in the pre/post_body so that root
 * sequences raise objections but subsequences do not. All other slave sequences
 * in the collection extend from this base sequence.
 *
 * Execution phase: run_phase
 * Sequencer: Slave agent sequencer
 */
class svt_axi_slave_base_sequence extends svt_sequence #(`SVT_AXI_SLAVE_TRANSACTION_TYPE);
  
   /** Port Configuration handle set by pre_body. */
   svt_axi_port_configuration cfg;

   /** Field for updating slave memory in request order. This can be
    * configured by the user. Default value is 0. When set to 1, 
    * updates slave memory in request order. 
    */
   int update_memory_in_request_order = 0;

   `svt_xvm_object_utils_begin(svt_axi_slave_base_sequence)
    `svt_xvm_field_int(update_memory_in_request_order, `SVT_XVM_ALL_ON)
  `svt_xvm_object_utils_end
  `svt_xvm_declare_p_sequencer(svt_axi_slave_sequencer)

  /** A handle to the slave memory instantiated in the agent. */
  svt_mem axi_slave_mem;

  /** Constructor of base sequence */
  extern function new(string name="svt_axi_slave_base_sequence");

  /** This task called before executing the body of sequence */
  extern virtual task pre_body();

  /** Used to sink the responses from the response queue */
  extern virtual task sink_responses();

  /** Puts the write transaction data to memory, if response type is OKAY */
  extern virtual task put_write_transaction_data_to_mem(svt_axi_transaction xact);

  /** Gets the read transactions data from memory.*/
  extern virtual task get_read_data_from_mem_to_transaction(svt_axi_transaction xact);

  /** Dummy method. Kept for backward compatibility */
  extern virtual function void instantiate_axi_slave_mem();

  /** Task for setting update_mem_in_req_order field */
  extern virtual task set_update_mem_in_req_order_field(svt_axi_transaction xact);

endclass: svt_axi_slave_base_sequence


/**
 * This sequence generates random responses to response requests. This sequence
 * gets the slave response sequence item from slave sequencer, randomizes the
 * response, and provides the randomized response to the slave driver.
 * 
 * This sequence runs forever, and so is not registered with the slave sequence
 * library.
 */
class svt_axi_slave_response_sequence extends svt_axi_slave_base_sequence;
  
  function new(string name="svt_axi_slave_response_sequence");
    super.new(name);
  endfunction

  `svt_xvm_object_utils(svt_axi_slave_response_sequence)
  `svt_xvm_declare_p_sequencer(svt_axi_slave_sequencer)

  virtual task body();

    //fork off a thread to pull the responses out of response queue
    sink_responses();

    forever begin
      p_sequencer.response_request_port.peek(req);

      `svt_xvm_rand_send(req)
    end
  endtask: body

endclass: svt_axi_slave_response_sequence

// =============================================================================
/**
 * This sequence gets the slave response sequence item from slave sequencer.
 * The slave response is then randomized based on certain weights. User can
 * modify these weights.  The sequence uses the built-in slave memory. For read
 * transactions, it reads the data from the slave memory. For write
 * transactions, it writes the data into slave memory. The randomized response
 * is then provided to the slave driver.
 * 
 * This sequence runs forever, and so is not registered with the slave sequence
 * library.
 */
class svt_axi_slave_memory_sequence extends svt_axi_slave_base_sequence;
  
  /** A reference to the slave agent where this sequence is running */
  `_SVT_AXI_INTNL_SLV_AGNT slave_agent;

  /** Okay response weight. */
  int unsigned OKAY_wt = 100;

  /** ExOkay response weight. */
  int unsigned EXOKAY_wt = 10;

  /** Slverr response weight. */
  int unsigned SLVERR_wt = 0;

  /** Decerr response weight. */
  int unsigned DECERR_wt = 1;

  /** Customize the sequence for performance measurements */
  int unsigned enable_perf_mode = 0;  

  /** svt_configuration handle */
  svt_configuration get_cfg;

  /** Variable to delay bresp */
  int bvalid_delay = -1;

  function new(string name="svt_axi_slave_memory_sequence");
    super.new(name);
  endfunction

  `svt_xvm_object_utils_begin(svt_axi_slave_memory_sequence)
    `svt_xvm_field_int(OKAY_wt, `SVT_XVM_ALL_ON)
    `svt_xvm_field_int(EXOKAY_wt, `SVT_XVM_ALL_ON)
    `svt_xvm_field_int(SLVERR_wt, `SVT_XVM_ALL_ON)
    `svt_xvm_field_int(DECERR_wt, `SVT_XVM_ALL_ON)
  `svt_xvm_object_utils_end

  `svt_xvm_declare_p_sequencer(svt_axi_slave_sequencer)

  virtual task body();
    `SVT_XVM(object) my_parent;
    integer status;
    bit status_OKAY_wt;
    bit status_EXOKAY_wt;
    bit status_SLVERR_wt;
    bit status_DECERR_wt;
    bit status_perf_mode;
    bit status_update_memory_in_request_order;

    my_parent = p_sequencer.get_parent();
    if (!($cast(slave_agent,my_parent))) begin
      `svt_xvm_fatal("svt_axi_slave_base_sequence-new","Internal Error - Expected parent to be of type svt_axi_slave_agent, but it is not");
    end

    //fork off a thread to pull the responses out of response queue
    sink_responses();

    /** Refernce axi_slave_mem to slave agent's memori. */
    instantiate_axi_slave_mem();

    /** Get the user response weigths. */
`ifdef SVT_UVM_TECHNOLOGY
    status_OKAY_wt = uvm_config_db#(int unsigned)::get(m_sequencer, get_type_name(), "OKAY_wt", OKAY_wt);
    status_EXOKAY_wt = uvm_config_db#(int unsigned)::get(m_sequencer, get_type_name(), "EXOKAY_wt", EXOKAY_wt);
    status_SLVERR_wt = uvm_config_db#(int unsigned)::get(m_sequencer, get_type_name(), "SLVERR_wt", SLVERR_wt);
    status_DECERR_wt = uvm_config_db#(int unsigned)::get(m_sequencer, get_type_name(), "DECERR_wt", DECERR_wt);
    status_update_memory_in_request_order = uvm_config_db#(int unsigned)::get(m_sequencer, get_type_name(), "update_memory_in_request_order", update_memory_in_request_order);
    status_perf_mode = uvm_config_db#(int unsigned)::get(m_sequencer, get_type_name(), "enable_perf_mode", enable_perf_mode);
`else
    status_OKAY_wt = m_sequencer.get_config_int({get_type_name(), ".OKAY_wt"}, OKAY_wt);
    status_EXOKAY_wt = m_sequencer.get_config_int({get_type_name(), ".EXOKAY_wt"}, EXOKAY_wt);
    status_SLVERR_wt = m_sequencer.get_config_int({get_type_name(), ".SLVERR_wt"}, SLVERR_wt);
    status_DECERR_wt = m_sequencer.get_config_int({get_type_name(), ".DECERR_wt"}, DECERR_wt);
    status_update_memory_in_request_order = m_sequencer.get_config_int({get_type_name(), ".update_memory_in_request_order"}, update_memory_in_request_order);
    status_perf_mode = m_sequencer.get_config_int({get_type_name(), ".enable_perf_mode"},  enable_perf_mode);
`endif
    `svt_xvm_debug("body", $sformatf("OKAY_wt is 'd%0d as a result of %0s.", OKAY_wt, status_OKAY_wt ? "the config DB" : "the default value"));
    `svt_xvm_debug("body", $sformatf("EXOKAY_wt is 'd%0d as a result of %0s.", EXOKAY_wt, status_EXOKAY_wt ? "the config DB" : "the default value"));
    `svt_xvm_debug("body", $sformatf("SLVERR_wt is 'd%0d as a result of %0s.", SLVERR_wt, status_SLVERR_wt ? "the config DB" : "the default value"));
    `svt_xvm_debug("body", $sformatf("DECERR_wt is 'd%0d as a result of %0s.", DECERR_wt, status_DECERR_wt ? "the config DB" : "the default value"));
    `svt_xvm_debug("body", $sformatf("update_memory_in_request_order is 'd%0d as a result of %0s.", update_memory_in_request_order, status_update_memory_in_request_order ? "the config DB" : "the default value"));
    `svt_xvm_debug("body", $sformatf("enable_perf_mode is 'd%0d as a result of %0s.", enable_perf_mode, status_perf_mode ? "the config DB" : "the default value"));
    `svt_xvm_debug("body","Executing sequence svt_axi_slave_memory_sequence");

    /** Getting axi_port_configuration */ 
    p_sequencer.get_cfg(get_cfg);
    if(!($cast(cfg, get_cfg)))
      `svt_xvm_fatal("pre_body","Configuration retrieved through p_sequencer is not of type svt_axi_port_configuration");

    // Issue an error message if update_memory_in_request_order is set for
    // AXI3 and write data interleaving enabled
    if (update_memory_in_request_order && (cfg.axi_interface_type == svt_axi_port_configuration::AXI3) && (cfg.write_data_interleave_depth > 1)) begin
      `svt_xvm_error("svt_axi_slave_memory_sequence","Updating memory in request order is not supported for AXI3 and write data interleaving enabled");
    end

    forever begin
      bit is_slv_err = 0;
      bit is_slv_decerr = 0;
      bit is_addr_rcvd = 0;

      /** Gets the request from monitor. */
      p_sequencer.response_request_port.peek(req);
      post_response_request_port_get(req);
      `svt_amba_debug("svt_axi_slave_memory_sequence", $sformatf("received slave request %s ADDR_STATUS(%s)", `SVT_AXI_PRINT_PREFIX1(req), req.addr_status.name()));
      if ((req.addr_status == svt_axi_transaction::ACTIVE) || (req.addr_status == svt_axi_transaction::INITIAL)) 
           process_pre_response_xact_randomize(req); 
   
      // slave response request object is sent to sequencer after driver calls add_to_slave_active()
      // however, receive_read_addr() and receive_write_addr() are called within this task as non-blockinf process
      // hence it is possible that sequencer may receive response request when address status is not set yet
      // either because of internal process scheduling or axready hasn't been asserted yet
      // if ((req.addr_status == svt_axi_transaction::ACTIVE) || (req.addr_status == svt_axi_transaction::ACCEPT)) 
        is_addr_rcvd = 1;
      if (is_addr_rcvd &&
          !req.port_cfg.is_slave_addr_in_range(req.get_min_byte_address(req.addr),{(!req.is_secure())})
         )
        is_slv_decerr = 1;
      if (is_addr_rcvd && !req.port_cfg.is_slave_addr_in_range(req.get_max_byte_address(req.addr), {(!req.is_secure())}))
        is_slv_decerr = 1;
      if (is_slv_decerr) begin
       `svt_xvm_debug("body", {`SVT_AXI_PRINT_PREFIX1(req), "Driving DECERR response as the given address does not fall in the configured address map of this slave"});
`ifdef SVT_AXI_SLAVE_DRIVE_X_IF_MEMDATA_X
       if (req.transmitted_channel == svt_axi_transaction::READ) begin
         req.read_data_contains_x = new[req.data.size()];
         foreach (req.read_data_contains_x[i])
           req.read_data_contains_x[i] = 1;
       end
`endif
     end

     /*
      if(cfg.exclusive_access_enable == 1 && cfg.exclusive_monitor_enable == 1 && req.atomic_type == svt_axi_transaction::EXCLUSIVE) begin 
        `svt_xvm_debug("svt_axi_slave_memory_sequence", "Bypassing the Randomization if atomic type is exclusive and exclusive_access_enable bit is 1 and exclusive_monitor_enable == 1");
        status = 1;
      end else 
      */
        randomize_slave_xact(req,is_slv_decerr,enable_perf_mode);

      process_post_response_request_xact_randomize(req); 

      if(!status)
        `svt_xvm_fatal("body", "Randomization of slave response failed");

      if ((cfg.num_fifo_mem) && (req.burst_type == svt_axi_transaction::FIXED)) begin
        // Issue SLVERR if no FIFO found at given address for FIXED burst
        if (slave_agent.get_fifo_index(req.get_tagged_addr()) == -1) begin
          is_slv_err = 1;
          req.bresp = svt_axi_transaction::SLVERR;
          foreach(req.rresp[index])
            req.rresp[index] = svt_axi_transaction::SLVERR; 
        end
      end
      /** For write transaction, put the write data to memory.*/
      if(
          !is_slv_err &&
          (req.transmitted_channel == svt_axi_transaction::WRITE
`ifdef SVT_ACE5_ENABLE
          && req.xact_type != svt_axi_transaction::ATOMIC
`endif) //||
        )begin
        // If update_memory_in_request_order is set then call 
        // set_update_mem_in_req_order_field(req) task for updating
        // update_mem_in_req_order transaction attribute. Updating memory 
        // for this condition will be taken care in 
        // put_write_transaction_data_to_mem() task in
        // svt_axi_slave_agent
        if (update_memory_in_request_order) 
          set_update_mem_in_req_order_field(req);
        slave_agent.put_write_transaction_data_to_mem(req);
      end
      /** For Read transaction, get the read data from memory.*/
      else if (
          !is_slv_err &&
          (req.transmitted_channel == svt_axi_transaction::READ) //|| 
      ) begin
        slave_agent.get_read_data_from_mem_to_transaction(req);
      end
`ifdef SVT_ACE5_ENABLE
      else if(
               !is_slv_err &&
               (req.xact_type == svt_axi_transaction::ATOMIC)
             )begin
        // If update_memory_in_request_order is set then call 
        // set_update_mem_in_req_order_field(req) task for updating
        // update_mem_in_req_order transaction attribute. Updating memory 
        // for this condition will be taken care in 
        // put_write_transaction_data_to_mem() task in
        // svt_axi_slave_agent
        if (update_memory_in_request_order) 
          set_update_mem_in_req_order_field(req);
        slave_agent.get_read_data_from_mem_to_transaction(req);
        req.perform_atomic_xact_operation(req);
        slave_agent.put_write_transaction_data_to_mem(req);
      end
`endif
      `svt_xvm_send(req)
    end
  endtask: body

  /**
    * This method randomizes the slave transaction
    */
  virtual task randomize_slave_xact(`SVT_AXI_SLAVE_TRANSACTION_TYPE slave_xact, bit is_slv_decerr, bit enable_perf_mode = 0);
    integer status;
    status = req.randomize with {
      if(!(cfg.exclusive_access_enable == 1 && cfg.exclusive_monitor_enable == 1 && atomic_type == svt_axi_transaction::EXCLUSIVE)) {
        this.bresp dist {svt_axi_transaction::OKAY:=OKAY_wt,
                      svt_axi_transaction::EXOKAY:=EXOKAY_wt,
                      svt_axi_transaction::SLVERR:=SLVERR_wt,
                      svt_axi_transaction::DECERR:=DECERR_wt};
       
        foreach (this.rresp[index]) {
          rresp[index] dist {svt_axi_transaction::OKAY:=OKAY_wt,
                               svt_axi_transaction::EXOKAY:=EXOKAY_wt,
                               svt_axi_transaction::SLVERR:=SLVERR_wt,
                               svt_axi_transaction::DECERR:=DECERR_wt};
        }
      }
      // In performance mode, program all delays to 0
      if (enable_perf_mode) {
        addr_ready_delay == 0;
          foreach(wready_delay[idx])
            wready_delay[idx] == 0;
          bvalid_delay == 0;
          foreach(rvalid_delay[idx])
            rvalid_delay[idx] == 0;
      }
      if (is_slv_decerr) {
        foreach(this.rresp[index])
          this.rresp[index] == svt_axi_slave_transaction::DECERR;
        this.bresp == svt_axi_slave_transaction::DECERR;
      } else {
        foreach(this.rresp[index])
          this.rresp[index] != svt_axi_slave_transaction::DECERR;
        this.bresp != svt_axi_slave_transaction::DECERR;
      }

    };
  endtask

  /** 
   * This method is used for programming the slave responses
   * For example:
   *  #- suspends the response of a transaction is in process
   *  #- modify the response of write transactions from slave side
   *  #- program bvalid delay of write transactions from slave side
   */
  virtual task process_post_response_request_xact_randomize(`SVT_AXI_SLAVE_TRANSACTION_TYPE xact_req);
  endtask: process_post_response_request_xact_randomize

 /** 
   * This method is used for suspending the address and data phase signals from the slave
   * For example:
   *  #- suspends the awready of a transaction is in process
   */
  virtual task process_pre_response_xact_randomize (`SVT_AXI_SLAVE_TRANSACTION_TYPE xact_req);
  endtask: process_pre_response_xact_randomize


  /** To check first address fired by master and received by slave are same */
  virtual task post_response_request_port_get(`SVT_AXI_SLAVE_TRANSACTION_TYPE xact_req);
  endtask: post_response_request_port_get

endclass: svt_axi_slave_memory_sequence
// =============================================================================

/**
 * This sequence is used by the VIP to map traffic profile properties to AXI
 * transaction properties. Traffic profile attributes are modelled as properties of
 * this sequence. These are mapped to transaction level properties in the body of
 * the sequence. Users could potentially use this sequence even if 
 * traffic profiles are not used if the attributes of this sequence map to
 * the requirements of modelling the response parameters of slaves in their system
 */
class svt_axi_slave_traffic_profile_sequence extends svt_axi_slave_memory_sequence;
  
  /** The rate at which the slave processes data */
  int rate = `SVT_AXI_MAX_SLAVE_TRAFFIC_PROFILE_RATE;

  /** The granularity at which the slave processes data */
  int xact_size = `SVT_AXI_MAX_SLAVE_TRAFFIC_PROFILE_XACT_SIZE;

  /** Minimum value of read address valid to ready delay */
  int axi_arr_min = 0;

  /** Maximum value of read address valid to ready delay */
  int axi_arr_max = 0;

  /** Minimum value of read address handshake to first data valid delay */
  int axi_r1v_min = 1;

  /** Maximum value of read address handshake to first data valid delay */
  int axi_r1v_max = 1;

  /** Minimum value of write address valid to ready delay */
  int axi_awr_min = 0;

  /** Maximum value of write address valid to ready delay */
  int axi_awr_max = 0;

  /** Minimum value of last write data handshake to write response delay */
  int axi_bv_min = 1;

  /** Maximum value of last write data handshake to write response delay */
  int axi_bv_max = 1;

  /** Read data handshake to next beat valid delay */
  int axi_rbv = 1;

  /** Write data valid to same beat ready delay */
  int axi_wbr = 0;

  function new(string name="svt_axi_slave_traffic_profile_sequence");
    super.new(name);
  endfunction

  `svt_xvm_object_utils(svt_axi_slave_traffic_profile_sequence)

  virtual task body();
    super.body();
  endtask

  virtual task randomize_slave_xact(`SVT_AXI_SLAVE_TRANSACTION_TYPE slave_xact, bit is_slv_decerr,bit enable_perf_mode = 0);
    int first_resp_delay;
    bit status;
    if ((slave_xact.addr_status != svt_axi_transaction::INITIAL) &&
        (rate != 0)) begin
      int xact_bytes_aligned_to_xact_size;
      int xact_bytes = slave_xact.get_burst_length() <<  (slave_xact.burst_size);
      xact_bytes_aligned_to_xact_size = xact_size;
      // Since the granularity of processing data is xact_size, the total bytes
      // to be processed is a multiple of xact_size as set in the sequence attribute
      while (xact_bytes_aligned_to_xact_size < xact_bytes)
        xact_bytes_aligned_to_xact_size += xact_size;

      if (xact_bytes_aligned_to_xact_size > rate) begin
        if (xact_bytes_aligned_to_xact_size % rate)
          first_resp_delay = xact_bytes_aligned_to_xact_size/rate + 1;
        else
          first_resp_delay = xact_bytes_aligned_to_xact_size/rate;
      end
      else
        first_resp_delay = 1;

      if (slave_xact.transmitted_channel == svt_axi_transaction::WRITE) begin
        if (first_resp_delay > `SVT_AXI_MAX_WRITE_RESP_DELAY)
          first_resp_delay = `SVT_AXI_MAX_WRITE_RESP_DELAY;
      end
      else begin
        if (first_resp_delay > `SVT_AXI_MAX_RVALID_DELAY)
          first_resp_delay = `SVT_AXI_MAX_RVALID_DELAY;
      end
    end
    status = slave_xact.randomize with {
      this.bresp dist {svt_axi_transaction::OKAY:=OKAY_wt,
                      svt_axi_transaction::EXOKAY:=EXOKAY_wt,
                      svt_axi_transaction::SLVERR:=SLVERR_wt,
                      svt_axi_transaction::DECERR:=DECERR_wt};
       
      foreach (this.rresp[index]) {
        rresp[index] dist {svt_axi_transaction::OKAY:=OKAY_wt,
                               svt_axi_transaction::EXOKAY:=EXOKAY_wt,
                               svt_axi_transaction::SLVERR:=SLVERR_wt,
                               svt_axi_transaction::DECERR:=DECERR_wt};
      }
      if (is_slv_decerr) {
        foreach(this.rresp[index])
          this.rresp[index] == svt_axi_slave_transaction::DECERR;
        this.bresp == svt_axi_slave_transaction::DECERR;
      } else {
        foreach(this.rresp[index])
          this.rresp[index] != svt_axi_slave_transaction::DECERR;
        this.bresp != svt_axi_slave_transaction::DECERR;
      }
      if (slave_xact.addr_status != svt_axi_transaction::INITIAL) {
        
       if (`SVT_AXI_COHERENT_READ || (xact_type == READ)) {
         addr_ready_delay inside {[axi_arr_min:axi_arr_max]};
         foreach (rvalid_delay[i]) {
           // Use random values only if rate that is set is 0
           if (rate == 0)
             (i == 0)->rvalid_delay[i] inside {[axi_r1v_min:axi_r1v_max]};
           else
             (i == 0)->rvalid_delay[i] == first_resp_delay; 
           (i != 0)->rvalid_delay[i] == axi_rbv;
         }
       } else {
         addr_ready_delay inside {[axi_awr_min:axi_awr_max]};
         foreach (wready_delay[i])
           wready_delay[i] == axi_wbr;
         // Use random values only if rate that is set is 0
         if (rate == 0)
           bvalid_delay inside {[axi_bv_min:axi_bv_max]};
         else
           bvalid_delay == first_resp_delay;
       }
      }
    };
  endtask
endclass

// =============================================================================
/**
 * This sequence is used for the exclusive transactions.  It gets the slave
 * response sequence item from slave sequencer.  F?or exclusive access
 * transactions, response is not randomized as the response is pre-computed by
 * the slave, based on exclusive access monitors. If the pre-computed response
 * is modified, the response may not comply with exclusive access rules.  For
 * read transactions, it reads the data from the slave memory. For write
 * transactions, it writes the data into slave memory. For normal transactions,
 * randomized response provided to the slave driver.  This sequence runs
 * forever, and so is not registered with the slave sequence library.
 */

class svt_axi_slave_exclusive_sequence extends svt_axi_slave_base_sequence;
 
  /** A reference to the slave agent where this sequence is running */
  `_SVT_AXI_INTNL_SLV_AGNT slave_agent;

  function new(string name="svt_axi_slave_write_response_sequence");
    super.new(name);
  endfunction
 
  `svt_xvm_object_utils(svt_axi_slave_exclusive_sequence)
  `svt_xvm_declare_p_sequencer(svt_axi_slave_sequencer)
 
  virtual task body();
    
    `SVT_XVM(object) my_parent;
    integer status;
    my_parent = p_sequencer.get_parent();
    if (!($cast(slave_agent,my_parent))) begin
      `svt_xvm_fatal("svt_axi_slave_base_sequence-new","Internal Error - Expected parent to be of type svt_axi_slave_agent, but it is not");
    end
  
    //Will fork-off get_response(rsp) in a forever loop
    sink_responses();

    /** Refernce axi_slave_mem to slave agent's memory. */
    instantiate_axi_slave_mem();

    forever begin
      
      // Response sent in the same clock when wlast is  asserted
      p_sequencer.response_request_port.peek(req);


      if(cfg.exclusive_access_enable == 1 && cfg.exclusive_monitor_enable == 1 && req.atomic_type == svt_axi_transaction::EXCLUSIVE) begin 
        `svt_xvm_debug("svt_axi_slave_exclusive_sequence", $sformatf("Bypassing the Randomization if atomic type is exclusive and exclusive_access_enable bit is 1 and exclusive_monitor_enable bit is 1, port_kind=%s   %s", cfg.axi_port_kind.name(), `SVT_AXI_PRINT_PREFIX1(req)));
      end 
      begin
        // Randomize the response only if atomic type is non exclusive
        status = req.randomize with {
          if(!(cfg.exclusive_access_enable == 1 && cfg.exclusive_monitor_enable == 1 && atomic_type == svt_axi_transaction::EXCLUSIVE)) {
             foreach(rresp[i]) {
               rresp[i] == svt_axi_transaction :: OKAY;
             }
             bresp == svt_axi_transaction :: OKAY;
          }
        };
        if(!status)
          `svt_xvm_fatal("body", "Randomization of slave response failed");
      end  
      
      `svt_xvm_debug("svt_axi_slave_exclusive_sequence", $sformatf("Updated response for normal transaction cfg.exclusive_access_enable=%0d  cfg.exclusive_monitor_enable=%0d req.atomic_type=%s - %s", cfg.exclusive_access_enable,  cfg.exclusive_monitor_enable, req.atomic_type, `SVT_AXI_PRINT_PREFIX1(req)));

      /** For write transaction, put the write data to memory.*/
      if(
          (req.xact_type == svt_axi_transaction::WRITE) ||
          (
            (req.xact_type == svt_axi_transaction::COHERENT) &&
            (req.coherent_xact_type == svt_axi_transaction::WRITENOSNOOP)
          ) 
        )begin
        slave_agent.put_write_transaction_data_to_mem(req);
      end
      /** For Read transaction, get the read data from memory.*/
      else if(
          (req.xact_type == svt_axi_transaction::READ) || 
          (
            (req.xact_type == svt_axi_transaction::COHERENT) &&
            (req.coherent_xact_type == svt_axi_transaction::READNOSNOOP)
          ) 
      ) begin
        slave_agent.get_read_data_from_mem_to_transaction(req);
      end
      
      `svt_xvm_send(req)

    end

  endtask: body

endclass : svt_axi_slave_exclusive_sequence

// =============================================================================
/**
 * This sequence asserts slave response.
 * This sequence gets the slave response sequence item from slave sequencer.
 * The slave responds as OKAY response for first write transaction and SLVERR
 * response for second write transaction.  The sequence uses the built-in slave memory.
 * For write transactions, it writes the data into slave memory. The programmed response
 * is then provided to the slave driver.
 * 
 * This sequence runs forever, and so is not registered with the slave sequence
 * library.
 */

class svt_axi_slave_okay_slverr_resp_sequence extends svt_axi_slave_memory_sequence;
 
  /** Local variable */
  int xact_no;

  /** Class Constructor */
  function new(string name="svt_axi_slave_okay_slverr_resp_sequence");
    super.new(name);
  endfunction
 
  `svt_xvm_object_utils(svt_axi_slave_okay_slverr_resp_sequence)
  `svt_xvm_declare_p_sequencer(svt_axi_slave_sequencer)
  
  virtual task process_post_response_request_xact_randomize(`SVT_AXI_SLAVE_TRANSACTION_TYPE xact_req);
    /** Program the slave respones when address status is active */
    if(xact_req.addr_status == svt_axi_transaction::ACTIVE || xact_req.addr_status == svt_axi_transaction::ACCEPT)  begin
      xact_no++;
      
      /** Slave responds with OKAY response for first transaction and SLVERR
       *  response for second transaction.
       */
      if(xact_no%2)  begin
        xact_req.bresp = svt_axi_transaction::OKAY;
      end
      else  begin
        xact_req.bresp = svt_axi_transaction::SLVERR;
      end
 
      `svt_xvm_debug("svt_axi_slave_okay_slverr_resp_sequence ", "Updated response for transaction");
    end
  endtask: process_post_response_request_xact_randomize
endclass : svt_axi_slave_okay_slverr_resp_sequence 

// =============================================================================
/**
 * This sequence gets the slave response sequence item from slave sequencer.
 * User can modify these responses.  The sequence uses the built-in slave memory. 
 * For write transactions, it writes the data into slave memory. The randomized response
 * is then provided to the slave driver.
 * 
 * This sequence runs forever, and so is not registered with the slave sequence
 * library.
 */
class svt_axi_slave_programmed_response_sequence extends svt_axi_slave_memory_sequence;
  
  /** Class Constructor */
  function new(string name="svt_axi_slave_programmed_response_sequence");
    super.new(name);
  endfunction

  `svt_xvm_object_utils(svt_axi_slave_programmed_response_sequence)
  `svt_xvm_declare_p_sequencer(svt_axi_slave_sequencer)

  virtual task process_post_response_request_xact_randomize(`SVT_AXI_SLAVE_TRANSACTION_TYPE xact_req);
    `svt_xvm_debug("process_post_response_request_xact_randomize_method",$sformatf("Slave_bvalid_delay ='d%d ", bvalid_delay)); 
    if(bvalid_delay != -1) begin
      /** Program the bavalid_delay */
      xact_req.reference_event_for_bvalid_delay = svt_axi_transaction::LAST_DATA_HANDSHAKE;
      xact_req.bvalid_delay = bvalid_delay;
        
      `svt_xvm_debug("process_post_response_request_xact_randomize_method",$sformatf("Slave_bresp  = 'd%d", xact_req.bresp));  
    end
  endtask: process_post_response_request_xact_randomize
endclass: svt_axi_slave_programmed_response_sequence


// =============================================================================
/**
 * This sequence generates read interleaved data with interleave size of each
 * block equal to one by default. User can modify the interleave block size by
 * setting #interleave_block_size.
 *  
 * This sequence runs forever, and so is not registered with the slave sequence
 * library.
 */
class svt_axi_slave_read_data_fixed_interleave_block_sequence extends svt_axi_slave_base_sequence;

  /** 
   * Interleave block size, the block size must be less then or equal to
   * #svt_axi_transaction::burst_length. 
   */
  int unsigned interleave_block_size = 1;

  /** Class Constructor */
  function new(string name="svt_axi_slave_read_data_fixed_interleave_block_sequence");
    super.new(name);
  endfunction

  `svt_xvm_object_utils(svt_axi_slave_read_data_fixed_interleave_block_sequence)
  `svt_xvm_declare_p_sequencer(svt_axi_slave_sequencer)

  virtual task body();
    bit status;

    //fork off a thread to pull the responses out of response queue
    sink_responses();

`ifdef SVT_UVM_TECHNOLOGY
    status = uvm_config_db#(int unsigned)::get(m_sequencer, get_type_name(), "interleave_block_size", interleave_block_size);
`else
    status = m_sequencer.get_config_int({get_type_name(), ".interleave_block_size"}, interleave_block_size);
`endif
    `svt_xvm_debug("body", $sformatf("interleave_block_size is 'd%0d as a result of %0s.", interleave_block_size, status ? "the config DB" : "the default value"));
   
    forever begin
      p_sequencer.response_request_port.peek(req);

      `svt_xvm_rand_send_with(req,
         {
            this.interleave_pattern == svt_axi_transaction::RANDOM_BLOCK;
            // Equal blocks of interleave_block_size
            foreach(this.random_interleave_array[i])
              random_interleave_array[i] == interleave_block_size;             
         })

    end
  endtask: body

endclass: svt_axi_slave_read_data_fixed_interleave_block_sequence

// =============================================================================
/**
 * This sequence suspends the response of write transaction ,resumes it after  
 * after read transactions reaches the slave. 
 * This sequence gets the slave response sequence item from slave sequencer.
 * The slave response is then randomized based on certain weights. User can
 * modify these weights.  The sequence uses the built-in slave memory. For read
 * transactions, it reads the data from the slave memory. For write
 * transactions, it writes the data into slave memory. The randomized response
 * is then provided to the slave driver.
 * 
 * This sequence runs forever, and so is not registered with the slave sequence
 * library.
 */
class svt_axi_slave_memory_suspend_response_sequence extends svt_axi_slave_memory_sequence;
  
  /** Event triggered when actual Write Address transaction initiated.
   *  i.e it will only be triggered when Address status is ACTIVE or ACCEPT. Will
   *  not trigger early for data channel initiated transaction (when data 
   *  reaches slave before address)
   */
  event wr_addr_reached;   

  /** Handle to hold suspended req*/
  `SVT_AXI_SLAVE_TRANSACTION_TYPE suspended_req;

  /** Class Constructor */
  function new(string name="svt_axi_slave_memory_suspend_response_sequence");
    super.new(name);
  endfunction
 
  `svt_xvm_object_utils(svt_axi_slave_memory_suspend_response_sequence)
  `svt_xvm_declare_p_sequencer(svt_axi_slave_sequencer)

  virtual task process_post_response_request_xact_randomize(`SVT_AXI_SLAVE_TRANSACTION_TYPE xact_req);
    /** Check the received transactions and suspends the response of Write transaction */
    if((xact_req.transmitted_channel == svt_axi_transaction::WRITE) && 
      (xact_req.addr_status == svt_axi_transaction::ACTIVE || xact_req.addr_status == svt_axi_transaction::ACCEPT))begin 
      `svt_xvm_debug("body",$sformatf("Suspending the response of transaction with address = 'h%h,",xact_req.addr));
      /** Trigger an event to communicate with virtual sequence */
      -> wr_addr_reached; 
      xact_req.suspend_response = 1;
      suspended_req = xact_req;
    end
    /** Check the received transactions and not suspends the response of Read transaction */  
    if((xact_req.transmitted_channel == svt_axi_transaction::READ) && 
      (xact_req.addr_status == svt_axi_transaction::ACTIVE || xact_req.addr_status == svt_axi_transaction::ACCEPT))begin 

      suspended_req.suspend_response = 0;
      `svt_xvm_debug("body",$sformatf("Resuming suspended response of transaction with addr='h%h",suspended_req.addr));
    end 
  endtask: process_post_response_request_xact_randomize
endclass: svt_axi_slave_memory_suspend_response_sequence

// =============================================================================
/**
 * This sequence suspends the response of write transaction and resumes it, 
 * after sending the response of immediate read transaction.
 * This sequence gets the slave response sequence item from slave sequencer.
 * The slave response is then randomized based on certain weights. User can
 * modify these weights.  The sequence uses the built-in slave memory. For read
 * transactions, it reads the data from the slave memory. For write
 * transactions, it writes the data into slave memory. The randomized response
 * is then provided to the slave driver.
 * 
 * This sequence runs forever, and so is not registered with the slave sequence
 * library.
 */
class svt_axi_slave_suspend_write_response_sequence extends svt_axi_slave_memory_sequence; 
  
  /** event to communicate with virtual sequence */
  event resume_write_resp;

  /** Handle to hold suspended req*/
  `SVT_AXI_SLAVE_TRANSACTION_TYPE suspended_req;

  /** Class Constructor */
  function new(string name="svt_axi_slave_suspend_write_response_sequence");
    super.new(name);
  endfunction

  `svt_xvm_object_utils(svt_axi_slave_suspend_write_response_sequence)
  `svt_xvm_declare_p_sequencer(svt_axi_slave_sequencer)

  virtual task process_post_response_request_xact_randomize(`SVT_AXI_SLAVE_TRANSACTION_TYPE xact_req);
    /** Check the received transactions and suspends the response of Write transaction */
    if(xact_req.transmitted_channel == svt_axi_transaction::WRITE)begin 
      xact_req.suspend_response = 1;
      `svt_xvm_debug("body",$sformatf("Suspending the response of transaction with address = 'h%h,",xact_req.addr));
      suspended_req = xact_req;
      fork
        begin
          /** To resume the suspended response of Write transaction */
          @(resume_write_resp);
          suspended_req.suspend_response = 0;    
          `svt_xvm_debug("body",$sformatf("EVENT resume_write_resp is triggered,Resuming suspended response of transaction with addr='h%h",suspended_req.addr));
        end
      join_none
    end
  endtask: process_post_response_request_xact_randomize
endclass: svt_axi_slave_suspend_write_response_sequence

// =============================================================================
/**
 * This sequence suspends the response of write transaction and resumes it, 
 * after sending the response of immediate read transaction.
 * This sequence gets the slave response sequence item from slave sequencer.
 * The slave response is then randomized based on certain weights. User can
 * modify these weights.  The sequence uses the built-in slave memory. For read
 * transactions, it reads the data from the slave memory. For write
 * transactions, it writes the data into slave memory. The randomized response
 * is then provided to the slave driver.
 * 
 * This sequence runs forever, and so is not registered with the slave sequence
 * library.
 */
class svt_axi_slave_suspend_read_response_sequence extends svt_axi_slave_memory_sequence; 
  
  /** event to communicate with virtual sequence */
  event resume_read_resp;

  /** Handle to hold suspended req*/
  `SVT_AXI_SLAVE_TRANSACTION_TYPE suspended_req;

  /** Class Constructor */
  function new(string name="svt_axi_slave_suspend_read_response_sequence");
    super.new(name);
  endfunction

  `svt_xvm_object_utils(svt_axi_slave_suspend_read_response_sequence)
  `svt_xvm_declare_p_sequencer(svt_axi_slave_sequencer)

  virtual task process_post_response_request_xact_randomize(`SVT_AXI_SLAVE_TRANSACTION_TYPE xact_req);
    /** Check the received transactions and suspends the response of Read transaction */
    if(xact_req.transmitted_channel == svt_axi_transaction::READ)begin 
      `svt_xvm_debug("body",$sformatf("Suspending the response of transaction with address = 'h%h,",xact_req.addr));
      xact_req.suspend_response = 1;
      suspended_req = xact_req;
      fork
        begin
          /** To resume the suspended response of Read transaction */
          @(resume_read_resp);
          suspended_req.suspend_response = 0;    
          `svt_xvm_debug("body",$sformatf("EVENT resume_read_resp is triggered,Resuming suspended response of transaction with addr='h%h",suspended_req.addr));
        end
      join_none
    end
  endtask: process_post_response_request_xact_randomize
endclass: svt_axi_slave_suspend_read_response_sequence

// =============================================================================
/**
 * This sequence suspends the response of write transaction and resumes it, 
 * after sending the response of immediate read transaction.
 * This sequence gets the slave response sequence item from slave sequencer.
 * The slave response is then randomized based on certain weights. User can
 * modify these weights.  The sequence uses the built-in slave memory. For read
 * transactions, it reads the data from the slave memory. For write
 * transactions, it writes the data into slave memory. The randomized response
 * is then provided to the slave driver.
 * 
 * This sequence runs forever, and so is not registered with the slave sequence
 * library.
 */
class svt_axi_slave_suspend_read_response_on_address_sequence extends svt_axi_slave_memory_sequence; 
  
  /** event to communicate with virtual sequence */
  event resume_read_resp;

  /** variable to suspend the response */
  longint address_to_suspend;

  /** Handle to hold suspended req*/
  `SVT_AXI_SLAVE_TRANSACTION_TYPE suspended_req;

  /** Class Constructor */
  function new(string name="svt_axi_slave_suspend_read_response_on_address_sequence");
    super.new(name);
  endfunction

  `svt_xvm_object_utils(svt_axi_slave_suspend_read_response_on_address_sequence)
  `svt_xvm_declare_p_sequencer(svt_axi_slave_sequencer)

  virtual task process_post_response_request_xact_randomize(`SVT_AXI_SLAVE_TRANSACTION_TYPE xact_req);
    /** Check the received transactions and suspends the response of Read transaction based on address */
    if(xact_req.transmitted_channel == svt_axi_transaction::READ)begin 
      //if(xact_req.addr==address_to_suspend && (xact_req.addr_status == svt_axi_transaction::ACTIVE || xact_req.addr_status == svt_axi_transaction::ACCEPT))begin
      if(xact_req.addr==address_to_suspend)begin
        xact_req.suspend_response = 1;
        suspended_req = xact_req;
        `svt_xvm_debug("body",$sformatf("Suspending the response of transaction with address_to_suspend = 'h%h,suspended_req.suspend_response = 'd%d",xact_req.addr,suspended_req.suspend_response));
        fork
          begin
            /** To resume the suspended response of Read transaction */
            @(resume_read_resp);
              begin
                suspended_req.suspend_response = 0;    
                `svt_xvm_debug("body",$sformatf("EVENT resume_read_resp is triggered,Resuming suspended response of transaction with addr='h%h",address_to_suspend));
              end
          end
        join_none
      end  
    end
  endtask: process_post_response_request_xact_randomize
endclass: svt_axi_slave_suspend_read_response_on_address_sequence

// =============================================================================
/**
 * This sequence suspends the response of write transaction and resumes it, 
 * after sending the response of immediate read transaction.
 * This sequence gets the slave response sequence item from slave sequencer.
 * The slave response is then randomized based on certain weights. User can
 * modify these weights.  The sequence uses the built-in slave memory. For read
 * transactions, it reads the data from the slave memory. For write
 * transactions, it writes the data into slave memory. The randomized response
 * is then provided to the slave driver.
 * 
 * This sequence runs forever, and so is not registered with the slave sequence
 * library.
 */
class svt_axi_slave_suspend_write_response_on_address_sequence extends svt_axi_slave_memory_sequence; 
  
  /** event to communicate with virtual sequence */
  event resume_write_resp;

  /** variable to suspend the response */
  longint address_to_suspend;

  /** Handle to hold suspended req*/
  `SVT_AXI_SLAVE_TRANSACTION_TYPE suspended_req;

  /** Class Constructor */
  function new(string name="svt_axi_slave_suspend_write_response_on_address_sequence");
    super.new(name);
  endfunction

  `svt_xvm_object_utils(svt_axi_slave_suspend_write_response_on_address_sequence)
  `svt_xvm_declare_p_sequencer(svt_axi_slave_sequencer)

  virtual task process_post_response_request_xact_randomize(`SVT_AXI_SLAVE_TRANSACTION_TYPE xact_req);
    /** Check the received transactions and suspends the response of Write transaction based on address */
    if(xact_req.transmitted_channel == svt_axi_transaction::WRITE)begin 
      if(xact_req.addr==address_to_suspend && (xact_req.addr_status == svt_axi_transaction::ACTIVE || xact_req.addr_status == svt_axi_transaction::ACCEPT))begin
        xact_req.suspend_response = 1;
        suspended_req = xact_req;
        `svt_xvm_debug("body",$sformatf("Suspending the response of transaction with address_to_suspend = 'h%h,suspended_req.suspend_response = 'd%d",xact_req.addr,suspended_req.suspend_response));
        fork
          begin
            /** To resume the suspended response of Write transaction */  
            @(resume_write_resp);
              begin
                suspended_req.suspend_response = 0;    
                `svt_xvm_debug("body",$sformatf("EVENT resume_write_resp is triggered,Resuming suspended response of transaction with addr='h%h",address_to_suspend));
              end
          end
        join_none
      end  
    end
  endtask: process_post_response_request_xact_randomize
endclass: svt_axi_slave_suspend_write_response_on_address_sequence

// =============================================================================
/**
 * This sequence trigger event(xact_request_received_event) when transaction 
 * request is received to communicate the other block.
 * This sequence gets the slave response sequence item from slave sequencer.
 * The slave response is then randomized based on certain weights. User can
 * modify these weights.  The sequence uses the built-in slave memory. For read
 * transactions, it reads the data from the slave memory. For write
 * transactions, it writes the data into slave memory. The randomized response
 * is then provided to the slave driver.
 * 
 * This sequence runs forever, and so is not registered with the slave sequence
 * library.
 */
class svt_axi_slave_get_xact_request_sequence extends svt_axi_slave_memory_sequence; 
  
  /** event to communicate with virtual sequence */
  event xact_request_received_event;

  /** Handle of slave request transaction */
  `SVT_AXI_SLAVE_TRANSACTION_TYPE slave_req;

  /** Class Constructor */
  function new(string name="svt_axi_slave_get_xact_request_sequence");
    super.new(name);
  endfunction

  `svt_xvm_object_utils(svt_axi_slave_get_xact_request_sequence)
  `svt_xvm_declare_p_sequencer(svt_axi_slave_sequencer)

  virtual task post_response_request_port_get(`SVT_AXI_SLAVE_TRANSACTION_TYPE xact_req);
    /** Assign local handle for the xact_req */
    slave_req = xact_req;

    /** Trigger this event to communicate the other block that the transaction request is received */
    ->xact_request_received_event;

  endtask: post_response_request_port_get
endclass: svt_axi_slave_get_xact_request_sequence

// =============================================================================
/**
 * This sequence responds out-of-order and issues OKAY response for multiple write
 * transactions from master M0 and SLVERR response for multiple write transactions from
 * master M1.
 * This sequence gets the slave response sequence item from slave sequencer.
 * The slave response is then randomized based on certain weights. User can
 * modify these weights.  The sequence uses the built-in slave memory. For read
 * transactions, it reads the data from the slave memory. For write
 * transactions, it writes the data into slave memory. The randomized response
 * is then provided to the slave driver.
 * 
 * This sequence runs forever, and so is not registered with the slave sequence
 * library.
 */
class svt_axi_slave_diff_write_resp_for_diff_masters_sequence extends svt_axi_slave_memory_sequence; 
  
  /** Variables to the Queues */ 
  int addr_index_m0[$],addr_index_m1[$] ;
  int same_addr_index_m0[$],same_addr_index_m1[$] ;
  int data_transfer_index_m0[$],data_transfer_index_m1[$] ;
  int burst_length_count_m0[$],burst_length_count_m1[$] ;
  
  /** Variables to capture the write transactions address */
  bit[`SVT_AXI_MAX_ADDR_WIDTH - 1:0] num_addr_m0[int], num_addr_m1[int];
  
  /** Variables to capture the write transactions data transfers */
  bit [(`SVT_AXI_MAX_DATA_WIDTH +`SVT_AXI_MAX_ADDR_WIDTH) - 1:0] num_data_transfer_m0[$], num_data_transfer_m1[$];
  
  /** Local Variables */
  bit [(`SVT_AXI_MAX_DATA_WIDTH + `SVT_AXI_MAX_ADDR_WIDTH) - 1:0] temp_transfer_data;

  /** Class Constructor */
  function new(string name="svt_axi_slave_diff_write_resp_for_diff_masters_sequence");
    super.new(name);
  endfunction

  `svt_xvm_object_utils(svt_axi_slave_diff_write_resp_for_diff_masters_sequence)
  `svt_xvm_declare_p_sequencer(svt_axi_slave_sequencer)

  virtual task process_post_response_request_xact_randomize(`SVT_AXI_SLAVE_TRANSACTION_TYPE xact_req);
    /** Check the received transactions and modify the response for Write Transactions */
    if(xact_req.transmitted_channel == svt_axi_transaction::WRITE && 
      (xact_req.addr_status == svt_axi_transaction::ACTIVE ||
       xact_req.addr_status == svt_axi_transaction::ACCEPT) ) begin

      /** Mapping Write transaction addresses from multiple masters into different array */
      this.addr_index_m0 = this.num_addr_m0.find_index with (item==xact_req.addr);
      this.addr_index_m1 = this.num_addr_m1.find_index with (item==xact_req.addr);

      /** 
       * Issues OKAY or SLVERR response to respective master,when both masters have same 
       * write address location.
       */
      if(this.addr_index_m0.size() > 0 && this.addr_index_m1.size() > 0) begin
        same_addr_index_m0.push_back(addr_index_m0.pop_front());
        same_addr_index_m1.push_back(addr_index_m1.pop_front());
        fork 
          begin
            /** Wait until data status is accept */
            wait(xact_req.data_status == svt_axi_transaction::ACCEPT);    
            foreach(xact_req.data[i]) begin
              temp_transfer_data = {xact_req.addr,xact_req.data[i]};  
              this.data_transfer_index_m0 = this.num_data_transfer_m0.find_index with (item == temp_transfer_data);
              this.data_transfer_index_m1 = this.num_data_transfer_m1.find_index with (item == temp_transfer_data);
              if(data_transfer_index_m0.size() > 0) begin
                burst_length_count_m0.push_back(data_transfer_index_m0.pop_front());
              end
              if(data_transfer_index_m1.size() > 0) begin
                burst_length_count_m1.push_back(data_transfer_index_m1.pop_front());
              end
            end
            if(burst_length_count_m0.size() == xact_req.burst_length) begin
              xact_req.bresp = svt_axi_transaction::OKAY;
              burst_length_count_m0.delete();
              num_addr_m0.delete(same_addr_index_m0.pop_front());
            end
            else if(burst_length_count_m1.size() == xact_req.burst_length) begin
              xact_req.bresp = svt_axi_transaction::SLVERR;  
              burst_length_count_m1.delete();
              num_addr_m1.delete(same_addr_index_m1.pop_front());
            end
            else begin
              xact_req.bresp = svt_axi_transaction::SLVERR;
              `svt_xvm_debug("body",$sformatf("Mismatch in actual transaction and IC transaction data:: burst_length_m0= 'd0%d,burst_length_m1= 'd0%d, burst_length= 'd0%d",burst_length_count_m0.size(), burst_length_count_m1.size(), xact_req.burst_length ));
              end
          end
        join_none
      end
      /** Issues OKAY response for Selected master M0 */
      else if(this.addr_index_m0.size() > 0 ) begin
        xact_req.bresp = svt_axi_transaction::OKAY;  
        num_addr_m0.delete(addr_index_m0.pop_front());
      end
      /** Issues SLVERR response for Selected master M1 */
      else if(this.addr_index_m1.size() > 0 ) begin
        xact_req.bresp = svt_axi_transaction::SLVERR;  
        num_addr_m1.delete(addr_index_m1.pop_front());
      end       
    end
  endtask: process_post_response_request_xact_randomize
endclass: svt_axi_slave_diff_write_resp_for_diff_masters_sequence

`ifdef SVT_UVM_TECHNOLOGY
// =============================================================================
/**
 * This sequence is used as Reactive seuqnce which translates slave transactions into
 * corresponding AMBA-PV extended TLM Generic Payload Transactions and forwards it via
 * the resp_socket socket for fulfillment by an AMBA-PV Slave.
 * The response returned by the socket is then sent back to the driver.
 *
 * Automatically configured as the run_phase default sequence for every instance of
 * the svt_axi_slave_sequencer if the use_pv_socket property in the port configuration is TRUE
 */

class svt_axi_slave_tlm_response_sequence extends svt_axi_slave_base_sequence;
  /** Port Configuration handle set by pre_body. */
  svt_axi_port_configuration cfg;

  /** A reference to the slave agent where this sequence is running */
  `_SVT_AXI_INTNL_SLV_AGNT agent;
  
  extern function new(string name="svt_axi_slave_tlm_response_sequence");
  `svt_xvm_declare_p_sequencer(svt_axi_slave_sequencer)
  `svt_xvm_object_utils(svt_axi_slave_tlm_response_sequence)
  extern task pre_body();
  extern virtual task body();
  extern virtual task process_read_request(`SVT_AXI_SLAVE_TRANSACTION_TYPE req,
                                           uvm_tlm_generic_payload   gp,
                                           svt_amba_pv_extension     pv);

  extern virtual task process_write_request(uvm_tlm_generic_payload   gp,
                                           `SVT_AXI_SLAVE_TRANSACTION_TYPE req,
					   svt_amba_pv_extension     pv);

endclass :svt_axi_slave_tlm_response_sequence

//--------------------------------------------------------------------------------------
function svt_axi_slave_tlm_response_sequence::new(string name="svt_axi_slave_tlm_response_sequence");
  super.new(name);
endfunction

//--------------------------------------------------------------------------------------
task svt_axi_slave_tlm_response_sequence::pre_body();
  svt_configuration get_cfg;
    p_sequencer.get_cfg(get_cfg);
    if(!($cast(cfg, get_cfg)))
      `svt_xvm_fatal("pre_body","Configuration retrieved through p_sequencer is not of type svt_axi_port_configuration");
  endtask

//--------------------------------------------------------------------------------------
task svt_axi_slave_tlm_response_sequence::body();
  uvm_tlm_generic_payload gp;
  svt_amba_pv_extension   pv;
  `SVT_AXI_SLAVE_TRANSACTION_TYPE req;
  bit status;

  `svt_xvm_debug("body", "Entering sequence...");
  
  if (p_sequencer == null) begin
    `svt_fatal("body", "The svt_axi_slave_tlm_response_sequence was not started on a sequencer");
    return;
  end

  if (!$cast(agent, p_sequencer.get_parent()) || agent == null) begin
    `svt_fatal("body", "The svt_axi_slave_tlm_response_sequence was started on a sequencer that is not a child of a svt_axi_slave_agent slave_agent");
    return;
  end

  forever begin
    // Get the response request from the slave sequencer. The response request is provided to the slave sequencer by the slave port monitor, through TLM port. 
    p_sequencer.response_request_port.peek(req);

    gp = uvm_tlm_generic_payload::type_id::create("gp", p_sequencer);
    pv = new({gp.get_full_name(), ".pv"});
    void'(gp.set_extension(pv));
    
    if (req.transmitted_channel == svt_axi_transaction::WRITE) begin
      process_write_request(gp, req, pv);
      `svt_xvm_send(req)
    end
    else begin
      process_read_request(req, gp, pv);
      `svt_xvm_send(req)
    end
  end

  `svt_xvm_debug("body", "Exiting sequence...");
endtask
//--------------------------------------------------------------------------------------
task svt_axi_slave_tlm_response_sequence::process_read_request(`SVT_AXI_SLAVE_TRANSACTION_TYPE req,
                                                               uvm_tlm_generic_payload   gp,
                                                               svt_amba_pv_extension     pv);
  uvm_tlm_time delay = new("del",1e-12);
  bit status;
  int n_bytes;
  int bytes_in_first_transfer;
  int bytes_in_transfer;
  byte unsigned data_buffer[];
`ifdef SVT_MEM_LOGIC_DATA 
  logic [7:0] data_buffer_tmp[];
  typedef logic [7:0]  logic_[];
`endif
  bit[`SVT_AXI_MAX_DATA_WIDTH-1:0] unpacked_data[];
  bit [`SVT_AXI_MAX_ADDR_WIDTH -1:0] aligned_addr = (req.addr >> req.burst_size) << req.burst_size;

  `svt_xvm_debug("process_read_request", "Entering sequence...");
  
  /*if (req.addr != aligned_addr) begin
    bytes_in_first_transfer = bytes_in_transfer - (req.addr - aligned_addr);
  end
  else begin
    bytes_in_first_transfer = bytes_in_transfer;
  end */
  
  `protected
F:GB92R+XMS[#)AW:LEaPaHA8HT+VZ/6dTeA&aLDfe^#eXZTb@1P+)#?1RD[fK<;
TVIYF54:6A;[:(<C^GMdWe6Af\<K#4R]/WQVPQI4Z:C9,Zd\_PS9DF2f3Y+B)B.W
T[M(TFDcZ+LE<XXa:0ZS7E6A1$
`endprotected

  bytes_in_first_transfer = bytes_in_transfer;
  n_bytes = (req.burst_length-1) * bytes_in_transfer + bytes_in_first_transfer;
  
  req.rvalid_delay = new [req.burst_length];
  req.wready_delay = new [req.burst_length];
  req.random_interleave_array = new [req.burst_length];
  foreach (req.random_interleave_array[index]) 
    req.random_interleave_array[index] = req.burst_length;

  if(cfg.use_pv_socket) begin
    req.suspend_response = 1;
    fork 
      begin
        svt_axi_transaction::resp_type_enum resp;
        data_buffer = new[n_bytes];
        gp.set_address(req.addr);
        gp.set_data_length( n_bytes );
        gp.set_response_status(UVM_TLM_INCOMPLETE_RESPONSE);
        gp.set_streaming_width(n_bytes);
        gp.set_read();
        gp.set_data(data_buffer);
	if (pv != null) begin
	  pv.set_size(req.get_burst_size());
	  pv.set_length(req.get_burst_length());
          pv.set_burst(svt_amba_pv::burst_t'(req.get_burst_type()));
        end    
        void'(gp.set_extension(pv));
        agent.resp_socket.b_transport( gp, delay );
        gp.get_data(data_buffer);
        for ( int k=0; k  < data_buffer.size() ; k++)
        `svt_xvm_debug("process_read_request",$sformatf("read data received on Slave is data_buffer['d%d]='h%h for addre ='h%0h ", k, data_buffer[k],req.addr));
        req.data = new[req.burst_length];
        for ( int k=0; k  < req.data.size() ; k++)
        `svt_xvm_debug("process_read_request",$sformatf("read data received on Slave is 'd%d is 'h%h", k, req.data[k]));
`ifdef SVT_MEM_LOGIC_DATA 
        data_buffer_tmp = logic_'(data_buffer);
        req.unpack_byte_stream_to_data(data_buffer_tmp,unpacked_data);
`else
        req.unpack_byte_stream_to_data(data_buffer,unpacked_data);
`endif
        foreach (req.data[i]) begin
          req.data[i] = unpacked_data[i];
        end

	case (gp.get_response_status)
	  UVM_TLM_INCOMPLETE_RESPONSE,UVM_TLM_OK_RESPONSE:
	    resp = svt_axi_transaction::OKAY;
          UVM_TLM_ADDRESS_ERROR_RESPONSE:
	    resp = svt_axi_transaction::DECERR;
        endcase
	
        req.suspend_response = 0;
      end
    join_none
  end 
  `svt_xvm_debug("process_read_request", "Exiting sequence...");
endtask

//--------------------------------------------------------------------------------------
task svt_axi_slave_tlm_response_sequence::process_write_request(uvm_tlm_generic_payload   gp,
                                                                `SVT_AXI_SLAVE_TRANSACTION_TYPE req,
								svt_amba_pv_extension     pv);
  uvm_tlm_time delay = new("del",1e-12);
  byte unsigned  temp_byte_en[];
  byte unsigned data_buffer[];
`ifdef SVT_MEM_LOGIC_DATA 
  typedef byte unsigned byte_unsigned[];
  logic[7:0] data_buffer_tmp[];
`endif
  int n_bytes;
  int bytes_in_first_transfer;
  int bytes_in_transfer;
  bit _packed_wstrb[];

  `svt_xvm_debug("process_write_request", "Entering sequence...");

  req.rvalid_delay = new [req.burst_length];
  req.wready_delay = new [req.burst_length];
  req.random_interleave_array = new [req.burst_length];
  foreach (req.random_interleave_array[index]) 
    req.random_interleave_array[index] = req.burst_length;

  if(cfg.use_pv_socket) begin
    req.suspend_response = 1;
    fork
      begin
        svt_axi_transaction::resp_type_enum resp;
        wait( req.data_status == svt_axi_transaction::ACCEPT );
        //-----------------------------------------------
       `ifdef SVT_MEM_LOGIC_DATA 
        req.pack_data_to_byte_stream(req.data,data_buffer_tmp); // Takes care of all burst_type, burst_size etc.
        data_buffer = byte_unsigned'(data_buffer_tmp);
        `else
        req.pack_data_to_byte_stream(req.data,data_buffer); // Takes care of all burst_type, burst_size etc.
        `endif

        req.pack_wstrb_to_byte_stream(req.wstrb,_packed_wstrb); // Takes care of all burst_type, burst_size etc.
        //n_bytes = data_buffer.size();
        `protected
NRCHO?B6#Pf,(L1Oc(-bU/WHcQ#>2P[6fgDQ[ZgdI-V1]fV)YdEc7)KTA\KYYUSI
DDS02J@Q;.OK4@.4&^D42)[BJbb;7;>0^@=100D6@1^5895c<V_.-FSA7UE_-T-N
BD?/PHUJS/6@PY3Vf;0ECK^<ASDMOD2.=$
`endprotected

        bytes_in_first_transfer = bytes_in_transfer;
        n_bytes = (req.burst_length-1) * bytes_in_transfer + bytes_in_first_transfer;
        temp_byte_en = new[n_bytes];
        for (int i = 0; i < _packed_wstrb.size(); i++) begin
          if (_packed_wstrb[i] == 1'b1)
            temp_byte_en[i] = 8'hFF;
          else
            temp_byte_en[i] = 8'h00;
        end
        //-----------------------------------------------                     
        gp.set_write();
        gp.set_data_length( n_bytes );
        gp.set_byte_enable_length(n_bytes);
        gp.set_response_status(UVM_TLM_INCOMPLETE_RESPONSE);
        if (req.burst_type != svt_axi_transaction::FIXED)
          gp.set_streaming_width(n_bytes);
        else
          gp.set_streaming_width(1);
        gp.set_byte_enable (temp_byte_en);
        gp.set_address(req.addr);
        for ( int k=0; k  < req.data.size() ; k++)
        `svt_xvm_debug("process_write_request",$sformatf("write data received on Slave is req.data['d%0d]= 'h%h data_buffer['d%0d] ='h%h for addr='h%0h ", k, req.data[k],k,data_buffer[k],req.addr));
        gp.set_data(data_buffer);

        delay.set_abstime(0,1.0e-12);
        if (pv != null) begin
	  pv.set_size(req.get_burst_size());
	  pv.set_length(req.get_burst_length());
          pv.set_burst(svt_amba_pv::burst_t'(req.get_burst_type()));
        end  
	void'(gp.set_extension(pv));
        agent.resp_socket.b_transport( gp, delay );

	case (gp.get_response_status)
	  UVM_TLM_INCOMPLETE_RESPONSE,UVM_TLM_OK_RESPONSE:
	    resp = svt_axi_transaction::OKAY;
          UVM_TLM_ADDRESS_ERROR_RESPONSE:
	    resp = svt_axi_transaction::DECERR;
        endcase
	
        req.suspend_response = 0;
      end
    join_none
  end
  `svt_xvm_debug("process_write_request", "Exiting sequence...");
endtask
`endif

class svt_axi_slave_random_snoop_sequence extends svt_sequence #(svt_axi_ic_snoop_transaction);

  /** Port Configuration handle set by pre_body. */
  svt_axi_port_configuration cfg;

  /** Parameter that controls the number of transactions that will be generated */
   rand int unsigned sequence_length = 10;

  `svt_xvm_object_utils(svt_axi_slave_random_snoop_sequence)
  `svt_xvm_declare_p_sequencer(svt_axi_slave_snoop_sequencer)

  /** Constrain the sequence length to a reasonable value */
  constraint reasonable_sequence_length {
    sequence_length <= 100;
  }
 

  function new(string name="svt_axi_ic_snoop_base_sequence");
`protected
<LM=fP\;:3\OAAVN:=\GU-_=4A)>[e7aXQ&E?BV.)cL(>aKS:LPG5)Le0SaX82fO
:)HLIbEWM-;IIYJ07ad<;Z&66_Oc68ZB[&XS6B)UEVB(B$
`endprotected

    //Set the response depth to -1, to accept infinite number of responses
    this.set_response_queue_depth(-1);
  endfunction

  task pre_body();
    svt_configuration get_cfg;
    p_sequencer.get_cfg(get_cfg);
    if(!($cast(cfg, get_cfg)))
      `svt_xvm_fatal("pre_body","Configuration retrieved through p_sequencer is not of type svt_axi_port_configuration");
  endtask


  virtual task body();
    bit status;

    `svt_xvm_debug("body", "Entered ...")

`ifdef SVT_UVM_TECHNOLOGY
    status = uvm_config_db#(int unsigned)::get(null, get_full_name(), "sequence_length", sequence_length);
`elsif SVT_OVM_TECHNOLOGY
     void'(m_sequencer.get_config_int({get_type_name(), ".sequence_length"},  sequence_length));
`endif

    `svt_xvm_note("body", $sformatf("sequence_length is 'd%0d as a result of %0s.", sequence_length, status ? "config DB" : "randomization"));

    for(int i = 0; i < sequence_length; i++) begin
      `svt_xvm_do(req)
    end

    `svt_xvm_note("body", "Exiting...")
  endtask: body


endclass: svt_axi_slave_random_snoop_sequence

/** @cond PRIVATE */
/**
 * This sequence generates random snoop requests. This sequence
 * gets the snoop object from the interconnect, randomizes it 
 * and provides the randomized transaction to the slave port of the interconnect.
 * 
 * This sequence runs forever, and so is not registered with the slave sequence
 * library.
 */
class svt_axi_ic_snoop_base_sequence extends svt_sequence #(svt_axi_ic_snoop_transaction);

  /** Port Configuration handle set by pre_body. */
  svt_axi_port_configuration cfg;

  `svt_xvm_object_utils(svt_axi_ic_snoop_base_sequence)
  `svt_xvm_declare_p_sequencer(svt_axi_slave_snoop_sequencer)

  function new(string name="svt_axi_ic_snoop_base_sequence");
`protected
0.@=SH#&[78^a0>ML69GaOKcdc(/a3-R80WL?#aHQFOXB&)+)71D))eDD?2T;]Y6
S2g^3gF]+CYFEAfedY[AfeL)YdO.H?^J7#^Q?6;NQbdXB$
`endprotected

    //Set the response depth to -1, to accept infinite number of responses
    this.set_response_queue_depth(-1);
  endfunction

  task pre_body();
    svt_configuration get_cfg;
    p_sequencer.get_cfg(get_cfg);
    if(!($cast(cfg, get_cfg)))
      `svt_xvm_fatal("pre_body","Configuration retrieved through p_sequencer is not of type svt_axi_port_configuration");
  endtask

  virtual task body();
`protected
C00Se.\^[#H&J,_b_K=8LBCBVL>6?R128.G=AY<.NgA.UV/X&Z)T-)EE>F)Z.VB4
4\MM8cMA7,gW&^adZgIgIb#CB@?KeF<1#&ML71#)?WFLMJf8U?[W)#I.PS&3)P/M
1J?UcccV4>ALEYE,,?:?,E+1MN3G4TfW@-6e_VZf],6Bd1]&eH[XK/.c3VYUb_=L
8>46@M/605DL,$
`endprotected

  endtask: body

endclass: svt_axi_ic_snoop_base_sequence
/** @endcond */

// =============================================================================
/**
Utility methods definition of svt_axi_slave_sequence_collection  class
*/


`protected
(7IH_F:;+;\1K\FD=aEH9SSBB;3[8bV9Y?3921#S2=L)+e1JO&SA+)NB@.G_3N1I
)60ED@&[SS+,1Kc,_D1/ARN4<-egc&Ad5,.OOU5dWHHE<U1R8Q<;87SI#PV==3;D
3^RJ_[^75)\K17^=VB2+gA6V>]1K>f4IeCW.[.c#M:/USCdb@f<0T,,&TP/U/;cR
G<EVcNT)\JD+]2OE@@3?AYW:&B9Z,UN/:_NNC;6CN-;W#&M1cW6VC5Lg(E)7IA--
--f)P;C17.DJKWX<3d,+9/4N2VVMa^e4<$
`endprotected


//vcs_vip_protect

`protected
1D#U2ce=H1;L);\D5e0CbLfUf\EH7Y..333La(XUPJLV2TJ-9:a4+(]e7NX-dg=+
:H&ZWV15])b5>e/5\KGb&8D]_4b-)<[1HQgV)U+Z/B&5>QC[9P?HP+?F;QN]9G(2
9<d[Gf0HY:dceZ=]F<f]6de?S?F]R&R0a[8+<.QaT@eT(U)bf2[KGRIDWYd1Y+8A
-=FdgRQeECD4]g@;7@Y/EBZgEf]AWd)c7-#]=D=Ng7O3.YM.\MfKbG9Mc9L8dZ&N
XZd84eXH:I>@@AIQCT1#)2/Y-CH2bd\>OUHH.,\/d_NO3.8Jb#@?:b/@;f)+T:+?
2UegbfefTAcI-fGC6DCI]geIR2YZB2IB+_GB.RS2BP^JZ,7;;.XDHccdMO>Bf]@(
<//5dZR-6@Q<:ERE8Rf8Z(ag>?T7L)9[;Nf9c,-fB>:[O+;d5[c3b3IA?&UM.RK]
#\YT4?F/2>#6=VI5.<OQ6<Mceg[I?Q)K=c\XL_8VfE_Y[EL^eADa7+7JM7,YVe:^
:=&2,geN)a1DcA4K>-5R\HN3MeIWFK,9-FK>J[7P\eJZ[&XOUeJ88I[>2&EGfYE.
S_-#[E5Y[eX<Kd/G)L,g>f#39WGCCgJY#c(PaP:Be-8A-PD9gPeeMWZALdM+Tg4Z
A9R5@3+R25S#@RZQTQ,#>)>4@XI/2?RPS(<LWVdRG1gM0Z^/RO#VA4=+\)6AC>I)
336eCJ/P&I2KE7Z2QH[aXSW.cO>/1?egXA/JJ21+eZN4acBU5ALaN<RCA9<<g\ED
e<V678.P6VQ&UV[MHLSH54Cg]>2Y,KGb?@XU51^Bee#-)_-NOe>)PNHa4T7Q\.N;
-a,)B^B<P(--E5[32bKFZ.-gV.b/^BFD:,D#fcT#YU&=3EX/PLATM/Z?]=/F4_5X
8CO&+OG,d:+R\7\Q1QH.@RP4=AJ3=C(Z8-#KPS:C^6X.:OG7<E?3A;.TTO1^@TU]
G7<?+CHW+4gBTB?D))?V[C6<=X@)MBMbcEVZc5]HbO&IgaNUA=a.B9E6@^_[Q63e
=X6e#6D6?ZTYN9ZgML^NVec26V:?#F,H(57\HEg4DQe&V#5;R9K0USHCE[/MO6R6
fDf4:U2E[eAS]CLQ)\IDa;7DP)F1BdRg:G/78/I[J?N4&0#K10@S+dWg]O&)&8Y3
VL3[gaC8K4,[FV0:<[1C<I[UG;VS8dXMd,[Q,3-43^:-b+M1&[(0IPfW2dWQ#Tg]
-OJ6<a9=\W2LG?O]P3+1IMCXc^e-#cf+eTXY48QU4@V>JY9AHN8=X5Y1JS\Zb2).
]4RKGIRNIfMTK7X#&:bI#eE=D:.Y.Y27+_?&Rb)WAVVJRTOT:BCSQ:].=ZQ]]T]H
CfI3I\B5Z50aZ4<AETA(RQUfKUM3F/:]Y5W]KfS<].RM<O-fg(A,I#dSe7d-J.)D
[^W1)O#P\KA0\(E:#[IVdb>:JWKHR9d0_3:O+16A)J&J5Y3[f-5XaZJ[7@[Z#JFQ
-)aU5[R5TgK]_YX6A8(K]-65dXH>cZa3X<TX(/<F>)0(G[K5H#g_aW,<KN+>2b<#
A:@=aaA(b]b+;#HTZUgBPZXOQ8bYIYC5(Z.Ia/-HM9G\0Nf^8Qbbg0Ma\Kga&L6V
aI(3(Vac&PZd16=KgPcG&G2I>&cf_>EKZcd33B6YgdCLC3EU/X8,B/^S=Q;+X64=
Bf19/e+0CS7A.1Y&))^L?JB_70:;7_I8>TZ=@Qd&S9S?-27aL4\4&gS/e##Jb/2[
(FPRcJ_?OA<Z2Q@Q.]H6]G,S/40<>4G_@eS2B:=\b/H7;Q_C@V#5CPXP?g185)(9
5\BE-OeB8a@,6=R2L.(JMf-M[78bAP](@@/8>#TYNPD4]eK&@_NP#1De]LPPeFdf
HAK9(PY:28:8B2K_/?da[(_7#LBBR+6T;UG:<Y8VZ<UD6+,.MD@6>Y?WHd2gP1=]
gJ2K1[Jg&5Wf.N@>X5eAT4?7P:Q-2Z>KVT_3;+M\&0&X[3a]4310;+Dbc0Q9LJg+
I8/Qb0Jg81M4>7^ZU7&OSD24J]M]+;WJF>/6fM9EF^[I#CU=eeNFUfabb6Q_O2OZ
0CE[3>NP#(7)V3?7ZO-<&dbV__O?cIO:HaD3RCDeXP^YbX_aTP+,[c4B/H&Z-VGX
_O1=&eW^^E:4>@O=g9QPgG7@T3VO>PTJ#>DZ\Ib6A9/Ta1_U;)AP:/_IOcVDeT9C
UU)O>\,?)dee[P.M[IU^<67D.H.5\ZL_4KbeMX5#[E)NV;;]X[g^1cEKc4=K@(>G
#T4\T6\^>2eG2>geb_:^L@>aTPZNLQD[Ie):/C:eXc_,AcO&A;e_,)f?bcXS_GK)
^N#YV8=ITWAb64.+8F_RZ341S<:;ZTVf1RJ91g^?CHZ#BeM(d8E-bYI3KYY^UeHA
S75FL(/X&dc:>fT]e6e90_^cf##6(43@9HcALTPJQ7]3G;V8_(J;2Z2BAb]?-JH5
^KbHaf?U^H.E?a?TI,a\XEffc=DP53LCd4HIHV01S(#,d2N]K<I]?e>8bVbZMK</
K;0HQ/U+DLgcMDf\VXM;?O1[T)Ecf[L=XIOcD3dSP9d9S<ZKCM/V3#fb]#=+;d7B
C<B>HbW6MNI:g/WdL8\+?]=.=Y69>H+?Lc[V-D7.Z>7eKVBE1JYE.T5f@J&WE,aT
I=A-@^U]LF3PFKRQBOJ9_0A.LA@M8RgZR=@#I.2>.3RK97B\,MOVDRI5W5,-UUXc
46H?\BUaA(875(.JOP>CT1bE-:<gT_44LT2W>@46<?,SYG-82>I>KCd^JHcSU\4Q
(6M=Ed&H<<IYT(?#H23<9c,(>L&4TV7\Ed)aD8S[_-OR#7YY@Dd<aG=d[]6O/:=,
Q\TZUYCOO6V44Y\B)/M?JJ<G/Y<.R7fX5fCQ?G:6C/@=12A]Wg31CS;XNb(.b=K/
g5<T7/e\=1BL=;^4P?dU;05;a)XM(D:,4a\Ia39Xdb;aCe5+5)A_UW/CILLZJ9g6
DSF\c3UC(J.:f?G57SY\EFfg=X]X[AQ[C9N[[+@2R02Y027A&CU]Ib3E=DG[d(A^
HTaD]UW+)K[SY.[EDUC0TNbI;_Q]7\(0aD-O(]^/FT6ETd?R>=HWL/4M?^d.2.1C
d;DCOQQF3SP)\[UN2>],43L=Z?Z,7_\R5FK\[[MYM_J21J,X&:R?PPSN/=g/H<d/
_U)&AON,CUEH.V0]Q]f[95MKR9d)65)fef@BB_8HVge?3&bH1LA2#7;1eY](2/Ve
Z)6A5V8&XVg<:f0S-_MF9FD>,=>@6CUe1;aMP9?>YLP4L<J^0MZ_dOI0XZSF-3a_
>[75BQW(V(WPI/Ud_dbO5307c^@_:VI8VO6WXCYQ1TL;V_K&>G,=<UW2(_K^<gIK
K0E3Q03+)J.RALCHGPX^QGH])\G3)I+)+(Rc8PCJZ2RP3-?J;Y0I0@M4A[/<B0?P
]QS@2g&[[3RV5X,UgRdNNgfBK3>c\FSJJLI)=GY/@(YW:[fR[<>0G1T4aAKIX6AL
D=E;X;Rd+8>T)GQA^^PR=H]<gN_EKDB,SY-^U+LG\+Y,U1-EcFC.gR8J-X7^H)/P
.0PTZbc\0VA@,8CZ)bT&K,=T,A?<HUZ0ZU?THQZfE8@B-R\2&@W-MZ[]QcOIX7EK
,d7-0+)K&-\Pf^#VETe:=aIJfY;GJ=6P+46dG+6I(aQ78Va444QHZBJb?40=5H,T
0SNC2;H,Q=+.1KB@(@T0?1aBTNOQbb@?VO<\4U1)]:^BXG;YSPOC;Dg]M3X0EC)X
UV1&UI@3A-^&bFZH@E)6//?>7[7+\b_CQC#(N&Ue/D)<A&[eQMBcOZJDd:aDH=bb
Q\g:Xa4BLJ.1G^BYAVTV?GX7<A4g;W?X?(X3@WFCE2b)A<b:-V_ZE.+.EK>7T?K&
ZEKK&U<,=XR;W2JX<B6>YD5f_HFLgd,PGD)TXM^S4I^1)&=F)eBO&A1.<Y<M&+GC
.H;(F=NRaWD83FEa<25L^>YKR3;JZ.R52,H2e\RfMeX?EVMQKI1egYcSFfT<QC(b
:#VNZ:I/H;KWQ+WUPK[QD#9E);2(TIRZ84&9e?<2K;6\,6M.B+P<&6;\dT@IQE.C
JeQZ&T<P2dYYNU2BESa:#VS#N_FI@<9.&ACHg(B(5eTf8WV>M-0W+S[;3a-a8A&<
]^(@O;/K(MJ.WDYLLD1&)dcO_NQgFV6>Ud8OYHQ+V_F7QcfUN9-17]D1RVUM=(,J
f^Cd\5UP>>b=)DQF,_DLLG55<K;8-Z@&0.RE9S:))DCbE/Z80&N3,(95#LHU>5P1
<ES;.CL]ZJ,KH9;(5\bN<CI^I;@&.VK949,W(?c+_GL]OD/CC55V_J&;=)FV=/bD
CFOEECZ=97F>>-.ZNHR9XLR8;<f3_f<g)d+Q2^7e-FM?L[+Y9\J.6BN6UGQQ@,:-
VU:6?BXJ#JZ/TA#cHcD>#6ODEgP3SIe\?Y&DCXSVI[-\eD=a?BTE0>N<NVCRYe9R
@BXfI6/QH0>E6_X./c.U;60MB6_KR0(Z]<^T.3&B7/?#0DSX21;I9QR<N-+U2Dfa
e]/KR<&A108g(#C7V8UDV#e4#/7N19#Cc[GR<@BM2?/;AE)&QCDQ=g;?]R==&TOV
WI&<&A/b/7fUFH1NX0b_W&^PERQ)/Kg&15_+TeeSeT>PU+0&I-:0;bYa8eff^(d/
RUNF/[R@^.-HC1I-)e^HO/7-<62Df]\SR(?OOOZRYK)PNN@da2^^YKZMeIGQ(6(8
2T)]]CO]-/eT@SUEDd1_Dd,-b0P+YZRP]N/SGW5KS&JT0g1C0-gQFI.:IDX,L)U)
B)Y[=gZ]7bX:+Z(4>ZV.efL4^>O?9Q[_LN6KPgV:&9&IEEY<R4f<2>7b?KO=UTT/
IN=X4<5ED^I9N7fBaa7;B[#POc1WCLQg:$
`endprotected


`endif // GUARD_SVT_AXI_SLAVE_SEQUENCE_COLLECTION_SV

