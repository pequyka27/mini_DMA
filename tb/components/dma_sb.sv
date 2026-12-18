typedef struct {
    bit[31:0] addr;
    bit[31:0] data;
} addr_data_t;


class dma_sb;
    mailbox #(dma_tx) mon_sb;
    dma_ram dma_ram_h;
    dma_tx item;

    bit[31:0] rd_addr_exp[$];
    addr_data_t wt_exp[$];
    bit[31:0] rd_data_exp[$];
    int tx_cnt, pass, fail;

    function new(mailbox #(dma_tx) mon_sb, dma_ram dma_ram_h);
        this.mon_sb= mon_sb;  
        this.dma_ram_h= dma_ram_h;
        tx_cnt= 0;
        pass= 0;
        fail= 0;
    endfunction //new()

    task automatic run();
        forever begin
            mon_sb.get(item);

            if (item.start)
                tx_cnt++;

            if (item.start && !item.error) begin
                rd_addr_exp.delete();
                wt_exp.delete();
                rd_data_exp.delete();

                for (int i=0; i<item.len; i++) begin: pre_calculate_expect
                    bit[31:0] data = dma_ram_h.read(item.src_addr+i*4);
                    rd_addr_exp.push_back(item.src_addr+i*4);
                    rd_data_exp.push_back(data);
                    wt_exp.push_back('{item.dst_addr+i*4, data});
                end
            end 
            if (item.rd_en) begin
                if (rd_addr_exp.size()==0) begin
                    $error("Unexpected rd_en signal from DUT.");
                    fail++;
                end else begin
                    bit[31:0] exp_addr= rd_addr_exp.pop_front();
                    if (exp_addr!==item.rd_addr) begin
                        $error("Read address mismatch. Expected: %h, Got: %h", exp_addr, item.rd_addr);
                        fail++;
                    end else begin
                        pass++;
                    end
                end
            end
            if (item.wt_en) begin
                if (wt_exp.size()==0) begin
                    $error("Unexpected wt_en signal from DUT.");
                    fail++;
                end else begin
                    addr_data_t write_item= wt_exp.pop_front();

                    if (write_item.addr!==item.wt_addr) begin
                        $error("Write address mismatch. Expected: %h, Got: %h", write_item.addr, item.wt_addr);
                        fail++;
                    end else
                        pass++;
                    if (write_item.data!==item.wt_data) begin
                        $error("Write data mismatch. Expected: %h, Got: %h", write_item.data, item.wt_data);
                        fail++;
                    end else
                        pass++;
                end
            end
        end
    endtask //automatic

    function void report;
        $display("\n =============================================");
        $display("              SCOREBOARD REPORT");
        $display("---------------------------------------------");
        $display("    Total DMA transfers: %d.", tx_cnt);
        $display("    Total checks passed: %d.", pass);
        $display("    Total checks failed: %d.", fail);
        if (fail==0) 
            $display("                                TEST PASSED.");
        else 
            $display("                                TEST FAILED.");
        $display("==============================================");
    endfunction
endclass //dma_sb
