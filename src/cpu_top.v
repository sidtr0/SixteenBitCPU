`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.05.2026 11:35:06
// Design Name: 
// Module Name: cpu_top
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


module cpu_top(
    input wire clk,
    input wire rst,
    
    output wire [15:0] dbg_pc,
    output wire [15:0] dbg_reg,
    input wire [2:0] dbg_reg_sel,
    
    output wire [3:0] dbg_flags,
    output wire dbg_halt
);
    // states
    localparam S_FETCH = 2'b00;
    localparam S_DECODE = 2'b01;
    localparam S_EXECUTE = 2'b10;
    
    reg [1:0] state;
    
    // PC
    reg [15:0] pc;
    
    // IR
    reg [15:0] ir;
    
    // memory : 256 words x 16 bits
    reg [15:0] imem [0:255];
    
    initial begin : i_initializer
        integer k;
        for (k = 0; k < 256; k = k + 1)
            imem[k] = 16'h2000;   // NOP
    end
    
    // data memory : 256 words x 16 bits
    reg [15:0] dmem [0:255];
    
    initial begin  : d_initializer
        integer k;
        for (k = 0; k < 256; k = k + 1)
            dmem[k] = 16'h0000;
    end
    
    reg [15:0] dmem_rdata; // registered read data
    
    wire [1:0] alu_op;
    wire alu_src;
    wire reg_write;
    wire [2:0] dec_rd, dec_rs;
    wire [15:0] dec_imm;
    wire mem_read, mem_write, mem_to_reg, dec_invalid;
    
    decoder u_decoder(
        .ir(ir),
        .alu_op(alu_op),
        .alu_src(alu_src),
        .reg_write(reg_write),
        .rd(dec_rd),
        .rs(dec_rs),
        .imm(dec_imm),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .invalid(dec_invalid)
    );
    
    wire rf_we;
    wire [15:0] rf_rd_data;
    wire [15:0] rf_rs_data;
    
    wire [15:0] alu_result;
    reg [15:0] wb_data;
    
    reg_file u_regfile(
        .clk(clk),
        .rst(rst),
        .we(rf_we),
        .rd_addr(dec_rd),
        .rs_addr(dec_rs),
        .wd(wb_data),
        .rd_data(rf_rd_data),
        .rs_data(rf_rs_data)        
    );
    
    assign dbg_reg = (dbg_reg_sel == dec_rs) ? rf_rs_data : rf_rd_data;
    
    wire [15:0] alu_b = alu_src ? dec_imm : rf_rs_data;
    wire [15:0] alu_a = rf_rd_data;
    
    wire [15:0] alu_mul_hi;
    wire [15:0] alu_div_rem;
    wire flag_z, flag_c, flag_v, flag_n;
    
    assign dbg_flags = {flag_n, flag_v, flag_c, flag_z};
    
    alu u_alu (
        .clk     (clk),
        .rst     (rst),
        .op      (alu_op),
        .a       (alu_a),
        .b       (alu_b),
        .result  (alu_result),
        .mul_hi  (alu_mul_hi),
        .div_rem (alu_div_rem),
        .flag_z  (flag_z),
        .flag_c  (flag_c),
        .flag_v  (flag_v),
        .flag_n  (flag_n)
    );
    
    reg halt;
    assign dbg_halt = halt;
    
endmodule






