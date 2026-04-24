`timescale 1ns / 1ps
module test;

logic clk;
logic rst;
logic rx_0;
logic tx_0;

memctrl_wrapper dut (
    .clk(clk),
    .rst(rst),
    .rx_0(rx_0),
    .tx_0(tx_0)
);

initial begin
    clk = 0;
    forever #5 clk = ~clk; // 100 MHz clock
end

// 100 MHz clock = 10ns per clock
// time per bit (9600 baud) = 104166 ns
localparam CLKS_PER_BIT = 10417;

// task to send a serial byte on the rx wire
task send_uart_byte(input logic [7:0] data);
    integer i;
    begin
        // start bit (rx => 0)
        rx_0 = 0;
        repeat(CLKS_PER_BIT) @(posedge clk);
        for (i = 0; i < 8; i = i + 1) begin
            rx_0 = data[i];
            repeat(CLKS_PER_BIT) @(posedge clk);
        end

        // stop bit (rx => 1)
        rx_0 = 1;
        repeat(CLKS_PER_BIT) @(posedge clk);
        
        // small break between bytes
        repeat(CLKS_PER_BIT * 2) @(posedge clk);
    end
endtask

initial begin
    
    rst = 0;
    rx_0 = 1; // idle for UART
    #100;
    rst = 1; // release system from reset
    #100;

    $display("Start simulation");

    // reset processor
    $display("[pc] -> sending 0x01 (reset)");
    send_uart_byte(8'h01);
    repeat(CLKS_PER_BIT * 10) @(posedge clk);

    // load a small program into bram (address 0, 2 words)
    $display("[pc] -> sending write (2 words at address 0x00000000)");
    send_uart_byte(8'h04); // write command
    send_uart_byte(8'h00); send_uart_byte(8'h00); send_uart_byte(8'h00); send_uart_byte(8'h00); // address = 0
    send_uart_byte(8'h00); send_uart_byte(8'h00); send_uart_byte(8'h00); send_uart_byte(8'h02); // length = 2
    
    // word 1 
    send_uart_byte(8'h11); send_uart_byte(8'h22); send_uart_byte(8'h33); send_uart_byte(8'h44);
    // word 2
    send_uart_byte(8'hAA); send_uart_byte(8'hBB); send_uart_byte(8'hCC); send_uart_byte(8'hDD);
    repeat(CLKS_PER_BIT * 20) @(posedge clk);

    // start the processor
    $display("[pc] -> sending 0x02 (start processor)");
    send_uart_byte(8'h02);
    
    // let the processor run freely for a while
    $display("Processor is running and executing instructions");
    repeat(CLKS_PER_BIT * 100) @(posedge clk); 

    // stop the processor
    $display("[pc] -> sending 0x03 (stop processor)");
    send_uart_byte(8'h03);
    repeat(CLKS_PER_BIT * 10) @(posedge clk);

    // read memory contents
    $display("[pc] -> sending read (reading back the 2 words from address 0)");
    send_uart_byte(8'h05); // read command
    send_uart_byte(8'h00); send_uart_byte(8'h00); send_uart_byte(8'h00); send_uart_byte(8'h00); // address = 0
    send_uart_byte(8'h00); send_uart_byte(8'h00); send_uart_byte(8'h00); send_uart_byte(8'h02); // length = 2

    // wait for the controller to fetch data from bram and send it back over uart
    repeat(CLKS_PER_BIT * 150) @(posedge clk);
    
    $display("Simulation finished successfully!");
    $finish;
end
endmodule