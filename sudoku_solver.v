`timescale 1ns / 1ps

module sudoku_solver(
    input wire clk,
    input wire reset,
    input wire start,
    output reg done,
    output reg solved,
    // Flattened board input: 81 cells * 4 bits each = 324 bits
    input wire [323:0] board_in_flat,
    output reg [323:0] board_out_flat
);

    // Internal board storage as 1D array
    reg [3:0] board [0:80]; // 81 cells (9x9)

    // State machine
    parameter IDLE = 3'd0, INIT = 3'd1, FIND_EMPTY = 3'd2, TRY_VALUE = 3'd3, 
              BACKTRACK = 3'd4, SOLVED_STATE = 3'd5, FAILED = 3'd6;
    reg [2:0] state;

    // Current position and value being tried
    reg [6:0] current_pos; // 0 to 80 (9*9-1)
    reg [3:0] current_val; // 1 to 9
    reg [3:0] current_row, current_col;

    // Stack for backtracking
    reg [6:0] pos_stack [0:80];
    reg [3:0] val_stack [0:80];
    reg [6:0] stack_ptr;

    // Validation result
    reg is_valid_placement;

    // Temporary variables
    integer temp_i;
    reg [3:0] box_start_row, box_start_col;
    reg [6:0] check_pos;

    // Function to convert row,col to position
    function [6:0] pos_from_rc;
        input [3:0] row, col;
        begin
            pos_from_rc = row * 9 + col;
        end
    endfunction

    // Function to get row from position
    function [3:0] row_from_pos;
        input [6:0] pos;
        begin
            row_from_pos = pos / 9;
        end
    endfunction

    // Function to get col from position  
    function [3:0] col_from_pos;
        input [6:0] pos;
        begin
            col_from_pos = pos % 9;
        end
    endfunction

    // Task to validate a placement
    task validate_placement;
        input [3:0] check_row;
        input [3:0] check_col;  
        input [3:0] check_val;
        begin
            is_valid_placement = 1;

            // Check row
            for (temp_i = 0; temp_i < 9 && is_valid_placement; temp_i = temp_i + 1) begin
                check_pos = check_row * 9 + temp_i;
                if (temp_i != check_col && board[check_pos] == check_val) begin
                    is_valid_placement = 0;
                end
            end

            // Check column  
            for (temp_i = 0; temp_i < 9 && is_valid_placement; temp_i = temp_i + 1) begin
                check_pos = temp_i * 9 + check_col;
                if (temp_i != check_row && board[check_pos] == check_val) begin
                    is_valid_placement = 0;
                end
            end

            // Check 3x3 box
            if (is_valid_placement) begin
                box_start_row = (check_row / 3) * 3;
                box_start_col = (check_col / 3) * 3;
                for (temp_i = 0; temp_i < 9 && is_valid_placement; temp_i = temp_i + 1) begin
                    check_pos = (box_start_row + temp_i/3) * 9 + (box_start_col + temp_i%3);
                    if ((box_start_row + temp_i/3) != check_row || (box_start_col + temp_i%3) != check_col) begin
                        if (board[check_pos] == check_val) begin
                            is_valid_placement = 0;
                        end
                    end
                end
            end
        end
    endtask

    // Task to copy flattened input to internal board
    task copy_input;
        integer i;
        begin
            for (i = 0; i < 81; i = i + 1) begin
                board[i] = board_in_flat[i*4 +: 4]; // Extract 4 bits for each cell
            end
        end
    endtask

    // Task to copy internal board to flattened output
    task copy_output;
        integer i;
        begin
            board_out_flat = 324'b0; // Clear output
            for (i = 0; i < 81; i = i + 1) begin
                board_out_flat[i*4 +: 4] = board[i]; // Pack 4 bits for each cell
            end
        end
    endtask

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            done <= 0;
            solved <= 0;
            current_pos <= 0;
            current_val <= 1;
            stack_ptr <= 0;
            board_out_flat <= 324'b0;

            // Clear internal board
            for (temp_i = 0; temp_i < 81; temp_i = temp_i + 1) begin
                board[temp_i] <= 0;
            end
        end
        else begin
            case (state)
                IDLE: begin
                    if (start) begin
                        copy_input();
                        current_pos <= 0;
                        current_val <= 1;
                        stack_ptr <= 0;
                        state <= FIND_EMPTY;
                        done <= 0;
                        solved <= 0;
                    end
                end

                FIND_EMPTY: begin
                    current_row <= current_pos / 9;
                    current_col <= current_pos % 9;

                    if (current_pos >= 81) begin
                        // All cells filled - solved!
                        copy_output();
                        solved <= 1;
                        done <= 1;
                        state <= SOLVED_STATE;
                    end
                    else if (board[current_pos] != 0) begin
                        // Cell already filled, move to next
                        current_pos <= current_pos + 1;
                        // Stay in FIND_EMPTY state
                    end
                    else begin
                        // Found empty cell, try values
                        current_val <= 1;
                        current_row <= current_pos / 9;
                        current_col <= current_pos % 9;
                        state <= TRY_VALUE;
                    end
                end

                TRY_VALUE: begin
                    if (current_val > 9) begin
                        // No valid value found, backtrack
                        state <= BACKTRACK;
                    end
                    else begin
                        validate_placement(current_row, current_col, current_val);
                        if (is_valid_placement) begin
                            // Valid placement found
                            board[current_pos] <= current_val;
                            pos_stack[stack_ptr] <= current_pos;
                            val_stack[stack_ptr] <= current_val;
                            stack_ptr <= stack_ptr + 1;
                            current_pos <= current_pos + 1;
                            state <= FIND_EMPTY;
                        end
                        else begin
                            // Try next value
                            current_val <= current_val + 1;
                            // Stay in TRY_VALUE state
                        end
                    end
                end

                BACKTRACK: begin
                    if (stack_ptr == 0) begin
                        // No solution exists
                        copy_output();
                        solved <= 0;
                        done <= 1;
                        state <= FAILED;
                    end
                    else begin
                        // Pop from stack
                        stack_ptr <= stack_ptr - 1;
                        current_pos <= pos_stack[stack_ptr - 1];
                        current_val <= val_stack[stack_ptr - 1] + 1;
                        current_row <= pos_stack[stack_ptr - 1] / 9;
                        current_col <= pos_stack[stack_ptr - 1] % 9;
                        board[pos_stack[stack_ptr - 1]] <= 0; // Clear the cell
                        state <= TRY_VALUE;
                    end
                end

                SOLVED_STATE: begin
                    // Stay here until reset
                end

                FAILED: begin
                    // Stay here until reset  
                end

                default: begin
                    state <= IDLE;
                end
            endcase
        end
    end

endmodule