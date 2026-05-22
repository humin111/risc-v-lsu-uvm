// =============================================================================
// lsu_scoreboard.sv — Golden model checker
// Verifies: (1) byte enable, (2) address pass-through, (3) sign extension
// =============================================================================
class lsu_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(lsu_scoreboard)

  import lsu_pkg::*;

  uvm_analysis_imp #(lsu_transaction, lsu_scoreboard) analysis_export;

  int unsigned total_checks;
  int unsigned pass_count;
  int unsigned fail_count;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    analysis_export = new("analysis_export", this);
  endfunction

  // ── Called automatically for every transaction Monitor broadcasts ──────────
  function void write(lsu_transaction tr);
    check_byte_enable(tr);
    check_address(tr);
    if (tr.op == LSU_LOAD && tr.resp == RESP_OKAY)
      check_sign_extension(tr);
  endfunction

  // ── Check 1: byte enable matches access size ───────────────────────────────
  function void check_byte_enable(lsu_transaction tr);
    logic [3:0] exp_be = tr.get_byte_enable();
    total_checks++;
    if (tr.data_be_obs === exp_be) begin
      pass_count++;
      `uvm_info("SCB", $sformatf("BE PASS | %s %s addr=%08h be=%04b",
                tr.op.name(), tr.size.name(), tr.addr, tr.data_be_obs), UVM_HIGH)
    end else begin
      fail_count++;
      `uvm_error("SCB", $sformatf("BE FAIL | %s %s addr=%08h | exp=%04b got=%04b",
                 tr.op.name(), tr.size.name(), tr.addr, exp_be, tr.data_be_obs))
    end
  endfunction

  // ── Check 2: address passed through correctly (aligned) ───────────────────
  function void check_address(lsu_transaction tr);
    logic [ADDR_WIDTH-1:0] exp_addr;
    total_checks++;
    case (tr.size)
      SIZE_WORD:     exp_addr = {tr.addr[31:2], 2'b00};
      SIZE_HALFWORD: exp_addr = {tr.addr[31:1], 1'b0};
      SIZE_BYTE:     exp_addr = tr.addr;
      default:       exp_addr = tr.addr;
    endcase
    if (tr.addr === exp_addr) begin
      pass_count++;
      `uvm_info("SCB", $sformatf("ADDR PASS | addr=%08h", tr.addr), UVM_HIGH)
    end else begin
      fail_count++;
      `uvm_error("SCB", $sformatf("ADDR FAIL | exp=%08h got=%08h",
                 exp_addr, tr.addr))
    end
  endfunction

  // ── Check 3: sign extension (LOAD only) ───────────────────────────────────
  function void check_sign_extension(lsu_transaction tr);
    logic [DATA_WIDTH-1:0] exp_cpu;
    total_checks++;
    case (tr.size)
      SIZE_WORD:     exp_cpu = tr.rdata;
      SIZE_HALFWORD: exp_cpu = {{16{tr.rdata[15]}}, tr.rdata[15:0]};
      SIZE_BYTE:     exp_cpu = {{24{tr.rdata[7]}},  tr.rdata[7:0]};
      default:       exp_cpu = tr.rdata;
    endcase
    if (tr.cpu_rdata === exp_cpu) begin
      pass_count++;
      `uvm_info("SCB", $sformatf("SIGN_EXT PASS | %s rdata=%08h cpu=%08h",
                tr.size.name(), tr.rdata, tr.cpu_rdata), UVM_HIGH)
    end else begin
      fail_count++;
      `uvm_error("SCB", $sformatf(
                 "SIGN_EXT FAIL | %s rdata=%08h | exp=%08h got=%08h",
                 tr.size.name(), tr.rdata, exp_cpu, tr.cpu_rdata))
    end
  endfunction

  // ── End-of-simulation summary ─────────────────────────────────────────────
  function void report_phase(uvm_phase phase);
    `uvm_info("SCB", "========== SCOREBOARD REPORT ==========", UVM_NONE)
    `uvm_info("SCB", $sformatf("Total : %0d  PASS : %0d  FAIL : %0d",
              total_checks, pass_count, fail_count), UVM_NONE)
    if (fail_count == 0)
      `uvm_info("SCB",  ">>> ALL CHECKS PASSED <<<", UVM_NONE)
    else
      `uvm_error("SCB", $sformatf(">>> %0d CHECKS FAILED <<<", fail_count))
    `uvm_info("SCB", "=======================================", UVM_NONE)
  endfunction

endclass
