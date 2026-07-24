typedef struct  {
    bit[31:0] addr;
    bit[31:0] data;
} addr_data_t;


class dma_sb;
    mailbox #(dma_tx) mon_sb;

    dma_ram dma_ram_h;
    dma_tx item;

    bit[31:0] expected_rd[$];
    addr_data_t expected_wt[$];
    bit[31:0] src_data_buf[$];
    bit[31:0] cur_dst_addr;
    int wt_count, rd_count;
    int pass, fail;

    function new(mailbox #(dma_tx) mon_sb, dma_ram dma_ram_h);
        this.mon_sb= mon_sb;  
        this.dma_ram_h= dma_ram_h;
        pass= 0;
        fail= 0;
    endfunction //new()

    task automatic run();
        forever begin
            mon_sb.get(item);

            if (item.start) begin
                expected_rd.delete();
                expected_wt.delete();
                src_data_buf.delete();
                cur_dst_addr= item.dst_addr;
                wt_count= 0;
                rd_count= 0;

                if (!item.error) begin
                    for (int i=0; i<item.len; i++) begin
                        expected_rd.push_back(item.src_addr+i*4);
                        src_data_buf.push_back(dma_ram_h.read(item.src_addr+i*4));
                    end
                end
            end 
            if (item.rd_en) begin
                if (expected_rd.size()==0) begin
                    $error("Unexpected rd_en signal from DUT.");
                    fail++;
                end else begin
                    bit[31:0] expected_rd_addr= expected_rd.pop_front();
                    if (expected_rd_addr!==item.rd_addr) begin
                        $error("Read address mismatch. Expected: %h, Got: %h", expected_rd_addr, item.rd_addr);
                        fail++;
                    end else begin
                        pass++;
                        expected_wt.push_back('{cur_dst_addr+wt_count*4, src_data_buf[rd_count]});
                        wt_count++;
                        rd_count++;
                    end
                end
            end
            if (item.wt_en) begin
                if (expected_wt.size()==0) begin
                    $error("Unexpected wt_en signal from DUT.");
                    fail++;
                end else begin
                    addr_data_t write_item= expected_wt.pop_front();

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
        $display("\n=============================================");
        $display("              SCOREBOARD REPORT");
        $display("---------------------------------------------");
        $display("    Total checks passed: %0d.", pass);
        $display("    Total checks failed: %0d.", fail);
        if (fail==0) 
            $display("                               TEST PASSED.");
        else 
            $display("                               TEST FAILED.");
        $display("=============================================");
    endfunction
endclass //dma_sb