// sudoku_solver_main.v  
// Top-level integration module for Sudoku solver
module sudoku_solver_main (
    input clk,
    input rst,
    input start_solve,
    input load_puzzle,
    input [323:0] initial_puzzle,
    output [323:0] solved_grid,
    output solver_done,
    output solver_failed
);

    // Internal wires for module interconnections
    wire [3:0] mem_row_addr, mem_col_addr;
    wire [3:0] mem_write_data, mem_read_data;
    wire mem_write_enable;
    wire [323:0] current_grid_state;
    
    // Empty cell finder connections
    wire [3:0] found_row, found_col;
    wire empty_cell_found, puzzle_complete;
    wire find_next_cell;
    
    // Constraint checker connections  
    wire [3:0] candidate_digit;
    wire valid_placement;
    
    // Controller connections
    wire [3:0] current_row, current_col;
    
    // Assign output
    assign solved_grid = current_grid_state;
    
    // Memory module instantiation
    sudoku_cell_memory memory_inst (
        .clk(clk),
        .rst(rst),
        .row_addr(mem_row_addr),
        .col_addr(mem_col_addr), 
        .write_data(mem_write_data),
        .write_enable(mem_write_enable),
        .load_puzzle(load_puzzle),
        .initial_puzzle(initial_puzzle),
        .read_data(mem_read_data),
        .grid_state(current_grid_state)
    );
    
    // Empty cell finder instantiation
    empty_cell_finder cell_finder_inst (
        .grid_state(current_grid_state),
        .current_row(current_row),
        .current_col(current_col),
        .find_next(find_next_cell),
        .next_row(found_row),
        .next_col(found_col),
        .empty_cell_found(empty_cell_found),
        .puzzle_complete(puzzle_complete)
    );
    
    // Constraint checker instantiation
    constraint_checker checker_inst (
        .grid_state(current_grid_state),
        .candidate_digit(candidate_digit),
        .target_row(current_row),
        .target_col(current_col),
        .valid_placement(valid_placement)
    );
    
    // Backtrack controller instantiation
    backtrack_controller controller_inst (
        .clk(clk),
        .rst(rst),
        .start_solve(start_solve),
        .empty_cell_found(empty_cell_found),
        .puzzle_complete(puzzle_complete),
        .valid_placement(valid_placement),
        .found_row(found_row),
        .found_col(found_col),
        .current_row(current_row),
        .current_col(current_col),
        .candidate_digit(candidate_digit),
        .write_enable(mem_write_enable),
        .find_next_cell(find_next_cell),
        .solver_done(solver_done),
        .solver_failed(solver_failed)
    );
    
    // Connect memory control signals
    assign mem_row_addr = current_row;
    assign mem_col_addr = current_col;
    assign mem_write_data = (mem_write_enable && solver_failed) ? 4'b0000 : candidate_digit;

    // Debug monitoring - track all solver activity
    always @(posedge clk) begin
        if (!rst) begin
            if (start_solve) begin
                $display("=== SOLVER STARTED ===");
            end
            
            if (find_next_cell) begin
                $display("SEARCHING for next empty cell from (%0d,%0d)", current_row, current_col);
            end
            
            if (empty_cell_found) begin
                $display("FOUND empty cell at (%0d,%0d)", found_row, found_col);
            end
            
            if (mem_write_enable) begin
                $display("WRITING value %0d to posn - (%0d,%0d)", mem_write_data, current_row, current_col);
            end
            
            if (solver_done) begin
                $display("=== SOLVER COMPLETED SUCCESSFULLY ===");
            end
            
            if (solver_failed) begin
                $display("=== SOLVER FAILED - NO SOLUTION ===");
            end
        end
    end

endmodule