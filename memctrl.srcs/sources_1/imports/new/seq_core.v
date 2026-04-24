`timescale 1ns / 1ps
`include "macros.vh"
module seq_core(
    // general
    input rst,   // active 0
    input clk,
    
    // external pins for controlling processor
    input ext_reset,
    input ext_start,
    input ext_stop,
    
    // program memory
    output [`A_SIZE-1:0] pc,
    input [15:0] instruction,
    // data memory
    output read,  // active 1
    output [3:0] write, // active 1
    output [`A_SIZE-1:0] address,
    input  [`D_SIZE-1:0] data_in,
    output [`D_SIZE-1:0] data_out
);

// internal registers for outputs
    reg [`A_SIZE-1:0] pc_reg;
    reg [`D_SIZE-1:0] reg_file [0:7];
    
    reg read_reg;
    reg write_reg;
    reg [`A_SIZE-1:0] address_reg;
    reg [`D_SIZE-1:0] data_out_reg;
    
    // commands for processor
    reg run_flag;
    always @(posedge clk or negedge rst) begin
        if(~rst) begin
            run_flag <= 1'b0;
        end else begin
            if(ext_reset)
                run_flag <= 1'b0;
            else if (ext_stop)
                run_flag <= 1'b0;
             else if(ext_start)
                run_flag <= 1'b1;
        end
    end  
      
    assign pc       =   pc_reg;
    assign read     =   read_reg & run_flag;
    assign write    =  (write_reg & run_flag) ? 4'b1111 : 4'b0000;
    assign address  =   address_reg;
    assign data_out =   data_out_reg;
    
    
    wire [6:0] opcode = instruction[15:9];
    wire [2:0] rd     = instruction[8:6];
    wire [2:0] rs1    = instruction[5:3];
    wire [2:0] rs2    = instruction[2:0];
    
    wire [`D_SIZE-1:0] rs1_val = reg_file[rs1];
    wire [`D_SIZE-1:0] rs2_val = reg_file[rs2];
    reg  [`A_SIZE-1:0] pc_next;
    reg                reg_write_enable;
    reg  [`D_SIZE-1:0] reg_write_data;
    integer i;
    
always @(*) begin
    read_reg         = 1'b0;
    write_reg        = 1'b0;
    reg_write_enable = 1'b0;
    reg_write_data   = 32'b0;
    address_reg      = 0;
    data_out_reg     = 0;
    pc_next          = pc_reg + 1;
    case (opcode)
        `NOP: begin
                // do nothing  
            end
        `ADD: begin
                reg_write_data = rs1_val + rs2_val;
                reg_write_enable = 1'b1;
            end
        `SUB: begin
                reg_write_data = rs1_val - rs2_val;
                reg_write_enable = 1'b1;
            end
        `AND: begin
                reg_write_data = rs1_val & rs2_val;
                reg_write_enable = 1'b1;
            end
        `OR: begin
                reg_write_data = rs1_val | rs2_val;
                reg_write_enable = 1'b1;
            end
        `XOR: begin
                reg_write_data = rs1_val ^ rs2_val;
                reg_write_enable = 1'b1;
            end
        `LOAD: begin
            // LOAD rd, rs1 (rd = mem[rs1_val])
                read_reg         = 1'b1;
                address_reg      = rs1_val; // sets read address
                reg_write_data   = data_in; // data comes from memory
                reg_write_enable = 1'b1;
            end
        `STORE: begin
            // STORE rs2, rs1 (mem[rs1_val] = rs2_val)
                write_reg        = 1'b1;
                address_reg      = rs1_val;   // sets write address
                data_out_reg     = rs2_val;   // the data to write comes from 'rs2'
            end
        `JUMP: begin
                pc_next          = rs1_val[`A_SIZE-1:0]; // jump to address from rs1
            end
        `SHIFTRA: begin
            // SHIFTRA rd, rs1, rs2  (rd = rs1 >>> rs2)
            // we use $signed for arithmetic shift
                reg_write_data   = $signed(rs1_val) >>> rs2_val;
                reg_write_enable = 1'b1;
            end
        `HALT: begin
            // stops the processor for not incrementing pc
                pc_next          = pc_reg;
        end
        default: begin
                pc_next          = pc_reg + 1;
        end
     endcase
end
always @(posedge clk or negedge rst) begin
        if (~rst || ext_reset) begin
            // reset
            pc_reg <= 0;
            for (i = 0; i <= 7; i = i + 1) begin
                reg_file[i] <= 0;
            end

        end else if(run_flag) begin
            pc_reg <= pc_next;
            if (reg_write_enable) begin
                reg_file[rd] <= reg_write_data;
            end
        end
    end
endmodule
