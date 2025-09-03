module axi_lite_top (
    input  wire clk,
    input  wire resetn,
    input  wire start,
    input  wire rw,  // 0=read, 1=write
    input  wire [3:0] addr,
    input  wire [31:0] wdata,
    output wire [31:0] rdata,
    output wire done
);

    // Wires between master and slave
    wire [3:0]  awaddr;
    wire        awvalid, awready;
    wire [31:0] wdata_m;
    wire [3:0]  wstrb;
    wire        wvalid, wready;
    wire [1:0]  bresp;
    wire        bvalid, bready;
    wire [3:0]  araddr;
    wire        arvalid, arready;
    wire [31:0] rdata_s;
    wire [1:0]  rresp;
    wire        rvalid, rready;

    axi_lite_master AXI_Lite_M (
        .clk(clk), .resetn(resetn), .start(start), .rw(rw), .addr(addr), .wdata(wdata),
        .rdata(rdata), .done(done),
        .M_AXI_AWADDR(awaddr), .M_AXI_AWVALID(awvalid), .M_AXI_AWREADY(awready),
        .M_AXI_WDATA(wdata_m), .M_AXI_WSTRB(wstrb), .M_AXI_WVALID(wvalid), .M_AXI_WREADY(wready),
        .M_AXI_BRESP(bresp), .M_AXI_BVALID(bvalid), .M_AXI_BREADY(bready),
        .M_AXI_ARADDR(araddr), .M_AXI_ARVALID(arvalid), .M_AXI_ARREADY(arready),
        .M_AXI_RDATA(rdata_s), .M_AXI_RRESP(rresp), .M_AXI_RVALID(rvalid), .M_AXI_RREADY(rready)
    );

    axi_lite_slave AXI_Lite_S (
        .clk(clk), .resetn(resetn),
        .S_AXI_AWADDR(awaddr), .S_AXI_AWVALID(awvalid), .S_AXI_AWREADY(awready),
        .S_AXI_WDATA(wdata_m), .S_AXI_WSTRB(wstrb), .S_AXI_WVALID(wvalid), .S_AXI_WREADY(wready),
        .S_AXI_BRESP(bresp), .S_AXI_BVALID(bvalid), .S_AXI_BREADY(bready),
        .S_AXI_ARADDR(araddr), .S_AXI_ARVALID(arvalid), .S_AXI_ARREADY(arready),
        .S_AXI_RDATA(rdata_s), .S_AXI_RRESP(rresp), .S_AXI_RVALID(rvalid), .S_AXI_RREADY(rready)
    );

endmodule