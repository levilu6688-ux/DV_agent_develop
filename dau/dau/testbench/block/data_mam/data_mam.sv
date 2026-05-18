`ifndef __data_mam__
`define __data_mam__

class data_mam extends uvm_object;

svt_mem                 mem;
protected yamm          mm;
protected yamm_size_width_t size;

`uvm_object_utils(data_mam)

extern function new( string name = "data_mam");

extern function build(
                    svt_mem mem,
                    yamm_size_width_t size
                   );


extern virtual function void        check();
extern virtual function bit         buffer_all_mode_allocate(string name,yamm_size_width_t size,int align_byte_num=1);
extern virtual function bit         buffer_allocate(string name,yamm_size_width_t size,int align_byte_num=1,data_mam_allocation_mode_e mode = RANDOM_FIT);
extern virtual function bit         all_buffer_allocate(data_mam_size_width_t buffers_size[string],int buffers_align_byte_num[string]);
extern virtual function int         get_buffer_num();
extern virtual function yamm_buffer get_buffer_by_name(string buffer_name);
extern virtual function bit[64-1:0] get_buffer_start_addr_by_name(string buffer_name);
extern virtual function bit[64-1:0] get_buffer_size_by_name(string buffer_name);
extern virtual function bit         set_buffer_content_by_name(string buffer_name,ref bit[`SVT_MEM_MAX_DATA_WIDTH-1:0] data[]);
extern virtual function bit         release_buffer_by_name(string buffer_name);
extern virtual function bit         get_buffer_content_by_name(string buffer_name,ref bit[`SVT_MEM_MAX_DATA_WIDTH-1:0] data[]);
extern virtual function void        reset();
extern virtual function void        dump(string file_name,string buffer_name,bit dump_mode=0);
extern virtual function void        print_memory_map();
extern virtual function svt_mem     get_svt_mem(int mem_data_width);
extern virtual function void        set_buffer_destined_addr(input string name,input yamm_size_width_t size, input yamm_addr_width_t addr);

endclass : data_mam 

function data_mam::new(string name = "data_mam");
    super.new(name);
endfunction 

function data_mam::build(
                           svt_mem mem,
                           yamm_size_width_t size
                          );
                            
    this.mem  = mem;
    this.mm   = new;
    this.size = size;
    mm.build("M_YAMM",size);
    mm.reset();
endfunction 

function void data_mam::check();
    if(!mm.check_alignment()) begin `uvm_fatal("check","Alignment error!") end
    if(!mm.check_address_space_consistency()) begin `uvm_fatal("check", "space consistency error!") end
endfunction 

function bit data_mam::buffer_all_mode_allocate(string name,yamm_size_width_t size,int align_byte_num=1);
    data_mam_allocation_mode_e alloc_mode;
		for (int i=0; i<alloc_mode.num(); i++) begin
            repeat(1000)begin
	            alloc_mode = data_mam_allocation_mode_e'(i);
                if(buffer_allocate(name,size,align_byte_num,alloc_mode)) return 1'b1;
            end
        end
    return 1'b0;
endfunction 

function bit data_mam::all_buffer_allocate(data_mam_size_width_t buffers_size[string],int buffers_align_byte_num[string]);
    data_mam_size_width_t  buffer_size;
    string                 buffer_name;
    string                 buffer_name_qu[$];
    int                    buffer_align_byte_num;
    data_mam_size_width_t  buffers_size_tmp[string];
    yamm_allocation_mode_e alloc_mode; 
    data_mam_size_width_t  qu[$];
    yamm_buffer            n ;
    int                    allocated_num;

    if(buffers_size.size()!=buffers_align_byte_num.size())`uvm_fatal("buffers_size","buffers_size and buffers_align_byte_num not equel")
    if(!buffers_size.size())`uvm_fatal("buffers_size","buffers_size empty")
    if(!buffers_align_byte_num.size())`uvm_fatal("buffers_size","buffers_align_byte_num empty")

    /*yamm_allocation_mode_e:
        RANDOM_FIT=0   : free buffers randomly selected,start addr randomly in free buffer selected  
        FIRST_FIT_RND=1: the first free buffers selected, start addr randomly in  free buffer selected 
        BEST_FIT_RND=2 : the smallest free buffers selected, start addr randomly in free buffer selected  
        FIRST_FIT=3    : the first free buffers selected, start addr as close as free buffer selected 
        BEST_FIT=4     : the smallest free buffers selected, start addr as close as free buffer selected
        UNIFORM_FIT=5  : the largest free buffer selected,start addr in the middle of the free buffer selected 
    */
    for (int i=0; i<alloc_mode.num(); i++) begin:alloc_mode_loop
	    alloc_mode = yamm_allocation_mode_e'(i);
        allocated_num = 0;
        buffers_size_tmp = buffers_size;
        for(int j=0;j<buffers_size.size();j++)begin
            qu                    = buffers_size_tmp.max();
            buffer_size           = qu[$];
            buffer_name_qu        = buffers_size_tmp.find_index with (item == buffer_size);
            buffer_name           = buffer_name_qu[$];
            buffer_align_byte_num = buffers_align_byte_num[buffer_name];

	        n = new;
	        n.set_size(buffer_size);
            n.set_name(buffer_name);
            n.set_start_addr_alignment(buffer_align_byte_num);
            
            repeat(1000)begin 
                if(mm.allocate(n,alloc_mode)) begin
                    buffers_size_tmp.delete(buffer_name);
                    allocated_num++;
                    break; 
                end
            end
        end
        if(allocated_num == buffers_size.size())return 1;
        else mm.reset();
    end
    if(allocated_num == buffers_size.size())return 1;
    else return 0;
endfunction 

function bit data_mam::buffer_allocate(string name,yamm_size_width_t size,int align_byte_num=1,data_mam_allocation_mode_e mode = RANDOM_FIT);
        yamm_allocation_mode_e alloc_mode; 
		yamm_buffer n = new;
		n.set_size(size);
        n.set_name(name);
        n.set_start_addr_alignment(align_byte_num);
        if(!$cast(alloc_mode,mode))begin `uvm_fatal("buffer_allocate","mode translation failed")end
        //while(mm.get_usage_statistics() < 100) begin
        repeat(1000)begin
		    if(mm.allocate(n,alloc_mode))begin
                return 1'b1;
            end
		end;
        return 1'b0;
endfunction 

function int data_mam::get_buffer_num();
    return mm.number_of_buffers;//occupied buffer number
endfunction 

function yamm_buffer data_mam::get_buffer_by_name(string buffer_name);
	yamm_buffer qu[$];
    qu =  mm.get_all_buffers_by_type(buffer_name);
    if(qu.size() != 1)begin `uvm_fatal("get_buffer_by_name",$sformatf("multiple buffer name detected,buffer_name=%s",buffer_name)) end
    return qu.pop_front();
endfunction

function bit[`YAMM_ADDR_WIDTH-1:0] data_mam::get_buffer_start_addr_by_name(string buffer_name);
    yamm_buffer handle_to_buffer ;
    handle_to_buffer =  get_buffer_by_name(buffer_name);
    return handle_to_buffer.get_start_addr(); 
endfunction

function bit[`YAMM_ADDR_WIDTH-1:0] data_mam::get_buffer_size_by_name(string buffer_name);
    yamm_buffer handle_to_buffer ;
    handle_to_buffer =  get_buffer_by_name(buffer_name);
    return handle_to_buffer.get_size(); 
endfunction

function bit data_mam::set_buffer_content_by_name(string buffer_name,ref bit[`SVT_MEM_MAX_DATA_WIDTH-1:0] data[]);
    yamm_buffer handle_to_buffer ;
    yamm_addr_width_t addr;
    handle_to_buffer = get_buffer_by_name(buffer_name); 
    addr = handle_to_buffer.get_start_addr(); 
    if(handle_to_buffer.get_size() != data.size())begin 
        `uvm_warning("set_buffer_content_by_name","data size not equal to the buffer size") 
        return 0;
    end
    foreach(data[i])begin    
        if(mem.write(addr,data[i],1'b1))begin
            `uvm_fatal("set_buffer_content_by_name",$sformatf("%0s backdoor write operation failed,addr:%0h,data:%0h",mem.get_mcd_class_name(),addr,data[i]))
        end
        addr++;
    end
    return 1;
endfunction

function bit data_mam::get_buffer_content_by_name(string buffer_name,ref bit[`SVT_MEM_MAX_DATA_WIDTH-1:0] data[]);
    yamm_buffer handle_to_buffer ;
    yamm_addr_width_t addr;
    handle_to_buffer = get_buffer_by_name(buffer_name); 
    addr = handle_to_buffer.get_start_addr(); 
    if(handle_to_buffer.get_size() != data.size())begin
        `uvm_warning("get_buffer_content_by_name","data size not equal to the buffer size")
        return 0;
    end
    foreach(data[i])begin    
        data[i] = mem.read(addr,data[i]);
        addr++;
    end
    return 1;
endfunction

function bit data_mam::release_buffer_by_name(string buffer_name);
    yamm_buffer handle_to_buffer ;
    handle_to_buffer = get_buffer_by_name(buffer_name); 
    if(mm.deallocate(handle_to_buffer,1))begin//deallocate recurse enable
        return 1;
    end
    else begin
        return 0;
    end
endfunction

function void data_mam::reset();
    mm.reset();
endfunction

function void  data_mam::print_memory_map();
    string info;
    info = mm.sprint_buffer(1);
    `uvm_info("print_memory_map",$sformatf("\n%0s\n",info),UVM_MEDIUM)
endfunction

function svt_mem data_mam::get_svt_mem(int mem_data_width);
    if(mem == null)begin
        mem = new("mem",          // Memory name
                  "AMBA4",        // Suite name
                  mem_data_width, // data_width
                  0,              // Address region
                  0,              // Lower address bound to memory 
                  size-1);
        mem.set_meminit(svt_mem::ADDRESS,0,0);
    end
    return mem;
endfunction

function void data_mam::dump(string file_name,string buffer_name,bit dump_mode=0);
   bit[64-1:0]  addr;
   bit[64-1:0]  size;
   bit[8-1:0]  data;
   bit[64-1:0]  raw_addr;
   bit[256-1:0] raw_data;
   int          fd;

   addr = get_buffer_start_addr_by_name(buffer_name);
   size = get_buffer_size_by_name(buffer_name);
   if(dump_mode==0)begin
     fd = $fopen(file_name,"aw");
     for(int index=0;index<size;index++)begin
         raw_addr = addr +index;
         raw_data = mem.read({raw_addr[63:5],5'd0});
         data[8-1:0] = raw_data[(raw_addr%32)*8+:8];
         $fwrite(fd,"%08h %02h\n",raw_addr+32'h140000+32'h3000_0000,data);
     end
     $fclose(fd);
   end
   else begin
     fd = $fopen(file_name,"aw");
     $fwrite(fd,"@4%08h\n",addr);
     for(int index=0;index<size;index++)begin
         raw_addr = addr +index;
         raw_data = mem.read({raw_addr[63:5],5'd0});
         data[(index%4)*8+:8] = raw_data[(index%32)*8+:8];
         if(raw_addr%4==3) $fwrite(fd,"%08h\n",data);
     end
     $fclose(fd);
   end
endfunction
function void data_mam::set_buffer_destined_addr(string name,input yamm_size_width_t size, input yamm_addr_width_t addr);
	int aaa;
	yamm_buffer buff=new;
	buff.set_size(size);
	buff.set_name(name);
	buff.set_start_addr(addr);
	assert(mm.insert(buff)) else `uvm_fatal("set_buffer_destined_addr",$sformatf("set_buffer_destined_addr fail,name=%s,size=%0h,addr=%0h",name,size,addr))
endfunction
`endif//__data_mam__
