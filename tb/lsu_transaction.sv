// =============================================================================
// lsu_transaction.sv — Sequence Item
// Represents one complete LSU memory operation (load or store).
// =============================================================================
class lsu_transaction extends uvm_sequence_item;
  `uvm_object_utils_begin(lsu_transaction)
    `uvm_field_enum(lsu_pkg::lsu_op_e,   op,           UVM_ALL_ON)
    `uvm_field_enum(lsu_pkg::lsu_size_e, size,          UVM_ALL_ON)
    `uvm_field_int (addr,                               UVM_ALL_ON)
    `uvm_field_int (wdata,                              UVM_ALL_ON)
    `uvm_field_int (gnt_delay,                          UVM_ALL_ON)
    `uvm_field_int (rvalid_delay,                       UVM_ALL_ON)
    `uvm_field_enum(lsu_pkg::lsu_resp_e, resp,          UVM_ALL_ON)
    `uvm_field_int (rdata,                              UVM_ALL_ON)
    `uvm_field_int (data_be_obs,                        UVM_ALL_ON)
    `uvm_field_int (cpu_rdata,                          UVM_ALL_ON)
  `uvm_object_utils_end

  import lsu_pkg::*;

  // ── Randomised by Sequence ─────────────────────────────────────────────────
  rand lsu_op_e              op;
  rand lsu_size_e            size;
  rand logic [ADDR_WIDTH-1:0] addr;
  rand logic [DATA_WIDTH-1:0] wdata;
  rand int unsigned           gnt_delay;     // cycles before gnt
  rand int unsigned           rvalid_delay;  // cycles after gnt before rvalid
  rand lsu_resp_e             resp;          // OKAY or ERROR

  // ── Filled by Monitor (observed values) ───────────────────────────────────
  logic [DATA_WIDTH-1:0]     rdata;          // raw data from memory
  logic [3:0]                data_be_obs;   // actual byte enable seen on bus
  logic [DATA_WIDTH-1:0]     cpu_rdata;     // LSU output after sign extension

  // ── Constraints ───────────────────────────────────────────────────────────

  constraint c_word_align {
    if (size == SIZE_WORD) addr[1:0] == 2'b00;
  }

  constraint c_half_align {
    if (size == SIZE_HALFWORD) addr[0] == 1'b0;
  }

  constraint c_gnt_delay {
    gnt_delay dist { 0 := 70, [1:3] := 20, [4:8] := 10 };
  }

  constraint c_rvalid_delay {
    rvalid_delay dist { 1 := 60, [2:4] := 30, [5:8] := 10 };
  }

  constraint c_addr_range {
    addr inside { [32'h0000_0000 : 32'h0000_FFFC] };
  }

  constraint c_resp {
    resp dist { RESP_OKAY := 95, RESP_ERROR := 5 };
  }

  function new(string name = "lsu_transaction");
    super.new(name);
  endfunction

  // ── Compute expected byte enable from size ─────────────────────────────────
  function logic [3:0] get_byte_enable();
    case (size)
      SIZE_BYTE:     return 4'b0001;
      SIZE_HALFWORD: return 4'b0011;
      SIZE_WORD:     return 4'b1111;
      default:       return 4'b1111;
    endcase
  endfunction

endclass
