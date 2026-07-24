module dma_write (
    input logic clk, rstn,
    input logic start, full, busy,
    input bit[31:0] src_addr,
    input shortint len,
    output logic wt_en, push,
    output bit[31:0] rd_addr
);  
    localparam IDLE= 0, READ=1;

    logic state, next_state;
    logic read_start;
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
            IDLE: next_state<= (read_start)? READ:IDLE;
            READ: next_state<= (len_left==1)? IDLE:READ;
        endcase
    end

    always_ff @(posedge clk) begin
        if (~rstn) begin
            rd_addr<= 0;
            len_left<= 0;
            push<= 0;
        end else begin
            if (state==IDLE&read_start) begin
                rd_addr<= src_addr;
                push<= 1;
                len_left<= len;
            end else begin
                rd_addr<= rd_addr+4;
                len_left<= len_left-1;
            end
        end
    end

    assign read_start= (len>0&&~busy);
    assign wt_en= (state==READ || (state==IDLE&&start&&len>0));
    
endmodule