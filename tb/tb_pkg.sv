`timescale 1ns/1ps
package tb_pkg;

  parameter logic [31:0] HALT_INSTR = 32'hEAFFFFFE;
  parameter int          MAX_CYCLES = 5000;
  parameter int          IMEM_WORDS = 64;
  parameter int          DMEM_WORDS = 64;

  localparam logic [3:0] K_AND   = 4'd0,
                         K_SUB   = 4'd1,
                         K_ADD   = 4'd2,
                         K_ORR   = 4'd3,
                         K_CMP   = 4'd4,
                         K_LDR   = 4'd5,
                         K_STR   = 4'd6,
                         K_B     = 4'd7,
                         K_BL    = 4'd8,
                         K_OTHER = 4'd15;

  typedef struct packed {
    logic [31:0] pc;
    logic [31:0] instr;
    logic [3:0]  flags;
    logic        reg_we;
    logic [3:0]  rd;
    logic [31:0] wd;
    logic        mem_we;
    logic [31:0] mem_addr;
    logic [31:0] mem_wdata;
    logic [31:0] pc_next;
    logic        supported;
    logic [3:0]  kind;
    logic        cond_pass;
    logic [31:0] op_a, op_b;
    logic [3:0]  alu_nzcv;
    logic [3:0]  flags_new;
    logic [31:0] mem_rdata;
  } cpu_tr_t;

  function automatic logic [3:0] classify(input logic [31:0] i);
    logic [3:0] k;
    k = K_OTHER;
    case (i[27:26])
      2'b00: case (i[24:21])
               4'b0000: k = K_AND;
               4'b0010: k = K_SUB;
               4'b0100: k = K_ADD;
               4'b1100: k = K_ORR;
               4'b1010: k = i[20] ? K_CMP : K_OTHER;
               default: k = K_OTHER;
             endcase
      2'b01: k = i[20] ? K_LDR : K_STR;
      2'b10: k = i[24] ? K_BL : K_B;
      default: k = K_OTHER;
    endcase
    return k;
  endfunction

  function automatic string kind_name(input logic [3:0] k);
    case (k)
      K_AND: return "AND";  K_SUB: return "SUB";  K_ADD: return "ADD";
      K_ORR: return "ORR";  K_CMP: return "CMP";  K_LDR: return "LDR";
      K_STR: return "STR";  K_B:   return "B";    K_BL:  return "BL";
      default: return "???";
    endcase
  endfunction

  function automatic string cond_name(input logic [3:0] c);
    case (c)
      4'd0: return "EQ";  4'd1: return "NE";  4'd2: return "CS";  4'd3: return "CC";
      4'd4: return "MI";  4'd5: return "PL";  4'd6: return "VS";  4'd7: return "VC";
      4'd8: return "HI";  4'd9: return "LS";  4'd10: return "GE"; 4'd11: return "LT";
      4'd12: return "GT"; 4'd13: return "LE"; 4'd14: return "";   default: return "NV";
    endcase
  endfunction

  function automatic string flags_str(input logic [3:0] f);
    string s;
    s = "----";
    if (f[3]) s[0] = "N";
    if (f[2]) s[1] = "Z";
    if (f[1]) s[2] = "C";
    if (f[0]) s[3] = "V";
    if (^f === 1'bx) s = "xxxx";
    return s;
  endfunction

  function automatic string disasm(input logic [31:0] i);
    logic [3:0]  k;
    string       c, src2, sfx, sgn, sh;
    logic [31:0] imm, off;
    k = classify(i);
    c = cond_name(i[31:28]);
    if (^i === 1'bx) return "xxxxxxxx (lenh X)";
    case (k)
      K_AND, K_SUB, K_ADD, K_ORR, K_CMP: begin
        if (i[25]) begin
          imm  = {24'b0, i[7:0]};
          imm  = (imm >> (2 * i[11:8])) | (imm << (32 - 2 * i[11:8]));
          src2 = $sformatf("#%0d", imm);
        end else if (i[11:4] == 8'b0)
          src2 = $sformatf("R%0d", i[3:0]);
        else begin
          case (i[6:5])
            2'b00:   sh = "LSL";
            2'b01:   sh = "LSR";
            2'b10:   sh = "ASR";
            default: sh = "ROR";
          endcase
          src2 = $sformatf("R%0d, %s #%0d", i[3:0], sh, i[11:7]);
        end
        if (k == K_CMP)
          return $sformatf("CMP%s R%0d, %s", c, i[19:16], src2);
        sfx = "";
        if (i[20]) sfx = "S";
        return $sformatf("%s%s%s R%0d, R%0d, %s", kind_name(k), c, sfx,
                         i[15:12], i[19:16], src2);
      end
      K_LDR, K_STR: begin
        sgn = "";
        if (!i[23]) sgn = "-";
        return $sformatf("%s%s R%0d, [R%0d, #%s%0d]", kind_name(k), c, i[15:12], i[19:16],
                         sgn, i[11:0]);
      end
      K_B, K_BL: begin
        off = {{6{i[23]}}, i[23:0], 2'b00};
        sgn = "+";
        if (off[31]) begin sgn = "-"; off = -off; end
        return $sformatf("%s%s PC+8%s%0d", kind_name(k), c, sgn, off);
      end
      default: return $sformatf("??? %h", i);
    endcase
  endfunction

endpackage
