
module tb_sync_fifo;

    // Configuration
localparam DATA_WIDTH = 8;
localparam DEPTH = 16;
localparam COUNT_WIDTH = 5;

    // DUT signals
    logic clk;
    logic rst;

    logic wr_en;
    logic rd_en;

    logic [DATA_WIDTH-1:0] data_in;
    logic [DATA_WIDTH-1:0] data_out;

    logic [COUNT_WIDTH-1:0] almost_full_threshold;
    logic [COUNT_WIDTH-1:0] almost_empty_threshold;

    logic full;
    logic empty;
    logic almost_full;
    logic almost_empty;

    logic [COUNT_WIDTH-1:0] count;

    // Scoreboard
    logic [7:0] expected_q[$];

    // DUT instantiation
    sync_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) DUT (

        .clk(clk),
        .rst(rst),

        .wr_en(wr_en),
        .data_in(data_in),

        .rd_en(rd_en),
        .data_out(data_out),

        .almost_full_threshold(almost_full_threshold),
        .almost_empty_threshold(almost_empty_threshold),

        .full(full),
        .empty(empty),
        .almost_full(almost_full),
        .almost_empty(almost_empty),

        .count(count)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // One transaction and scoreboard check
    task automatic apply_cycle(
        input logic w,
        input logic r,
        input logic [7:0] d
    );

        logic do_wr;
        logic do_rd;
        logic [7:0] expected_data;
        logic [7:0] removed_data;

        begin

            @(negedge clk);

            wr_en = w;
            rd_en = r;
            data_in = d;

            // Determine accepted operations before clock edge
            #1;

            do_wr = wr_en && !full;
            do_rd = rd_en && !empty;

            if (do_rd)
                expected_data = expected_q[0];

            @(posedge clk);

            // Update expected queue
            if (do_rd)
                removed_data = expected_q.pop_front();

            if (do_wr)
                expected_q.push_back(d);

            #1;

            // Check output data
            if (do_rd && data_out !== expected_data)
                $fatal(1, "DATA ERROR: Expected %0h, Got %0h",
                       expected_data, data_out);

            // Check occupancy
            if (count != expected_q.size())
                $fatal(1, "COUNT ERROR: Expected %0d, Got %0d",
                       expected_q.size(), count);

            // Check status flags
            if (full !== (expected_q.size() == DEPTH))
                $fatal(1, "FULL FLAG ERROR");

            if (empty !== (expected_q.size() == 0))
                $fatal(1, "EMPTY FLAG ERROR");

            if (almost_full !== (expected_q.size() >= 12))
                $fatal(1, "ALMOST FULL FLAG ERROR");

            if (almost_empty !== (expected_q.size() <= 2))
                $fatal(1, "ALMOST EMPTY FLAG ERROR");

        end

    endtask

    // Main test sequence
    integer i;

    initial begin

        rst = 1;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        almost_full_threshold = 12;
        almost_empty_threshold = 2;

        expected_q.delete();

        // Reset
        repeat (2) @(posedge clk);

        @(negedge clk);
        rst = 0;

        $display("RESET COMPLETED");

        // Test 1: Write 16 values
        $display("TEST 1: FIFO WRITE");

        for (i = 0; i < DEPTH; i = i + 1)
            apply_cycle(1'b1, 1'b0, i);

        // Test 2: Overflow attempt
        $display("TEST 2: OVERFLOW CHECK");

        apply_cycle(1'b1, 1'b0, 8'hAA);

        // Test 3: Read 5 values
        $display("TEST 3: FIFO READ");

        for (i = 0; i < 5; i = i + 1)
            apply_cycle(1'b0, 1'b1, 8'h00);

        // Test 4: Simultaneous read and write
        $display("TEST 4: SIMULTANEOUS READ/WRITE");

        for (i = 0; i < 5; i = i + 1)
            apply_cycle(1'b1, 1'b1, 8'hA0 + i);

        // Test 5: Read remaining values
        $display("TEST 5: EMPTY CHECK");

        while (expected_q.size() > 0)
            apply_cycle(1'b0, 1'b1, 8'h00);

        // Test 6: Underflow attempt
        apply_cycle(1'b0, 1'b1, 8'h00);

        // Test 7: Randomized operations
        $display("TEST 6: RANDOM TESTING");

        for (i = 0; i < 100; i = i + 1)
            apply_cycle(
                $urandom_range(0,1),
                $urandom_range(0,1),
                $urandom_range(0,255)
            );

        // Finish
        @(negedge clk);

        wr_en = 0;
        rd_en = 0;

        $display("--------------------------------");
        $display("ALL FIFO TESTS PASSED");
        $display("--------------------------------");

        $finish;

    end

endmodule
