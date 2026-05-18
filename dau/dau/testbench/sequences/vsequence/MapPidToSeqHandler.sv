`ifndef __MapPidToSeqHandler__
`define __MapPidToSeqHandler__

class MapPidToSeqHandler;

static uvm_object class_handle_table[process];
string name;

function new(string name = "MapPidToSeqHandler");
    this.name = name;
endfunction

static function uvm_object get();
    uvm_object class_handle;
    process pid;
    pid = process::self();
    if(class_handle_table.exists(pid))class_handle = class_handle_table[pid];
    else `uvm_fatal("MapPidToSeqHandler","class_handle_table[%0d] not exist ...")
    return class_handle;
endfunction

static function void set(uvm_object class_handle);
    process pid;
    pid = process::self();
    class_handle_table[pid] = class_handle;
endfunction

// Just like get(), but call class_handle.get_full_name()
static function string get_full_name();
    uvm_object class_handle;
    process pid;
    pid = process::self();
    class_handle = class_handle_table[pid];
    return $sformatf("%s::%0d",
    class_handle.get_full_name(), pid);
endfunction

endclass:MapPidToSeqHandler

`endif//__MapPidToSeqHandler__
