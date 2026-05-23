`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.05.2026 21:29:24
// Design Name: 
// Module Name: decoder_tb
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


module decoder_tb;
 
    // ── DUT signals ───────────────────────────────────────────
    reg  [15:0] ir;
    wire [1:0]  alu_op;
    wire        alu_src, reg_write, mem_read, mem_write, mem_to_reg, invalid;
    wire [2:0]  rd, rs;
    wire [15:0] imm;
 
    // ── Instantiate DUT ───────────────────────────────────────
    decoder dut (
        .ir        (ir),
        .alu_op    (alu_op),
        .alu_src   (alu_src),
        .reg_write (reg_write),
        .rd        (rd),
        .rs        (rs),
        .imm       (imm),
        .mem_read  (mem_read),
        .mem_write (mem_write),
        .mem_to_reg(mem_to_reg),
        .invalid   (invalid)
    );
 
    // ── Counters ──────────────────────────────────────────────
    integer pass_count = 0;
    integer fail_count = 0;
 
    // ── Helper: build instruction word ───────────────────────
    //  encode(opcode, rd, rs, imm) → 16-bit IR
    function [15:0] encode;
        input [5:0] opc;
        input [2:0] f_rd, f_rs;
        input [3:0] f_imm;
        begin
            encode = {opc, f_rd, f_rs, f_imm};
        end
    endfunction
 
    // ── Check task ────────────────────────────────────────────
    task check_signals;
        input [1:0]  e_alu_op;
        input        e_alu_src, e_reg_write;
        input        e_mem_read, e_mem_write, e_mem_to_reg;
        input        e_invalid;
        input [2:0]  e_rd, e_rs;
        input [15:0] e_imm;
        input [127:0] label;
        reg failed;
        begin
            #1; failed = 0;
 
            if (alu_op    !== e_alu_op)    begin $display("FAIL [%s] alu_op:     got %b, exp %b",    label, alu_op,    e_alu_op);    failed=1; end
            if (alu_src   !== e_alu_src)   begin $display("FAIL [%s] alu_src:    got %b, exp %b",    label, alu_src,   e_alu_src);   failed=1; end
            if (reg_write !== e_reg_write) begin $display("FAIL [%s] reg_write:  got %b, exp %b",    label, reg_write, e_reg_write); failed=1; end
            if (mem_read  !== e_mem_read)  begin $display("FAIL [%s] mem_read:   got %b, exp %b",    label, mem_read,  e_mem_read);  failed=1; end
            if (mem_write !== e_mem_write) begin $display("FAIL [%s] mem_write:  got %b, exp %b",    label, mem_write, e_mem_write); failed=1; end
            if (mem_to_reg!==e_mem_to_reg) begin $display("FAIL [%s] mem_to_reg: got %b, exp %b",    label, mem_to_reg,e_mem_to_reg);failed=1; end
            if (invalid   !== e_invalid)   begin $display("FAIL [%s] invalid:    got %b, exp %b",    label, invalid,   e_invalid);   failed=1; end
            if (rd        !== e_rd)        begin $display("FAIL [%s] rd:         got %0d, exp %0d",  label, rd,        e_rd);        failed=1; end
            if (rs        !== e_rs)        begin $display("FAIL [%s] rs:         got %0d, exp %0d",  label, rs,        e_rs);        failed=1; end
            if (imm       !== e_imm)       begin $display("FAIL [%s] imm:        got 0x%04h, exp 0x%04h", label, imm, e_imm);       failed=1; end
 
            if (!failed) begin
                $display("PASS [%s]", label);
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
            end
        end
    endtask
 
    // ── Stimulus ──────────────────────────────────────────────
    //  encode(opc, rd, rs, imm)
    //  check(alu_op, alu_src, reg_write, mem_r, mem_w, mem2reg, invalid, rd, rs, imm, label)
 
    initial begin
 
        // ADD R2, R3  →  opcode=0x00, rd=2, rs=3, imm=0
        ir = encode(6'h00, 3'd2, 3'd3, 4'd0);
        check_signals(2'b00, 0,1, 0,0,0, 0, 3'd2,3'd3,16'h0000, "ADD R2,R3");
 
        // SUB R5, R1  →  opcode=0x01, rd=5, rs=1
        ir = encode(6'h01, 3'd5, 3'd1, 4'd0);
        check_signals(2'b01, 0,1, 0,0,0, 0, 3'd5,3'd1,16'h0000, "SUB R5,R1");
 
        // MUL R0, R7
        ir = encode(6'h02, 3'd0, 3'd7, 4'd0);
        check_signals(2'b10, 0,1, 0,0,0, 0, 3'd0,3'd7,16'h0000, "MUL R0,R7");
 
        // DIV R4, R2
        ir = encode(6'h03, 3'd4, 3'd2, 4'd0);
        check_signals(2'b11, 0,1, 0,0,0, 0, 3'd4,3'd2,16'h0000, "DIV R4,R2");
 
        // LDI R1, #9  →  alu_src=1, imm=9
        ir = encode(6'h04, 3'd1, 3'd0, 4'd9);
        check_signals(2'b00, 1,1, 0,0,0, 0, 3'd1,3'd0,16'h0009, "LDI R1,#9");
 
        // MOV R3, R6
        ir = encode(6'h05, 3'd3, 3'd6, 4'd0);
        check_signals(2'b00, 0,1, 0,0,0, 0, 3'd3,3'd6,16'h0000, "MOV R3,R6");
 
        // LD R2, [R4]  →  mem_read=1, mem_to_reg=1, reg_write=1
        ir = encode(6'h06, 3'd2, 3'd4, 4'd0);
        check_signals(2'b00, 0,1, 1,0,1, 0, 3'd2,3'd4,16'h0000, "LD R2,[R4]");
 
        // ST [R1], R5  →  mem_write=1, reg_write=0
        ir = encode(6'h07, 3'd1, 3'd5, 4'd0);
        check_signals(2'b00, 0,0, 0,1,0, 0, 3'd1,3'd5,16'h0000, "ST [R1],R5");
 
        // NOP
        ir = encode(6'h08, 3'd0, 3'd0, 4'd0);
        check_signals(2'b00, 0,0, 0,0,0, 0, 3'd0,3'd0,16'h0000, "NOP");
 
        // Unknown opcode → invalid=1
        ir = encode(6'h3F, 3'd0, 3'd0, 4'd0);
        check_signals(2'b00, 0,0, 0,0,0, 1, 3'd0,3'd0,16'h0000, "INVALID opcode");
 
        // Immediate field check: LDI R0, #15 (max 4-bit imm)
        ir = encode(6'h04, 3'd0, 3'd0, 4'hF);
        check_signals(2'b00, 1,1, 0,0,0, 0, 3'd0,3'd0,16'h000F, "LDI R0,#15");
 
        $display("--- %0d passed, %0d failed ---", pass_count, fail_count);
        $finish;
    end
 
endmodule




