`include "axis_m.v"
`include "axis_s.v"

module axis (
    input clk,
    input resetn,
    input new_data,
    input [7:0] data_in,
    output [7:0] dout,
    output t_last
);
    wire [7:0] m_axis_tdata;
    wire t_valid, t_ready;

    axis_m Master(clk, resetn, new_data, data_in, t_ready, t_valid, m_axis_tdata, t_last);
    axis_s Slave(clk, resetn, t_valid, m_axis_tdata, t_last, t_ready, dout);

endmodule