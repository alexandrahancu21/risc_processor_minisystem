module MemCtrl(
    input  clk,
    input  rst,
    // AXI write
    output reg [3:0]  AWADDR,
    output reg        AWVALID,
    input             AWREADY,
    output reg [31:0] WDATA,
    output reg        WVALID,
    input             WREADY,
    input      [1:0]  BRESP,
    input             BVALID,
    output reg        BREADY,
    // AXI read
    output reg [3:0]  ARADDR,
    output reg        ARVALID,
    input             ARREADY,
    input      [31:0] RDATA,
    input             RVALID,
    output reg        RREADY,
    
    // risc processor's pins
    output reg risc_reset,
    output reg risc_start,
    output reg risc_stop,
    
    input  [9:0]  risc_pc, // get the PC from the processor
    output [15:0] risc_instruction, // give the instruction back to the processor
    
    // interface to BRAM Memory (Port A)
    output        bram_en,   
    output [3:0]  bram_we,   
    output [9:0]  bram_addr, 
    output [31:0] bram_din,  
    input  [31:0] bram_dout  
);

// internal registers of the FSM (for when the MemCtrl controls the BRAM)
reg        fsm_bram_en;
reg [3 :0] fsm_bram_we;
reg [9 :0] fsm_bram_addr;
reg [31:0] fsm_bram_din;

reg [4:0] state;
reg [15:0] byte_count;      // general counter for wagons of 8 bits each
reg [2:0]  word_byte_count; // counter (0-3) to paste a 32-bit word
reg [7:0]  current_cmd;     // current command
reg [31:0] rx_addr;         // assembled address
reg [31:0] rx_length;       // assembled length (how many words?)
reg [31:0] words_left;      // how many words are left to read on write
reg [31:0] rx_data;         // current data word        

// read disassembly
reg        is_reading;
reg [31:0] tx_word_buffer;
reg [2:0]  tx_byte_count;

// flag that tells us if the processor is on
reg        is_running;

always @(posedge clk) begin
    if (!rst) begin
        state      <= 0;
        AWADDR     <= 0; AWVALID <= 0; WDATA <= 0; WVALID <= 0; BREADY <= 0;
        ARADDR     <= 0; ARVALID <= 0; RREADY <= 0;
        risc_reset <= 0; risc_start <= 0; risc_stop <= 0;
        is_running <= 0;
        
        fsm_bram_en   <= 1'b0;
        fsm_bram_we   <= 4'b0000;
        fsm_bram_addr <= 10'd0;
        fsm_bram_din  <= 32'd0;
        
        byte_count <= 0; word_byte_count <= 0; current_cmd <= 0;
        rx_addr <= 0; rx_length <= 0; words_left <= 0; rx_data <= 0;
        is_reading <= 0; tx_word_buffer <= 0; tx_byte_count <= 0;
    end else begin
        case (state)
            // checking if anything had arrived
            0: begin 
                fsm_bram_en <= 1'b0; 
                fsm_bram_we <= 4'b0000; 
                ARADDR  <= 4'h8; // Status Register Address
                ARVALID <= 1'b1;
                RREADY  <= 1'b0;
                state   <= 1;
            end
            
            1: begin 
                if (ARREADY) begin // slave is ready to accept an address
                    ARVALID <= 1'b0; 
                    RREADY  <= 1'b1; 
                    state   <= 2;
                end
            end
            
            2: begin 
                if (RVALID) begin // received the Status
                    RREADY <= 1'b0;
                    if (RDATA[0] == 1'b1) begin 
                        ARADDR  <= 4'h0; // Rx FIFO Address
                        ARVALID <= 1'b1;
                        state   <= 3;
                    end else begin 
                        state <= 0;
                    end
                end
            end
            
            3: begin 
            // we read the data and make the decision
                if (ARREADY) begin 
                    ARVALID <= 1'b0; 
                    RREADY <= 1'b1; 
                    state <= 4;
                end
            end
            
            4: begin 
                if (RVALID) begin
                    RREADY <= 1'b0;
                    
                    if (byte_count == 0) begin
                        case (RDATA[7:0])
                            8'h01: begin risc_reset <= 1; risc_start <= 0; risc_stop <= 0; is_running <= 0; end
                            8'h02: begin risc_reset <= 0; risc_start <= 1; risc_stop <= 0; is_running <= 1; end
                            8'h03: begin risc_reset <= 0; risc_start <= 0; risc_stop <= 1; is_running <= 0; end
                            8'h04, 8'h05: begin 
                                current_cmd <= RDATA[7:0];
                                byte_count  <= 1; // we start to count the address
                                rx_addr <= 0; 
                                rx_length <= 0;
                            end
                        endcase
                    end else if (byte_count >= 1 && byte_count <= 4) begin
                        // wagons 1-4: Address
                        rx_addr <= {rx_addr[23:0], RDATA[7:0]};
                        byte_count <= byte_count + 1;
                    end else if (byte_count >= 5 && byte_count <= 8) begin
                        // wagons 5-8: Length
                        rx_length <= {rx_length[23:0], RDATA[7:0]};
                        if (byte_count == 8) begin 
                            words_left <= {rx_length[23:0], RDATA[7:0]};
                            if (current_cmd == 8'h05) begin
                                is_reading <= 1'b1; 
                                byte_count <= 0; 
                            end else begin
                                word_byte_count <= 0;
                                byte_count <= 9; 
                            end
                        end else begin
                            byte_count <= byte_count + 1;
                        end
                    end else if (byte_count == 9) begin
                        // data for write
                        rx_data <= {rx_data[23:0], RDATA[7:0]};
                        if (word_byte_count == 3) begin
                            fsm_bram_en   <= 1'b1;
                            fsm_bram_we   <= 4'b1111;
                            fsm_bram_addr <= rx_addr[9:0];
                            fsm_bram_din  <= {rx_data[23:0], RDATA[7:0]};
                            
                            $display("-> Write into BRAM at address %h: %h", rx_addr, {rx_data[23:0], RDATA[7:0]});
                            
                            rx_addr <= rx_addr + 1; 
                            word_byte_count <= 0;
                            words_left <= words_left - 1; 
                            
                            if (words_left == 1) byte_count <= 0; 
                        end else begin
                            word_byte_count <= word_byte_count + 1;
                        end
                    end
                    
                    // echo back to the computer
                    AWADDR  <= 4'h4; 
                    WDATA   <= {24'd0, RDATA[7:0]};
                    AWVALID <= 1'b1;
                    WVALID  <= 1'b1;
                    BREADY  <= 1'b0;
                    state   <= 5;
                end
            end
            
            // sending the Echo back
            5: begin 
                fsm_bram_we <= 4'b0000; 
                if (AWREADY) AWVALID <= 1'b0;
                if (WREADY)  WVALID  <= 1'b0;
                if (AWREADY & WREADY)  begin
                    BREADY <= 1'b1; state  <= 6;
                end
            end
            
            6: begin 
                if (BVALID) begin 
                    BREADY <= 1'b0;
                    if (is_reading && byte_count == 0) state <= 7; 
                    else state <= 0;  
                end
            end
            
            7: begin
                fsm_bram_en   <= 1'b1;
                fsm_bram_we   <= 4'b0000; // next will be a read 
                fsm_bram_addr <= rx_addr[9:0];
                state         <= 8;
            end
            
            8: begin state <= 9; end
            
            9: begin
                tx_word_buffer <= bram_dout;
                tx_byte_count  <= 0;
                state          <= 10;
            end
            
            10: begin
                AWADDR  <= 4'h4; 
                WDATA   <= {24'd0, tx_word_buffer[31:24]}; 
                AWVALID <= 1'b1;
                WVALID  <= 1'b1;
                BREADY  <= 1'b0;
                state   <= 11;
            end
            
            11: begin
                if (AWREADY) AWVALID <= 1'b0;
                if (WREADY)  WVALID  <= 1'b0;
                if (AWREADY & WREADY) begin
                    BREADY <= 1'b1; state  <= 12;
                end
            end
            
            12: begin
                if (BVALID) begin
                    BREADY <= 1'b0;
                    tx_word_buffer <= {tx_word_buffer[23:0], 8'h00};
                    tx_byte_count  <= tx_byte_count + 1;
                    
                    if (tx_byte_count == 3) begin
                        words_left <= words_left - 1;
                        rx_addr    <= rx_addr + 1;
                        if (words_left == 1) begin
                            is_reading <= 1'b0; state <= 0;
                        end else state <= 7; 
                    end else state <= 10; 
                end
            end
        endcase
    end
end

// if is_running = 1 (processor is on), we get the PC
// if is_running = 0 (processor is off), we get the orders of FSM
assign bram_en   = is_running ? 1'b1             : fsm_bram_en;
assign bram_we   = is_running ? 4'b0000          : fsm_bram_we; // when running, the processor only reads instructions (does not overwrite)
assign bram_addr = is_running ? risc_pc          : fsm_bram_addr;
assign bram_din  = fsm_bram_din;

// We send back the first 16 bits of BRAM as the instruction requested by the PC
assign risc_instruction = bram_dout[15:0]; 

endmodule