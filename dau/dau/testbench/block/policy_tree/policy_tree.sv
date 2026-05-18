`ifndef __policy_tree__
`define __policy_tree__

class policy_tree#(type T=policy_tree_node) extends uvm_report_object;
tree#(T) TREE;
tree_node#(T) NODES[string];

`uvm_object_param_utils(policy_tree#(T))

function new(string name = "policy_tree");
    super.new(name);
    TREE = new();
endfunction

virtual function void add_element(T element,string parent="root");
    string node_name;
    string na;

    node_name = element.get_name();
    foreach(NODES[na]) if(na==node_name)`uvm_fatal("add_element",$sformatf("node %0s already exists",na))

    if(TREE.root==null) begin 
        `uvm_info("add_element",$sformatf("policy tree root node %0s generated",node_name),UVM_MEDIUM)
        if(TREE.add(element)) NODES[node_name] = TREE.root;
        else `uvm_fatal("add_element","root tree generation failed")
    end
    else NODES[node_name] = TREE.add_to_node(element,NODES[parent]);

    TREE.update_locations();
endfunction

virtual function T get_element(string node_location="0");
    string node_name;
    iterator#(T)  it;
    T elem;

    it = TREE.get_iterator();
    while ( it.has_next() ) begin
        elem = it.next();
        node_name = elem.get_name();
        if(node_location == TREE.get_location_name(NODES[node_name]))begin
            `uvm_info("get_element",$sformatf("node %0s found at localtion %0s ",node_name,node_location),UVM_MEDIUM)
            return elem;
        end
    end
    `uvm_fatal("get_element",$sformatf("nothing found at node location %0s not found",node_location));
endfunction

virtual function bit print_node(string node_name);
    string node_location;
    iterator#(T)  it;
    T elem;

    it = TREE.get_iterator();
    node_location = TREE.get_location_name(NODES[node_name]);

    while ( it.has_next() ) begin
        elem = it.next();
        if(node_name == elem.get_name())begin
            //`uvm_info("print_node",$sformatf("node %20s @ %0s ",node_name,node_location),UVM_MEDIUM)
            return 1;
        end
    end
    `uvm_info("print_node",$sformatf("node %0s not found",node_name),UVM_MEDIUM);
    return 0;
endfunction

virtual function void print_tree();
    string node_location;
    string node_name;
    iterator#(T)  it;
    T elem;

    it = TREE.get_iterator();
    while ( it.has_next() ) begin
        elem = it.next();
        node_name = elem.get_name();
        node_location = TREE.get_location_name(NODES[node_name]);
        //`uvm_info("print_node",$sformatf("node %20s @ %0s ",node_name,node_location),UVM_MEDIUM)
    end
endfunction

virtual function bit is_location(string node_location);
    string node_name;
    iterator#(T)  it;
    T elem;

    it = TREE.get_iterator();
    while ( it.has_next() ) begin
        elem = it.next();
        node_name = elem.get_name();
        if(node_location == TREE.get_location_name(NODES[node_name]))begin
            `uvm_info("is_location",$sformatf("node %0s found at localtion %0s ",node_name,node_location),UVM_MEDIUM)
            return 1;
        end
    end
    return 0;
endfunction

endclass : policy_tree 

`endif//__policy_tree__
