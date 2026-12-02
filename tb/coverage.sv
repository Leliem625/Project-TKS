`timescale 1ns/1ps
module coverage;

  import tb_pkg::*;

  localparam int NB = 128;
  int    hits [0:NB-1];
  string name [0:NB-1];
  int    nbins = 0;

  bit ld_seen [0:DMEM_WORDS-1];
  bit st_seen [0:DMEM_WORDS-1];
  int st_count[0:DMEM_WORDS-1];

  function automatic int bin(input string n);
    for (int k = 0; k < nbins; k++) if (name[k] == n) return k;
    $display("[COVERAGE] bin khong ton tai: %s", n);
    return -1;
  endfunction

  task automatic add(input string n);
    name[nbins] = n;
    hits[nbins] = 0;
    nbins++;
  endtask

  task automatic hit(input string n);
    int k;
    k = bin(n);
    if (k >= 0) hits[k]++;
  endtask

  task automatic init();
    string cn;
    nbins = 0;
    add("instr.ADD");  add("instr.SUB");  add("instr.AND");  add("instr.ORR");
    add("instr.LDR");  add("instr.STR");  add("instr.BEQ");  add("instr.B");
    add("src2.ADD_imm"); add("src2.ADD_reg"); add("src2.SUB_imm"); add("src2.SUB_reg");
    add("src2.AND_imm"); add("src2.AND_reg"); add("src2.ORR_imm"); add("src2.ORR_reg");
    add("setflags.ADDS"); add("setflags.SUBS"); add("setflags.ANDS"); add("setflags.ORRS");
    add("branch.BEQ_taken"); add("branch.BEQ_not_taken");
    add("branch.forward");   add("branch.backward");
    for (int c = 0; c < 14; c++) begin
      cn = cond_name(c);
      add({"cond.", cn, "_true"});
      add({"cond.", cn, "_false"});
    end
    add("cond.AL");
    add("alu.ADD_C0V0"); add("alu.ADD_C1V0"); add("alu.ADD_C0V1"); add("alu.ADD_C1V1");
    add("alu.SUB_C0V0"); add("alu.SUB_C1V0"); add("alu.SUB_C0V1"); add("alu.SUB_C1V1");
    add("alu.result_N"); add("alu.result_Z");
    add("operand.A_zero"); add("operand.B_zero"); add("operand.A_eq_B");
    add("operand.all_ones"); add("operand.max_pos_7FFFFFFF"); add("operand.min_neg_80000000");
    add("operand.alternating_AA_55");
    add("mem.LDR_4plus_addr"); add("mem.STR_4plus_addr");
    add("mem.STR_data_zero");  add("mem.STR_data_ones");
    add("mem.LDR_after_STR_same_addr"); add("mem.STR_overwrite");
    add("mem.first_word_0x00"); add("mem.last_word_0xFC");
    for (int r = 0; r < 15; r++) add($sformatf("rd.R%0d", r));
    add("r15.read_as_PC_plus_8"); add("r15.write_PC");
    add("reset.mid_run");
    for (int a = 0; a < DMEM_WORDS; a++) begin
      ld_seen[a] = 0; st_seen[a] = 0; st_count[a] = 0;
    end
  endtask

  initial init();

  task automatic sample(input cpu_tr_t t);
    logic [3:0]  c;
    logic        is_dp, imm;
    logic [31:0] w;
    if (!t.supported) return;
    c     = t.instr[31:28];
    is_dp = (t.kind == K_ADD || t.kind == K_SUB || t.kind == K_AND || t.kind == K_ORR);
    imm   = t.instr[25];

    if (c == 4'hE) hit("cond.AL");
    else if (c < 4'hE) begin
      if (t.cond_pass) hit({"cond.", cond_name(c), "_true"});
      else             hit({"cond.", cond_name(c), "_false"});
    end

    if (t.kind == K_B && c == 4'h0) begin
      if (t.cond_pass) hit("branch.BEQ_taken");
      else             hit("branch.BEQ_not_taken");
    end

    if (t.kind != K_B && t.kind != K_BL &&
        (t.instr[19:16] == 4'd15 || (!imm && t.instr[3:0] == 4'd15 && t.kind != K_LDR && t.kind != K_STR)))
      hit("r15.read_as_PC_plus_8");

    if (!t.cond_pass) return;

    case (t.kind)
      K_ADD: hit("instr.ADD");
      K_SUB: hit("instr.SUB");
      K_AND: hit("instr.AND");
      K_ORR: hit("instr.ORR");
      K_LDR: hit("instr.LDR");
      K_STR: hit("instr.STR");
      K_B:   begin
               if (c == 4'h0)    hit("instr.BEQ");
               else              hit("instr.B");
               if (t.instr[23])  hit("branch.backward");
               else              hit("branch.forward");
             end
      default: ;
    endcase

    if (is_dp) begin
      if (imm) hit({"src2.", kind_name(t.kind), "_imm"});
      else     hit({"src2.", kind_name(t.kind), "_reg"});
      if (t.instr[20]) hit({"setflags.", kind_name(t.kind), "S"});
      if (t.kind == K_ADD || t.kind == K_SUB)
        hit($sformatf("alu.%s_C%0dV%0d", kind_name(t.kind), t.alu_nzcv[1], t.alu_nzcv[0]));
      if (t.alu_nzcv[3]) hit("alu.result_N");
      if (t.alu_nzcv[2]) hit("alu.result_Z");
      if (t.op_a == 32'h0) hit("operand.A_zero");
      if (t.op_b == 32'h0) hit("operand.B_zero");
      if (t.op_a == t.op_b) hit("operand.A_eq_B");
      if (t.op_a == 32'hFFFFFFFF || t.op_b == 32'hFFFFFFFF) hit("operand.all_ones");
      if (t.op_a == 32'h7FFFFFFF || t.op_b == 32'h7FFFFFFF) hit("operand.max_pos_7FFFFFFF");
      if (t.op_a == 32'h80000000 || t.op_b == 32'h80000000) hit("operand.min_neg_80000000");
      if (t.op_a == 32'hAAAAAAAA || t.op_b == 32'hAAAAAAAA ||
          t.op_a == 32'h55555555 || t.op_b == 32'h55555555) hit("operand.alternating_AA_55");
    end

    if (t.kind == K_LDR || t.kind == K_STR) begin
      w = t.instr[23] ? (t.op_a + t.op_b) : (t.op_a - t.op_b);
      w = w >> 2;
      if (w < DMEM_WORDS) begin
        if (w == 0)  hit("mem.first_word_0x00");
        if (w == 63) hit("mem.last_word_0xFC");
        if (t.kind == K_LDR) begin
          if (!ld_seen[w]) begin ld_seen[w] = 1; if (count_seen(1) == 4) hit("mem.LDR_4plus_addr"); end
          if (st_seen[w]) hit("mem.LDR_after_STR_same_addr");
        end else begin
          if (!st_seen[w]) begin st_seen[w] = 1; if (count_seen(0) == 4) hit("mem.STR_4plus_addr"); end
          st_count[w]++;
          if (st_count[w] == 2) hit("mem.STR_overwrite");
          if (t.mem_wdata == 32'h0) hit("mem.STR_data_zero");
          if (t.mem_wdata == 32'hFFFFFFFF) hit("mem.STR_data_ones");
        end
      end
    end

    if (t.reg_we) hit($sformatf("rd.R%0d", t.rd));
    if (t.pc_next != t.pc + 4 && t.kind != K_B && t.kind != K_BL) hit("r15.write_PC");
  endtask

  function automatic int count_seen(input bit ld);
    int n;
    n = 0;
    for (int a = 0; a < DMEM_WORDS; a++) n += ld ? ld_seen[a] : st_seen[a];
    return n;
  endfunction

  task automatic sample_reset_mid_run();
    hit("reset.mid_run");
  endtask

  task automatic report(input string test);
    int fd, covered;
    covered = 0;
    for (int k = 0; k < nbins; k++) if (hits[k] > 0) covered++;
    $display("  coverage (test nay) : %0d / %0d bin = %0d%%   -> %s/%s_coverage.txt",
             covered, nbins, covered * 100 / nbins, tb_top.outdir, test);
    fd = $fopen({tb_top.outdir, "/", test, "_coverage.txt"}, "w");
    if (fd == 0) return;
    $fdisplay(fd, "# coverage %s : %0d/%0d bin", test, covered, nbins);
    for (int k = 0; k < nbins; k++)
      $fdisplay(fd, "%-34s %0d", name[k], hits[k]);
    $fclose(fd);
  endtask

endmodule
