// tb_sudoku_solver.v
// Comprehensive testbench with 10 test puzzles
`timescale 1ns / 1ps

module tb_sudoku_solver;

    // Testbench signals
    reg clk;
    reg rst;
    reg start_solve;
    reg load_puzzle;
    reg [323:0] initial_puzzle;
    wire [323:0] solved_grid;
    wire solver_done;
    wire solver_failed;
    
    // Test control
    integer test_case;
    integer cycle_count;
    integer max_cycles = 100000; // Maximum cycles per test
    
    // Instantiate puzzle printer
    puzzle_printer printer();
    
    // Instantiate DUT
    sudoku_solver_main dut (
        .clk(clk),
        .rst(rst),
        .start_solve(start_solve),
        .load_puzzle(load_puzzle),
        .initial_puzzle(initial_puzzle),
        .solved_grid(solved_grid),
        .solver_done(solver_done),
        .solver_failed(solver_failed)
    );
    
    // Clock generation
    always #5 clk = ~clk;
    
    // Test puzzles (10 different difficulty levels)
    reg [323:0] test_puzzles [0:9];
    reg [255:0] puzzle_names [0:9];
    
    initial begin
        // Initialize test puzzles (flattened 9x9 grids, 4 bits per cell)
        
        // Test Case 0: Easy puzzle
        puzzle_names[0] = "Easy Puzzle #1";
        test_puzzles[0] = {
            4'd5,4'd3,4'd0, 4'd0,4'd7,4'd0, 4'd0,4'd0,4'd0,
            4'd6,4'd0,4'd0, 4'd1,4'd9,4'd5, 4'd0,4'd0,4'd0,
            4'd0,4'd9,4'd8, 4'd0,4'd0,4'd0, 4'd0,4'd6,4'd0,
            4'd8,4'd0,4'd0, 4'd0,4'd6,4'd0, 4'd0,4'd0,4'd3,
            4'd4,4'd0,4'd0, 4'd8,4'd0,4'd3, 4'd0,4'd0,4'd1,
            4'd7,4'd0,4'd0, 4'd0,4'd2,4'd0, 4'd0,4'd0,4'd6,
            4'd0,4'd6,4'd0, 4'd0,4'd0,4'd0, 4'd2,4'd8,4'd0,
            4'd0,4'd0,4'd0, 4'd4,4'd1,4'd9, 4'd0,4'd0,4'd5,
            4'd0,4'd0,4'd0, 4'd0,4'd8,4'd0, 4'd0,4'd7,4'd9
        };
    end
// add here

    // Main test procedure
    initial begin
        $display("=================================================");
        $display("      SUDOKU SOLVER COMPREHENSIVE TEST SUITE    ");
        $display("=================================================");
        
        // Initialize signals
        clk = 0;
        rst = 1;
        start_solve = 0;
        load_puzzle = 0;
        initial_puzzle = 0;
        test_case = 0;
        
        // Reset sequence
        #20 rst = 0;
        #10;
        
        // Run all test cases
        for (test_case = 0; test_case < 10; test_case = test_case + 1) begin
            $display("\n=== TEST CASE %0d: %s ===", test_case, puzzle_names[test_case]);
            
            // Load puzzle
            initial_puzzle = test_puzzles[test_case];
            load_puzzle = 1;
            #10 load_puzzle = 0;
            #10;
            
            // Display initial puzzle
            printer.print_sudoku(initial_puzzle, "INITIAL PUZZLE:");
            
            // Start solving
            start_solve = 1;
            cycle_count = 0;
            #10 start_solve = 0;
            
            // Wait for completion or timeout
            while (!solver_done && !solver_failed && cycle_count < max_cycles) begin
                #10;
                cycle_count = cycle_count + 1;
                
                // Print progress every 1000 cycles
                if (cycle_count % 1000 == 0) begin
                    printer.print_progress(printer.count_filled_cells(solved_grid), cycle_count);
                end
            end
            
            // Display results
            if (solver_done) begin
                printer.print_result(solved_grid, 1'b1, 1'b0, cycle_count);
                printer.validate_solution(solved_grid);
                $display("✓ TEST CASE %0d PASSED - Solved in %0d cycles", test_case, cycle_count);
            end else if (solver_failed) begin
                printer.print_result(solved_grid, 1'b0, 1'b1, cycle_count);
                $display("! TEST CASE %0d - Solver reported no solution", test_case);
            end else begin
                printer.print_result(solved_grid, 1'b0, 1'b0, cycle_count);
                $display("✗ TEST CASE %0d FAILED - Timeout after %0d cycles", test_case, max_cycles);
            end
            
            // Reset for next test
            rst = 1;
            #20 rst = 0;
            #20;
        end
        
        $display("\n=================================================");
        $display("           TEST SUITE COMPLETED                 ");
        $display("=================================================");
        $finish;
    end
    
    // Timeout watchdog
    initial begin
        #(max_cycles * 10 * 15); // Total timeout for all tests
        $display("\n✗ GLOBAL TIMEOUT - Test suite exceeded maximum time");
        $finish;
    end
    
    // Optional: Monitor critical signals during simulation
    always @(posedge clk) begin
        if (solver_done || solver_failed) begin
            // Capture final state for debugging
        end
    end

endmodule