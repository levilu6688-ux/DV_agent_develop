`ifndef __axi_slave_bus_senario_manager__
`define __axi_slave_bus_senario_manager__

class axi_slave_bus_senario_manager;
    protected CAxiSlaveDelayIf           queue[string];
    protected svt_axi_slave_transaction  req_resp; 
    protected string name;

    function new(string name);
        this.name = name;
    endfunction

    function add(CAxiSlaveDelayIf mAxiSlaveDelayIf,string name); 
        foreach(queue[i])if(i==name)`uvm_fatal("add","double queue name !!!")
        queue[name]=mAxiSlaveDelayIf;
    endfunction

    function CAxiSlaveDelayIf get(string name);
        get = queue[name];
    endfunction

    function AxiSlaveBusSenarioGen(string name,svt_axi_slave_transaction  req_resp);
        CAxiSlaveDelayIf handler;
        if(name!="none")begin
            handler = queue[name];
            handler.FAxiSlvRespGen(req_resp);
        end
    endfunction
endclass:axi_slave_bus_senario_manager

`endif//__axi_slave_bus_senario_manager__

