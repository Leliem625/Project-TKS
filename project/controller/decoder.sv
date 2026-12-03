`timescale 1ns/1ps
module decoder(input  logic [1:0] Op,
               input  logic [5:0] Funct,
               input  logic [3:0] Rd,
               output logic [1:0] FlagW,
               output logic       PCS, RegW, MemW,
               output logic       MemtoReg, ALUSrc,
               output logic [1:0] ImmSrc, RegSrc, ALUControl);

  logic [9:0] controls;
  logic       Branch, ALUOp;
  always_comb
    case (Op)
      2'b00:
        if (Funct[5]) controls = 10'b00_00_1_0_1_0_0_1;
        else          controls = 10'b00_00_0_0_1_0_0_1;
      2'b01:
        if (Funct[0]) controls = 10'b00_01_1_1_1_0_0_0;
        else          controls = 10'b10_01_1_1_0_1_0_0;
      2'b10:          controls = 10'b01_10_1_0_0_0_1_0;
      default:        controls = 10'bx;
    endcase

  assign {RegSrc, ImmSrc, ALUSrc, MemtoReg,
          RegW, MemW, Branch, ALUOp} = controls;

  always_comb
    if (ALUOp) begin
      case (Funct[4:1])
        4'b0100: ALUControl = 2'b00;
        4'b0010: ALUControl = 2'b01;
        4'b0000: ALUControl = 2'b10;
        4'b1100: ALUControl = 2'b11;
        default: ALUControl = 2'bx;
      endcase
      FlagW[1] = Funct[0];
      FlagW[0] = Funct[0] & (ALUControl == 2'b00 | ALUControl == 2'b01);
    end else begin
      ALUControl = 2'b00;
      FlagW      = 2'b00;
    end

  assign PCS = ((Rd == 4'b1111) & RegW) | Branch;

endmodule
