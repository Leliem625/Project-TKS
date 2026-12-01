`timescale 1ns/1ps
module monitor(input logic        clk, reset,
               input logic [31:0] PC, Instr,
               input logic        RegWrite,
               input logic [31:0] Result,
               input logic        MemWrite,
               input logic [31:0] DataAdr, WriteData, ReadData,
               input logic [31:0] PCNext,
               input logic [3:0]  Flags);

  import tb_pkg::*;

  int fd = 0;
  int n_sampled = 0;

  task automatic open_log(input string test);
    fd = $fopen({tb_top.outdir, "/", test, "_trace.log"}, "w");
    if (fd == 0)
      $display("[MONITOR] CANH BAO: khong tao duoc %s/%s_trace.log", tb_top.outdir, test);
    else
      $fdisplay(fd, "%6s %-8s %-8s  %-32s %-4s | %-15s | %-24s | %s",
                "lenh", "PC", "Instr", "Hop ngu", "NZCV", "Ghi thanh ghi", "Ghi bo nho", "PCNext");
  endtask

  task automatic sample(output cpu_tr_t tr);
    string sreg, smem;
    tr           = '0;
    tr.pc        = PC;
    tr.instr     = Instr;
    tr.flags     = Flags;
    tr.reg_we    = RegWrite & (Instr[15:12] != 4'd15);
    tr.rd        = Instr[15:12];
    tr.wd        = Result;
    tr.mem_we    = MemWrite;
    tr.mem_addr  = DataAdr;
    tr.mem_wdata = WriteData;
    tr.pc_next   = PCNext;
    tr.mem_rdata = ReadData;
    n_sampled++;
    if (fd != 0) begin
      sreg = "";
      smem = "";
      if (tr.reg_we === 1'b1) sreg = $sformatf("R%0d <= %h", tr.rd, tr.wd);
      if (tr.mem_we === 1'b1) smem = $sformatf("M[%h] <= %h", tr.mem_addr, tr.mem_wdata);
      $fdisplay(fd, "%6d %h %h  %-32s %-4s | %-15s | %-24s | %h",
                n_sampled, tr.pc, tr.instr, disasm(tr.instr), flags_str(tr.flags),
                sreg, smem, tr.pc_next);
    end
  endtask

  task automatic note(input string msg);
    if (fd != 0) $fdisplay(fd, "------ %s", msg);
  endtask

  task automatic close_log();
    if (fd != 0) $fclose(fd);
    fd = 0;
  endtask

endmodule
