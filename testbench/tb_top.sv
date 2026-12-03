`timescale 1ns/1ps
module tb_top;

  import tb_pkg::*;

  logic        clk, reset;
  logic [31:0] WriteData, DataAdr;
  logic        MemWrite;

  top dut(clk, reset, WriteData, DataAdr, MemWrite);

  driver          u_drv (.clk(clk), .reset(reset));
  monitor         u_mon (.clk(clk), .reset(reset),
                         .PC(dut.PC), .Instr(dut.Instr),
                         .RegWrite(dut.arm.RegWrite), .Result(dut.arm.dp.Result),
                         .MemWrite(dut.MemWrite), .DataAdr(dut.DataAdr),
                         .WriteData(dut.WriteData), .ReadData(dut.ReadData),
                         .PCNext(dut.arm.dp.PCNext), .Flags(dut.arm.c.cl.Flags));
  reference_model u_ref ();
  scoreboard      u_sb  ();
  coverage        u_cov ();

  string   test_name;
  string   outdir;
  string   tdir;
  string   why_stop;
  cpu_tr_t dut_tr, exp_tr;
  int      n_instr, cycles;
  bit      verbose, did_reset;

  task automatic find_tests_dir();
    string cand [0:3];
    int    fd;
    cand[0] = "testbench/tests/";
    cand[1] = "../../../../testbench/tests/";
    cand[2] = "../testbench/tests/";
    cand[3] = "tests/";
    tdir = cand[0];
    for (int k = 0; k < 4; k++) begin
      fd = $fopen({cand[k], test_name, "/program.hex"}, "r");
      if (fd != 0) begin
        $fclose(fd);
        tdir = cand[k];
        break;
      end
    end
  endtask

  task automatic check_outdir();
    int fd;
    fd = $fopen({outdir, "/summary.txt"}, "a");
    if (fd == 0) outdir = ".";
    else $fclose(fd);
  endtask

  task automatic do_reset(input int n);
    u_drv.assert_reset();
    u_ref.reset_state();
    repeat (n) begin
      @(posedge clk);
      u_ref.reset_cycle_effect();
    end
    #1 u_drv.release_reset();
  endtask

  initial begin
    if (!$value$plusargs("TEST=%s", test_name)) test_name = "test_add_sub";
    if (!$value$plusargs("OUTDIR=%s", outdir)) outdir = "results";
    if (!$value$plusargs("TESTDIR=%s", tdir)) find_tests_dir();
    check_outdir();
    verbose = $test$plusargs("VERBOSE");
    if ($test$plusargs("VCD")) begin
      $dumpfile({outdir, "/", test_name, ".vcd"});
      $dumpvars(0, tb_top);
    end
    $display("\n================ TEST: %s ================", test_name);

    #1;
    u_drv.load_program(test_name);
    u_ref.load(test_name);
    u_mon.open_log(test_name);

    do_reset(2);

    n_instr  = 0;
    cycles   = 0;
    why_stop = "";
    did_reset = 0;
    forever begin
      @(negedge clk);
      cycles++;
      u_mon.sample(dut_tr);
      u_ref.step(exp_tr);
      u_sb.compare(dut_tr, exp_tr);
      u_cov.sample(exp_tr);
      n_instr++;
      if (verbose)
        $display("%5d  PC=%h  %h  %-30s  %s", n_instr, dut_tr.pc, dut_tr.instr,
                 disasm(dut_tr.instr), flags_str(dut_tr.flags));

      if (dut_tr.instr === HALT_INSTR && exp_tr.instr === HALT_INSTR) begin
        why_stop = "gap lenh done: B done";
        break;
      end
      if (cycles >= u_drv.max_cycles) begin
        why_stop = "HET THOI GIAN (MAX_CYCLES)";
        u_sb.error($sformatf("chay qua %0d chu ky ma chua gap 'done: B done'", u_drv.max_cycles));
        break;
      end
      if (u_sb.n_fail > 50) begin
        why_stop = "qua nhieu loi";
        break;
      end
      if (!did_reset && n_instr == u_drv.reset_at) begin
        @(posedge clk);
        #1;
        u_mon.note($sformatf("RESET giua chung sau %0d lenh, giu %0d chu ky",
                             n_instr, u_drv.reset_cycles));
        $display("[TB] reset giua chung sau %0d lenh", n_instr);
        do_reset(u_drv.reset_cycles);
        u_cov.sample_reset_mid_run();
        did_reset = 1;
      end
    end

    @(posedge clk); #1;
    u_sb.check_final();
    u_sb.check_expect(test_name);
    u_sb.report(test_name, cycles, why_stop);
    u_cov.report(test_name);
    u_mon.close_log();

`ifdef __ICARUS__
    $finish;
`elsif VERILATOR
    $finish;
`else
    $stop;
`endif
  end

endmodule
