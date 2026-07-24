module dma_write (
    input logic clk, rstn,
    input logic start, empty, busy,
    input bit[31:0] dst_addr,
    input shortint len,
    output logic pop, wt_en, done
);
    localparam IDLE= 0, WRITE=1;

    logic state, next_state;
    shortint len_left;
    bit[31:0] wt_addr;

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
            WRITE: next_state<= (len_left==1 || empty)? IDLE:WRITE;
        endcase
    end

    always_ff @(posedge clk) begin
        if (~rstn) begin
            wt_addr<= 0;
            len_left<= 0;
            pop<= 0;
            wt_en<= 0;
            done<= 0;
        end else begin
            done<= 0;
            
            case (state)
                IDLE: begin
                    pop<= 0;
                    wt_en<= 0;

                    if (start&len>0&&~busy) begin
                        wt_addr<= dst_addr;
                        len_left<= len;
                    end
                end
                WRITE: begin
                    if (~empty&len_left>0) begin
                        pop<= 1;
                        wt_en<= 1;

                        wt_addr<= (wt_en)? wt_addr+4: wt_addr;
                        len_left<= len_left-1;
                    end else begin
                        pop<= 0;
                        wt_en<= 0;

                        if (len_left==0&wt_en)
                            done<= 1;
                    end
                end
            endcase
        end
    end
    
endmodule