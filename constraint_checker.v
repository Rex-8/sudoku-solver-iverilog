// constraint_checker.v
// Pure combinational logic to check Sudoku constraints using logic gates
module constraint_checker (
    input [323:0] grid_state,
    input [3:0] candidate_digit,
    input [3:0] target_row,
    input [3:0] target_col,
    output valid_placement
);

    wire [8:0] row_conflicts;
    wire [8:0] col_conflicts;
    wire [8:0] block_conflicts;
    
    wire row_valid, col_valid, block_valid;
    
    // Extract current cell values for checking
    wire [3:0] grid_cells [8:0][8:0];
    
    genvar i, j;
    generate
        for (i = 0; i < 9; i = i + 1) begin : row_extract
            for (j = 0; j < 9; j = j + 1) begin : col_extract
                assign grid_cells[i][j] = grid_state[(i*9 + j)*4 +: 4];
            end
        end
    endgenerate
    
    // Row conflict detection using XOR/AND comparators
    generate
        for (j = 0; j < 9; j = j + 1) begin : row_check
            wire [3:0] cell_value = grid_cells[target_row][j];
            wire cells_equal;
            wire cell_not_empty;
            
            // Comparator using XOR gates - cells_equal = 1 when values match
            assign cells_equal = ~|(cell_value ^ candidate_digit);
            // Check if cell is not empty (not zero)
            assign cell_not_empty = |cell_value;
            // Conflict if digit matches and cell is not empty and not target cell
            assign row_conflicts[j] = cells_equal & cell_not_empty & (j != target_col);
        end
    endgenerate
    
    // Column conflict detection
    generate
        for (i = 0; i < 9; i = i + 1) begin : col_check
            wire [3:0] cell_value = grid_cells[i][target_col];
            wire cells_equal;
            wire cell_not_empty;
            
            assign cells_equal = ~|(cell_value ^ candidate_digit);
            assign cell_not_empty = |cell_value;
            assign col_conflicts[i] = cells_equal & cell_not_empty & (i != target_row);
        end
    endgenerate
    
    // 3x3 block conflict detection
    wire [3:0] block_start_row = (target_row / 3) * 3;
    wire [3:0] block_start_col = (target_col / 3) * 3;
    
    generate
        for (i = 0; i < 3; i = i + 1) begin : block_row_check
            for (j = 0; j < 3; j = j + 1) begin : block_col_check
                wire [3:0] check_row = block_start_row + i;
                wire [3:0] check_col = block_start_col + j;
                wire [3:0] cell_value = grid_cells[check_row][check_col];
                wire cells_equal;
                wire cell_not_empty;
                wire not_target_cell;
                
                assign cells_equal = ~|(cell_value ^ candidate_digit);
                assign cell_not_empty = |cell_value;
                assign not_target_cell = ~((check_row == target_row) & (check_col == target_col));
                assign block_conflicts[i*3 + j] = cells_equal & cell_not_empty & not_target_cell;
            end
        end
    endgenerate
    
    // OR gates to combine conflict signals
    assign row_valid = ~|row_conflicts;    // No conflicts in row
    assign col_valid = ~|col_conflicts;    // No conflicts in column  
    assign block_valid = ~|block_conflicts; // No conflicts in 3x3 block
    
    // Final AND gate - valid only if all constraints pass
    assign valid_placement = row_valid & col_valid & block_valid & (candidate_digit != 4'b0000);

    // Debug monitoring - print when constraint checking occurs
    always @(*) begin
        if (candidate_digit != 0 && target_row < 9 && target_col < 9) begin
            $display("posn - (%0d,%0d) val - %0d", target_row, target_col, candidate_digit);
            if (!valid_placement) begin
                if (!row_valid) $display("  ROW CONFLICT detected");
                if (!col_valid) $display("  COL CONFLICT detected");
                if (!block_valid) $display("  BLOCK CONFLICT detected");
            end else begin
                $display("  VALID placement");
            end
        end
    end

endmodule