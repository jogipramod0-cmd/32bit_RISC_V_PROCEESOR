
module data_memory (
    input clk,
    input mem_write,
    input [7:0] word_address,
    input [31:0] write_data,
    output [31:0] read_data
);

reg [31:0] mem [0:255];

integer i;

initial begin
    for (i = 0; i < 256; i = i + 1)
        mem[i] = 32'd0;
end

always @(posedge clk) begin
    if (mem_write)
        mem[word_address] <= write_data;
end

assign read_data = mem[word_address];

endmodule
