`timescale 1ns/1ps
module reference_model;

  import tb_pkg::*;

  logic [31:0] imem [0:IMEM_WORDS-1];
  logic [31:0] dmem [0:DMEM_WORDS-1];
  logic [31:0] R    [0:14];
  logic [31:0] pc;
  logic [3:0]  nzcv;
  int          n_steps = 0;

  task automatic load(input string test);
    string path;
    int    fd;
    for (int i = 0; i < IMEM_WORDS; i++) imem[i] = 32'h0;
    for (int i = 0; i < DMEM_WORDS; i++) dmem[i] = 32'h0;
    for (int i = 0; i < 15; i++)         R[i]    = 32'hx;
    $readmemh({tb_top.tdir, test, "/program.hex"}, imem);
    path = {tb_top.tdir, test, "/data.hex"};
    fd = $fopen(path, "r");
    if (fd != 0) begin
      $fclose(fd);
      $readmemh(path, dmem);
    end
    reset_state();
  endtask

  task automatic reset_state();
    pc   = 32'h0;
    nzcv = 4'b0000;
  endtask

  task automatic reset_cycle_effect();
    cpu_tr_t t;
    t = compute(32'h0, 4'b0000);
    if (t.reg_we) R[t.rd] = t.wd;
    if (t.mem_we && (t.mem_addr >> 2) < DMEM_WORDS) dmem[t.mem_addr >> 2] = t.mem_wdata;
  endtask

  function automatic logic [31:0] rd_reg(input logic [3:0] n, input logic [31:0] cur_pc);
    if (n == 4'd15) return cur_pc + 32'd8;
    return R[n];
  endfunction

  function automatic logic [31:0] mem_read(input logic [31:0] addr);
    if ((addr >> 2) < DMEM_WORDS) return dmem[addr >> 2];
    return 32'hx;
  endfunction

  function automatic logic [31:0] ror32(input logic [31:0] v, input int n);
    n = n % 32;
    if (n == 0) return v;
    return (v >> n) | (v << (32 - n));
  endfunction

  function automatic logic cond_holds(input logic [3:0] cond, input logic [3:0] f);
    logic N, Z, C, V;
    {N, Z, C, V} = f;
    case (cond)
      4'h0: return Z;
      4'h1: return !Z;
      4'h2: return C;
      4'h3: return !C;
      4'h4: return N;
      4'h5: return !N;
      4'h6: return V;
      4'h7: return !V;
      4'h8: return C && !Z;
      4'h9: return !C || Z;
      4'hA: return N == V;
      4'hB: return N != V;
      4'hC: return !Z && (N == V);
      4'hD: return Z || (N != V);
      4'hE: return 1'b1;
      default: return 1'b0;
    endcase
  endfunction

  function automatic cpu_tr_t compute(input logic [31:0] cur_pc, input logic [3:0] cur_f);
    cpu_tr_t     t;
    logic [31:0] i, a, b, res, addr;
    logic [32:0] wide;
    logic        c_out, v_out, sh_c, write_rd;
    logic [4:0]  shamt;
    longint      sa, sb, sr;

    t           = '0;
    i           = ((cur_pc >> 2) < IMEM_WORDS) ? imem[cur_pc >> 2] : 32'hx;
    t.pc        = cur_pc;
    t.instr     = i;
    t.flags     = cur_f;
    t.flags_new = cur_f;
    t.pc_next   = cur_pc + 32'd4;
    t.kind      = classify(i);
    t.supported = 1'b1;
    t.rd        = i[15:12];

    if (^i === 1'bx || i[31:28] == 4'b1111) begin
      t.supported = 1'b0;
      return t;
    end
    t.cond_pass = cond_holds(i[31:28], cur_f);

    case (i[27:26])
      2'b00: begin
        if (t.kind == K_OTHER) begin t.supported = 1'b0; return t; end
        a = rd_reg(i[19:16], cur_pc);
        if (i[25]) begin
          b    = ror32({24'b0, i[7:0]}, 2 * i[11:8]);
          sh_c = (i[11:8] == 4'b0) ? cur_f[1] : b[31];
        end else begin
          if (i[4]) begin t.supported = 1'b0; return t; end
          b     = rd_reg(i[3:0], cur_pc);
          shamt = i[11:7];
          sh_c  = cur_f[1];
          case (i[6:5])
            2'b00: if (shamt != 0) begin sh_c = b[32 - shamt]; b = b << shamt; end
            2'b01: if (shamt == 0) begin sh_c = b[31]; b = 32'b0; end
                   else            begin sh_c = b[shamt - 1]; b = b >> shamt; end
            2'b10: if (shamt == 0) begin sh_c = b[31]; b = {32{b[31]}}; end
                   else            begin sh_c = b[shamt - 1]; b = $signed(b) >>> shamt; end
            2'b11: if (shamt == 0) begin sh_c = b[0]; b = {cur_f[1], b[31:1]}; end
                   else            begin sh_c = b[shamt - 1]; b = ror32(b, shamt); end
          endcase
        end
        t.op_a = a;
        t.op_b = b;
        sa = $signed(a);
        sb = $signed(b);
        c_out = cur_f[1];
        v_out = cur_f[0];
        write_rd = 1'b1;
        case (t.kind)
          K_ADD: begin
            wide  = {1'b0, a} + {1'b0, b};
            res   = wide[31:0];
            c_out = wide[32];
            sr    = sa + sb;
            v_out = (sr > 64'sd2147483647) || (sr < -64'sd2147483648);
          end
          K_SUB, K_CMP: begin
            res   = a - b;
            c_out = (a >= b);
            sr    = sa - sb;
            v_out = (sr > 64'sd2147483647) || (sr < -64'sd2147483648);
            write_rd = (t.kind == K_SUB);
          end
          K_AND: begin res = a & b; c_out = sh_c; end
          K_ORR: begin res = a | b; c_out = sh_c; end
          default: res = 32'hx;
        endcase
        t.alu_nzcv = {res[31], res == 32'b0, c_out, v_out};
        if (!t.cond_pass) return t;
        if (i[20]) begin
          if (i[15:12] == 4'd15 && write_rd) begin t.supported = 1'b0; return t; end
          t.flags_new = t.alu_nzcv;
        end
        if (write_rd) begin
          if (i[15:12] == 4'd15) t.pc_next = res;
          else begin t.reg_we = 1'b1; t.wd = res; end
        end
      end

      2'b01: begin
        if (i[25] || !i[24] || i[21] || i[22]) begin t.supported = 1'b0; return t; end
        a    = rd_reg(i[19:16], cur_pc);
        b    = {20'b0, i[11:0]};
        addr = i[23] ? a + b : a - b;
        t.op_a = a;
        t.op_b = b;
        if (!t.cond_pass) return t;
        if (i[20]) begin
          t.mem_rdata = mem_read(addr);
          if (i[15:12] == 4'd15) t.pc_next = t.mem_rdata;
          else begin t.reg_we = 1'b1; t.wd = t.mem_rdata; end
        end else begin
          t.mem_we    = 1'b1;
          t.mem_addr  = addr;
          t.mem_wdata = rd_reg(i[15:12], cur_pc);
        end
      end

      2'b10: begin
        if (!i[25]) begin t.supported = 1'b0; return t; end
        if (!t.cond_pass) return t;
        t.pc_next = cur_pc + 32'd8 + {{6{i[23]}}, i[23:0], 2'b00};
        if (i[24]) begin
          t.reg_we = 1'b1;
          t.rd     = 4'd14;
          t.wd     = cur_pc + 32'd4;
        end
      end

      default: t.supported = 1'b0;
    endcase
    return t;
  endfunction

  task automatic step(output cpu_tr_t exp);
    exp = compute(pc, nzcv);
    if (exp.reg_we) R[exp.rd] = exp.wd;
    if (exp.mem_we && (exp.mem_addr >> 2) < DMEM_WORDS) dmem[exp.mem_addr >> 2] = exp.mem_wdata;
    nzcv = exp.flags_new;
    pc   = exp.pc_next;
    n_steps++;
  endtask

endmodule
