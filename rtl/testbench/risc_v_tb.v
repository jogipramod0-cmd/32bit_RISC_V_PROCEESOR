
`timescale 1ns/1ps

module tb_riscv_simple;

    reg clk;
    reg reset;

    wire [31:0] instruction;
    wire [31:0] pc;
    wire [31:0] alu_result;
    wire [31:0] rdata;

    riscv_top dut (
        .clk(clk),
        .reset(reset)
    );

    // Clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Reset
    initial begin
        reset = 1;
        #20 reset = 0;
        #200 $finish;
    end

    // Waveform signals
    assign instruction = dut.instruction;
    assign pc = dut.pc;
    assign alu_result = dut.alu_result;
    assign rdata = dut.memory_data;

    initial begin
        $dumpfile("riscv_simple.vcd");
        $dumpvars(0, tb_riscv_simple);
    end

endmodule
