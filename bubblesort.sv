module bubble_sort_unit (
    input  logic        clk,
    input  logic        rst_n,
    input  logic [31:0] addr,
    input  logic [31:0] write_data,
    input  logic        write_en,
    output logic [31:0] read_data,
    output logic        done
);

    logic [31:0] data [0:3];       // 4 element storage
    logic [1:0]  step;             // which step we're on (0,1,2,3)
    logic        busy;

    // ----------------------------------------
    // memory mapped writes from CPU (interface)
    // ----------------------------------------
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            busy <= 0;
            done <= 0;
            step <= 0;
        end
        else if (write_en) begin
            case (addr)
                32'h2000_0000: data[0] <= write_data;
                32'h2000_0004: data[1] <= write_data;
                32'h2000_0008: data[2] <= write_data;
                32'h2000_000C: data[3] <= write_data;
                32'h2000_0044: begin                   // start trigger
                    busy <= 1;
                    done <= 0;
                    step <= 0;
                end
            endcase
        end

        // ----------------------------------------
        // THIS IS THE ACTUAL SORT LOGIC
        // ----------------------------------------
        else if (busy) begin
            case (step)

                2'd0: begin
                    // step 1: compare [0,1] AND [2,3] at the same time
                    if (data[0] > data[1]) begin
                        data[0] <= data[1];     // swap
                        data[1] <= data[0];     // non-blocking so both
                    end                         // see old values, true swap
                    if (data[2] > data[3]) begin
                        data[2] <= data[3];
                        data[3] <= data[2];
                    end
                    step <= 2'd1;
                end

                2'd1: begin
                    // step 2: compare [0,2] AND [1,3] at the same time
                    if (data[0] > data[2]) begin
                        data[0] <= data[2];
                        data[2] <= data[0];
                    end
                    if (data[1] > data[3]) begin
                        data[1] <= data[3];
                        data[3] <= data[1];
                    end
                    step <= 2'd2;
                end

                2'd2: begin
                    // step 3: compare [1,2] — the middle two
                    if (data[1] > data[2]) begin
                        data[1] <= data[2];
                        data[2] <= data[1];
                    end
                    step <= 2'd3;
                end

                2'd3: begin
                    // done
                    busy <= 0;
                    done <= 1;
                end

            endcase
        end
    end

    // CPU reads results back out
    always_comb begin
        case (addr)
            32'h2000_0050: read_data = data[0];
            32'h2000_0054: read_data = data[1];
            32'h2000_0058: read_data = data[2];
            32'h2000_005C: read_data = data[3];
            32'h2000_0048: read_data = {31'b0, done};  // status
            default:       read_data = 32'b0;
        endcase
    end

endmodule
