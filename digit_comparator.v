// digit_comparator.v - Custom Logic Gate Implementation for Digit Comparison
module digit_comparator (
    input [3:0] cell_value,
    input [3:0] target_digit,
    input [6:0] cell_pos,
    input [6:0] current_pos,
    output match
);

    wire equal_digits, same_position, not_same_position;
    wire [3:0] xor_result;
    
    // XOR gate implementation for equality checking
    assign xor_result[0] = cell_value[0] ^ target_digit[0];
    assign xor_result[1] = cell_value[1] ^ target_digit[1]; 
    assign xor_result[2] = cell_value[2] ^ target_digit[2];
    assign xor_result[3] = cell_value[3] ^ target_digit[3];
    
    // NOR gate to check if all bits are equal (all XOR results are 0)
    assign equal_digits = ~(xor_result[0] | xor_result[1] | xor_result[2] | xor_result[3]);
    
    // Check if we're comparing the cell with itself
    wire [6:0] pos_xor;
    assign pos_xor = cell_pos ^ current_pos;
    assign same_position = ~(|pos_xor);
    assign not_same_position = ~same_position;
    
    // Match if digits are equal AND not the same position AND cell is not empty
    wire not_empty;
    assign not_empty = |cell_value; // OR of all bits to check if non-zero
    
    assign match = equal_digits & not_same_position & not_empty;

endmodule