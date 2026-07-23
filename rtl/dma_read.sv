module dma_write (
    input logic clk, rstn,
    input logic start,
    input bit[31:0] src_addr,
    input shortint len,
    output logic wt_en
);  
    shortint len_left;

    always_ff @(posedge clk) begin
        if (~rstn) begin
            
        end else begin
            if (start) begin
                
            end
        end
    end
    
endmodule