`timescale 1ns / 1ps

module sudoku_solver_tb;

    // Testbench signals
    reg clk;
    reg reset;
    reg start;
    wire done;
    wire solved;

    // Flattened board arrays (81 cells * 4 bits = 324 bits)
    reg [323:0] board_in_flat;
    wire [323:0] board_out_flat;

    // Helper arrays for easier manipulation (not connected to module)
    reg [3:0] board_in [0:80];  // 1D array: 0-80 represents positions 0,0 to 8,8
    reg [3:0] board_out [0:80];

    // Temporary variables for tasks
    integer temp_i, temp_j, temp_pos;

    // Instantiate the solver
    sudoku_solver uut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .done(done),
        .solved(solved),
        .board_in_flat(board_in_flat),
        .board_out_flat(board_out_flat)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 10ns period, 100MHz
    end

    // Function to convert row,col to 1D position
    function [6:0] get_pos;
        input [3:0] row, col;
        begin
            get_pos = row * 9 + col;
        end
    endfunction

    // Task to print board_in array
    task print_board_in;
        input [8*20:1] title;
        begin
            $display("\n%s", title);
            $display("  +-------+-------+-------+");
            for (temp_i = 0; temp_i < 9; temp_i = temp_i + 1) begin
                if (temp_i == 3 || temp_i == 6) begin
                    $display("  +-------+-------+-------+");
                end
                $write("  | ");
                for (temp_j = 0; temp_j < 9; temp_j = temp_j + 1) begin
                    temp_pos = temp_i * 9 + temp_j;
                    if (board_in[temp_pos] == 0) begin
                        $write(". ");
                    end else begin
                        $write("%0d ", board_in[temp_pos]);
                    end
                    if (temp_j == 2 || temp_j == 5) begin
                        $write("| ");
                    end
                end
                $display("|");
            end
            $display("  +-------+-------+-------+");
        end
    endtask

    // Task to print board_out array
    task print_board_out;
        input [8*20:1] title;
        begin
            $display("\n%s", title);
            $display("  +-------+-------+-------+");
            for (temp_i = 0; temp_i < 9; temp_i = temp_i + 1) begin
                if (temp_i == 3 || temp_i == 6) begin
                    $display("  +-------+-------+-------+");
                end
                $write("  | ");
                for (temp_j = 0; temp_j < 9; temp_j = temp_j + 1) begin
                    temp_pos = temp_i * 9 + temp_j;
                    if (board_out[temp_pos] == 0) begin
                        $write(". ");
                    end else begin
                        $write("%0d ", board_out[temp_pos]);
                    end
                    if (temp_j == 2 || temp_j == 5) begin
                        $write("| ");
                    end
                end
                $display("|");
            end
            $display("  +-------+-------+-------+");
        end
    endtask

    // Task to pack board_in into flattened format
    task pack_board_in;
        begin
            board_in_flat = 324'b0;
            for (temp_i = 0; temp_i < 81; temp_i = temp_i + 1) begin
                board_in_flat[temp_i*4 +: 4] = board_in[temp_i];
            end
        end
    endtask

    // Task to unpack flattened format into board_out
    task unpack_board_out;
        begin
            for (temp_i = 0; temp_i < 81; temp_i = temp_i + 1) begin
                board_out[temp_i] = board_out_flat[temp_i*4 +: 4];
            end
        end
    endtask

    // Task to initialize test board
    task init_test_board;
        begin
            // Initialize all to 0 first
            for (temp_pos = 0; temp_pos < 81; temp_pos = temp_pos + 1) begin
                board_in[temp_pos] = 0;
            end

            // Initialize the Sudoku puzzle using get_pos function
            // Row 0: [5, 3, 0, 0, 7, 0, 0, 0, 0]
            board_in[get_pos(0,0)] = 5; board_in[get_pos(0,1)] = 3; board_in[get_pos(0,2)] = 0;
            board_in[get_pos(0,3)] = 0; board_in[get_pos(0,4)] = 7; board_in[get_pos(0,5)] = 0;
            board_in[get_pos(0,6)] = 0; board_in[get_pos(0,7)] = 0; board_in[get_pos(0,8)] = 0;

            // Row 1: [6, 0, 0, 1, 9, 5, 0, 0, 0]
            board_in[get_pos(1,0)] = 6; board_in[get_pos(1,1)] = 0; board_in[get_pos(1,2)] = 0;
            board_in[get_pos(1,3)] = 1; board_in[get_pos(1,4)] = 9; board_in[get_pos(1,5)] = 5;
            board_in[get_pos(1,6)] = 0; board_in[get_pos(1,7)] = 0; board_in[get_pos(1,8)] = 0;

            // Row 2: [0, 9, 8, 0, 0, 0, 0, 6, 0]
            board_in[get_pos(2,0)] = 0; board_in[get_pos(2,1)] = 9; board_in[get_pos(2,2)] = 8;
            board_in[get_pos(2,3)] = 0; board_in[get_pos(2,4)] = 0; board_in[get_pos(2,5)] = 0;
            board_in[get_pos(2,6)] = 0; board_in[get_pos(2,7)] = 6; board_in[get_pos(2,8)] = 0;

            // Row 3: [8, 0, 0, 0, 6, 0, 0, 0, 3]
            board_in[get_pos(3,0)] = 8; board_in[get_pos(3,1)] = 0; board_in[get_pos(3,2)] = 0;
            board_in[get_pos(3,3)] = 0; board_in[get_pos(3,4)] = 6; board_in[get_pos(3,5)] = 0;
            board_in[get_pos(3,6)] = 0; board_in[get_pos(3,7)] = 0; board_in[get_pos(3,8)] = 3;

            // Row 4: [4, 0, 0, 8, 0, 3, 0, 0, 1]
            board_in[get_pos(4,0)] = 4; board_in[get_pos(4,1)] = 0; board_in[get_pos(4,2)] = 0;
            board_in[get_pos(4,3)] = 8; board_in[get_pos(4,4)] = 0; board_in[get_pos(4,5)] = 3;
            board_in[get_pos(4,6)] = 0; board_in[get_pos(4,7)] = 0; board_in[get_pos(4,8)] = 1;

            // Row 5: [7, 0, 0, 0, 2, 0, 0, 0, 6]
            board_in[get_pos(5,0)] = 7; board_in[get_pos(5,1)] = 0; board_in[get_pos(5,2)] = 0;
            board_in[get_pos(5,3)] = 0; board_in[get_pos(5,4)] = 2; board_in[get_pos(5,5)] = 0;
            board_in[get_pos(5,6)] = 0; board_in[get_pos(5,7)] = 0; board_in[get_pos(5,8)] = 6;

            // Row 6: [0, 6, 0, 0, 0, 0, 2, 8, 0]
            board_in[get_pos(6,0)] = 0; board_in[get_pos(6,1)] = 6; board_in[get_pos(6,2)] = 0;
            board_in[get_pos(6,3)] = 0; board_in[get_pos(6,4)] = 0; board_in[get_pos(6,5)] = 0;
            board_in[get_pos(6,6)] = 2; board_in[get_pos(6,7)] = 8; board_in[get_pos(6,8)] = 0;

            // Row 7: [0, 0, 0, 4, 1, 9, 0, 0, 5]
            board_in[get_pos(7,0)] = 0; board_in[get_pos(7,1)] = 0; board_in[get_pos(7,2)] = 0;
            board_in[get_pos(7,3)] = 4; board_in[get_pos(7,4)] = 1; board_in[get_pos(7,5)] = 9;
            board_in[get_pos(7,6)] = 0; board_in[get_pos(7,7)] = 0; board_in[get_pos(7,8)] = 5;

            // Row 8: [0, 0, 0, 0, 8, 0, 0, 7, 9]
            board_in[get_pos(8,0)] = 0; board_in[get_pos(8,1)] = 0; board_in[get_pos(8,2)] = 0;
            board_in[get_pos(8,3)] = 0; board_in[get_pos(8,4)] = 8; board_in[get_pos(8,5)] = 0;
            board_in[get_pos(8,6)] = 0; board_in[get_pos(8,7)] = 7; board_in[get_pos(8,8)] = 9;
        end
    endtask

    // Main test sequence
    initial begin
        $display("Sudoku Solver Testbench (Basic Verilog)");
        $display("======================================");

        // Initialize
        reset = 1;
        start = 0;

        // Initialize test board
        init_test_board();

        // Pack the board for the module
        pack_board_in();

        // Wait a few clocks
        repeat(5) @(posedge clk);
        reset = 0;

        // Print initial board
        print_board_in("Initial Board:");

        // Start solving
        @(posedge clk);
        start = 1;
        @(posedge clk);
        start = 0;

        $display("\nSolving...");

        // Wait for completion
        wait(done);

        // Unpack the result
        unpack_board_out();

        // Print results
        if (solved) begin
            $display("\nSUCCESS: Sudoku solved!");
            print_board_out("Solved Board:");
        end else begin
            $display("\nFAILED: No solution found.");
            print_board_out("Final Board:");
        end

        $display("\nSimulation completed.");

        // Wait a bit more then finish
        repeat(10) @(posedge clk);
        $finish;
    end

    // Timeout protection (in case solver gets stuck)
    initial begin
        #500000000; // 500ms timeout (longer for complex puzzles)
        $display("\nTIMEOUT: Simulation took too long!");
        $finish;
    end

    // Optional: Monitor progress (uncomment for debugging)
    /*
    always @(posedge clk) begin
        if (uut.state != 3'd0 && uut.state != 3'd5 && uut.state != 3'd6) begin
            $display("Time %t: State=%d, Pos=%d, Val=%d", $time, uut.state, uut.current_pos, uut.current_val);
        end
    end
    */

endmodule