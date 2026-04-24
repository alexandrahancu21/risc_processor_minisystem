//Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
//Copyright 2022-2023 Advanced Micro Devices, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2023.1 (win64) Build 3865809 Sun May  7 15:05:29 MDT 2023
//Date        : Wed Apr 22 19:39:53 2026
//Host        : DESKTOP-82R06SS running 64-bit major release  (build 9200)
//Command     : generate_target memctrl_wrapper.bd
//Design      : memctrl_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module memctrl_wrapper
   (clk,
    rst,
    rx_0,
    tx_0);
  input clk;
  input rst;
  input rx_0;
  output tx_0;

  wire clk;
  wire rst;
  wire rx_0;
  wire tx_0;

  memctrl memctrl_i
       (.clk(clk),
        .rst(rst),
        .rx_0(rx_0),
        .tx_0(tx_0));
endmodule
