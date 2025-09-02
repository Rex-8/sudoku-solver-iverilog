    // backtrack_controller.v
    // Sequential state machine to manage backtracking algorithm
    module backtrack_controller (
        input clk,
        input rst,
        input start_solve,
        input empty_cell_found,
        input puzzle_complete,
        input valid_placement,
        input [3:0] found_row,
        input [3:0] found_col,
        output reg [3:0] current_row,
        output reg [3:0] current_col,
        output reg [3:0] candidate_digit,
        output reg write_enable,
        output reg find_next_cell,
        output reg solver_done,
        output reg solver_failed
    );

        // State definitions
        localparam IDLE         = 3'b000;
        localparam FIND_CELL    = 3'b001;
        localparam TRY_DIGIT    = 3'b010;
        localparam PLACE_DIGIT  = 3'b011;
        localparam NEXT_CELL    = 3'b100;
        localparam BACKTRACK    = 3'b101;
        localparam COMPLETE     = 3'b110;
        localparam FAILED       = 3'b111;
        
        reg [2:0] state, next_state;
        
        // Stack for backtracking - stores position and digit of filled cells
        reg [3:0] stack_row [80:0];
        reg [3:0] stack_col [80:0]; 
        reg [3:0] stack_digit [80:0];
        reg [6:0] stack_ptr; // Points to next empty position
        
        // Digit attempt tracking
        reg [3:0] max_digit_tried [80:0]; // Track max digit tried at each stack level
        
        integer i;
        
        // State register
        always @(posedge clk or posedge rst) begin
            if (rst) begin
                state <= IDLE;
                current_row <= 4'd0;
                current_col <= 4'd0;
                candidate_digit <= 4'd1;
                stack_ptr <= 7'd0;
                for (i = 0; i <= 80; i = i + 1) begin
                    stack_row[i] <= 4'd0;
                    stack_col[i] <= 4'd0;
                    stack_digit[i] <= 4'd0;
                    max_digit_tried[i] <= 4'd0;
                end
            end else begin
                state <= next_state;
            end
        end
        
        // State transition logic
        always @(*) begin
            next_state = state;
            write_enable = 1'b0;
            find_next_cell = 1'b0;
            solver_done = 1'b0;
            solver_failed = 1'b0;
            
            case (state)
                IDLE: begin
                    if (start_solve) begin
                        next_state = FIND_CELL;
                    end
                end
                
                FIND_CELL: begin
                    find_next_cell = 1'b1;
                    if (puzzle_complete) begin
                        next_state = COMPLETE;
                    end else if (empty_cell_found) begin
                        next_state = TRY_DIGIT;
                    end else begin
                        next_state = FAILED; // No empty cells but not complete
                    end
                end
                
                TRY_DIGIT: begin
                    if (candidate_digit > 4'd9) begin
                        next_state = BACKTRACK;
                    end else if (valid_placement) begin
                        next_state = PLACE_DIGIT;
                    end else begin
                        // Try next digit (handled in sequential block)
                    end
                end
                
                PLACE_DIGIT: begin
                    write_enable = 1'b1;
                    next_state = NEXT_CELL;
                end
                
                NEXT_CELL: begin
                    next_state = FIND_CELL;
                end
                
                BACKTRACK: begin
                    if (stack_ptr == 0) begin
                        next_state = FAILED; // No more cells to backtrack to
                    end else begin
                        next_state = TRY_DIGIT;
                    end
                end
                
                COMPLETE: begin
                    solver_done = 1'b1;
                end
                
                FAILED: begin
                    solver_failed = 1'b1;
                end
            endcase
        end
        
        // Sequential operations
        always @(posedge clk) begin
            if (!rst) begin
                case (state)
                    FIND_CELL: begin
                        if (empty_cell_found) begin
                            current_row <= found_row;
                            current_col <= found_col;
                            candidate_digit <= max_digit_tried[stack_ptr] + 1;
                        end
                    end
                    
                    TRY_DIGIT: begin
                        if (candidate_digit <= 4'd9 && !valid_placement) begin
                            candidate_digit <= candidate_digit + 1;
                        end
                    end
                    
                    PLACE_DIGIT: begin
                        // Push current state onto stack
                        stack_row[stack_ptr] <= current_row;
                        stack_col[stack_ptr] <= current_col;
                        stack_digit[stack_ptr] <= candidate_digit;
                        max_digit_tried[stack_ptr] <= candidate_digit;
                        stack_ptr <= stack_ptr + 1;
                        max_digit_tried[stack_ptr + 1] <= 4'd0; // Reset for next level
                    end
                    
                    BACKTRACK: begin
                        if (stack_ptr > 0) begin
                            // Pop from stack
                            stack_ptr <= stack_ptr - 1;
                            current_row <= stack_row[stack_ptr - 1];
                            current_col <= stack_col[stack_ptr - 1];
                            // Clear the cell (will be done by writing 0)
                            candidate_digit <= stack_digit[stack_ptr - 1] + 1;
                            max_digit_tried[stack_ptr - 1] <= stack_digit[stack_ptr - 1];
                            // Write 0 to clear the cell
                            write_enable = 1'b1;
                        end
                    end
                endcase
            end
        end

    endmodule