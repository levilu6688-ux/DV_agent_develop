`ifndef __dau_vsequence_bus__
`define __dau_vsequence_bus__

task dau_vsequence_base::word_write_frontdoor(input bit[31:0] waddr, input bit[31:0]wdata);  
    apb_write_seq  w_seq;
    w_seq       = apb_write_seq::type_id::create();
    w_seq.addr  = waddr;
    w_seq.wdata = wdata; 
    w_seq.start(p_sequencer.amba_sys_seqr.apb_system_sequencer[0].master_sequencer);
endtask

task dau_vsequence_base::word_read_frontdoor(input bit[31:0] raddr, output bit[31:0] rdata);
    apb_read_seq  r_seq;
    r_seq      = apb_read_seq::type_id::create("r_seq");
    r_seq.addr = raddr;
    r_seq.start(p_sequencer.amba_sys_seqr.apb_system_sequencer[0].master_sequencer);
    rdata = r_seq.rdata;
endtask

task dau_vsequence_base::TDispConfigChReg(bit[11:0] addr, bit[31:0] data);
    CDispTransaction tr;
    tr = CDispTransaction::type_id::create("CDispTransaction");
    tr.set_sequencer(p_sequencer.dispSqr);
    tr.addr = addr;
    tr.wdata = data;
    `uvm_send(tr)
endtask

`endif//__dau_vsequence_bus__
