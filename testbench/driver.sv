`timescale 1ns/1ps
module driver(output logic clk,
              output logic reset);

  import tb_pkg::*;

  parameter int CLK_PERIOD = 10;

  int reset_at     = -1;
  int reset_cycles = 1;
  int max_cycles   = MAX_CYCLES;

  initial begin
    clk   = 1'b0;
    reset = 1'b1;
  end
  always #(CLK_PERIOD/2) clk = ~clk;

  task automatic assert_reset();
    reset = 1'b1;
  endtask

  task automatic release_reset();
    reset = 1'b0;
  endtask

  task automatic load_program(input string test);
    string path;
    int    fd;
    for (int i = 0; i < IMEM_WORDS; i++) tb_top.dut.imem.RAM[i] = 32'h0;

    path = {tb_top.tdir, test, "/program.hex"};
    fd = $fopen(path, "r");
    if (fd == 0) begin
      $display("[DRIVER] LOI: khong mo duoc %s  (sai ten test, hoac khong chay tu thu muc goc cua project)", path);
      $finish;
    end
    $fclose(fd);
    $readmemh(path, tb_top.dut.imem.RAM, 0, IMEM_WORDS-1);
    $display("[DRIVER] nap %s", path);

    path = {tb_top.tdir, test, "/data.hex"};
    fd = $fopen(path, "r");
    if (fd == 0) begin
      $display("[DRIVER] LOI: khong mo duoc %s", path);
      $finish;
    end
    $fclose(fd);
    $readmemh(path, tb_top.dut.dmem.RAM, 0, DMEM_WORDS-1);
    $display("[DRIVER] nap %s", path);
    read_config(test);
  endtask

  task automatic read_config(input string test);
    int    fd, a, b, n;
    string line, key;
    fd = $fopen({tb_top.tdir, test, "/expect.txt"}, "r");
    if (fd == 0) return;
    while (!$feof(fd)) begin
      line = "";
      n = $fgets(line, fd);
      if (n <= 0) continue;
      key = "";
      a = 0; b = 1;
      n = $sscanf(line, "%s %d %d", key, a, b);
      if (key == "RESET_AT")   begin reset_at = a; reset_cycles = (n >= 3) ? b : 1; end
      if (key == "MAX_CYCLES") max_cycles = a;
    end
    $fclose(fd);
    if (reset_at >= 0)
      $display("[DRIVER] test co reset giua chung: sau %0d lenh, giu reset %0d chu ky",
               reset_at, reset_cycles);
  endtask

endmodule
