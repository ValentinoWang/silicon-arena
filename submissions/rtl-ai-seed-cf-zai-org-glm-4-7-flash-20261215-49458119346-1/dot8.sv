module dot8 (
    input wire [63:0] a,
    input wire [63:0] b,
    output signed [31:0] result
);
    reg signed [18:0] acc;
    reg signed [7:0] lhs;
    reg signed [7:0] rhs;
    reg signed [15:0] prod;
    integer i;
    always @* begin
        acc = 0;
        for (i = 0; i < 8; i = i + 1) begin
            lhs = a[i * 8 +: 8];
            rhs = b[i * 8 +: 8];
            prod = lhs * rhs;
            acc = acc + {{3{prod[15]}}, prod};
        end
        result = {{14{acc[18]}}, acc};
    end
endmodule
