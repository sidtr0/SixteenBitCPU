`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.05.2026 19:51:49
// Design Name: 
// Module Name: alu_tb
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


module alu_tb();
    reg clk, rst;
    reg [1:0] op;
    reg [15:0] a, b;
    wire [15:0] result, mul_hi, div_rem;
    wire flag_z, flag_c, flag_v, flag_n;

    alu dut(
        .clk(clk),
        .rst(rst),
        
        .op(op),
        .a(a),
        .b(b),
        
        .result(result),
        .mul_hi(mul_hi),
        .div_rem(div_rem),
        
        .flag_z(flag_z),
        .flag_c(flag_c),
        .flag_v(flag_v),
        .flag_n(flag_n)
    );
    
    initial clk = 0;
    always #5 clk = ~clk;
    
    integer pass_count = 0;
    integer fail_count = 0;
    
    task run_check;
        input [1:0] t_op;
        input [15:0] t_a, t_b;
        
        input [15:0] exp_result;
        input [15:0] exp_hi;
        
        input exp_z, exp_c, exp_v, exp_n;
        input [127:0] label;
        begin
            @(negedge clk);
            op = t_op;
            a = t_a;
            b = t_b;
            @(posedge clk); #1;
            
            if (result !== exp_result) begin
                $display("FAIL [%s] result:  got 0x%04h, exp 0x%04h", label, result,  exp_result);
                fail_count = fail_count + 1;
            end else if (t_op == 2'b10 && mul_hi !== exp_hi) begin
                $display("FAIL [%s] mul_hi:  got 0x%04h, exp 0x%04h", label, mul_hi,  exp_hi);
                fail_count = fail_count + 1;
            end else if (t_op == 2'b11 && div_rem !== exp_hi) begin
                $display("FAIL [%s] div_rem: got 0x%04h, exp 0x%04h", label, div_rem, exp_hi);
                fail_count = fail_count + 1;
            end else if ({flag_z, flag_c, flag_v, flag_n} !== {exp_z, exp_c, exp_v, exp_n}) begin
                $display("FAIL [%s] flags: ZCVN got %b%b%b%b, exp %b%b%b%b",
                          label, flag_z,flag_c,flag_v,flag_n, exp_z,exp_c,exp_v,exp_n);
                fail_count = fail_count + 1;
            end else begin
                $display("PASS [%s]", label);
                pass_count = pass_count + 1;
            end
        end
    endtask;

    initial begin
        rst = 1; op = 0; a = 0; b = 0;
        @(posedge clk); #1;
        rst = 0;
        
        // add
        run_check(2'b00, 16'd5, 16'd4, 16'd9, 16'h0, 0, 0, 0, 0, "ADD basic");
        run_check(2'b00, 16'hFFFF, 16'h0001, 16'd0, 16'h0, 1, 1, 0, 0, "ADD carry");
        run_check(2'b00, 16'h7FFF, 16'h0001, 16'h8000, 16'h0, 0, 0, 1, 1, "ADD signed overflow");
        run_check(2'b00, 16'd0, 16'd0, 16'd0, 16'h0, 1, 0, 0, 0, "ADD zero");
        
        // sub
        run_check(2'b01, 16'd5, 16'd4, 16'd1, 16'h0, 0, 0, 0, 0, "SUB basic");
        run_check(2'b01, 16'h0000, 16'h0001, 16'hFFFF, 16'h0, 0, 1, 0, 1, "SUB borrow");
        run_check(2'b01, 16'h8000, 16'h0001, 16'h7FFF, 16'h0, 0, 0, 1, 0, "SUB signed overflow");
        run_check(2'b01, 16'd3, 16'd3, 16'd0, 16'h0, 1, 0, 0, 0, "SUB zero");
        
        // mul
        run_check(2'b10, 16'd5, 16'd3, 16'd15, 16'h0, 0, 0, 0, 0, "MUL basic");
        run_check(2'b10, 16'h0100, 16'h0100, 16'h0000, 16'h0001, 1, 0, 0, 0, "MUL hi");
        run_check(2'b10, 16'h0100, 16'h0000, 16'h0000, 16'h0000, 1, 0, 0, 0, "MUL by zero");
        
        // div
        run_check(2'b11, 16'd15, 16'd4, 16'd3, 16'd3, 0, 0, 0, 0, "DIV basic");
        run_check(2'b11, 16'd15, 16'd3, 16'd5, 16'd0, 0, 0, 0, 0, "DIV rem zero");
        run_check(2'b11, 16'd42, 16'd0, 16'hFFFF, 16'h0, 0, 0, 0, 1, "DIV by zero");
        
        // neg flag
        run_check(2'b00, 16'hFFFF, 16'd0, 16'hFFFF, 16'h0, 0, 0, 0, 1, "NEG flag");
        
        $display("--- %0d passed, %0d failed ---", pass_count, fail_count);
        $finish;
    end
    
    initial begin
        $dumpfile("alu_tb.vcd");
        $dumpvars(0, alu_tb);
    end

endmodule
