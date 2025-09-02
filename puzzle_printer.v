// puzzle_printer.v
// Display formatting module for Sudoku grid with ASCII output and debug info
module puzzle_printer;
    
    // Task to print a Sudoku grid with proper formatting
    task print_sudoku;
        input [323:0] grid_state;
        input [255:0] title; // String title for the puzzle
        
        reg [3:0] cell_value;
        integer row, col, bit_pos;
        
        begin
            $display("\n%s", title);
            $display("+-------+-------+-------+");
            
            for (row = 0; row < 9; row = row + 1) begin
                $write("| ");
                for (col = 0; col < 9; col = col + 1) begin
                    bit_pos = (row*9 + col)*4;
                    cell_value = grid_state[bit_pos +: 4];
                    
                    // Debug: Print position being checked
                    $display("DEBUG: Checking position [%0d,%0d] = index %0d, bit_pos %0d, value %0d", 
                            row, col, row*9+col, bit_pos, cell_value);
                    
                    if (cell_value == 0)
                        $write(". ");
                    else
                        $write("%0d ", cell_value);
                    
                    if (col == 2 || col == 5)
                        $write("| ");
                end
                $display("|");
                
                if (row == 2 || row == 5) begin
                    $display("+-------+-------+-------+");
                end
            end
            $display("+-------+-------+-------+");
        end
    endtask
    
    // Task to print solving progress with detailed info
    task print_progress;
        input [6:0] filled_cells;
        input [15:0] iterations;
        
        begin
            $display("DEBUG: Progress check - filled_cells=%0d, iterations=%0d", filled_cells, iterations);
            $display("Progress: %0d/81 cells filled, Iterations: %0d", filled_cells, iterations);
        end
    endtask
    
    // Task to print final result
    task print_result;
        input [323:0] final_grid;
        input solved;
        input failed;
        input [31:0] total_time;
        
        begin
            $display("DEBUG: print_result called - solved=%0b, failed=%0b, time=%0d", solved, failed, total_time);
            
            if (solved) begin
                print_sudoku(final_grid, "SOLVED PUZZLE:");
                $display("SUCCESS: Puzzle solved successfully!");
                $display("Total solving time: %0d clock cycles", total_time);
            end else if (failed) begin
                print_sudoku(final_grid, "FAILED PUZZLE:");
                $display("FAILED: Puzzle could not be solved (no valid solution)");
            end else begin
                print_sudoku(final_grid, "CURRENT STATE:");
                $display("IN PROGRESS: Solving in progress...");
            end
            $display("");
        end
    endtask
    
    // Function to count filled cells with debug output
    function [6:0] count_filled_cells;
        input [323:0] grid_state;
        
        integer i;
        reg [6:0] count;
        reg [3:0] cell_value;
        
        begin
            count = 0;
            $display("DEBUG: Starting cell count...");
            for (i = 0; i < 81; i = i + 1) begin
                cell_value = grid_state[i*4 +: 4];
                if (cell_value != 0) begin
                    count = count + 1;
                    $display("DEBUG: Cell %0d (row %0d, col %0d) = %0d", i, i/9, i%9, cell_value);
                end
            end
            $display("DEBUG: Total filled cells = %0d", count);
            count_filled_cells = count;
        end
    endfunction
    
    // Task to validate and print solution with detailed checking
    task validate_solution;
        input [323:0] grid_state;
        
        reg [3:0] cell_value;
        reg [8:0] row_check, col_check, block_check;
        reg valid_solution;
        integer row, col, digit, block_row, block_col, i;
        
        begin
            $display("DEBUG: Starting solution validation...");
            valid_solution = 1'b1;
            
            // Check all cells are filled first
            for (i = 0; i < 81; i = i + 1) begin
                cell_value = grid_state[i*4 +: 4];
                if (cell_value == 0) begin
                    $display("DEBUG: Empty cell found at position %0d", i);
                    valid_solution = 1'b0;
                end
            end
            
            // Check rows
            $display("DEBUG: Checking rows...");
            for (row = 0; row < 9; row = row + 1) begin
                for (digit = 1; digit <= 9; digit = digit + 1) begin
                    row_check = 0;
                    for (col = 0; col < 9; col = col + 1) begin
                        cell_value = grid_state[(row*9 + col)*4 +: 4];
                        if (cell_value == digit) begin
                            row_check = row_check + 1;
                        end
                    end
                    $display("DEBUG: Row %0d, digit %0d, count %0d", row+1, digit, row_check);
                    if (row_check != 1) begin
                        valid_solution = 1'b0;
                        $display("ERROR: Row %0d validation failed for digit %0d (count: %0d)", row+1, digit, row_check);
                    end
                end
            end
            
            // Check columns  
            $display("DEBUG: Checking columns...");
            for (col = 0; col < 9; col = col + 1) begin
                for (digit = 1; digit <= 9; digit = digit + 1) begin
                    col_check = 0;
                    for (row = 0; row < 9; row = row + 1) begin
                        cell_value = grid_state[(row*9 + col)*4 +: 4];
                        if (cell_value == digit) begin
                            col_check = col_check + 1;
                        end
                    end
                    $display("DEBUG: Col %0d, digit %0d, count %0d", col+1, digit, col_check);
                    if (col_check != 1) begin
                        valid_solution = 1'b0;
                        $display("ERROR: Column %0d validation failed for digit %0d (count: %0d)", col+1, digit, col_check);
                    end
                end
            end
            
            // Check 3x3 blocks
            $display("DEBUG: Checking 3x3 blocks...");
            for (block_row = 0; block_row < 3; block_row = block_row + 1) begin
                for (block_col = 0; block_col < 3; block_col = block_col + 1) begin
                    for (digit = 1; digit <= 9; digit = digit + 1) begin
                        block_check = 0;
                        for (row = block_row*3; row < (block_row+1)*3; row = row + 1) begin
                            for (col = block_col*3; col < (block_col+1)*3; col = col + 1) begin
                                cell_value = grid_state[(row*9 + col)*4 +: 4];
                                if (cell_value == digit) begin
                                    block_check = block_check + 1;
                                end
                            end
                        end
                        $display("DEBUG: Block (%0d,%0d), digit %0d, count %0d", 
                               block_row+1, block_col+1, digit, block_check);
                        if (block_check != 1) begin
                            valid_solution = 1'b0;
                            $display("ERROR: Block (%0d,%0d) validation failed for digit %0d (count: %0d)", 
                                   block_row+1, block_col+1, digit, block_check);
                        end
                    end
                end
            end
            
            if (valid_solution) begin
                $display("SUCCESS: Solution validation passed - all constraints satisfied!");
            end else begin
                $display("FAILED: Solution validation failed - constraints violated!");
            end
        end
    endtask

endmodule