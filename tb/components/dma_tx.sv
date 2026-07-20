class dma_tx;
    rand logic rstn;
    rand shortint len;
    rand logic[31:0] src_addr, dst_addr;
    rand logic[31:0] rd_data;

    logic busy, done, error;
    logic[31:0] rd_addr, wt_addr;
    logic rd_en, wt_en;
    logic[31:0] wt_data;

    constraint rstn_rate {
        rstn dist {1:/990, 0:/10};
    }

    function bit compare(dma_tx other);
        bit identical;
        
        if (this.busy!==other.busy) begin
            identical=0;
            $display("Time: %0t: 'busy' flag expected: %b, got: %b",this.busy, other.busy);
        end
        if (this.done!==other.done) begin
            identical=0;
            $display("Time: %0t: done flag expected: %b, got: %b",this.done, other.done);
        end
        if (this.error!==other.error) begin
            identical=0;
            $display("Time: %0t: error flag expected: %b, got: %b",this.error, other.error);
        end
        if (this.rd_addr!==other.rd_addr) begin
            identical=0;
            $display("Time: %0t: read address expected: %h, got: %h",this.rd_addr, other.rd_addr);
        end
        if (this.wt_addr!==other.wt_addr) begin
            identical=0;
            $display("Time: %0t: write address expected: %h, got: %h",this.wt_addr, other.wt_addr);
        end
        if (this.rd_en!==other.rd_en) begin
            identical=0;
            $display("Time: %0t: 'read enable' flag expected: %b, got: %b",this.rd_en, other.rd_en);
        end
        if (this.wt_en!==other.wt_en) begin
            identical=0;
            $display("Time: %0t: 'write enable' flag expected: %b, got: %b",this.wt_en, other.wt_en);
        end
        if (this.wt_data!==other.wt_data) begin
            identical=0;
            $display("Time: %0t: write data expected: %h, got: %h",this.wt_data, other.wt_data);
        end
        
        return identical;
    endfunction
endclass //dma_tx
