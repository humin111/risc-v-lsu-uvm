// =============================================================================
// lsu_coverage.sv — Functional coverage collector
// Covergroups: op×size, delay, alignment, response
// =============================================================================
class lsu_coverage extends uvm_subscriber #(lsu_transaction);
  `uvm_component_utils(lsu_coverage)

  import lsu_pkg::*;

  lsu_transaction tr;

  // ── CG1: Transaction Type × Data Size ─────────────────────────────────────
  covergroup op_size_cg;
    cp_op: coverpoint tr.op {
      bins LOAD  = {LSU_LOAD};
      bins STORE = {LSU_STORE};
    }
    cp_size: coverpoint tr.size {
      bins BYTE     = {SIZE_BYTE};
      bins HALFWORD = {SIZE_HALFWORD};
      bins WORD     = {SIZE_WORD};
    }
    cx_op_size: cross cp_op, cp_size;   // LB/LH/LW/SB/SH/SW — all 6 bins
  endgroup

  // ── CG2: Transaction Type × Grant Delay ───────────────────────────────────
  covergroup delay_cg;
    cp_gnt: coverpoint tr.gnt_delay {
      bins no_delay    = {0};
      bins short_delay = {[1:3]};
      bins long_delay  = {[4:8]};
    }
    cp_rvalid: coverpoint tr.rvalid_delay {
      bins fast   = {1};
      bins medium = {[2:4]};
      bins slow   = {[5:8]};
    }
    cp_op: coverpoint tr.op {
      bins LOAD  = {LSU_LOAD};
      bins STORE = {LSU_STORE};
    }
    cx_op_gnt: cross cp_op, cp_gnt;
  endgroup

  // ── CG3: Size × Address Alignment ─────────────────────────────────────────
  covergroup alignment_cg;
    cp_size: coverpoint tr.size {
      bins BYTE     = {SIZE_BYTE};
      bins HALFWORD = {SIZE_HALFWORD};
      bins WORD     = {SIZE_WORD};
    }
    cp_addr_lsb: coverpoint tr.addr[1:0] {
      bins b00 = {2'b00};
      bins b01 = {2'b01};
      bins b10 = {2'b10};
      bins b11 = {2'b11};
    }
    cx_size_align: cross cp_size, cp_addr_lsb;
  endgroup

  // ── CG4: Response Type × Operation ────────────────────────────────────────
  covergroup resp_cg;
    cp_resp: coverpoint tr.resp {
      bins OKAY  = {RESP_OKAY};
      bins ERROR = {RESP_ERROR};
    }
    cp_op: coverpoint tr.op {
      bins LOAD  = {LSU_LOAD};
      bins STORE = {LSU_STORE};
    }
    cx_resp_op: cross cp_resp, cp_op;
  endgroup

  function new(string name, uvm_component parent);
    super.new(name, parent);
    op_size_cg   = new();
    delay_cg     = new();
    alignment_cg = new();
    resp_cg      = new();
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
  endfunction

  // ── Sample all groups on every transaction ─────────────────────────────────
  function void write(lsu_transaction t);
    tr = t;
    op_size_cg.sample();
    delay_cg.sample();
    alignment_cg.sample();
    resp_cg.sample();
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("COV", "========== COVERAGE REPORT ==========", UVM_NONE)
    `uvm_info("COV", $sformatf("Op×Size   : %.1f%%",
              op_size_cg.get_inst_coverage()),   UVM_NONE)
    `uvm_info("COV", $sformatf("Delay     : %.1f%%",
              delay_cg.get_inst_coverage()),      UVM_NONE)
    `uvm_info("COV", $sformatf("Alignment : %.1f%%",
              alignment_cg.get_inst_coverage()),  UVM_NONE)
    `uvm_info("COV", $sformatf("Response  : %.1f%%",
              resp_cg.get_inst_coverage()),       UVM_NONE)
    `uvm_info("COV", "=====================================", UVM_NONE)
  endfunction

endclass
