`ifndef __axi_slave_resp_lib__
`define __axi_slave_resp_lib__

class CAxiSlaveCommonResp implements CAxiSlaveDelayIf;

  virtual function void FAxiSlvRespGen(ref svt_axi_slave_transaction req_resp);
    integer status;

    req_resp.reasonable_rvalid_delay.constraint_mode(0);
    req_resp.reasonable_addr_ready_delay.constraint_mode(0);
    req_resp.reasonable_bvalid_delay.constraint_mode(0);
    req_resp.reasonable_wready_delay.constraint_mode(0);

    status=req_resp.randomize with {
      bresp == svt_axi_slave_transaction::OKAY;
      foreach (rresp[index])  {
        rresp[index] == svt_axi_slave_transaction::OKAY;
        }

      addr_ready_delay dist {
                  0 :/ ZERO_DELAY_wt,
                  [1:( 16 >> 2)] :/ SHORT_DELAY_wt,
                  [(( 16 >> 2)+1): 16] :/ LONG_DELAY_wt
      };

      bvalid_delay dist {
                  0 :/ ZERO_DELAY_wt,
                  [( + 1):( 16 >> 2)] :/ SHORT_DELAY_wt,
                  [(( 16 >> 2)+1): 16] :/ LONG_DELAY_wt
      };

      foreach (rvalid_delay[idx]) {
           rvalid_delay[idx] dist {
                  0 :/ ZERO_DELAY_wt,
                  [1:( 16 >> 2)] :/ SHORT_DELAY_wt,
                  [(( 16 >> 2)+1): 16] :/ LONG_DELAY_wt
        };
      }

      foreach (wready_delay[idx]) {
          wready_delay[idx] dist {
                  0 :/ ZERO_DELAY_wt,
                  [1:( 16 >> 2)] :/ SHORT_DELAY_wt/2,
                  [(( 16 >> 2)+1): 16] :/ LONG_DELAY_wt
          };
     }

     };
     if(!status)
      `uvm_fatal("body","Unable to randomize a response")
  endfunction
endclass

class CAxiSlaveReadFirstLongOtherZeroResp implements CAxiSlaveDelayIf;

  virtual function void FAxiSlvRespGen(ref svt_axi_slave_transaction req_resp);
    integer status;
    req_resp.ZERO_DELAY_wt = 0;
    req_resp.SHORT_DELAY_wt = 0;
    req_resp.LONG_DELAY_wt = 100;

    req_resp.reasonable_rvalid_delay.constraint_mode(0);
    status=req_resp.randomize with {
      bresp == svt_axi_slave_transaction::OKAY;
      foreach (rresp[index])  {
        rresp[index] == svt_axi_slave_transaction::OKAY;
        }

      foreach(rvalid_delay[idx]) {
        rvalid_delay[idx] dist {
          0:/ZERO_DELAY_wt,
          [1:255]:/SHORT_DELAY_wt,
          [256:`SVT_AXI_MAX_RVALID_DELAY]:/LONG_DELAY_wt
        };
      }
     };

     foreach(req_resp.rvalid_delay[idx]) begin
       if(idx !== 0)
         req_resp.rvalid_delay[idx] = 0;
     end

     if(!status)
      `uvm_fatal("body","Unable to randomize a response")
  endfunction
endclass

class CAxiSlaveReadAllLongResp implements CAxiSlaveDelayIf;

  virtual function void FAxiSlvRespGen(ref svt_axi_slave_transaction req_resp);
    //integer status;
    //req_resp.ZERO_DELAY_wt = 0;
    //req_resp.SHORT_DELAY_wt = 0;
    //req_resp.LONG_DELAY_wt = 100;

    //status=req_resp.randomize with {
    //  bresp == svt_axi_slave_transaction::OKAY;
    //  foreach (rresp[index])  {
    //    rresp[index] == svt_axi_slave_transaction::OKAY;
    //    }
    // };

    // if(!status)
    //  `uvm_fatal("body","Unable to randomize a response")
    integer status;

    req_resp.reasonable_rvalid_delay.constraint_mode(0);
    req_resp.reasonable_addr_ready_delay.constraint_mode(0);
    status=req_resp.randomize with {
      bresp == svt_axi_slave_transaction::OKAY;
      foreach (rresp[index])  { rresp[index] == svt_axi_slave_transaction::OKAY;}
      foreach(rvalid_delay[idx]) { rvalid_delay[idx] inside {[128:`SVT_AXI_MAX_RVALID_DELAY]};}
      addr_ready_delay inside {[128:`SVT_AXI_MAX_ADDR_DELAY]};
    };

     if(!status)
      `uvm_fatal("body","Unable to randomize a response")
  endfunction
endclass

class CAxiSlaveReadAllZeroResp implements CAxiSlaveDelayIf;

  virtual function void FAxiSlvRespGen(ref svt_axi_slave_transaction req_resp);
    integer status;

    req_resp.reasonable_rvalid_delay.constraint_mode(0);
    req_resp.reasonable_addr_ready_delay.constraint_mode(0);
    status=req_resp.randomize with {
      bresp == svt_axi_slave_transaction::OKAY;
      foreach (rresp[index])  {
        rresp[index] == svt_axi_slave_transaction::OKAY;
        }
      foreach(rvalid_delay[idx]) {
        rvalid_delay[idx] == 0;
        }

      addr_ready_delay == 0;
      };

     if(!status)
      `uvm_fatal("body","Unable to randomize a response")
  endfunction
endclass

class CAxiSlaveRexceptionResp implements CAxiSlaveDelayIf;

  virtual function void FAxiSlvRespGen(ref svt_axi_slave_transaction req_resp);
    integer status;

    status=req_resp.randomize with {
      bresp == svt_axi_slave_transaction::OKAY;
      foreach (rresp[index])  {
        rresp[index] != svt_axi_slave_transaction::OKAY;
        }
      };

     if(!status)
      `uvm_fatal("body","Unable to randomize a response")
  endfunction
endclass

class CAxiSlaveWexceptionResp implements CAxiSlaveDelayIf;

  virtual function void FAxiSlvRespGen(ref svt_axi_slave_transaction req_resp);
    integer status;

    status=req_resp.randomize with {
      bresp != svt_axi_slave_transaction::OKAY;
      foreach (rresp[index])  {
        rresp[index] == svt_axi_slave_transaction::OKAY;
        }
      };

     if(!status)
      `uvm_fatal("body","Unable to randomize a response")
  endfunction
endclass

class CAxiSlaveWriteFirstLongOtherZeroResp implements CAxiSlaveDelayIf;

  virtual function void FAxiSlvRespGen(ref svt_axi_slave_transaction req_resp);
    integer status;

    req_resp.ZERO_DELAY_wt = 0;
    req_resp.SHORT_DELAY_wt = 0;
    req_resp.LONG_DELAY_wt = 100;
    req_resp.reasonable_wready_delay.constraint_mode(0);
    req_resp.reasonable_bvalid_delay.constraint_mode(0);

    status=req_resp.randomize with {
      bresp == svt_axi_slave_transaction::OKAY;
      foreach (rresp[index])  {
        rresp[index] == svt_axi_slave_transaction::OKAY;
        }

      foreach(wready_delay[idx]) {
        wready_delay[idx] dist {
          0:/ZERO_DELAY_wt,
          [1:128]:/SHORT_DELAY_wt,
          [128+1:`SVT_AXI_MAX_WREADY_DELAY]:/LONG_DELAY_wt
        };
      }

      bvalid_delay dist {
        0 :/ZERO_DELAY_wt,
        [1:128]:/SHORT_DELAY_wt,
        [128+1:`SVT_AXI_MAX_WRITE_RESP_DELAY]:/LONG_DELAY_wt
      };
     };

     foreach(req_resp.wready_delay[idx]) begin
       if(idx !== 0)
         req_resp.wready_delay[idx] = 0;
     end

     if(!status)
      `uvm_fatal("body","Unable to randomize a response")
  endfunction
endclass

class CAxiSlaveWriteAllLongResp implements CAxiSlaveDelayIf;

  virtual function void FAxiSlvRespGen(ref svt_axi_slave_transaction req_resp);
    integer status;
    req_resp.ZERO_DELAY_wt = 0;
    req_resp.SHORT_DELAY_wt = 0;
    req_resp.LONG_DELAY_wt = 100;
    req_resp.reasonable_wready_delay.constraint_mode(0);
    req_resp.reasonable_bvalid_delay.constraint_mode(0);

    status=req_resp.randomize with {
      bresp == svt_axi_slave_transaction::OKAY;
      foreach (rresp[index])  {
        rresp[index] == svt_axi_slave_transaction::OKAY;
        }

      foreach(wready_delay[idx]) {
        wready_delay[idx] dist {
          0:/ZERO_DELAY_wt,
          [1:128]:/SHORT_DELAY_wt,
          [128:`SVT_AXI_MAX_WREADY_DELAY]:/LONG_DELAY_wt
        };
      }
      bvalid_delay dist {
        0 :/ ZERO_DELAY_wt,
        [1:128]:/SHORT_DELAY_wt,
        [128:`SVT_AXI_MAX_WRITE_RESP_DELAY]:/LONG_DELAY_wt
      };

      addr_ready_delay dist {
                  0 := ZERO_DELAY_wt,
                  [1:( 16 >> 2)] :/ SHORT_DELAY_wt,
                  [(( 16 >> 2)+1): 16] :/ LONG_DELAY_wt
      };

     };

     if(!status)
      `uvm_fatal("body","Unable to randomize a response")
  endfunction
endclass


class CAxiSlaveWriteAllZeroResp implements CAxiSlaveDelayIf;

  virtual function void FAxiSlvRespGen(ref svt_axi_slave_transaction req_resp);
    integer status;
    req_resp.reasonable_bvalid_delay.constraint_mode(0);
    req_resp.reasonable_wready_delay.constraint_mode(0);
    req_resp.reasonable_addr_ready_delay.constraint_mode(0);

    status=req_resp.randomize with {
      bresp == svt_axi_slave_transaction::OKAY;
      foreach (rresp[index])  {
        rresp[index] == svt_axi_slave_transaction::OKAY;
        }
      foreach(wready_delay[idx]) {
        wready_delay[idx] == 0;
        }

      addr_ready_delay == 0;
      bvalid_delay inside {[0:`SVT_AXI_MAX_WRITE_RESP_DELAY]};
      };

     if(!status)
      `uvm_fatal("body","Unable to randomize a response")
  endfunction
endclass

`endif//__axi_slave_resp_lib__
