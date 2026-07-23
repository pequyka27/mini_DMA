module mini_dma (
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

    localparam IDLE= 0, RD_REQ= 1, WAIT_RD= 2, WAIT_WT= 3;

    logic[1:0] state, next_state;
    shortint len_left;

    always_ff @(posedge clk) begin
        if (~rstn) begin
            state<= 0;
        end else begin
            state<= next_state;
        end
    end

    always_comb begin
        case (state)
            IDLE:       next_state= (start&&len>0)? RD_REQ:IDLE;
            RD_REQ:     next_state= WAIT_RD;
            WAIT_RD:    next_state= WAIT_WT;
            WAIT_WT:    next_state= (len_left!=0 || len_left==0&&start)? RD_REQ:IDLE;
        endcase
    end

    always_ff @(posedge clk) begin
        if (~rstn) begin
            rd_addr<= 0;
            wt_addr<= 0;
            len_left<= 0;
        end else begin
            if (state==IDLE&&start || state==WAIT_WT&&len_left==0&&start) begin
                rd_addr<= src_addr;
                wt_addr<= dst_addr;
                len_left<= len-1;
            end else if (state==WAIT_WT) begin
                rd_addr<= rd_addr+4;
                wt_addr<= wt_addr+4;
                len_left<= len_left-1;
            end
        end
    end

    assign wt_data= rd_data;

    always_comb begin
        rd_en= (state==RD_REQ);
        wt_en= (state==WAIT_WT);

        busy= (state==IDLE)? 0:1;
        done= (state==WAIT_WT&&len_left==0);
        error= (start&&len<=0) || (start&&busy);
    end
    
endmodule