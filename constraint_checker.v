// constraint_checker.v - Sudoku Constraint Validation using Logic Gates
module constraint_checker (
    input [8:0] grid [80:0],
    input [6:0] cell_pos,
    input [3:0] digit,
    output row_valid,
    output col_valid,  
    output block_valid
);

    wire [8:0] row_conflicts, col_conflicts, block_conflicts;
    
    // Row constraint checker
    row_checker row_inst (
        .grid(grid),
        .cell_pos(cell_pos),
        .digit(digit),
        .conflicts(row_conflicts),
        .valid(row_valid)
    );
    
    // Column constraint checker  
    col_checker col_inst (
        .grid(grid),
        .cell_pos(cell_pos),
        .digit(digit),
        .conflicts(col_conflicts),
        .valid(col_valid)
    );
    
    // 3x3 Block constraint checker
    block_checker block_inst (
        .grid(grid),
        .cell_pos(cell_pos),
        .digit(digit),
        .conflicts(block_conflicts),
        .valid(block_valid)
    );

endmodule