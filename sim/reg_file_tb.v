`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 15.05.2026 12:53:59
// Design Name: 
// Module Name: reg_file_tb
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


module reg_file_tb();

    reg clk, rst, we;
    reg [2:0] rd_addr, rs_addr;
    reg [15:0] wd;
    wire [15:0] rd_data, rs_data;
    
    reg_file dut(
        .clk(clk),
        .rst(rst),
        
        .we(we),
        .rd_addr(rd_addr),
        .wd(wd),
        
        .rs_addr(rs_addr),
        
        .rd_data(rd_data),
        .rs_data(rs_data)
    );
    
    initial clk = 0;
    always #5 clk = ~clk;
    
    task write_reg;
        input [2:0] addr;
        input [15:0] data;
        begin
            @(negedge clk);
            we = 1;
            rd_addr = addr;
            wd = data;
            @(posedge clk);
            #1;
        end
    endtask
    
    task check;
        input [2:0] addr;
        input [15:0] expected;
        input [63:0] test_id;
        begin
            @(negedge clk);
            we = 0;
            rs_addr = addr;
            #1;
            if (rs_data != expected)
                $display("FAIL test %0d: R%0d = 0x%04h, expected 0x%04h",
                          test_id, addr, rs_data, expected);
            else
                $display("PASS test %0d: R%0d = 0x%04h", test_id, addr, rs_data);
        end
    endtask

    initial begin
        rst = 1;
        we = 0;
        rd_addr = 0;
        rs_addr = 0;
        wd =0;
        
        @(posedge clk); #1;
        
        // test 1
        rst = 0;
        @(negedge clk);
        we = 0;
        begin : t1
            integer k;
            for (k = 0; k < 8; k = k + 1) begin
                rs_addr = k[2:0];
                #1;
                if (rs_data !== 16'h0000)
                    $display("FAIL reset: R%0d = 0x%04h (expected 0x0000)", k, rs_data);
            end
            $display("PASS test 1: reset verified");
        end
        
        // test 2
        begin : t2
            integer k;
            for (k = 0; k < 8; k = k + 1)
                write_reg(k[2:0], 16'hA000 + k);
            for (k = 0; k < 8; k = k + 1)
                check(k[2:0], 16'hA000 + k, 2);
        end
        
        // test 3
        @(negedge clk);
        we      = 1;
        rd_addr = 3'd4;
        rs_addr = 3'd4;          // read same addr being written
        wd      = 16'hBEEF;
        #1;
        if (rs_data === 16'hBEEF)
            $display("PASS test 3: write-first forwarding rd_addr=rs_addr");
        else
            $display("FAIL test 3: forwarding expected 0xBEEF, got 0x%04h", rs_data);
        @(posedge clk); #1;
        we = 0;
 
        // test 4
        write_reg(3'd2, 16'h1234);   // set R2 = 0x1234
        @(negedge clk);
        we      = 0;                 // disable write
        rd_addr = 3'd2;
        wd      = 16'hDEAD;          // this should be ignored
        @(posedge clk); #1;
        check(3'd2, 16'h1234, 4);    // R2 must still be 0x1234
 
        $display("--- simulation complete ---");
        $finish;
    end
    
endmodule
