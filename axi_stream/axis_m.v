module axis_m(
    input  wire        clk,
    input  wire        resetn,
    input  wire        new_data,
    input  wire [7:0]  data_in,
    input  wire        m_axis_tready,
    output reg         m_axis_tvalid,
    output reg  [7:0]  m_axis_tdata,
    output reg         m_axis_tlast
);

    localparam IDLE =0, TX=1; 
    reg state, next;
    reg [1:0] byte_count;  // To count 4 bytes (0 to 3)

    always @(posedge clk) begin
        if(~resetn)
            state <= IDLE;
        else
            state <= next;
    end

    always @(*) begin
        case(state)
            IDLE: next = (new_data)? TX:IDLE;
            TX  : begin
                if(m_axis_tready) begin
                    next = (byte_count==2'd3)? IDLE:TX;
                end
                else
                    next = TX;
            end
        endcase
    end

    always @(posedge clk) begin
        case (state)
            IDLE: begin
                m_axis_tvalid <= 0;
                m_axis_tlast <= 0;
                byte_count <= 0;
            end
            TX: begin
                m_axis_tvalid <= 1;
                if (m_axis_tready) begin
                    m_axis_tdata <= data_in;
                    byte_count <= byte_count + 1;
                end
                m_axis_tlast <= (byte_count==2'd3)? 1'b1:1'b0;
                    // If m_axis_tready is LOW, tdata holds previous value, tvalid remains HIGH
            end
        endcase
    end
    

endmodule
