`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 19.05.2026 11:54:26
// Design Name: 
// Module Name: alu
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
OP
00 - ADD
01 - SUB
10 - MUL
11 - DIV
*/

module alu(
    input wire clk,
    input wire rst,
    
    input wire [1:0] op,
    input wire [15:0] a,
    input wire [15:0] b,
    
    output reg [15:0] result,
    output reg [15:0] mul_hi, // upper 16 bits of multiplication
    output reg [15:0] div_rem, // remainder of division
    
    output reg flag_z, // zero flag
    output reg flag_c, // carry flag
    output reg flag_v, // overflow flag
    output reg flag_n // negative flag
);
    localparam OP_ADD = 2'b00;
    localparam OP_SUB = 2'b01;
    localparam OP_MUL = 2'b10;
    localparam OP_DIV = 2'b11;
    
    reg [16:0] add_sub_res; // 17 bit to store carry
    reg [31:0] mul_full; // 32 bit multiplication result
    
    // next outputs
    reg [15:0] next_result;
    reg [15:0] next_mul_hi;
    reg [15:0] next_div_rem;
    reg next_z, next_c, next_v, next_n;
    
    // combinational part
    always @(*) begin
        add_sub_res = 17'b0;
        mul_full = 32'b0;
        next_result = 16'h0000;
        next_mul_hi = 16'h0000;
        next_c = 1'b0;
        next_v = 1'b0;
        
        case (op)
            OP_ADD: begin
                add_sub_res = {1'b0, a} + {1'b0, b};
                next_result = add_sub_res[15:0];
                next_c = add_sub_res[16];
                next_v = (~a[15] & ~b[15] & next_result[15]) |
                        (a[15] & b[15] & ~next_result[15]);
            end 
            
            OP_SUB: begin
                add_sub_res = {1'b0, a} - {1'b0, b};
                next_result = add_sub_res[15:0];
                next_c = add_sub_res[16];
                next_v = (~a[15] & b[15] & next_result[15]) |
                        (a[15] & ~b[15] & ~next_result[15]);
            end
            
            OP_MUL: begin
                mul_full = a * b;
                next_result = mul_full[15:0];
                next_mul_hi = mul_full[31:16];
                next_c = 1'b0;
                next_v = 1'b0;
            end
            
            OP_DIV: begin
                if (b == 16'h0000) begin // division by zero
                    next_result = 16'hFFFF;
                    next_div_rem = 16'h0000;
                end else begin
                    next_result = a / b;
                    next_div_rem = a % b;
                end
                next_c = 1'b0;
                next_v = 1'b0;
            end
        endcase
        
        next_z = (next_result == 16'h0000);
        next_n = next_result[15];
    end
    
    always @(posedge clk) begin
        if (rst) begin
            result <= 16'h0000;
            mul_hi <= 16'h0000;
            div_rem <= 16'h0000;
            flag_z <= 1'b0;
            flag_c <= 1'b0;
            flag_v <= 1'b0;
            flag_n <= 1'b0;
        end else begin
            result <= next_result;
            mul_hi <= next_mul_hi;
            div_rem <= next_div_rem;
            flag_z <= next_z;
            flag_c <= next_c;
            flag_v <= next_v;
            flag_n <= next_n;
        end
    end
endmodule
