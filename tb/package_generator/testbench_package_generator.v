`timescale 1ns/1ps

module testbench_package_generator();

    reg CLOCK_50, pulse, reset, conveyor_free, run_enable;
    wire package_type, package_status;

    packageGenerator dut(
        CLOCK_50, pulse, reset, conveyor_free,
        run_enable, package_type, package_status
    );

    always #10 CLOCK_50 = ~CLOCK_50;

    initial begin
        CLOCK_50 = 0;
        pulse = 0;
        reset = 1;
        conveyor_free = 1;
        run_enable = 0;

        #20;
        reset = 0;

        // Test 1: System stopped
        // package_status should stay 0 even with pulses.
        repeat (5) begin
            pulse = 1;
            #20;
            pulse = 0;
            #20;
        end

        // Test 2: Run enabled, but no movement pulse
        // package_status should stay 0.
        run_enable = 1;
        #100;

        // Test 3: Random package generation
        // Some pulses insert packages; others insert empty slots.
        repeat (40) begin
            pulse = 1;
            #20;
            pulse = 0;
            #60;
        end

        // Test 4: Conveyor unavailable
        // package_status should stay 0.
        conveyor_free = 0;

        repeat (5) begin
            pulse = 1;
            #20;
            pulse = 0;
            #60;
        end

        // Test 5: Conveyor available again
        conveyor_free = 1;

        repeat (40) begin
            pulse = 1;
            #20;
            pulse = 0;
            #60;
        end

        // Test 6: Pause system
        // package_status should stay 0.
        run_enable = 0;

        repeat (5) begin
            pulse = 1;
            #20;
            pulse = 0;
            #60;
        end

        // Test 7: Reset while run and pulse are enabled
        // Reset must prevent package generation.
        run_enable = 1;
        reset = 1;
        pulse = 1;
        #40;

        pulse = 0;
        reset = 0;
        #20;

        // Test 8: Resume after reset
        repeat (40) begin
            pulse = 1;
            #20;
            pulse = 0;
            #60;
        end

        $stop;
    end

endmodule
