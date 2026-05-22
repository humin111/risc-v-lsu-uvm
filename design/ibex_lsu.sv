// =============================================================================
// ibex_lsu.sv — Simplified behavioural LSU model (DUT)
// Models the data-memory interface of an Ibex-style RISC-V Load/Store Unit.
//
// Responsibilities:
//   1. Pass CPU requests to the data memory bus
//   2. Generate correct byte-enables from access size
//   3. Sign-extend read data before returning to CPU
// =============================================================================
module ibex_lsu (
  input  logic        clk_i,
  input  logic        rst_ni,

  // ── CPU side ───────────────────────────────────────────────────────────────
  input  logic        lsu_req_i,        // CPU requests a memory op
  input  logic        lsu_we_i,         // 1 = store, 0 = load
  input  logic [1:0]  lsu_size_i,       // 00=byte 01=half 10=word
  input  logic [31:0] lsu_addr_i,
  input  logic [31:0] lsu_wdata_i,
  output logic [31:0] lsu_rdata_o,      // sign-extended read data
  output logic        lsu_rdata_valid_o,

  // ── Data memory side ───────────────────────────────────────────────────────
  output logic        data_req_o,
  output logic        data_we_o,
  output logic [3:0]  data_be_o,
  output logic [31:0] data_addr_o,
  output logic [31:0] data_wdata_o,
  input  logic        data_gnt_i,
  input  logic        data_rvalid_i,
  input  logic [31:0] data_rdata_i,
  input  logic        data_err_i
);

  // ── Latch the size of the outstanding load (for sign-extension) ────────────
  logic [1:0] size_q;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      size_q <= 2'b10;   // default WORD
    end else if (data_req_o && data_gnt_i && !lsu_we_i) begin
      size_q <= lsu_size_i;
    end
  end

  // ── Pass request straight through to memory bus ────────────────────────────
  assign data_req_o   = lsu_req_i;
  assign data_we_o    = lsu_we_i;
  assign data_addr_o  = lsu_addr_i;
  assign data_wdata_o = lsu_wdata_i;

  // ── Byte-enable generation ─────────────────────────────────────────────────
  always_comb begin
    case (lsu_size_i)
      2'b00:   data_be_o = 4'b0001;   // SB / LB
      2'b01:   data_be_o = 4'b0011;   // SH / LH
      2'b10:   data_be_o = 4'b1111;   // SW / LW
      default: data_be_o = 4'b1111;
    endcase
  end

  // ── Sign-extension of read data ────────────────────────────────────────────
  assign lsu_rdata_valid_o = data_rvalid_i;

  always_comb begin
    case (size_q)
      2'b00:   lsu_rdata_o = {{24{data_rdata_i[7]}},  data_rdata_i[7:0]};   // LB
      2'b01:   lsu_rdata_o = {{16{data_rdata_i[15]}}, data_rdata_i[15:0]};  // LH
      2'b10:   lsu_rdata_o = data_rdata_i;                                    // LW
      default: lsu_rdata_o = data_rdata_i;
    endcase
  end

endmodule
