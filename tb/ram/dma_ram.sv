class dma_ram;
    bit [7:0] memory[bit[31:0]];

    function new();
        memory.delete();
    endfunction //new()

    function bit[31:0] read (bit[31:0] rd_addr);
        if (!memory.exists(rd_addr)) begin
            bit[31:0] data = $urandom();
            for (int i=0; i<4; i++)     
                memory[rd_addr+i]= data[(rd_addr*i) +:8];
        end

        return memory[rd_addr];        
    endfunction

    function void write (bit[31:0] wt_addr, bit[31:0] data);
        for (int i=0; i<4; i++) begin
            memory[wt_addr+i]= data[(wt_addr*i) +:8];
        end
    endfunction
endclass //dma_ram