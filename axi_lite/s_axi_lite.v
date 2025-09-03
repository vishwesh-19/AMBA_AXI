module axi_lite_slave #(
    parameter ADDR_WIDTH = 4,
    parameter DATA_WIDTH = 32
)(
    input  wire                   clk,
    input  wire                   resetn,

    // Write Address
    input  wire [ADDR_WIDTH-1:0]  S_AXI_AWADDR,
    input  wire                   S_AXI_AWVALID,
    output reg                    S_AXI_AWREADY,

    // Write Data
    input  wire [DATA_WIDTH-1:0]  S_AXI_WDATA,
    input  wire [3:0]             S_AXI_WSTRB,
    input  wire                   S_AXI_WVALID,
    output reg                    S_AXI_WREADY,

    // Write Response
    output reg [1:0]              S_AXI_BRESP,
    output reg                    S_AXI_BVALID,
    input  wire                   S_AXI_BREADY,

    // Read Address
    input  wire [ADDR_WIDTH-1:0]  S_AXI_ARADDR,
    input  wire                   S_AXI_ARVALID,
    output reg                    S_AXI_ARREADY,

    // Read Data
    output reg [DATA_WIDTH-1:0]   S_AXI_RDATA,
    output reg [1:0]              S_AXI_RRESP,
    output reg                    S_AXI_RVALID,
    input  wire                   S_AXI_RREADY
);

    reg [DATA_WIDTH-1:0] mem [0:(1<<ADDR_WIDTH)-1];

    // Write transaction
    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            S_AXI_AWREADY <= 0; S_AXI_WREADY <= 0;
            S_AXI_BVALID <= 0; S_AXI_BRESP <= 2'b00;
        end else begin
            if (S_AXI_AWVALID && !S_AXI_AWREADY)
                S_AXI_AWREADY <= 1;
            else
                S_AXI_AWREADY <= 0;

            if (S_AXI_WVALID && !S_AXI_WREADY) begin
                mem[S_AXI_AWADDR] <= S_AXI_WDATA; // write
                S_AXI_WREADY <= 1;
                S_AXI_BVALID <= 1;
                S_AXI_BRESP <= 2'b00;
            end else begin
                S_AXI_WREADY <= 0;
                if (S_AXI_BREADY) S_AXI_BVALID <= 0;
            end
        end
    end

    // Read transaction
    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            S_AXI_ARREADY <= 0; S_AXI_RVALID <= 0;
            S_AXI_RDATA <= 0; S_AXI_RRESP <= 2'b00;
        end else begin
            if (S_AXI_ARVALID && !S_AXI_ARREADY) begin
                S_AXI_ARREADY <= 1;
                S_AXI_RDATA <= mem[S_AXI_ARADDR]; // read
                S_AXI_RVALID <= 1;
                S_AXI_RRESP <= 2'b00;
            end else begin
                S_AXI_ARREADY <= 0;
                if (S_AXI_RREADY) S_AXI_RVALID <= 0;
            end
        end
    end
endmodule