// =============================================================================
// lsu_pkg.sv — Global types and parameters
// RISC-V LSU UVM Verification Project
// =============================================================================
package lsu_pkg;

  // ── Operation type ─────────────────────────────────────────────────────────
  typedef enum logic {
    LSU_LOAD  = 1'b0,
    LSU_STORE = 1'b1
  } lsu_op_e;

  // ── Data size (maps to byte enable) ────────────────────────────────────────
  // BYTE     → be = 4'b0001
  // HALFWORD → be = 4'b0011
  // WORD     → be = 4'b1111
  typedef enum logic [1:0] {
    SIZE_BYTE     = 2'b00,
    SIZE_HALFWORD = 2'b01,
    SIZE_WORD     = 2'b10
  } lsu_size_e;

  // ── Memory response type ───────────────────────────────────────────────────
  typedef enum logic {
    RESP_OKAY  = 1'b0,
    RESP_ERROR = 1'b1
  } lsu_resp_e;

  // ── Global parameters ──────────────────────────────────────────────────────
  parameter int DATA_WIDTH = 32;
  parameter int ADDR_WIDTH = 32;

endpackage
