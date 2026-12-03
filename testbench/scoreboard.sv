`timescale 1ns/1ps
module scoreboard;

  import tb_pkg::*;

  int n_checked = 0;
  int n_fail    = 0;
  int n_expect  = 0;
  int max_print = 20;
  string first_err = "";

  task automatic error(input string msg);
    n_fail++;
    if (first_err == "") first_err = msg;
    if (n_fail <= max_print) $display("[SCOREBOARD] FAIL: %s", msg);
    if (n_fail == max_print + 1) $display("[SCOREBOARD] ... (an bot cac loi tiep theo)");
    tb_top.u_mon.note({"FAIL: ", msg});
  endtask

  task automatic compare(input cpu_tr_t dut, input cpu_tr_t exp);
    string where;
    n_checked++;
    where = $sformatf("lenh #%0d PC=%h %h (%s)", n_checked, exp.pc, exp.instr, disasm(exp.instr));

    if (!exp.supported)
      error({where, ": lenh NGOAI tap lenh model ho tro - sua chuong trinh test"});
    if (dut.pc !== exp.pc)
      error($sformatf("%s: PC DUT=%h ky vong=%h", where, dut.pc, exp.pc));
    if (dut.instr !== exp.instr)
      error($sformatf("%s: Instr DUT=%h ky vong=%h", where, dut.instr, exp.instr));
    if (dut.flags !== exp.flags)
      error($sformatf("%s: NZCV dang luu DUT=%b ky vong=%b (sai tu lenh dat co truoc do)",
                      where, dut.flags, exp.flags));
    if (dut.reg_we !== exp.reg_we)
      error($sformatf("%s: ghi thanh ghi DUT=%b ky vong=%b", where, dut.reg_we, exp.reg_we));
    else if (exp.reg_we && (dut.rd !== exp.rd || dut.wd !== exp.wd))
      error($sformatf("%s: ghi R%0d=%h, ky vong R%0d=%h", where, dut.rd, dut.wd, exp.rd, exp.wd));
    if (dut.mem_we !== exp.mem_we)
      error($sformatf("%s: MemWrite DUT=%b ky vong=%b", where, dut.mem_we, exp.mem_we));
    else if (exp.mem_we && (dut.mem_addr !== exp.mem_addr || dut.mem_wdata !== exp.mem_wdata))
      error($sformatf("%s: ghi M[%h]=%h, ky vong M[%h]=%h", where,
                      dut.mem_addr, dut.mem_wdata, exp.mem_addr, exp.mem_wdata));
    if (dut.pc_next !== exp.pc_next)
      error($sformatf("%s: PCNext DUT=%h ky vong=%h", where, dut.pc_next, exp.pc_next));
  endtask

  task automatic check_final();
    logic [31:0] d, e;
    for (int i = 0; i < 15; i++) begin
      d = tb_top.dut.arm.dp.rf.rf[i];
      e = tb_top.u_ref.R[i];
      if (d !== e) error($sformatf("cuoi test: R%0d DUT=%h ky vong=%h", i, d, e));
    end
    for (int i = 0; i < DMEM_WORDS; i++) begin
      d = tb_top.dut.dmem.RAM[i];
      e = tb_top.u_ref.dmem[i];
      if (d !== e) error($sformatf("cuoi test: MEM[%h] DUT=%h ky vong=%h", i * 4, d, e));
    end
    if (tb_top.dut.arm.c.cl.Flags !== tb_top.u_ref.nzcv)
      error($sformatf("cuoi test: NZCV DUT=%b ky vong=%b",
                      tb_top.dut.arm.c.cl.Flags, tb_top.u_ref.nzcv));
  endtask

  task automatic check_expect(input string test);
    int          fd, n;
    string       line, key;
    logic [31:0] a, v, d;
    fd = $fopen({tb_top.tdir, test, "/expect.txt"}, "r");
    if (fd == 0) return;
    while (!$feof(fd)) begin
      line = "";
      n = $fgets(line, fd);
      if (n <= 0) continue;
      key = "";
      n = $sscanf(line, "%s", key);
      if (key == "R") begin
        n = $sscanf(line, "%s %d %h", key, a, v);
        d = tb_top.dut.arm.dp.rf.rf[a];
        n_expect++;
        if (d !== v) error($sformatf("@expect R%0d = %h nhung DUT = %h", a, v, d));
      end else if (key == "M") begin
        n = $sscanf(line, "%s %h %h", key, a, v);
        d = tb_top.dut.dmem.RAM[a >> 2];
        n_expect++;
        if (d !== v) error($sformatf("@expect MEM[%h] = %h nhung DUT = %h", a, v, d));
      end else if (key == "F") begin
        n = $sscanf(line, "%s %h", key, v);
        d = {28'b0, tb_top.dut.arm.c.cl.Flags};
        n_expect++;
        if (d[3:0] !== v[3:0])
          error($sformatf("@expect FLAGS = %b nhung DUT = %b", v[3:0], d[3:0]));
      end
    end
    $fclose(fd);
  endtask

  task automatic report(input string test, input int cycles, input string why_stop);
    int    fd;
    string verdict, mode;
    if (n_fail == 0 && n_checked > 0) verdict = "PASS";
    else                              verdict = "FAIL";
    $display("");
    $display("==================================================================");
    $display("  TEST %-22s : %s", test, verdict);
    $display("  so lenh da so sanh : %0d   (chu ky: %0d, dung vi: %s)", n_checked, cycles, why_stop);
    $display("  ky vong @expect    : %0d dong", n_expect);
    $display("  so loi             : %0d", n_fail);
    if (n_fail) $display("  loi dau tien       : %s", first_err);
    $display("  log tung lenh      : %s/%s_trace.log", tb_top.outdir, test);
    $display("==================================================================");
    if ($test$plusargs("APPEND")) mode = "a";
    else                          mode = "w";
    fd = $fopen({tb_top.outdir, "/summary.txt"}, mode);
    if (fd != 0) begin
      $fdisplay(fd, "%-4s  %-22s lenh=%-5d expect=%-3d loi=%-4d %s", verdict, test,
                n_checked, n_expect, n_fail, why_stop);
      $fclose(fd);
    end
  endtask

endmodule
