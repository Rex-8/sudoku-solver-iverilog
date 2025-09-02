// sudoku_cell_memory.v
// Storage module for 9x9 Sudoku grid
module sudoku_cell_memory (
    input clk,
    input rst,
    input [3:0] row_addr,
    input [3:0] col_addr,
    input [3:0] write_data,
    input write_enable,
    input load_puzzle,
    input [323:0] initial_puzzle, // 81 cells * 4 bits each
    output reg [3:0] read_data,
    output [323:0] grid_state // Flattened 9x9 grid output
);

    // 9x9 grid storage - 4 bits per cell (0-9, where 0 = empty)
    reg [3:0] grid [8:0][8:0];
    
    integer i, j;
    
    // Flatten grid for output
    genvar row, col;
    generate
        for (row = 0; row < 9; row = row + 1) begin : row_gen
            for (col = 0; col < 9; col = col + 1) begin : col_gen
                assign grid_state[(row*9 + col)*4 +: 4] = grid[row][col];
            end
        end
    endgenerate
    
    // Memory operations
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Clear grid
            for (i = 0; i < 9; i = i + 1) begin
                for (j = 0; j < 9; j = j + 1) begin
                    grid[i][j] <= 4'b0000;
                end
            end
            read_data <= 4'b0000;
            $display("MEMORY: Grid cleared/reset");
        end
        else if (load_puzzle) begin
            // Load initial puzzle from input
            $display("MEMORY: Loading initial puzzle...");
            for (i = 0; i < 9; i = i + 1) begin
                for (j = 0; j < 9; j = j + 1) begin
                    grid[i][j] <= initial_puzzle[(i*9 + j)*4 +: 4];
                    if (initial_puzzle[(i*9 + j)*4 +: 4] != 0) begin
                        $display("MEMORY: Loaded posn - (%0d,%0d) val - %0d", i, j, initial_puzzle[(i*9 + j)*4 +: 4]);
                    end
                end
            end
        end
        else begin
            // Normal read/write operations
            read_data <= grid[row_addr][col_addr];
            if (write_enable && row_addr < 9 && col_addr < 9) begin
                $display("MEMORY: Writing posn - (%0d,%0d) val - %0d", row_addr, col_addr, write_data);
                grid[row_addr][col_addr] <= write_data;
            end
            
            // Debug read operations
            if (row_addr < 9 && col_addr < 9) begin
                $display("MEMORY: Reading posn - (%0d,%0d) val - %0d", row_addr, col_addr, grid[row_addr][col_addr]);
            end
        end
    end

endmodule