// =============================================================================
// lsu_sequences.sv — Stimulus generators
// =============================================================================

// ── Base sequence ─────────────────────────────────────────────────────────────
class lsu_base_seq extends uvm_sequence #(lsu_transaction);
  `uvm_object_utils(lsu_base_seq)
  import lsu_pkg::*;
  function new(string name = "lsu_base_seq"); super.new(name); endfunction
endclass

// ── 1. Word read/write — smoke test ──────────────────────────────────────────
class lsu_word_rw_seq extends lsu_base_seq;
  `uvm_object_utils(lsu_word_rw_seq)
  int unsigned num_ops = 20;
  function new(string name = "lsu_word_rw_seq"); super.new(name); endfunction

  task body();
    lsu_transaction tr;
    repeat (num_ops) begin
      tr = lsu_transaction::type_id::create("tr");
      start_item(tr);
      if (!tr.randomize() with { size == SIZE_WORD; gnt_delay == 0; })
        `uvm_fatal("SEQ", "Randomize failed")
      finish_item(tr);
    end
  endtask
endclass

// ── 2. All size combinations — coverage closure ───────────────────────────────
class lsu_all_sizes_seq extends lsu_base_seq;
  `uvm_object_utils(lsu_all_sizes_seq)
  function new(string name = "lsu_all_sizes_seq"); super.new(name); endfunction

  task body();
    lsu_transaction tr;
    lsu_op_e   op_list[2]   = '{LSU_LOAD, LSU_STORE};
    lsu_size_e size_list[3] = '{SIZE_BYTE, SIZE_HALFWORD, SIZE_WORD};

    for (int i = 0; i < 2; i++) begin
      for (int j = 0; j < 3; j++) begin
        repeat (5) begin
          tr = lsu_transaction::type_id::create("tr");
          start_item(tr);
          if (!tr.randomize() with {
                op   == op_list[i];
                size == size_list[j];
          })
            `uvm_fatal("SEQ", "Randomize failed")
          finish_item(tr);
        end
      end
    end
  endtask
endclass

// ── 3. Back-to-back — stress FIFO / deadlock detection ───────────────────────
class lsu_back2back_seq extends lsu_base_seq;
  `uvm_object_utils(lsu_back2back_seq)
  int unsigned num_ops = 50;
  function new(string name = "lsu_back2back_seq"); super.new(name); endfunction

  task body();
    lsu_transaction tr;
    repeat (num_ops) begin
      tr = lsu_transaction::type_id::create("tr");
      start_item(tr);
      if (!tr.randomize() with {
            gnt_delay    == 0;
            rvalid_delay == 1;
      })
        `uvm_fatal("SEQ", "Randomize failed")
      finish_item(tr);
    end
  endtask
endclass

// ── 4. Random back-pressure — stress req_stable assertion ─────────────────────
class lsu_backpressure_seq extends lsu_base_seq;
  `uvm_object_utils(lsu_backpressure_seq)
  int unsigned num_ops = 30;
  function new(string name = "lsu_backpressure_seq"); super.new(name); endfunction

  task body();
    lsu_transaction tr;
    repeat (num_ops) begin
      tr = lsu_transaction::type_id::create("tr");
      start_item(tr);
      if (!tr.randomize() with {
            gnt_delay inside {[4:8]};
            if (op == LSU_LOAD) rvalid_delay inside {[4:8]};
      })
        `uvm_fatal("SEQ", "Randomize failed")
      finish_item(tr);
    end
  endtask
endclass

// ── 5. Error response — hit RESP_ERROR coverage bin ──────────────────────────
class lsu_error_seq extends lsu_base_seq;
  `uvm_object_utils(lsu_error_seq)
  int unsigned num_ops = 10;
  function new(string name = "lsu_error_seq"); super.new(name); endfunction

  task body();
    lsu_transaction tr;
    repeat (num_ops) begin
      tr = lsu_transaction::type_id::create("tr");
      start_item(tr);
      if (!tr.randomize() with { resp == RESP_ERROR; op == LSU_LOAD; })
        `uvm_fatal("SEQ", "Randomize failed")
      finish_item(tr);
    end
  endtask
endclass

// ── 6. Fully random — regression workhorse ────────────────────────────────────
class lsu_rand_seq extends lsu_base_seq;
  `uvm_object_utils(lsu_rand_seq)
  int unsigned num_ops = 200;
  function new(string name = "lsu_rand_seq"); super.new(name); endfunction

  task body();
    lsu_transaction tr;
    repeat (num_ops) begin
      tr = lsu_transaction::type_id::create("tr");
      start_item(tr);
      if (!tr.randomize())
        `uvm_fatal("SEQ", "Randomize failed")
      finish_item(tr);
    end
  endtask
endclass
