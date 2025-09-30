// row_checker.v - Row Constraint Validation Logic
module row_checker (
    input [8:0] grid [80:0],
    input [6:0] cell_pos,
    input [3:0] digit,
    output [8:0] conflicts,
    output valid
);

    wire [6:0] row_start;
    wire [8:0] digit_matches [8:0];
    
    // Calculate row start position
    assign row_start = (cell_pos / 9) * 9;
    
    // Generate comparators for each cell in the row
    genvar i;
    generate
        for (i = 0; i < 9; i = i + 1) begin : row_check
            digit_comparator comp (
                .cell_value(grid[row_start + i]),
                .target_digit(digit),
                .cell_pos(row_start + i),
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