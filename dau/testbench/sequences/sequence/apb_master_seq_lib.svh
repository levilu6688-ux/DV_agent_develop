`ifndef     _APB_MASTER_SEQ_LIB_SVH_
`define     _APB_MASTER_SEQ_LIB_SVH_
//===========================================================
//===========================================================
class apb_write_seq extends svt_apb_master_base_sequence;
  svt_apb_master_transaction write_tran;
  bit[31:0]  addr;
  bit[32-1:0] wdata;

  function new(string name= "apb_write_seq");
    super.new(name);
  endfunction
  `uvm_object_utils(apb_write_seq)
   
  virtual task body();
    `uvm_create(write_tran);
    write_tran.randomize();
    write_tran.cfg       = cfg;
    write_tran.xact_type = svt_apb_transaction::WRITE;
    write_tran.address   = addr;
    write_tran.data      = wdata;
    //write_tran.num_wait_cycles = 3;
    /** Send the write transaction */
    `uvm_send(write_tran)

    /** Wait for the write transaction to complete */
    get_response(rsp);
   
   endtask
endclass

//===========================================================
//===========================================================

class apb_read_seq extends svt_apb_master_base_sequence;
  svt_apb_master_transaction read_tran;
  bit[31:0]  addr;
  bit[32-1:0] rdata;

  `uvm_object_utils(apb_read_seq)
   
  function new(string name= "apb_read_seq");
    super.new(name);
  endfunction
  virtual task body();
    `uvm_create(read_tran);
    read_tran.randomize();
    read_tran.cfg       = cfg;
    read_tran.xact_type = svt_apb_transaction::READ;
    read_tran.address   = addr;
    /** Send the write transaction */
    `uvm_send(read_tran)

    /** Wait for the write transaction to complete */
    get_response(rsp);
    `uvm_info(get_type_name(),rsp.sprint(),UVM_LOW)
    rdata = rsp.data;
  endtask 
endclass
`endif
