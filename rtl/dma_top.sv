module dma_top (
    input logic clk, rstn,
    input logic start, 
    input logic[31:0] src_addr, dst_addr, 
    input int unsigned len,
    input logic[31:0] rd_data,

    output logic busy, done, error, 
    output logic[31:0] rd_addr, wt_addr,
    output logic rd_en, wt_en,
    output logic[31:0] wt_data
);
    localparam MAX_LEN= 128;

    logic empty, almost_full;
    logic push, pop;
    logic rd_done, wt_done;

    dma_fifo #(.DEPTH(MAX_LEN), .LENGTH(32)) buffer (.clk(clk),
                                                 .rstn(rstn),
                                                 .push(push),
                                                 .pop(pop),
                                                 .din(rd_data),
                                                 .empty(empty),
                                                 .dout(wt_data),
                                                 .almost_full(almost_full));

    dma_read reader (.clk(clk),
                     .rstn(rstn),
                     .start(start),
                     .almost_full(almost_full),
                     .src_addr(src_addr),
                     .len(len),
                     .rd_en(rd_en),
                     .push(push),
                     .rd_done(rd_done),
                     .rd_addr(rd_addr));

    dma_write writer (.clk(clk),
                      .rstn(rstn),
                      .start(start),
                      .empty(empty),
                      .dst_addr(dst_addr),
                      .len(len),
                      .wt_en(wt_en),
                      .pop(pop),
                      .wt_done(wt_done),
                      .wt_addr(wt_addr));

    always_ff @(posedge clk or negedge rstn) begin
        if (~rstn)
            busy<= 0;
        else begin
            if (done) 
                busy<= 0;
            else if (start && ~busy && !error) 
                busy<= 1;
        end 
    end

    assign done= (rd_done &&wt_done);
    assign error= (start&&len<=0 || start&&busy || start&&len>MAX_LEN);
endmodule