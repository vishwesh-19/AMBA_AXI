module axis_s(
    input clk,
    input resetn,
    input s_axi_tvalid,
    input [7:0] s_axis_tdata,
    input s_axi_tlast,

    output s_axis_tready,
    output reg [7:0] s_axis_dout
);
    localparam IDLE  = 0,
               READY = 1;
                    // LAST  = 2;

    reg [1:0] byteCount;
    reg state, next;

    always @(posedge clk) begin
        if (~resetn)
            state <= IDLE;
        else
            state <= next;
        
        if(state == READY)
            s_axis_dout <= s_axis_tdata;
    end

    always @(*) begin
        case (state)
            IDLE   : next = (s_axi_tvalid)? READY : IDLE;
            READY  : begin
                if(s_axi_tvalid & s_axi_tlast)
                    next = IDLE;
                else if(s_axi_tvalid & ~s_axi_tlast)
                    next = READY;
                else
                    next = IDLE;
            end
            default: next = IDLE;
        endcase
    end

    assign s_axis_tready = (state == READY);

endmodule
