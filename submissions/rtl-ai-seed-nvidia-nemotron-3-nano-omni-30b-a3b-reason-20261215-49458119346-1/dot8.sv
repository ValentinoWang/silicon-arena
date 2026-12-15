module dot8 (
    input wire [63:0] a,
    input wire [63:0] b,
    output reg signed [31:0] result
);
    integer i;
    reg signed [7:0] lhs, rhs;
    reg signed [15:0] product;
    reg signed [31:0] acc;
    always @* begin
        acc = 0;
        for (i = 0; i < 8; i = i + 1) begin
            lhs = a[i*8 +: 8];
            rhs = b[i*8 +: 8];
            product = lhs * rhs;
            acc = acc + product;
        end
        result = acc;
    end
endmodule
