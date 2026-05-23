`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.05.2026 21:05:15
// Design Name: 
// Module Name: decoder
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

/*
    16-bit instructions
    [15:10] opcode
    [9:7] destination register
    [6:4] source register
    [3:0] immediate
    
    Opcodes
    6'h00 ADD RD, RS    RD <- RD + RS
    6'h01 SUB RD, RS    RD <- RD - RS
    6'h02 MUL RD, RS    RD <- RD * RS (lower bits)
    6'h03 DIV RD, RS    RD <- RD / RS
    6'h04 LDI RD, #imm  RD <- immediate
    6'h05 MOV RD, RS    RD <- RS
    6'h06 LD  RD, [RS]  RD <- MEM[RS]
    6'h07 ST  [RD], RS  MEM[RD] <- RS
    6'h08 NOP           No operation
*/

module decoder(
    input wire [15:0] ir,
    
    output reg [1:0] alu_op,
    output reg alu_src, // 0 = reg, 1 = imm
    
    output reg reg_write,
    output reg [2:0] rd,
    output reg [2:0] rs,
    output reg [15:0] imm,
    
    output reg mem_read,
    output reg mem_write,
    output reg mem_to_reg, // 0 = ALU, 1 = MEM
    
    output reg invalid
);

    localparam OP_ADD = 6'h00;
    localparam OP_SUB = 6'h01;
    localparam OP_MUL = 6'h02;
    localparam OP_DIV = 6'h03;
    localparam OP_LDI = 6'h04;
    localparam OP_MOV = 6'h05;
    localparam OP_LD  = 6'h06;
    localparam OP_ST  = 6'h07;
    localparam OP_NOP = 6'h08;
    
    localparam ALU_ADD = 2'b00;
    localparam ALU_SUB = 2'b01;
    localparam ALU_MUL = 2'b10;
    localparam ALU_DIV = 2'b11;
    
    wire [5:0] opcode = ir[15:10];
    wire [2:0] ir_rd = ir[9:7];
    wire [2:0] ir_rs = ir[6:4];
    wire [3:0] ir_imm = ir[3:0];
    
    always @(*) begin
        // default
        alu_op = ALU_ADD;
        alu_src = 1'b0;
        reg_write = 1'b0;
        rd = ir_rd;
        rs = ir_rs;
        imm = {12'b0, ir_imm};
        mem_read = 1'b0;
        mem_write = 1'b0;
        mem_to_reg = 1'b0;
        invalid = 1'b0;
        
        case (opcode) 
        
            OP_ADD: begin
                alu_op = ALU_ADD;
                reg_write = 1'b1;
            end
            
            OP_SUB: begin
                alu_op = ALU_SUB;
                reg_write = 1'b1;
            end
            
            OP_MUL: begin
                alu_op = ALU_MUL;
                reg_write = 1'b1;
            end
            
            OP_DIV: begin
                alu_op = ALU_DIV;
                reg_write = 1'b1;
            end
            
            OP_LDI: begin
                alu_op = ALU_ADD;
                alu_src = 1'b1;
                reg_write = 1'b1;
            end
            
            OP_MOV: begin
                alu_op = ALU_ADD;
                alu_src = 1'b0;
                reg_write = 1'b1;
            end
            
            OP_LD: begin
                alu_op = ALU_ADD;
                mem_read = 1'b1;
                mem_to_reg = 1'b1;
                reg_write = 1'b1;
            end
            
            OP_ST: begin
                alu_op = ALU_ADD;
                mem_write = 1'b1;
                reg_write = 1'b0;
            end
            
            OP_NOP: begin
                // nothing
            end
            
            default: begin
                invalid = 1'b1;
            end
        endcase
    end

endmodule
