// =============================================================================
// lsu_assertions.sv — SVA protocol checker
// Instantiated in top_tb and bound to DUT signals.
// =============================================================================
module lsu_assertions (
  input logic        clk,
  input logic        rst_n,
  input logic        data_req,
  input logic        data_we,
  input logic [3:0]  data_be,
  input logic [31:0] data_addr,
  input logic [31:0] data_wdata,
  input logic        data_gnt,
  input logic        data_rvalid
);

  // ── A1: Once req is asserted it must stay high until gnt ──────────────────
  // Violation = LSU abandoned a pending request → protocol deadlock
  property req_stable_until_gnt;
    @(posedge clk) disable iff (!rst_n)
    (data_req && !data_gnt) |=> data_req;
  endproperty
  assert property (req_stable_until_gnt)
    else `uvm_error("ASSERT", "A1: data_req dropped before data_gnt")

  // ── A2: Address and control must be stable while req is pending ───────────
  property ctrl_stable_until_gnt;
    @(posedge clk) disable iff (!rst_n)
    (data_req && !data_gnt) |=>
      ($stable(data_addr) && $stable(data_we) && $stable(data_be));
  endproperty
  assert property (ctrl_stable_until_gnt)
    else `uvm_error("ASSERT", "A2: addr/we/be changed while req pending")

  // ── A3: Byte enable must be one of the three legal values ─────────────────
  property be_legal;
    @(posedge clk) disable iff (!rst_n)
    data_req |-> data_be inside {4'b0001, 4'b0011, 4'b1111};
  endproperty
  assert property (be_legal)
    else `uvm_error("ASSERT",
                    $sformatf("A3: illegal byte_enable = %04b", data_be))

  // ── A4: Grant must only appear while a request is active ──────────────────
  property gnt_requires_req;
    @(posedge clk) disable iff (!rst_n)
    data_gnt |-> data_req;
  endproperty
  assert property (gnt_requires_req)
    else `uvm_error("ASSERT", "A4: data_gnt without data_req")

  // ── A5: rvalid is a single-cycle pulse ───────────────────────────────────
  property rvalid_is_pulse;
    @(posedge clk) disable iff (!rst_n)
    $rose(data_rvalid) |=> !data_rvalid;
  endproperty
  assert property (rvalid_is_pulse)
    else `uvm_error("ASSERT", "A5: data_rvalid held high for more than 1 cycle")

endmodule
