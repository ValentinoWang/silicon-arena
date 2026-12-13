module dot8 (
    input wire [63:0] a,
    input wire [63:0] b,
    output reg [31:0] result
);
    integer i;
    reg signed [7:0] sa, sb;
    reg signed [15:0] sp;
    reg signed [18:0] acc;

    always @* begin
        acc = 19'sd0;
        for (i = 0; i < 8; i = i + 1) begin
            sa = $signed(a[i*8 +: 8]);
            sb = $signed(b[i*8 +: 8]);
            sp = sa * sb;
            acc = acc + $signed(sp);
        end
        result = $signed(acc);
    end
endmodule
