// =============================================================================
// lsu_monitor.sv — Passive observer
// Reconstructs a complete lsu_transaction from bus signals and broadcasts it
// via the analysis port to Scoreboard and Coverage.
// =============================================================================
class lsu_monitor extends uvm_monitor;
  `uvm_component_utils(lsu_monitor)

  import lsu_pkg::*;

  virtual lsu_if vif;

  uvm_analysis_port #(lsu_transaction) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (!uvm_config_db #(virtual lsu_if)::get(this, "", "vif", vif))
      `uvm_fatal("MON", "Failed to get virtual interface from config_db")
  endfunction

  // ── Continuous sampling loop ───────────────────────────────────────────────
  task run_phase(uvm_phase phase);
    @(posedge vif.clk iff vif.rst_n);
    forever collect_transaction();
  endtask

  // ── Collect one complete transaction ──────────────────────────────────────
  task collect_transaction();
    lsu_transaction tr;
    tr = lsu_transaction::type_id::create("tr");

    // ── Phase 1: request accepted (req && gnt both high) ──────────────────
    @(vif.monitor_cb iff (vif.monitor_cb.data_req &&
                          vif.monitor_cb.data_gnt));

    tr.op          = vif.monitor_cb.data_we ? LSU_STORE : LSU_LOAD;
    tr.addr        = vif.monitor_cb.data_addr;
    tr.wdata       = vif.monitor_cb.data_wdata;
    tr.data_be_obs = vif.monitor_cb.data_be;

    case (vif.monitor_cb.data_be)
      4'b0001: tr.size = SIZE_BYTE;
      4'b0011: tr.size = SIZE_HALFWORD;
      4'b1111: tr.size = SIZE_WORD;
      default: begin
        `uvm_error("MON", $sformatf("Unexpected byte_enable=%04b",
                   vif.monitor_cb.data_be))
        tr.size = SIZE_WORD;
      end
    endcase

    `uvm_info("MON", $sformatf("REQ: op=%s size=%s addr=%08h be=%04b",
              tr.op.name(), tr.size.name(), tr.addr, tr.data_be_obs), UVM_HIGH)

    // ── Phase 2 (LOAD only): wait for rvalid and CPU output ───────────────
    if (tr.op == LSU_LOAD) begin
      @(vif.monitor_cb iff vif.monitor_cb.data_rvalid);
      tr.rdata    = vif.monitor_cb.data_rdata;
      tr.resp     = vif.monitor_cb.data_err ? RESP_ERROR : RESP_OKAY;

      // Wait one more cycle for LSU to produce sign-extended output
      @(vif.monitor_cb iff vif.monitor_cb.lsu_rdata_valid_o);
      tr.cpu_rdata = vif.monitor_cb.lsu_rdata_o;

      `uvm_info("MON", $sformatf("RESP: rdata=%08h cpu_out=%08h resp=%s",
                tr.rdata, tr.cpu_rdata, tr.resp.name()), UVM_HIGH)
    end else begin
      tr.resp = RESP_OKAY;
    end

    ap.write(tr);
  endtask

endclass
