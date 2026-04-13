module bubble_sort_unit (
    input  logic        clk,
    input  logic        rst_n,

    // memory mapped interface (from CPU)
    input  logic [31:0] addr,
    input  logic [31:0] write_data,
    input  logic        write_en,
    output logic [31:0] read_data,

    // status
    output logic        done
);

    // the unit's own internal registers
    logic [31:0] data_store [0:15];  // holds up to 16 elements
    logic [31:0] element_count;
    logic        start;
    logic        busy;

    // respond to CPU writes
    always_ff @(posedge clk) begin
        if (write_en) begin
            case (addr)
                32'h2000_0000: data_store[0]  <= write_data;
                32'h2000_0004: data_store[1]  <= write_data;
                // ... etc
                32'h2000_0040: element_count  <= write_data;
                32'h2000_0044: start          <= 1;  // trigger
            endcase
        end
    end

endmodule
