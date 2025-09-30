// sudoku_solver.v - Main Sudoku Solver with Backtracking FSM
module sudoku_solver (
    input clk,
    input reset,
    input start_solve,
    input [8:0] puzzle_in [80:0],  // Initial puzzle input (0 = empty cell)
    output reg [8:0] solution_out [80:0],
    output reg solved,
    output reg solving,
    output reg [6:0] current_cell,
    output reg [3:0] current_digit
);

    // FSM States
    parameter IDLE = 3'b000,
              INIT = 3'b001,
              FIND_EMPTY = 3'b010,
              TRY_DIGIT = 3'b011,
              CHECK_VALID = 3'b100,
              BACKTRACK = 3'b101,
              DONE = 3'b110;

    reg [2:0] state, next_state;
    reg [8:0] grid [80:0];
    reg [6:0] empty_cells [80:0]; // Stack to track empty cells
    reg [3:0] cell_digits [80:0]; // Current digit being tried for each empty cell
    reg [6:0] stack_ptr;
    reg [3:0] digit;
    reg valid_placement;
    reg found_empty;
    reg [6:0] next_empty_cell;

    // Constraint checker instances
    wire row_valid, col_valid, block_valid;
    constraint_checker cc_inst (
        .grid(grid),
        .cell_pos(current_cell),
        .digit(current_digit),
        .row_valid(row_valid),
        .col_valid(col_valid),
        .block_valid(block_valid)
    );

    // FSM State Register
    always @(posedge clk or posedge reset) begin
        if (reset)
            state <= IDLE;
        else
            state <= next_state;
    end

    // FSM Next State Logic
    always @(*) begin
        case (state)
            IDLE: next_state = start_solve ? INIT : IDLE;
            
            INIT: next_state = FIND_EMPTY;
            
            FIND_EMPTY: begin
                if (found_empty)
                    next_state = TRY_DIGIT;
                else
                    next_state = DONE;
            end
            
            TRY_DIGIT: begin
                if (current_digit <= 9)
                    next_state = CHECK_VALID;
                else
                    next_state = BACKTRACK;
            end
            
            CHECK_VALID: begin
                if (valid_placement)
                    next_state = FIND_EMPTY;
                else
                    next_state = TRY_DIGIT;
            end
            
            BACKTRACK: begin
                if (stack_ptr > 0)
                    next_state = TRY_DIGIT;
                else
                    next_state = DONE; // No solution
            end
            
            DONE: next_state = IDLE;
            
            default: next_state = IDLE;
        endcase
    end

    // FSM Output Logic and Operations
    always @(posedge clk) begin
        case (state)
            IDLE: begin
                solved <= 0;
                solving <= 0;
                stack_ptr <= 0;
                current_cell <= 0;
                current_digit <= 1;
            end
            
            INIT: begin
                solving <= 1;
                // Copy input puzzle to working grid
                grid <= puzzle_in;
                stack_ptr <= 0;
                current_cell <= 0;
            end
            
            FIND_EMPTY: begin
                // Find next empty cell (value 0)
                found_empty <= 0;
                for (integer i = current_cell; i < 81; i = i + 1) begin
                    if (grid[i] == 0 && !found_empty) begin
                        next_empty_cell <= i;
                        found_empty <= 1;
                        current_cell <= i;
                        current_digit <= 1;
                        empty_cells[stack_ptr] <= i;
                        cell_digits[stack_ptr] <= 1;
                    end
                end
            end
            
            TRY_DIGIT: begin
                if (current_digit <= 9) begin
                    // Try placing current digit
                    grid[current_cell] <= current_digit;
                end else begin
                    // Exhausted all digits, need to backtrack
                    grid[current_cell] <= 0; // Clear current cell
                    if (stack_ptr > 0) begin
                        stack_ptr <= stack_ptr - 1;
                        current_cell <= empty_cells[stack_ptr - 1];
                        current_digit <= cell_digits[stack_ptr - 1] + 1;
                        cell_digits[stack_ptr - 1] <= cell_digits[stack_ptr - 1] + 1;
                    end
                end
            end
            
            CHECK_VALID: begin
                valid_placement <= row_valid & col_valid & block_valid;
                if (valid_placement) begin
                    stack_ptr <= stack_ptr + 1;
                    current_cell <= current_cell + 1;
                end else begin
                    current_digit <= current_digit + 1;
                    grid[current_cell] <= 0; // Remove invalid placement
                end
            end
            
            BACKTRACK: begin
                // Handled in TRY_DIGIT state
            end
            
            DONE: begin
                solving <= 0;
                solved <= found_empty ? 0 : 1; // If no empty cells found, puzzle is solved
                solution_out <= grid;
            end
        endcase
    end

endmodule