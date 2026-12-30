module riscv_top (
    input clk,
    input reset,
    output [31:0] debug_pc,
    output [31:0] debug_instruction
);

localparam ALU_ADD  = 4'b0000;
localparam ALU_SUB  = 4'b0001;
localparam ALU_AND  = 4'b0010;
localparam ALU_OR   = 4'b0011;
localparam ALU_XOR  = 4'b0100;
localparam ALU_SLT  = 4'b0101;
localparam ALU_SLTU = 4'b0110;
localparam ALU_SLL  = 4'b0111;
localparam ALU_SRL  = 4'b1000;
localparam ALU_SRA  = 4'b1001;

wire [31:0] pc;
wire [31:0] next_pc;
wire [31:0] instruction;
wire [31:0] immediate;

wire [31:0] rs1_data;
wire [31:0] rs2_data;
wire [31:0] alu_a;
wire [31:0] alu_b;
wire [31:0] alu_result;
wire [31:0] memory_data;
wire [31:0] writeback_data;

wire [6:0] opcode;
wire [2:0] funct3;
wire [6:0] funct7;

wire [4:0] rd;
wire [4:0] rs1;
wire [4:0] rs2;

reg reg_write;
reg mem_write;
reg [3:0] alu_control;
reg branch;
reg jump;
reg jalr;
reg [1:0] result_src;
reg [31:0] pc_target;
reg branch_taken;

assign debug_pc = pc;
assign debug_instruction = instruction;

assign opcode = instruction[6:0];
assign rd = instruction[11:7];
assign funct3 = instruction[14:12];
assign rs1 = instruction[19:15];
assign rs2 = instruction[24:20];
assign funct7 = instruction[31:25];

program_counter pc_unit (
    .clk(clk),
    .reset(reset),
    .next_pc(next_pc),
    .pc(pc)
);

instruction_memory imem (
    .word_address(pc[9:2]),
    .instruction(instruction)
);

register_file rf (
    .clk(clk),
    .reg_write(reg_write),
    .read_addr1(rs1),
    .read_addr2(rs2),
    .write_addr(rd),
    .write_data(writeback_data),
    .read_data1(rs1_data),
    .read_data2(rs2_data)
);

immediate_generator immgen (
    .instruction(instruction),
    .immediate(immediate)
);

assign alu_a = (opcode == 7'b0010111) ? pc : rs1_data;

assign alu_b = (opcode == 7'b0110011 ||
                opcode == 7'b1100011) ? rs2_data : immediate;

alu alu_unit (
    .a(alu_a),
    .b(alu_b),
    .alu_control(alu_control),
    .result(alu_result)
);

data_memory dmem (
    .clk(clk),
    .mem_write(mem_write),
    .word_address(alu_result[9:2]),
    .write_data(rs2_data),
    .read_data(memory_data)
);

assign writeback_data =
    (result_src == 2'b00) ? alu_result :
    (result_src == 2'b01) ? memory_data :
    (result_src == 2'b10) ? pc + 32'd4 :
                            immediate;

always @(*) begin
    reg_write = 0;
    mem_write = 0;
    alu_control = ALU_ADD;
    branch = 0;
    jump = 0;
    jalr = 0;
    result_src = 2'b00;
    branch_taken = 0;
    pc_target = pc + 32'd4;

    case (opcode)

        7'b0110011: begin
            reg_write = 1;

            case (funct3)
                3'b000: alu_control =
                    (funct7 == 7'b0100000) ? ALU_SUB : ALU_ADD;
                3'b111: alu_control = ALU_AND;
                3'b110: alu_control = ALU_OR;
                3'b100: alu_control = ALU_XOR;
                3'b010: alu_control = ALU_SLT;
                3'b011: alu_control = ALU_SLTU;
                3'b001: alu_control = ALU_SLL;
                3'b101: alu_control =
                    (funct7 == 7'b0100000) ? ALU_SRA : ALU_SRL;
                default: alu_control = ALU_ADD;
            endcase
        end

        7'b0010011: begin
            reg_write = 1;

            case (funct3)
                3'b000: alu_control = ALU_ADD;
                3'b111: alu_control = ALU_AND;
                3'b110: alu_control = ALU_OR;
                3'b100: alu_control = ALU_XOR;
                3'b010: alu_control = ALU_SLT;
                3'b011: alu_control = ALU_SLTU;
                3'b001: alu_control = ALU_SLL;
                3'b101: alu_control =
                    (funct7 == 7'b0100000) ? ALU_SRA : ALU_SRL;
                default: alu_control = ALU_ADD;
            endcase
        end

        7'b0000011: begin
            reg_write = 1;
            result_src = 2'b01;
            alu_control = ALU_ADD;
        end

        7'b0100011: begin
            mem_write = 1;
            alu_control = ALU_ADD;
        end

        7'b1100011: begin
            branch = 1;
            alu_control = ALU_SUB;

            case (funct3)
                3'b000: branch_taken = (rs1_data == rs2_data);
                3'b001: branch_taken = (rs1_data != rs2_data);
                3'b100: branch_taken = ($signed(rs1_data) < $signed(rs2_data));
                3'b101: branch_taken = ($signed(rs1_data) >= $signed(rs2_data));
                3'b110: branch_taken = (rs1_data < rs2_data);
                3'b111: branch_taken = (rs1_data >= rs2_data);
                default: branch_taken = 0;
            endcase
        end

        7'b1101111: begin
            reg_write = 1;
            jump = 1;
            result_src = 2'b10;
        end

        7'b1100111: begin
            reg_write = 1;
            jump = 1;
            jalr = 1;
            result_src = 2'b10;
        end

        7'b0110111: begin
            reg_write = 1;
            result_src = 2'b11;
        end

        7'b0010111: begin
            reg_write = 1;
            alu_control = ALU_ADD;
        end

        default: begin
            reg_write = 0;
            mem_write = 0;
        end
    endcase

    if (branch && branch_taken)
        pc_target = pc + immediate;

    if (jump && !jalr)
        pc_target = pc + immediate;

    if (jump && jalr)
        pc_target = (rs1_data + immediate) & 32'hFFFFFFFE;
end

assign next_pc = pc_target;

endmodule