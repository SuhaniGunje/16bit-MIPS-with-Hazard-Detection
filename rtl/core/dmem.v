// Simple synchronous data memory — 4KB
module dmem (
    input  wire        clk,
    input  wire        en,
    input  wire        we,
    input  wire [1:0]  byte_en,
    input  wire [15:0] addr,
    input  wire [15:0] wdata,
    output reg  [15:0] rdata
);
    reg [7:0] mem [0:4095];
    integer i;
    initial begin
        for (i = 0; i < 4096; i = i + 1) mem[i] = 8'h00;
    end
    wire [11:0] waddr = addr[11:0];
    always @(posedge clk) begin
        if (en) begin
            if (we) begin
                if (byte_en[0]) mem[waddr]   <= wdata[7:0];
                if (byte_en[1]) mem[waddr+1] <= wdata[15:8];
            end
            rdata <= {mem[waddr+1], mem[waddr]};
        end
    end
endmodule
