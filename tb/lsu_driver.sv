// =============================================================================
// lsu_driver.sv
// Plays two roles:
//   1. CPU upstream  — drives lsu_req / we / size / addr / wdata
//   2. Memory model  — responds with gnt (+ rvalid/rdata for loads)
// =============================================================================
class lsu_driver extends uvm_driver #(lsu_transaction);
  `uvm_component_utils(lsu_driver)

  import lsu_pkg::*;

  virtual lsu_if vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(virtual lsu_if)::get(this, "", "vif", vif))
      `uvm_fatal("DRV", "Failed to get virtual interface from config_db")
  endfunction

  // ── Main loop ──────────────────────────────────────────────────────────────
  task run_phase(uvm_phase phase);
    lsu_transaction tr;
    init_signals();
    @(posedge vif.clk iff vif.rst_n);

    forever begin
      seq_item_port.get_next_item(tr);
      drive_transaction(tr);
      seq_item_port.item_done();
    end
  endtask

  // ── Initialise all driven signals to safe defaults ────────────────────────
  task init_signals();
    vif.driver_cb.lsu_req    <= 0;
    vif.driver_cb.lsu_we     <= 0;
    vif.driver_cb.lsu_size   <= 0;
    vif.driver_cb.lsu_addr   <= 0;
    vif.driver_cb.lsu_wdata  <= 0;
    vif.driver_cb.data_gnt    <= 0;
    vif.driver_cb.data_rvalid <= 0;
    vif.driver_cb.data_rdata  <= 0;
    vif.driver_cb.data_err    <= 0;
  endtask

  // ── Drive one full LSU transaction ────────────────────────────────────────
  task drive_transaction(lsu_transaction tr);

    // Step 1 — assert CPU-side request
    @(vif.driver_cb);
    vif.driver_cb.lsu_req   <= 1;
    vif.driver_cb.lsu_we    <= (tr.op == LSU_STORE);
    vif.driver_cb.lsu_size  <= tr.size;
    vif.driver_cb.lsu_addr  <= tr.addr;
    vif.driver_cb.lsu_wdata <= tr.wdata;

    // Step 2 — wait for DUT to assert data_req_o
    @(vif.driver_cb iff vif.driver_cb.data_req);

    // Step 3 — apply back-pressure then grant
    repeat (tr.gnt_delay) @(vif.driver_cb);
    vif.driver_cb.data_gnt <= 1;
    @(vif.driver_cb);
    vif.driver_cb.data_gnt <= 0;

    // CPU deasserts request once memory has accepted it
    vif.driver_cb.lsu_req  <= 0;

    // Step 4 — for LOADs: return rvalid + rdata after rvalid_delay
    if (tr.op == LSU_LOAD) begin
      repeat (tr.rvalid_delay) @(vif.driver_cb);
      vif.driver_cb.data_rvalid <= 1;
      vif.driver_cb.data_rdata  <= $urandom();   // random memory content
      vif.driver_cb.data_err    <= (tr.resp == RESP_ERROR);
      @(vif.driver_cb);
      vif.driver_cb.data_rvalid <= 0;
      vif.driver_cb.data_err    <= 0;
    end

    // Idle gap before next transaction
    @(vif.driver_cb);

  endtask

endclass
