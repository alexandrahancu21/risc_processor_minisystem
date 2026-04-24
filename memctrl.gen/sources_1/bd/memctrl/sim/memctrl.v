//Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
//Copyright 2022-2023 Advanced Micro Devices, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2023.1 (win64) Build 3865809 Sun May  7 15:05:29 MDT 2023
//Date        : Wed Apr 22 19:39:53 2026
//Host        : DESKTOP-82R06SS running 64-bit major release  (build 9200)
//Command     : generate_target memctrl.bd
//Design      : memctrl
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CORE_GENERATION_INFO = "memctrl,IP_Integrator,{x_ipVendor=xilinx.com,x_ipLibrary=BlockDiagram,x_ipName=memctrl,x_ipVersion=1.00.a,x_ipLanguage=VERILOG,numBlks=4,numReposBlks=4,numNonXlnxBlks=0,numHierBlks=0,maxHierDepth=0,numSysgenBlks=0,numHlsBlks=0,numHdlrefBlks=2,numPkgbdBlks=0,bdsource=USER,synth_mode=OOC_per_IP}" *) (* HW_HANDOFF = "memctrl.hwdef" *) 
module memctrl
   (clk,
    rst,
    rx_0,
    tx_0);
  (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 CLK.CLK CLK" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME CLK.CLK, ASSOCIATED_RESET rst, CLK_DOMAIN memctrl_clk, FREQ_HZ 100000000, FREQ_TOLERANCE_HZ 0, INSERT_VIP 0, PHASE 0.0" *) input clk;
  (* X_INTERFACE_INFO = "xilinx.com:signal:reset:1.0 RST.RST RST" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME RST.RST, INSERT_VIP 0, POLARITY ACTIVE_LOW" *) input rst;
  input rx_0;
  output tx_0;

  wire [3:0]MemCtrl_ARADDR;
  wire MemCtrl_ARVALID;
  wire [3:0]MemCtrl_AWADDR;
  wire MemCtrl_AWVALID;
  wire MemCtrl_BREADY;
  wire MemCtrl_RREADY;
  wire [31:0]MemCtrl_WDATA;
  wire MemCtrl_WVALID;
  wire [9:0]MemCtrl_bram_addr;
  wire [31:0]MemCtrl_bram_din;
  wire MemCtrl_bram_en;
  wire [3:0]MemCtrl_bram_we;
  wire [15:0]MemCtrl_risc_instruction;
  wire MemCtrl_risc_reset;
  wire MemCtrl_risc_start;
  wire MemCtrl_risc_stop;
  wire UART_drv_s_axi_arready;
  wire UART_drv_s_axi_awready;
  wire [1:0]UART_drv_s_axi_bresp;
  wire UART_drv_s_axi_bvalid;
  wire [31:0]UART_drv_s_axi_rdata;
  wire UART_drv_s_axi_rvalid;
  wire UART_drv_s_axi_wready;
  wire UART_drv_tx;
  wire [31:0]blk_mem_gen_0_douta;
  wire [31:0]blk_mem_gen_0_doutb;
  wire clk_1;
  wire rst_1;
  wire rx_0_1;
  wire [9:0]seq_core_0_address;
  wire [31:0]seq_core_0_data_out;
  wire [9:0]seq_core_0_pc;
  wire [3:0]seq_core_0_write;

  assign clk_1 = clk;
  assign rst_1 = rst;
  assign rx_0_1 = rx_0;
  assign tx_0 = UART_drv_tx;
  memctrl_MemCtrl_0_0 MemCtrl
       (.ARADDR(MemCtrl_ARADDR),
        .ARREADY(UART_drv_s_axi_arready),
        .ARVALID(MemCtrl_ARVALID),
        .AWADDR(MemCtrl_AWADDR),
        .AWREADY(UART_drv_s_axi_awready),
        .AWVALID(MemCtrl_AWVALID),
        .BREADY(MemCtrl_BREADY),
        .BRESP(UART_drv_s_axi_bresp),
        .BVALID(UART_drv_s_axi_bvalid),
        .RDATA(UART_drv_s_axi_rdata),
        .RREADY(MemCtrl_RREADY),
        .RVALID(UART_drv_s_axi_rvalid),
        .WDATA(MemCtrl_WDATA),
        .WREADY(UART_drv_s_axi_wready),
        .WVALID(MemCtrl_WVALID),
        .bram_addr(MemCtrl_bram_addr),
        .bram_din(MemCtrl_bram_din),
        .bram_dout(blk_mem_gen_0_douta),
        .bram_en(MemCtrl_bram_en),
        .bram_we(MemCtrl_bram_we),
        .clk(clk_1),
        .risc_instruction(MemCtrl_risc_instruction),
        .risc_pc(seq_core_0_pc),
        .risc_reset(MemCtrl_risc_reset),
        .risc_start(MemCtrl_risc_start),
        .risc_stop(MemCtrl_risc_stop),
        .rst(rst_1));
  memctrl_axi_uartlite_0_0 UART_drv
       (.rx(rx_0_1),
        .s_axi_aclk(clk_1),
        .s_axi_araddr(MemCtrl_ARADDR),
        .s_axi_aresetn(rst_1),
        .s_axi_arready(UART_drv_s_axi_arready),
        .s_axi_arvalid(MemCtrl_ARVALID),
        .s_axi_awaddr(MemCtrl_AWADDR),
        .s_axi_awready(UART_drv_s_axi_awready),
        .s_axi_awvalid(MemCtrl_AWVALID),
        .s_axi_bready(MemCtrl_BREADY),
        .s_axi_bresp(UART_drv_s_axi_bresp),
        .s_axi_bvalid(UART_drv_s_axi_bvalid),
        .s_axi_rdata(UART_drv_s_axi_rdata),
        .s_axi_rready(MemCtrl_RREADY),
        .s_axi_rvalid(UART_drv_s_axi_rvalid),
        .s_axi_wdata(MemCtrl_WDATA),
        .s_axi_wready(UART_drv_s_axi_wready),
        .s_axi_wstrb({1'b1,1'b1,1'b1,1'b1}),
        .s_axi_wvalid(MemCtrl_WVALID),
        .tx(UART_drv_tx));
  memctrl_blk_mem_gen_0_1 blk_mem_gen_0
       (.addra(MemCtrl_bram_addr),
        .addrb(seq_core_0_address),
        .clka(clk_1),
        .clkb(clk_1),
        .dina(MemCtrl_bram_din),
        .dinb(seq_core_0_data_out),
        .douta(blk_mem_gen_0_douta),
        .doutb(blk_mem_gen_0_doutb),
        .ena(MemCtrl_bram_en),
        .wea(MemCtrl_bram_we),
        .web(seq_core_0_write));
  memctrl_seq_core_0_0 seq_core_0
       (.address(seq_core_0_address),
        .clk(clk_1),
        .data_in(blk_mem_gen_0_doutb),
        .data_out(seq_core_0_data_out),
        .ext_reset(MemCtrl_risc_reset),
        .ext_start(MemCtrl_risc_start),
        .ext_stop(MemCtrl_risc_stop),
        .instruction(MemCtrl_risc_instruction),
        .pc(seq_core_0_pc),
        .rst(rst_1),
        .write(seq_core_0_write));
endmodule
