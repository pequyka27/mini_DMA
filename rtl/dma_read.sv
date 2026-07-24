module dma_read (
    input logic clk, rstn,
    input logic start, full, busy,
    input bit[31:0] src_addr,
    input shortint len,
    output logic rd_en,
    output bit[31:0] rd_addr
);  
    localparam IDLE= 0, READ=1;

    logic state, next_state;
    logic read_start;
    shortint len_left;

    always_ff @(posedge clk) begin
        if (~rstn) begin
            state<= IDLE;
        end else begin
            state<= next_state;
        end
    end

    always_comb begin
        case (state) 
            IDLE: next_state<= (read_start)? READ:IDLE;
            READ: next_state<= (len_left==0)? IDLE:READ;
            default: next_state<= IDLE;
        endcase
    end

    always_ff @(posedge clk) begin
        if (~rstn) begin
            rd_addr<= 0;
            len_left<= 0;
        end else begin
            case (state)
                IDLE: begin
                    if (read_start) begin
                        rd_addr<= src_addr;
                        len_left<= len;
                    end
                end
                READ: begin
                    if (~full && len_left>0) begin
                        rd_addr<= (rd_en)? rd_addr+4 : rd_addr;
                        len_left<= len_left-1;
                    end
                end
            endcase
        end
    end

    assign read_start= (start && len>0 && ~busy);
    assign rd_en= (state==READ && ~full && len_left>0);
    
endmodule