module dma_write (
    input logic clk, rstn,
    input logic start, empty,
    input bit[31:0] dst_addr,
    input int unsigned len,
    output logic wt_en, pop, wt_done,
    output bit[31:0] wt_addr
);
    localparam IDLE= 0, WRITE=1;

    logic state, next_state;
    int unsigned wt_cnt, wt_len;


    always_ff @(posedge clk or negedge rstn) begin
        if (~rstn) begin
            state<= IDLE;
        end else begin
            state<= next_state;
        end
    end

    always_comb begin
        case (state)
            IDLE:   next_state= (start && len > 0)? WRITE:IDLE;  
            WRITE:  next_state= (wt_done)? IDLE:WRITE;
        endcase
    end

    always_ff @(posedge clk or negedge rstn) begin
        if (~rstn) begin
            wt_cnt<= 0;
            wt_len<= 0;
            wt_addr<= 0;
            wt_en<= 0;
            pop<= 0;
        end else begin
            case (state) 
                IDLE: begin
                    pop<= 0;
                    wt_en<= 0;
                    if (start &&len>0) begin
                        wt_addr<= dst_addr;
                        wt_len<= len;
                        wt_cnt<= 0;
                    end
                end     
                WRITE: begin
                    wt_en<= pop;
                    if (wt_en) begin
                        wt_addr<= wt_addr + 4;
                    end

                    if (wt_cnt<wt_len &&~empty) begin
                        pop<= 1;
                        wt_cnt<= wt_cnt+1;
                    end else 
                        pop<= 0;
                end
            endcase
        end
    end

    assign wt_done= (state==WRITE && wt_cnt>=wt_len &&~wt_en &&~pop);
    
endmodule