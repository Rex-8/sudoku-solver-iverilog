// empty_cell_finder.v
// Combinational logic to find the next empty cell in the grid
module empty_cell_finder (
    input [323:0] grid_state,
    input [3:0] current_row,
    input [3:0] current_col,
    input find_next, // When high, find cell after current position
    output reg [3:0] next_row,
    output reg [3:0] next_col,
    output reg empty_cell_found,
    output puzzle_complete
);

    wire [3:0] grid_cells [8:0][8:0];
    wire [80:0] cell_empty; // 81 cells, 1 bit each indicating if empty
    
    genvar i, j;
    integer row, col;
    
    // Extract grid cells from flattened input
    generate
        for (i = 0; i < 9; i = i + 1) begin : row_extract
            for (j = 0; j < 9; j = j + 1) begin : col_extract
                assign grid_cells[i][j] = grid_state[(i*9 + j)*4 +: 4];
                // Cell is empty if value is 0
                assign cell_empty[i*9 + j] = (grid_cells[i][j] == 4'b0000);
            end
        end
    endgenerate
    
    // Puzzle is complete when no empty cells exist
    assign puzzle_complete = ~|cell_empty;
    
    // Find next empty cell logic
    always @(*) begin
        empty_cell_found = 1'b0;
        next_row = 4'd0;
        next_col = 4'd0;
        
        if (find_next) begin
            // Start searching from position after current cell
            for (row = 0; row < 9; row = row + 1) begin
                for (col = 0; col < 9; col = col + 1) begin
                    // Only consider cells after current position
                    if ((row > current_row) || (row == current_row && col > current_col)) begin
                        if (grid_cells[row][col] == 4'b0000 && !empty_cell_found) begin
                            next_row = row;
                            next_col = col;
                            empty_cell_found = 1'b1;
                        end
                    end
                end
            end
        end else begin
            // Find first empty cell from beginning
            for (row = 0; row < 9; row = row + 1) begin
                for (col = 0; col < 9; col = col + 1) begin
                    if (grid_cells[row][col] == 4'b0000 && !empty_cell_found) begin
                        next_row = row;
                        next_col = col;
                        empty_cell_found = 1'b1;
                    end
                end
            end
        end
    end

endmodule