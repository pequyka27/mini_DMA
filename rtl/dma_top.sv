module dma_top (
    input logic clk, rstn,
    input logic start, 
    input logic[31:0] src_addr, dst_addr, 
    input shortint len,
    input logic[31:0] rd_data,

    output logic busy, done, error, 
    output logic[31:0] rd_addr, wt_addr,
    output logic rd_en, wt_en,
    output logic[31:0] wt_data
);
    logic empty, full, push, pop;
    logic rd_en_next;

    dma_fifo #(.DEPTH(128), .LENGTH(32)) buffer (.clk(clk),
                     .rstn(rstn),
                     .push(push),
                     .pop(pop),
                     .din(rd_data), 
                     .full(full),
                     .empty(empty),
                     .dout(wt_data));

    dma_read reader (.clk(clk),
                     .rstn(rstn),
                     .start(start),
                     .full(full),
                     .busy(busy),
                     .src_addr(src_addr),
                     .len(len),
                     .rd_en(rd_en),
                     .rd_addr(rd_addr));

    dma_write writer (.clk(clk),
                      .rstn(rstn),
                      .start(start),
                      .empty(empty),
                      .done(done),
                      .dst_addr(dst_addr),
                      .len(len),
                      .wt_addr(wt_addr),
                      .wt_en(wt_en));

    always_ff @(posedge clk) begin
        if (~rstn) begin
            rd_en_next<= 0;
            busy<= 0;
        end else begin
            rd_en_next<= rd_en;
            if (start&&~busy)
                busy<= 1;
            else if (done)
                busy<= 0;
            else 
                busy<= busy;
        end
    end

    assign pop= wt_en;
    assign push= rd_en_next;
    assign error= (start&&len<=0 || start&&busy);
endmodule