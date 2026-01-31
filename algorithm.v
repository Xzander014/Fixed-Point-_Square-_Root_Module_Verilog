module fixed_sqrt #(
    parameter WIDTH = 32  // Width of input (must be even, e.g., 32, 16, 8)
)(
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire                 start,
    input  wire [WIDTH-1:0]     data_in,  // The number we want the Root of
    
    output reg  [WIDTH/2-1:0]   root_out, // The result
    output reg                  done      // High when finished
);

    // --- Internal Signals ---
    
    // 'remainder' holds the working value. 
    // It needs 2 extra bits: 1 for sign, 1 for arithmetic overflow handling.
    reg [WIDTH+1:0] remainder;
    
    // 'root' holds the result as we build it bit-by-bit.
    reg [WIDTH/2-1:0] root;
    
    // 'count' keeps track of how many loop iterations we have done.
    reg [$clog2(WIDTH/2):0] count;
    
    // State Machine States
    localparam IDLE   = 2'b00;
    localparam CALC   = 2'b01;
    localparam FINISH = 2'b10;
    
    reg [1:0] state;

    // --- Main Logic ---

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            // Reset everything to 0
            state    <= IDLE;
            root_out <= 0;
            done     <= 0;
            remainder<= 0;
            root     <= 0;
            count    <= 0;
        end else begin
            case (state)
            
                // STATE 1: WAITING
                IDLE: begin
                    done <= 0;
                    if (start) begin
                        // Load the input. 
                        // We place data_in in the middle. 
                        // The MSB (top bit) is 0 for the sign.
                        // The LSB (bottom bit) is 0 to align with the algorithm shifts.
                        remainder <= {1'b0, data_in, 1'b0}; 
                        root      <= 0;
                        count     <= 0;
                        state     <= CALC;
                    end
                end

                // STATE 2: CALCULATING (The Math)
                CALC: begin
                    if (count == WIDTH/2) begin
                        // We have calculated all bits
                        state <= FINISH;
                    end else begin
                        count <= count + 1;
                        
                        // ALGORITHM EXPLANATION:
                        // The algorithm looks at the Sign Bit of the remainder (MSB).
                        // If Remainder is POSITIVE (MSB is 0):
                        //    1. Shift Remainder Left 2
                        //    2. Subtract (4*root + 1)
                        //    3. Shift Root Left, insert '1'
                        
                        // If Remainder is NEGATIVE (MSB is 1):
                        //    1. Shift Remainder Left 2
                        //    2. Add (4*root + 3)
                        //    3. Shift Root Left, insert '0'

                        if (remainder[WIDTH+1] == 1'b0) begin 
                            // Case: Positive Remainder -> Subtract
                            remainder <= {remainder[WIDTH-1:0], 2'b00} - {root, 1'b0, 2'b01};
                            root      <= {root[WIDTH/2-2:0], 1'b1}; 
                        end else begin
                            // Case: Negative Remainder -> Add (Restore)
                            remainder <= {remainder[WIDTH-1:0], 2'b00} + {root, 1'b0, 2'b11};
                            root      <= {root[WIDTH/2-2:0], 1'b0};
                        end
                    end
                end

                // STATE 3: OUTPUT
                FINISH: begin
                    root_out <= root;
                    done     <= 1;
                    state    <= IDLE;
                end
                
            endcase
        end
    end

endmodule