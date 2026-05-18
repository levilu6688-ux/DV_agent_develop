// ------------------------------------------------------------------------------------------------
// fsdb related control for dumping
// ------------------------------------------------------------------------------------------------
reg            ENABLE_FSDB;
reg            fsdbToFile_enabled;
reg            fsdbStartTime_enabled;
reg            fsdbStopTime_enabled;
reg            fsdbDumpMda_enabled;
reg            fsdbDumpAll_enabled;
reg            fsdbFsdbSize;
reg            fsdbFsdbNumber;
reg [8*511:0]  fsdbToFile;
reg [63:0]     fsdbStartTime;
reg [63:0]     fsdbStopTime;
integer        fsdbDumpMda;
integer        fsdbDumpAll;
integer        fsdbNumber;
reg [8*511:0]  fsdbName;
reg [8*8:0]    fsdbSize;
reg            fsdbTopOffSwitch;
string         dump_fsdb_by_file;

// usage: 
//       1. sim option: FSDB=1                       ----- flow will dump fsdb name: "wave.fsdb", fsdb number: 1, fsdb size: no limited;
//       2. sim option: FSDBNUMBER=n                 ----- flow will dump fsdb name: "wave.fsdb", fsdb number: n, fsdb size: 10G(default);
//       3. sim option: FSDBNUMBER=n FSDBSIZE=20000  ----- flow will dump fsdb name: "wave.fsdb", fsdb number: n, fsdb size: 20G;
//       *  sim option: FSDBNAME=name                ----- option: name can be changed on all selection of above.


initial begin
    fsdbTopOffSwitch            =  $test$plusargs("FSDB_TOP_ALL_OFF");
    fsdbToFile_enabled          =  $value$plusargs("FSDBTOFILE=%s",       fsdbToFile      );
    fsdbStartTime_enabled       =  $value$plusargs("FSDBSTARTTIME=%d",    fsdbStartTime   );
    fsdbStopTime_enabled        =  $value$plusargs("FSDBSTOPTIME=%d",     fsdbStopTime    );
    fsdbDumpMda_enabled         =  $value$plusargs("FSDBDUMPMDA=%d",      fsdbDumpMda     );
    fsdbDumpAll_enabled         =  $value$plusargs("FSDBDUMPALL=%d",      fsdbDumpAll     );

    fsdbFsdbSize                =  $value$plusargs("FSDBSIZE=%d", fsdbSize);
    fsdbFsdbNumber              =  $value$plusargs("FSDBNUMBER=%d", fsdbNumber);

       // ------------------------------------------------------------------------------
       // PLI calls to generate FSDB
       // ------------------------------------------------------------------------------
      if(($test$plusargs("DUMP_FSDB") || $test$plusargs("FSDB") || fsdbToFile_enabled || fsdbStartTime_enabled || fsdbStopTime_enabled || fsdbDumpMda_enabled || fsdbDumpAll_enabled || fsdbFsdbNumber) && !fsdbTopOffSwitch) begin
        fsdbName = "wave.fsdb";

        if ($value$plusargs("FSDBNAME=%s", fsdbName)) begin
        end

        if (fsdbFsdbSize) begin
        end else begin
            fsdbSize = 10000; // 10G per fsdb
        end

        if (fsdbFsdbNumber) begin
        end else begin
            fsdbNumber = 10;
        end

        `uvm_info("",$psprintf("INFO : FSDB $fsdbAutoSwitchDumpfile(%0d,%0s,%0d)",fsdbSize,fsdbName,fsdbNumber),UVM_DEBUG)
        $fsdbAutoSwitchDumpfile (fsdbSize, fsdbName, fsdbNumber);
        // $fsdbDumpfile(fsdbName);

        if($value$plusargs("DUMP_FSDB_BY_FILE=%s", dump_fsdb_by_file))begin
          $fsdbDumpvarsByFile(dump_fsdb_by_file);
        end else if (fsdbToFile_enabled) begin
          `uvm_info("",$psprintf("INFO : FSDB $fsdbDumpvarsToFile(%0s)",fsdbToFile),UVM_NONE)
          $fsdbDumpvarsToFile(fsdbToFile);
        end 
        else if (fsdbDumpAll_enabled) begin
          `uvm_info("",$psprintf("INFO : FSDB $fsdbDumpvars(0,test_top,+all)"),UVM_NONE)
          $fsdbDumpvars(0,test_top,"+all");
        end else if (fsdbDumpMda_enabled) begin
          `uvm_info("",$psprintf("INFO : FSDB $fsdbDumpvars(0,test_top,+mda)"),UVM_NONE)
          $fsdbDumpvars(0,test_top,"+mda");
        end else begin
          `uvm_info("",$psprintf("INFO : FSDB $fsdbDumpvars(0,test_top)"),UVM_NONE)
          `ifdef LP_SIM
            $fsdbDumpvars(0,test_top,"+power");
          `else
           // $fsdbDumpvars(0,test_top);
          $fsdbDumpvars(0,test_top,"+all");
          `endif
        end
      end 
    end

  
initial begin
  if (fsdbStartTime_enabled) begin
    #1;
    $fsdbDumpoff;
    `uvm_info("",$psprintf("INFO : FSDB DUMP DISABLED will be enabled at %0d ns", fsdbStartTime),UVM_NONE)
    #((fsdbStartTime*1000)-1);
    $fsdbDumpon;
    `uvm_info("",$psprintf("INFO : FSDB DUMP ENABLED at %0d ns", fsdbStartTime),UVM_NONE)
  end
end
initial begin
  if (fsdbStopTime_enabled) begin
    #1;
    if (fsdbStartTime_enabled) begin
      if (fsdbStartTime > fsdbStopTime) `uvm_info("",$psprintf("INFO %m: ERROR: fsdbStartTime=%0d < fsdbStopTime=%0d",fsdbStartTime,fsdbStopTime),UVM_NONE)
    end
    `uvm_info("",$psprintf("INFO : FSDB DUMP will be disabled at %0d ns",fsdbStopTime),UVM_NONE)
    #((fsdbStopTime*1000)-1);
    $fsdbDumpoff;
    `uvm_info("",$psprintf("INFO : FSDB DUMP DISABLED at %0d ns", fsdbStopTime),UVM_NONE)
  end
end
