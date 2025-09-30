// block_checker.v - 3x3 Block Constraint Validation Logic
module block_checker (
    input [8:0] grid [80:0],
    input [6:0] cell_pos,
    input [3:0] digit,
    output [8:0] conflicts,
    output valid
);

    wire [6:0] block_row, block_col, block_start;
    wire [6:0] block_positions [8:0];
    wire [8:0] digit_matches [8:0];
    
    // Calculate 3x3 block coordinates
    assign block_row = (cell_pos / 9) / 3;
    assign block_col = (cell_pos % 9) / 3;
    assign block_start = block_row * 27 + block_col * 3;
    
    // Generate 3x3 block positions
    assign block_positions[0] = block_start;
    assign block_positions[1] = block_start + 1;
    assign block_positions[2] = block_start + 2;
    assign block_positions[3] = block_start + 9;
    assign block_positions[4] = block_start + 10;
    assign block_positions[5] = block_start + 11;
    assign block_positions[6] = block_start + 18;
    assign block_positions[7] = block_start + 19;
    assign block_positions[8] = block_start + 20;
    
    // Generate comparators for each cell in the 3x3 block
    genvar i;
    generate
        for (i = 0; i < 9; i = i + 1) begin : block_check
            digit_comparator comp (
                .cell_value(grid[block_positions[i]]),
                .target_digit(digit),
                .cell_pos(block_positions[i]),
                .current_pos(cell_pos),
                .match(digit_matches[i])
            );
        end
    endgenerate
    
    // OR all conflict signals
    assign conflicts = digit_matches[0] | digit_matches[1] | digit_matches[2] |
                      digit_matches[3] | digit_matches[4] | digit_matches[5] |
                      digit_matches[6] | digit_matches[7] | digit_matches[8];
    
    // Valid if no conflicts detected
    assign valid = ~(|conflicts);

endmodule