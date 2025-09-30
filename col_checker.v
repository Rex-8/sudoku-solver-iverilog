// col_checker.v - Column Constraint Validation Logic
module col_checker (
    input [8:0] grid [80:0],
    input [6:0] cell_pos,
    input [3:0] digit,
    output [8:0] conflicts,
    output valid
);

    wire [6:0] col_num;
    wire [6:0] col_positions [8:0];
    wire [8:0] digit_matches [8:0];
    
    // Calculate column number
    assign col_num = cell_pos % 9;
    
    // Generate column positions
    genvar i;
    generate
        for (i = 0; i < 9; i = i + 1) begin : col_pos_gen
            assign col_positions[i] = i * 9 + col_num;
        end
    endgenerate
    
    // Generate comparators for each cell in the column
    generate
        for (i = 0; i < 9; i = i + 1) begin : col_check
            digit_comparator comp (
                .cell_value(grid[col_positions[i]]),
                .target_digit(digit),
                .cell_pos(col_positions[i]),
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