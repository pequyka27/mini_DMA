module dma_fifo #(parameter LENGTH=32, DEPTH= 128) (
    input logic clk, rstn,
    input logic push, pop,
    input bit[31:0] din, 
    output logic full, empty,
    output bit[31:0] dout
);

    bit[LENGTH-1:0] fifo [0:DEPTH-1];

    shortint size= 0;
    shortint wt_h= 0, rd_h= 0;

    always_ff @(posedge clk) begin
        if (~rstn) begin
            wt_h<= 0;
            rd_h<= 0;
            size<= 0; 
        end else begin
            if (push&&~full) begin
                fifo[wt_h]<= din;
                wt_h<= (wt_h+1)%DEPTH;
            end
            if (pop&&~empty) begin
                
                rd_h<= (rd_h+1)%DEPTH;
            end

            case ({push&&~full,pop&&~empty})
                2'b10:  size<= size+1;
                2'b01:  size<= size-1;
                default:size<= size;
            endcase

        end
    end

    assign full= (size==DEPTH);
    assign empty= (size==0);
    assign dout= fifo[rd_h];
    
endmodule