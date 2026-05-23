`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: siddharth tripathy
// 
// Create Date: 15.05.2026 12:38:44
// Design Name: 
// Module Name: reg_file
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

// 8 registers

module reg_file (
    input wire clk,
    input wire rst,
 
    // Write port
    input wire we,
    input wire [2:0] rd_addr,   // destination / read-A address
    input wire [15:0] wd,        // write data
 
    // Read port B
    input wire [2:0] rs_addr,   // source register address
 
    // Read outputs (combinational, with write-first forwarding)
    output wire [15:0] rd_data,
    output wire [15:0] rs_data
);

    reg [15:0] regs [0:7];        // R0 - R7
 
    integer i;
 
    // synchronus write
    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 8; i = i + 1)
                regs[i] <= 16'h0000;
        end else if (we) begin
            regs[rd_addr] <= wd;
        end
    end
 
    // combinational read
    assign rd_data = (we && (rd_addr == rd_addr)) ? wd : regs[rd_addr];
    assign rs_data = (we && (rs_addr == rd_addr)) ? wd : regs[rs_addr];
 
endmodule