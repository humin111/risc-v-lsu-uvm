// =============================================================================
// lsu_if.sv — SystemVerilog Interface
// Bundles all DUT signals; provides clocking blocks to avoid race conditions.
// =============================================================================
interface lsu_if (input logic clk, input logic rst_n);
  import lsu_pkg::*;

  // ── CPU-side inputs to LSU (Driver drives these) ───────────────────────────
  logic              lsu_req;
  logic              lsu_we;
  logic [1:0]        lsu_size;
  logic [ADDR_WIDTH-1:0] lsu_addr;
  logic [DATA_WIDTH-1:0] lsu_wdata;

  // ── CPU-side outputs from LSU (Monitor observes these) ────────────────────
  logic [DATA_WIDTH-1:0] lsu_rdata_o;
  logic              lsu_rdata_valid_o;

  // ── Memory-side outputs from LSU (Monitor observes these) ─────────────────
  logic              data_req;
  logic              data_we;
  logic [3:0]        data_be;
  logic [ADDR_WIDTH-1:0] data_addr;
  logic [DATA_WIDTH-1:0] data_wdata;

  // ── Memory-side inputs to LSU (Driver drives these — acting as memory) ─────
  logic              data_gnt;
  logic              data_rvalid;
  logic [DATA_WIDTH-1:0] data_rdata;
  logic              data_err;

  // ── Driver Clocking Block ──────────────────────────────────────────────────
  clocking driver_cb @(posedge clk);
    default input #1step output #1ns;
    // Drive CPU-side
    output lsu_req;
    output lsu_we;
    output lsu_size;
    output lsu_addr;
    output lsu_wdata;
    // Drive memory-side responses
    output data_gnt;
    output data_rvalid;
    output data_rdata;
    output data_err;
    // Observe DUT memory request (needed to know when to respond)
    input  data_req;
  endclocking

  // ── Monitor Clocking Block ─────────────────────────────────────────────────
  clocking monitor_cb @(posedge clk);
    default input #1step;
    input lsu_req;
    input lsu_we;
    input lsu_size;
    input lsu_addr;
    input lsu_wdata;
    input lsu_rdata_o;
    input lsu_rdata_valid_o;
    input data_req;
    input data_we;
    input data_be;
    input data_addr;
    input data_wdata;
    input data_gnt;
    input data_rvalid;
    input data_rdata;
    input data_err;
  endclocking

  modport driver_mp  (clocking driver_cb,  input clk, input rst_n);
  modport monitor_mp (clocking monitor_cb, input clk, input rst_n);

endinterface
