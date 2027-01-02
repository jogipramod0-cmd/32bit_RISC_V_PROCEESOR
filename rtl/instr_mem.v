
module instruction_memory (
    input [7:0] word_address,
    output [31:0] instruction
);

reg [31:0] mem [0:255];

integer i;

initial begin
    for (i = 0; i < 256; i = i + 1)
        mem[i] = 32'h00000013;
end

assign instruction = mem[word_address];

endmodule
