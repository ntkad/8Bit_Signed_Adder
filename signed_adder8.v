module signed_adder8 (
    input  wire        clk,          // 100 MHz clock
    input  wire        rst_n,        // active-low async reset
    input  wire [7:0]  input_a,      // signed 8-bit input A
    input  wire [7:0]  input_b,      // signed 8-bit input B
    output reg  [7:0]  adder_out,    // signed 8-bit sum
    output reg         overflow,     // positive overflow
    output reg         underflow     // negative overflow
);

    // Registered inputs
    reg signed [7:0] a_reg;
    reg signed [7:0] b_reg;

    // Combinational signals
    reg signed [8:0] sum_ext;
    reg signed [7:0] sum_comb;
    reg ovf_comb;
    reg unf_comb;
    

    //combinational arithmetic + flag detection
    always @(*) begin
    
        //Function.1: Signed addition using extended width
        sum_ext  = {a_reg[7], a_reg} + {b_reg[7], b_reg};
        sum_comb = sum_ext[7:0];

        //function.2: overflow /underflow detection
        ovf_comb = (~a_reg[7]) & (~b_reg[7]) & (sum_comb[7]); 
        unf_comb = ( a_reg[7]) & ( b_reg[7]) & (~sum_comb[7]);
    end

    // Sequential logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_reg     <= 0;              //-------------------------------------------
            b_reg     <= 0;              
            adder_out <= 0;                 //reset clears everything
            overflow  <= 0;
            underflow <= 0;             //-------------------------------------------
        end else begin
        
            //function.3:register inputs
            a_reg <= input_a;
            b_reg <= input_b;

            //function.4: register outputs
            adder_out <= sum_comb;
            overflow  <= ovf_comb;
            underflow <= unf_comb;
        end
    end

endmodule
