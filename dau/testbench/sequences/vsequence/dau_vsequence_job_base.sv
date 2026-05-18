`ifndef __dau_vsequence_job_base__
`define __dau_vsequence_job_base__

class dau_vsequence_job_base extends dau_vsequence_base;
	rand int unsigned            frame_num;
	protected int                policy_tree_fd;
	policy_info                  PolicyInfo;
	
	`uvm_object_utils(dau_vsequence_job_base)
	
	extern virtual function void policy_tree_init(policy_info PolicyInfo);
	extern virtual function void policy_setup(npu_dau_cfg cfg,policy_info PolicyInfo);
	extern virtual function void policy_leaf_active(policy_info PolicyInfo,int frame_id);
	extern virtual function void cfg_add_policy(npu_dau_cfg cfg,policy_info PolicyInfo,int frame_id=0);
	
	constraint c_frame_num{
	    `ifdef CYCLE_CHECK 
		  	frame_num == 1;
		`else
			frame_num > 2;
			frame_num < 4;
		`endif
	}
	
	function new(string name = "dau_vsequence_job_base");
	  super.new(name);
	endfunction
	
	task pre_start();
	    bit status;
	
	    super.pre_start();
	
	    policy_tree_fd = $fopen("./result/policy_tree.txt" ,"w");
	
	    PolicyInfo = policy_info::type_id::create("PolicyInfo");
	
	    PolicyInfo.policy_location = policy_location;
	
	    PolicyInfo.PolicyTree = policy_tree#(policy_tree_node)::type_id::create("PolicyTree");
	
	    PolicyInfo.PolicyTree.set_report_severity_action( UVM_INFO,    UVM_LOG );
	    PolicyInfo.PolicyTree.set_report_severity_action( UVM_WARNING, UVM_LOG );
	    PolicyInfo.PolicyTree.set_report_severity_action( UVM_ERROR,   UVM_LOG );
	    PolicyInfo.PolicyTree.set_report_severity_action( UVM_FATAL,   UVM_LOG );
	    PolicyInfo.PolicyTree.set_report_default_file(policy_tree_fd); 
	
	    /*used for all job cases*/
	    policy_tree_init(PolicyInfo);
	
	    /*all cons policy for the cfg random*/
	    policy_setup(m_npu_dau_cfg,PolicyInfo);
	
	    if(PolicyInfo.get_frame_num())begin
	        frame_num = PolicyInfo.get_frame_num();
	        `uvm_info("pre_start", $sformatf("frame_num is %0d as a result of case dedicated", frame_num),UVM_MEDIUM)
	    end
	    else begin
			if(frame_num==1) begin 
				`uvm_info("pre_start", $sformatf("frame_num is %0d as a result of case.", frame_num),UVM_MEDIUM)
			end
			else begin
	        	status = uvm_config_db #(int unsigned)::get(null, get_full_name(), "frame_num", frame_num);
	        	`uvm_info("pre_start", $sformatf("frame_num is %0d as a result of %0s.", frame_num, status ? "config DB" : "randomization"), UVM_MEDIUM)
			end
	    end
		uvm_config_db #(int unsigned)::set(null, "uvm_test_top.m_env.m_scoreboard", "frame_num", frame_num);
	endtask
	
	virtual task excute();
		bit[`OCM_AW:0] used_capacity;
	    
	    PolicyInfo.print_info();
	    /*
	    * 1. call set_policy function in the leaf policy;
	    * 2. randomize the m_npu_dau_cfg;
	    * 3. print the contents of the m_npu_dau_cfg to the file
	    * 4. clone the m_npu_dau_cfg to the dau_cfg_pool
	    */
	    for(int i=0;i<frame_num;i++)begin
			cfg_add_policy(m_npu_dau_cfg,PolicyInfo,i);
			m_npu_dau_cfg.frame_id = i;
			`uvm_info("excute",$sformatf("frame_id=%0d",m_npu_dau_cfg.frame_id),UVM_LOW)
	        policy_leaf_active(PolicyInfo,i);
			m_npu_dau_cfg.remaining_capacity = `OCM_CAPACITY - used_capacity;
	        npu_dau_cfg_init(m_npu_dau_cfg); 
			used_capacity += m_npu_dau_cfg.buffer_capacity;
			`uvm_info("excute",$sformatf("m_npu_dau_cfg.remaining_capacity=%h",m_npu_dau_cfg.remaining_capacity),UVM_LOW)
	        dau_cfg_pool.put(m_npu_dau_cfg); 
			m_npu_dau_cfg.policy_reset();
	    end
	
		clk_gate_config();
	
	    /*reconfig start addr,offset addr*/
	    dau_buffer_gen(dau_cfg_pool,ocm_data_station,frame_num);
		src_data_backdoor_load(dau_cfg_pool,ocm_data_station,frame_num);
	    pool_print(dau_cfg_pool,frame_num);
	
		fork
		    begin
		        mcode_gen(dau_cfg_pool,ocm_data_station,frame_num);
		    
		        ocm_data_station.print_memory_map();
		    
		        api.wait_intr(1'b1);
		    
		        `uvm_fatal("excute","interrupt is unexpected !!!")
		    end
		join_none
		#0;
	
	    api.wait_eu_busy("SEQUENCE"); //waiting for the dau_eu_busy active
	
	    assert(frame_num>0);
	    for(int i=0;i<frame_num-1;i++)begin 
	        api.wait_wdma_busy("SEQUENCE"); 
	        api.wait_wdma_idle("SEQUENCE"); 
	    end 
	
	    fork
	        begin 
	            api.wait_wdma_busy("SEQUENCE"); 
	            api.wait_wdma_idle("SEQUENCE"); 
	        end
	        begin api.wait_eu_idle("SEQUENCE"); end
	    join
	
	endtask
	
	task body();
	    excute();
	endtask: body
	
	task post_start();
	    super.post_start();
	    $fclose(policy_tree_fd);
	endtask

endclass:dau_vsequence_job_base

function void dau_vsequence_job_base::policy_tree_init(policy_info PolicyInfo);
	string policy_name;

    npu_dmaocm_cfg_permit_policy    m_npu_rdmaocm_cfg_permit_policy   ;
    npu_dmaocm_cfg_permit_policy    m_npu_wdmaocm_cfg_permit_policy    ;
    npu_dau_core_cfg_permit_policy  m_npu_dau_core_cfg_permit_policy  ;
    npu_dau_cfg_permit_policy       m_npu_dau_cfg_permit_policy       ;
	//core cfg
	dau_core_max_permit_policy            m_max_permit_policy           ; 
	dau_core_padding_cfg_permit_policy    m_padding_cfg_permit_policy   ; 
	dau_core_pix_repeat_cfg_permit_policy m_pix_repeat_cfg_permit_policy;
	dau_core_topk_permit_policy           m_topk_permit_policy          ; 
	dau_core_trans_cfg_permit_policy      m_trans_cfg_permit_policy     ; 
	dau_core_sub_trans_permit_policy      m_sub_trans_permit_policy[5]  ; 
	
    policy_tree_node#(policy_handler) root_node;

    `uvm_info("policy_tree_init","policy tree initialization started ",UVM_MEDIUM)

    m_npu_rdmaocm_cfg_permit_policy    = new("m_npu_rdmaocm_cfg_permit_policy");
    m_npu_wdmaocm_cfg_permit_policy    = new("m_npu_wdmaocm_cfg_permit_policy");
    m_npu_dau_core_cfg_permit_policy   = new("m_npu_dau_core_cfg_permit_policy");
    m_npu_dau_cfg_permit_policy        = new("m_npu_dau_cfg_permit_policy");

	//core cfg
	m_max_permit_policy            = new("m_max_permit_policy")           ; 
	m_padding_cfg_permit_policy    = new("m_padding_cfg_permit_policy")   ; 
	m_pix_repeat_cfg_permit_policy = new("m_pix_repeat_cfg_permit_policy");
	m_topk_permit_policy           = new("m_topk_permit_policy")          ; 
	m_trans_cfg_permit_policy      = new("m_trans_cfg_permit_policy")     ; 
	foreach(m_sub_trans_permit_policy[i]) begin
		policy_name = $sformatf("m_sub_trans_permit_policy_%0d",i);
		m_sub_trans_permit_policy[i]          = new(policy_name);
		m_sub_trans_permit_policy[i].target   = $sformatf("m_sub_trans_%0d",i);
	end

    m_npu_rdmaocm_cfg_permit_policy.target = "m_rdmaocm";
    m_npu_wdmaocm_cfg_permit_policy.target = "m_wdmaocm";

    root_node = policy_tree_node#(policy_handler)::type_id::create("dau_root");

    root_node.add_policy(m_npu_rdmaocm_cfg_permit_policy);
    root_node.add_policy(m_npu_wdmaocm_cfg_permit_policy);
    root_node.add_policy(m_npu_dau_core_cfg_permit_policy);
    root_node.add_policy(m_npu_dau_cfg_permit_policy);
	//core cfg
	root_node.add_policy(m_max_permit_policy)           ;
	root_node.add_policy(m_padding_cfg_permit_policy)   ;
	root_node.add_policy(m_pix_repeat_cfg_permit_policy);
	root_node.add_policy(m_topk_permit_policy)          ;
	root_node.add_policy(m_trans_cfg_permit_policy)     ;
	root_node.add_policy(m_max_permit_policy)           ;
	foreach(m_sub_trans_permit_policy[i])
		root_node.add_policy(m_sub_trans_permit_policy[i]);

    PolicyInfo.PolicyTree.add_element(root_node);
endfunction

function void dau_vsequence_job_base::policy_setup(npu_dau_cfg cfg,policy_info PolicyInfo);
    string location;
    string w_location;
    string s_q[$];
    string ss_q[$];
    policy_tree_node#(policy_handler) element;

    /*collect policy infomation*/
    s_q=cl::text::split(PolicyInfo.policy_location,"_");
    `uvm_info("policy_setup",$sformatf("s_q: %p ",s_q),UVM_MEDIUM)
    foreach(s_q[i])begin
        ss_q=cl::text::split(s_q[i],"-");
        `uvm_info("policy_setup",$sformatf("ss_q: %p ",ss_q),UVM_MEDIUM)
        if(ss_q.size()>1)begin 
            foreach(ss_q[i])begin
                if(location.len())w_location = {"[",location,",",ss_q[i],"]"};
                else `uvm_fatal("policy_setup","Illegal direct num specified")

                `uvm_info("policy_setup",$sformatf("location %0s presented",w_location),UVM_MEDIUM)
                if(PolicyInfo.PolicyTree.is_location(w_location)) 
                    `uvm_fatal("policy_setup",$sformatf("direct id %0s cannot be location",ss_q[i]))
            end

            if(i==(s_q.size()-1)) begin
                if(ss_q.size()==2) begin for(int i=0;i<ss_q[1].atoi()-ss_q[0].atoi()+1;i++) PolicyInfo.leaf_direct_num[i] = ss_q[0].atoi()+i; end
                if(ss_q.size()>2) begin foreach(ss_q[i]) PolicyInfo.leaf_direct_num[i] = ss_q[i].atoi(); end
            end
            else `uvm_fatal("policy_setup","Illegal location specified,- only permitted on the leaf")
        end
        else begin
            if(location.len())location = {location,",",s_q[i]};
            else location = {s_q[i]};
            w_location = {"[",location,"]"};
            if(PolicyInfo.PolicyTree.is_location(w_location)) begin 
                PolicyInfo.policy_locations.push_back(w_location);
                `uvm_info("policy_setup",$sformatf("policy location %0s selected",w_location),UVM_MEDIUM)
            end
            else PolicyInfo.leaf_direct_num[0] = ss_q[0].atoi();
        end
    end
    PolicyInfo.leaf_policy_location = PolicyInfo.policy_locations[$];

    foreach(PolicyInfo.policy_locations[i])begin
        `uvm_info("policy_setup",$sformatf("policy location %0s active",PolicyInfo.policy_locations[i]),UVM_MEDIUM)
        element = PolicyInfo.PolicyTree.get_element(PolicyInfo.policy_locations[i]);
        element.remap();
        cfg.add_policy(element.get_policy());
    end
endfunction

function void dau_vsequence_job_base::cfg_add_policy(npu_dau_cfg cfg,policy_info PolicyInfo,int frame_id=0);
    policy_tree_node#(policy_handler) element;

    foreach(PolicyInfo.policy_locations[i])begin
        `uvm_info("cfg_add_policy",$sformatf("policy location %0s active",PolicyInfo.policy_locations[i]),UVM_MEDIUM)
        element = PolicyInfo.PolicyTree.get_element(PolicyInfo.policy_locations[i]);
        element.remap();
        cfg.add_policy(element.get_policy());
    end
endfunction

function void dau_vsequence_job_base::policy_leaf_active(policy_info PolicyInfo,int frame_id);
    policy_tree_node#(policy_handler) element;
    policy_queue#(policy_handler)     policy_q;
    policy_handler handler;

    if(PolicyInfo.get_frame_num())begin
        element  = PolicyInfo.PolicyTree.get_element(PolicyInfo.leaf_policy_location);
        policy_q = element.get_policy();
        if(policy_q.get_size()==1)begin
            handler = policy_q.peak(0);
            handler.set_policy(PolicyInfo.leaf_direct_num[frame_id]);
        end
        else `uvm_fatal("policy_leaf_active",$sformatf("leaf policy size is %0d",policy_q.get_size()))
    end
    else `uvm_info("policy_leaf_active",$sformatf("No%0d leaf policy active function bypass",frame_id),UVM_MEDIUM)
endfunction

`endif//__dau_vsequence_job_base__
