// =============================================================================
// lsu_tests.sv — Test classes
// Run with: +UVM_TESTNAME=lsu_smoke_test (or other test names)
// =============================================================================

// ── Base test ─────────────────────────────────────────────────────────────────
class lsu_base_test extends uvm_test;
  `uvm_component_utils(lsu_base_test)
  lsu_env m_env;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    m_env = lsu_env::type_id::create("m_env", this);
  endfunction

  task run_sequence(uvm_sequence #(lsu_transaction) seq);
    seq.start(m_env.m_agent.m_sequencer);
  endtask
endclass

// ── Smoke: basic WORD read/write ──────────────────────────────────────────────
class lsu_smoke_test extends lsu_base_test;
  `uvm_component_utils(lsu_smoke_test)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  task run_phase(uvm_phase phase);
    lsu_word_rw_seq seq;
    phase.raise_objection(this);
    seq = lsu_word_rw_seq::type_id::create("seq");
    seq.num_ops = 10;
    run_sequence(seq);
    phase.drop_objection(this);
  endtask
endclass

// ── Coverage: all sizes + error paths ────────────────────────────────────────
class lsu_coverage_test extends lsu_base_test;
  `uvm_component_utils(lsu_coverage_test)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  task run_phase(uvm_phase phase);
    lsu_all_sizes_seq sizes_seq;
    lsu_error_seq     err_seq;
    phase.raise_objection(this);
    sizes_seq = lsu_all_sizes_seq::type_id::create("sizes_seq");
    err_seq   = lsu_error_seq::type_id::create("err_seq");
    run_sequence(sizes_seq);
    run_sequence(err_seq);
    phase.drop_objection(this);
  endtask
endclass

// ── Stress: back-to-back + back-pressure ─────────────────────────────────────
class lsu_stress_test extends lsu_base_test;
  `uvm_component_utils(lsu_stress_test)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  task run_phase(uvm_phase phase);
    lsu_back2back_seq    b2b;
    lsu_backpressure_seq bp;
    phase.raise_objection(this);
    b2b = lsu_back2back_seq::type_id::create("b2b");
    bp  = lsu_backpressure_seq::type_id::create("bp");
    run_sequence(b2b);
    run_sequence(bp);
    phase.drop_objection(this);
  endtask
endclass

// ── Regression: full suite, used by run_regression.py ────────────────────────
class lsu_regression_test extends lsu_base_test;
  `uvm_component_utils(lsu_regression_test)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  task run_phase(uvm_phase phase);
    lsu_word_rw_seq      smoke;
    lsu_all_sizes_seq    sizes;
    lsu_back2back_seq    b2b;
    lsu_backpressure_seq bp;
    lsu_error_seq        err;
    lsu_rand_seq         rand_seq;
    phase.raise_objection(this);

    smoke    = lsu_word_rw_seq::type_id::create("smoke");
    sizes    = lsu_all_sizes_seq::type_id::create("sizes");
    b2b      = lsu_back2back_seq::type_id::create("b2b");
    bp       = lsu_backpressure_seq::type_id::create("bp");
    err      = lsu_error_seq::type_id::create("err");
    rand_seq = lsu_rand_seq::type_id::create("rand_seq");

    run_sequence(smoke);
    run_sequence(sizes);
    run_sequence(b2b);
    run_sequence(bp);
    run_sequence(err);
    run_sequence(rand_seq);

    phase.drop_objection(this);
  endtask
endclass
