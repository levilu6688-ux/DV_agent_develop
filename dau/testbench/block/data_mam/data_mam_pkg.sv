`ifndef __ocm_data_mam_pkg__
`define __ocm_data_mam_pkg__

package data_mam_pkg;

import uvm_pkg::*;
`include "uvm_macros.svh"

import svt_uvm_pkg::*;
import svt_amba_uvm_pkg::*; 

import yamm_pkg::*;

typedef enum { RANDOM_FIT    =0,
               FIRST_FIT_RND =1,
               BEST_FIT_RND  =2,
               FIRST_FIT     =3,
               BEST_FIT      =4,
               UNIFORM_FIT   =5
             } data_mam_allocation_mode_e;

typedef bit[`YAMM_ADDR_WIDTH-1:0] data_mam_size_width_t;

`include "data_mam.sv"
endpackage:data_mam_pkg

`endif//__ocm_data_mam_pkg__
