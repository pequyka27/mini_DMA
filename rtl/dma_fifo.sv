module dma_fifo #(parameter LENGTH=32, DEPTH= 128) (
    input logic clk, rstn,
    input logic push, pop,
    input bit[31:0] din, 
    output logic almost_full, empty,
    output bit[31:0] dout
);
    localparam ADDR_WIDTH= $clog2(DEPTH);

    bit[LENGTH-1:0] fifo [0:DEPTH-1];
    bit[ADDR_WIDTH:0] wt_h, rd_h;
    bit[ADDR_WIDTH:0] size;
    logic full;
    logic push_en, pop_en;

    always_ff @(posedge clk or negedge rstn) begin
        if (~rstn) begin
            wt_h<= 0;
            rd_h<= 0;
            dout<= 0;
        end else begin
            if (push_en) begin
                fifo[wt_h[ADDR_WIDTH-1:0]]<= din;
                wt_h<= wt_h+1;
            end
            if (pop_en) begin
                dout<= fifo[rd_h[ADDR_WIDTH-1:0]];
                rd_h<= rd_h+1;
            end
        end
    end

    assign push_en= push &&(~full | pop);
    assign pop_en= (pop &&~empty);

    assign size= (wt_h-rd_h);
    assign empty= (wt_h==rd_h);
    assign full= (size>=DEPTH);
    assign almost_full= (size>=(DEPTH-1));
    
endmodule