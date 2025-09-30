// sudoku_testbench.v - Testbench for Sudoku Solver
module sudoku_testbench;

    reg clk, reset, start_solve;
    reg [8:0] puzzle_in [80:0];
    wire [8:0] solution_out [80:0];
    wire solved, solving;
    wire [6:0] current_cell;
    wire [3:0] current_digit;
    
    // Instantiate the Sudoku solver
    sudoku_solver uut (
        .clk(clk),
        .reset(reset),
        .start_solve(start_solve),
        .puzzle_in(puzzle_in),
        .solution_out(solution_out),
        .solved(solved),
        .solving(solving),
        .current_cell(current_cell),
        .current_digit(current_digit)
    );
    
    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    // Test stimulus
    initial begin
        // Initialize
        reset = 1;
        start_solve = 0;
        
        // Initialize puzzle (simple example)
        // 0 represents empty cells
        puzzle_in[0] = 5; puzzle_in[1] = 3; puzzle_in[2] = 0; puzzle_in[3] = 0; puzzle_in[4] = 7; puzzle_in[5] = 0; puzzle_in[6] = 0; puzzle_in[7] = 0; puzzle_in[8] = 0;
        puzzle_in[9] = 6; puzzle_in[10] = 0; puzzle_in[11] = 0; puzzle_in[12] = 1; puzzle_in[13] = 9; puzzle_in[14] = 5; puzzle_in[15] = 0; puzzle_in[16] = 0; puzzle_in[17] = 0;
        puzzle_in[18] = 0; puzzle_in[19] = 9; puzzle_in[20] = 8; puzzle_in[21] = 0; puzzle_in[22] = 0; puzzle_in[23] = 0; puzzle_in[24] = 0; puzzle_in[25] = 6; puzzle_in[26] = 0;
        puzzle_in[27] = 8; puzzle_in[28] = 0; puzzle_in[29] = 0; puzzle_in[30] = 0; puzzle_in[31] = 6; puzzle_in[32] = 0; puzzle_in[33] = 0; puzzle_in[34] = 0; puzzle_in[35] = 3;
        puzzle_in[36] = 4; puzzle_in[37] = 0; puzzle_in[38] = 0; puzzle_in[39] = 8; puzzle_in[40] = 0; puzzle_in[41] = 3; puzzle_in[42] = 0; puzzle_in[43] = 0; puzzle_in[44] = 1;
        puzzle_in[45] = 7; puzzle_in[46] = 0; puzzle_in[47] = 0; puzzle_in[48] = 0; puzzle_in[49] = 2; puzzle_in[50] = 0; puzzle_in[51] = 0; puzzle_in[52] = 0; puzzle_in[53] = 6;
        puzzle_in[54] = 0; puzzle_in[55] = 6; puzzle_in[56] = 0; puzzle_in[57] = 0; puzzle_in[58] = 0; puzzle_in[59] = 0; puzzle_in[60] = 2; puzzle_in[61] = 8; puzzle_in[62] = 0;
        puzzle_in[63] = 0; puzzle_in[64] = 0; puzzle_in[65] = 0; puzzle_in[66] = 4; puzzle_in[67] = 1; puzzle_in[68] = 9; puzzle_in[69] = 0; puzzle_in[70] = 0; puzzle_in[71] = 5;
        puzzle_in[72] = 0; puzzle_in[73] = 0; puzzle_in[74] = 0; puzzle_in[75] = 0; puzzle_in[76] = 8; puzzle_in[77] = 0; puzzle_in[78] = 0; puzzle_in[79] = 7; puzzle_in[80] = 9;
        
        // Release reset and start solving
        #10 reset = 0;
        #10 start_solve = 1;
        #10 start_solve = 0;
        
        // Wait for solution
        wait(solved || !solving);
        
        // Display results
        if (solved) begin
            $display("Sudoku solved successfully!");
            $display("Solution:");
            for (integer i = 0; i < 81; i = i + 1) begin
                if (i % 9 == 0) $display();
                $write("%d ", solution_out[i]);
            end
            $display();
        end else begin
            $display("No solution found!");
        end
        
        $finish;
    end
    
    // Simulation timeout
    initial begin
        #50000;
        $display("Simulation timeout - puzzle too complex");
        $finish;
    end

endmodule