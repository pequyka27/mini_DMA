module dma_write (
    input logic clk, rstn,
    input logic start, empty,
    input bit[31:0] dst_addr,
    input shortint len,
    output logic wt_en, done,
    output bit[31:0] wt_addr
);
    localparam IDLE= 0, WRITE=1;

    logic state, next_state;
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
            IDLE: next_state<= (empty)? IDLE:WRITE;
            WRITE: next_state<= (len_left==0)? IDLE:WRITE;
        endcase
    end

    always_ff @(posedge clk) begin
        if (~rstn) begin
            wt_addr<= 0;
            len_left<= 0;
            wt_en<= 0;
            done<= 0;
        end else begin
            done<= 0;
            
            case (state)
                IDLE: begin
                    wt_en<= 0;

                    if (start&len>0) begin
                        wt_addr<= dst_addr;
                        len_left<= len;
                    end
                end
                WRITE: begin
                    if (~empty&len_left>0) begin
                        wt_en<= 1;

                        wt_addr<= (wt_en)? wt_addr+4: wt_addr;
                        len_left<= len_left-1;
                    end else begin
                        wt_en<= 0;

                        if (len_left==0&wt_en)
                            done<= 1;
                    end
                end
            endcase
        end
    end
    
endmodule