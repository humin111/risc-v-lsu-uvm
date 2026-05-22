// =============================================================================
// top_tb.sv — Top-level testbench
// Instantiates DUT, interface, assertions; starts UVM.
// =============================================================================
`timescale 1ns/1ps

`include "uvm_macros.svh"
import uvm_pkg::*;

// ── Package first ─────────────────────────────────────────────────────────────
`include "lsu_pkg.sv"

// ── Design ───────────────────────────────────────────────────────────────────
`include "../design/ibex_lsu.sv"

// ── Testbench components (order matters — dependencies first) ─────────────────
`include "lsu_if.sv"
`include "lsu_transaction.sv"
`include "lsu_driver.sv"
`include "lsu_monitor.sv"
`include "lsu_scoreboard.sv"
`include "lsu_coverage.sv"
`include "lsu_sequences.sv"
`include "lsu_agent.sv"
`include "lsu_env.sv"
`include "lsu_tests.sv"
`include "lsu_assertions.sv"

module top_tb;

  // ── Clock and reset ───────────────────────────────────────────────────────
  logic clk;
  logic rst_n;

  initial clk = 1'b0;
  always #5 clk = ~clk;      // 100 MHz

  initial begin
    rst_n = 1'b0;
    repeat (8) @(posedge clk);
    rst_n = 1'b1;
  end

  // ── Interface ────────────────────────────────────────────────────────────
  lsu_if dut_if (.clk(clk), .rst_n(rst_n));

  // ── DUT ──────────────────────────────────────────────────────────────────
  ibex_lsu u_lsu (
    .clk_i              (clk),
    .rst_ni             (rst_n),
    // CPU side
    .lsu_req_i          (dut_if.lsu_req),
    .lsu_we_i           (dut_if.lsu_we),
    .lsu_size_i         (dut_if.lsu_size),
    .lsu_addr_i         (dut_if.lsu_addr),
    .lsu_wdata_i        (dut_if.lsu_wdata),
    .lsu_rdata_o        (dut_if.lsu_rdata_o),
    .lsu_rdata_valid_o  (dut_if.lsu_rdata_valid_o),
    // Memory side
    .data_req_o         (dut_if.data_req),
    .data_we_o          (dut_if.data_we),
    .data_be_o          (dut_if.data_be),
    .data_addr_o        (dut_if.data_addr),
    .data_wdata_o       (dut_if.data_wdata),
    .data_gnt_i         (dut_if.data_gnt),
    .data_rvalid_i      (dut_if.data_rvalid),
    .data_rdata_i       (dut_if.data_rdata),
    .data_err_i         (dut_if.data_err)
  );

  // ── Protocol assertions ───────────────────────────────────────────────────
  lsu_assertions u_assert (
    .clk        (clk),
    .rst_n      (rst_n),
    .data_req   (dut_if.data_req),
    .data_we    (dut_if.data_we),
    .data_be    (dut_if.data_be),
    .data_addr  (dut_if.data_addr),
    .data_wdata (dut_if.data_wdata),
    .data_gnt   (dut_if.data_gnt),
    .data_rvalid(dut_if.data_rvalid)
  );

  // ── UVM kickoff ───────────────────────────────────────────────────────────
  initial begin
    uvm_config_db #(virtual lsu_if)::set(
      null, "uvm_test_top.*", "vif", dut_if);
    run_test();   // test name supplied via +UVM_TESTNAME=
  end

  // ── Simulation timeout guard ──────────────────────────────────────────────
  initial begin
    #2_000_000;
    `uvm_fatal("TOP", "Simulation timeout — check for deadlock")
  end

endmodule
