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

    function new(mailbox #(dma_tx) mon_sb, dma_ram dma_ram_h);
        this.mon_sb= mon_sb;  
        this.dma_ram_h= dma_ram_h;
    endfunction //new()

    task automatic run();
        forever begin
            mon_sb.get(item);

            if (item.start && ~item.busy) begin
                expected_rd.delete();
                expected_wt.delete();

                for (int i=0; i<item.len; i++) begin
                    expected_rd.push_back(item.src_addr+i);
                    expected_wt.push_back('{item.dst_addr+i,dma_ram_h.read(item.src_addr+i)});
                end
            end 
            if (item.rd_en) begin
                if (expected_rd.size()==0)
                    $error("Unexpected rd_en signal from DUT.");
                else begin
                    bit[31:0] expected_rd_addr= expected_rd.pop_front();
                    if (expected_rd_addr!==item.rd_addr)
                        $error("Read address mismatch. Expected: %h, Got: %h", expected_rd_addr, item.rd_addr);
                end
            end
            if (item.wt_en) begin
                if (expected_wt.size()==0)
                    $error("Unexpected wt_en signal from DUT.");
                else begin
                    addr_data_t write_item= expected_wt.pop_front();

                    if (write_item.addr!==item.wt_addr)
                        $error("Write address mismatch. Expected: %h, Got: %h", write_item.addr, item.wt_addr);
                    if (write_item.data!==item.wt_data)
                        $error("Write data mismatch. Expected: %h, Got: %h", write_item.data, item.wt_data);
                end
            end
        end
    endtask //automatic
endclass //dma_sb