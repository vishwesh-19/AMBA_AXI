module axi_lite_master #(
    parameter ADDR_WIDTH = 4,
    parameter DATA_WIDTH = 32
)(
    input  wire                   clk,
    input  wire                   resetn,
    input  wire                   start,     // start transaction
    input  wire                   rw,        // 0=read, 1=write
    input  wire [ADDR_WIDTH-1:0]  addr,
    input  wire [DATA_WIDTH-1:0]  wdata,
    output reg  [DATA_WIDTH-1:0]  rdata,
    output reg                    done,

    // AXI Lite Interface
    output reg  [ADDR_WIDTH-1:0]  M_AXI_AWADDR,
    output reg                    M_AXI_AWVALID,
    input  wire                   M_AXI_AWREADY,

    output reg  [DATA_WIDTH-1:0]  M_AXI_WDATA,
    output reg  [3:0]             M_AXI_WSTRB,
    output reg                    M_AXI_WVALID,
    input  wire                   M_AXI_WREADY,

    input  wire [1:0]             M_AXI_BRESP,
    input  wire                   M_AXI_BVALID,
    output reg                    M_AXI_BREADY,

    output reg  [ADDR_WIDTH-1:0]  M_AXI_ARADDR,
    output reg                    M_AXI_ARVALID,
    input  wire                   M_AXI_ARREADY,

    input  wire [DATA_WIDTH-1:0]  M_AXI_RDATA,
    input  wire [1:0]             M_AXI_RRESP,
    input  wire                   M_AXI_RVALID,
    output reg                    M_AXI_RREADY
);

    localparam [2:0] IDLE=0, WRITE_ADDR=1, WRITE_DATA=2, WRITE_RESP=3, READ_ADDR=4, READ_DATA=5;
    reg [2:0] state, next;

    // State register
    always @(posedge clk or negedge resetn) begin
        if (!resetn) state <= IDLE;
        else state <= next;
    end

    // Next-state logic
    always @(*) begin
        next = state;
        case (state)
            IDLE: if (start && rw) next = WRITE_ADDR;
                  else if (start && !rw) next = READ_ADDR;
            WRITE_ADDR: if (M_AXI_AWREADY) next = WRITE_DATA;
            WRITE_DATA: if (M_AXI_WREADY) next = WRITE_RESP;
            WRITE_RESP: if (M_AXI_BVALID) next = IDLE;
            READ_ADDR:  if (M_AXI_ARREADY) next = READ_DATA;
            READ_DATA:  if (M_AXI_RVALID) next = IDLE;
        endcase
    end

    // Outputs & internal registers
    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            M_AXI_AWVALID <= 0;
            M_AXI_WVALID  <= 0;
            M_AXI_BREADY  <= 0;
            M_AXI_ARVALID <= 0;
            M_AXI_RREADY  <= 0;
            done <= 0;
        end else begin
            done <= 0;
            case (state)
                IDLE: begin
                    M_AXI_AWVALID <= 0;
                    M_AXI_WVALID  <= 0;
                    M_AXI_BREADY  <= 0;
                    M_AXI_ARVALID <= 0;
                    M_AXI_RREADY  <= 0;
                    if (start && rw) begin
                        M_AXI_AWADDR <= addr;
                        M_AXI_AWVALID <= 1;
                    end else if (start && !rw) begin
                        M_AXI_ARADDR <= addr;
                        M_AXI_ARVALID <= 1;
                    end
                end
                WRITE_ADDR: if (M_AXI_AWREADY) begin
                    M_AXI_AWVALID <= 0;
                    M_AXI_WDATA   <= wdata;
                    M_AXI_WSTRB   <= 4'hF;
                    M_AXI_WVALID  <= 1;
                end
                WRITE_DATA: if (M_AXI_WREADY) begin
                    M_AXI_WVALID <= 0;
                    M_AXI_BREADY <= 1;
                end
                WRITE_RESP: if (M_AXI_BVALID) begin
                    M_AXI_BREADY <= 0;
                    done <= 1;
                end
                READ_ADDR: if (M_AXI_ARREADY) begin
                    M_AXI_ARVALID <= 0;
                    M_AXI_RREADY  <= 1;
                end
                READ_DATA: if (M_AXI_RVALID) begin
                    rdata <= M_AXI_RDATA;
                    M_AXI_RREADY <= 0;
                    done <= 1;
                end
            endcase
        end
    end

endmodule
