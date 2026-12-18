
module sync_fifo #(
    parameter int DATA_WIDTH = 8,
    parameter int DEPTH = 16,

    parameter int PTR_WIDTH =
                    (DEPTH <= 1) ? 1 : $clog2(DEPTH),

    parameter int COUNT_WIDTH =
                    (DEPTH <= 1) ? 1 : $clog2(DEPTH + 1)
)(
    input  logic clk,
    input  logic rst,

    // Write interface
    input  logic wr_en,
    input  logic [DATA_WIDTH-1:0] data_in,

    // Read interface
    input  logic rd_en,
    output logic [DATA_WIDTH-1:0] data_out,

    // Programmable thresholds
    input logic [COUNT_WIDTH-1:0] almost_full_threshold,
    input logic [COUNT_WIDTH-1:0] almost_empty_threshold,

    // Status outputs
    output logic full,
    output logic empty,
    output logic almost_full,
    output logic almost_empty,

    // FIFO occupancy
    output logic [COUNT_WIDTH-1:0] count
);

    // FIFO storage memory
    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // Read and write pointers
    logic [PTR_WIDTH-1:0] wr_ptr;
    logic [PTR_WIDTH-1:0] rd_ptr;

    // Accepted read/write operations
    logic wr_accept;
    logic rd_accept;

    // Status flags
    assign full  = (count == DEPTH);
    assign empty = (count == 0);

    assign almost_full =
              (count >= almost_full_threshold);

    assign almost_empty =
              (count <= almost_empty_threshold);

    // Operation control
    assign wr_accept = wr_en && !full;
    assign rd_accept = rd_en && !empty;

    // Sequential FIFO operation
    always_ff @(posedge clk) begin

        if (rst) begin

            wr_ptr  <= '0;
            rd_ptr  <= '0;
            count   <= '0;
            data_out <= '0;

        end

        else begin

            // Write operation
            if (wr_accept) begin

                mem[wr_ptr] <= data_in;

                if (wr_ptr == DEPTH - 1)
                    wr_ptr <= '0;
                else
                    wr_ptr <= wr_ptr + 1'b1;

            end

            // Read operation
            if (rd_accept) begin

                data_out <= mem[rd_ptr];

                if (rd_ptr == DEPTH - 1)
                    rd_ptr <= '0;
                else
                    rd_ptr <= rd_ptr + 1'b1;

            end

            // Occupancy counter
            case ({wr_accept, rd_accept})

                2'b10:
                    count <= count + 1'b1;

                2'b01:
                    count <= count - 1'b1;

                default:
                    count <= count;

            endcase

        end

    end

endmodule

