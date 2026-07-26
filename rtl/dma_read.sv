module dma_read (
    input logic clk, rstn,
    input logic start, almost_full,
    input bit[31:0] src_addr,
    input int unsigned len,
    output logic rd_en, push, rd_done,
    output bit[31:0] rd_addr
);  
    localparam IDLE= 0, READ=1;

    logic state, next_state;
    logic rd_valid;
    int unsigned rd_len, rd_cnt;

    always_ff @(posedge clk or negedge rstn) begin
        if (~rstn) begin
            state<= IDLE;
        end else begin
            state<= next_state;
        end
    end

    always_comb begin
        case (state)
            IDLE:   next_state= (rd_valid)? READ:IDLE;   
            READ:   next_state= (rd_done)? IDLE:READ;
        endcase
    end

    always_ff @(posedge clk or negedge rstn) begin
        if (~rstn) begin
            rd_addr<= 0;
            rd_en<= 0;
            rd_len<= 0;
            rd_cnt<= 0;
            push<= 0;
        end else begin
            push<= rd_en;
            case (state)
                IDLE: begin
                    rd_en<= 0;
                    if (rd_valid) begin
                        rd_addr<= src_addr;
                        rd_len<= len;
                        rd_en<= 1;
                        rd_cnt<= 1;
                    end
                end 
                READ: begin
                    if (rd_cnt<rd_len &&~almost_full) begin
                        rd_addr<= rd_addr+4;
                        rd_cnt<= rd_cnt+1;
                        rd_en<= 1;
                    end else begin
                        rd_en<=0;
                        rd_addr<= rd_addr;
                        rd_cnt<= rd_cnt;
                    end
                end
            endcase
        end
    end

    assign rd_done= (rd_cnt>=rd_len &&~rd_en &&~push);
    assign rd_valid= (start &&len>0 &&~almost_full);
endmodule