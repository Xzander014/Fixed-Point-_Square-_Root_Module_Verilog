`timescale 1ns / 1ps



module tb_fixed_sqrt;
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_fixed_sqrt);  // use your testbench module name
    end


    // ------------------------------------------------
    // 1. Configuration
    // ------------------------------------------------
    parameter WIDTH = 32;       // 32-bit Input
    parameter Q_IN  = 16;       // Input has 16 fractional bits (Q16.16)
    parameter Q_OUT = Q_IN / 2; // Output will have 8 fractional bits (Q8.8)

    // ------------------------------------------------
    // 2. Signals
    // ------------------------------------------------
    reg clk;
    reg rst_n;
    reg start;
    reg [WIDTH-1:0] data_in;
    
    wire [WIDTH/2-1:0] root_out;
    wire done;

    // ------------------------------------------------
    // 3. Instantiate the Module (DUT)
    // ------------------------------------------------
    fixed_sqrt #(
        .WIDTH(WIDTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .data_in(data_in),
        .root_out(root_out),
        .done(done)
    );

    // ------------------------------------------------
    // 4. Clock Generation (100 MHz)
    // ------------------------------------------------
    initial begin
        clk = 0;
        forever #5 clk = ~clk; 
    end

    // ------------------------------------------------
    // 5. Test Tasks (Helper Functions)
    // ------------------------------------------------
    // This task handles the "start -> wait -> check" flow
    task test_sqrt;
        input [WIDTH-1:0] val_in;
        input real expected_float; 
        begin
            // 1. Apply Input
            data_in = val_in;
            start = 1;
            @(posedge clk); // Hold start for 1 cycle
            start = 0;

            // 2. Wait for completion
            wait(done);
            @(posedge clk);

            // 3. Display Results
            // Note: We divide by 256.0 (2^8) to convert Q8.8 back to readable float
            $display("--------------------------------------------------");
            $display("Input Raw: %h | Input Float: %0.5f", val_in, val_in / 65536.0);
            $display("Root Raw : %h | Root Float : %0.5f", root_out, root_out / 256.0);
            $display("Expected : %0.5f", expected_float);
            
            // Optional: Simple pass/fail check logic could go here
        end
    endtask

    // ------------------------------------------------
    // 6. Main Test Procedure
    // ------------------------------------------------
    initial begin
        // Initialize
        rst_n = 0;
        start = 0;
        data_in = 0;

        // Apply Reset
        #20 rst_n = 1;
        #20;

        $display("STARTING FIXED POINT SQUARE ROOT TESTS");
        $display("Format: Input Q16.16 -> Output Q8.8");

        // TEST CASE 1: Sqrt(4.0)
        // 4.0 in Q16.16 = 4 * 65536 = 262144 (0x00040000)
        test_sqrt(32'h00040000, 2.0);

        // TEST CASE 2: Sqrt(2.0)
        // 2.0 in Q16.16 = 2 * 65536 = 131072 (0x00020000)
        test_sqrt(32'h00020000, 1.41421);

        // TEST CASE 3: Sqrt(0.5)
        // 0.5 in Q16.16 = 0.5 * 65536 = 32768 (0x00008000)
        test_sqrt(32'h00008000, 0.70711);

        // TEST CASE 4: Sqrt(100.0)
        // 100.0 in Q16.16 = 6553600 (0x00640000)
        test_sqrt(32'h00640000, 10.0);
        
        #50;
        $display("ALL TESTS COMPLETE");
        $finish;
    end

endmodule