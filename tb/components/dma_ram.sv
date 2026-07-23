class dma_ram;
    bit [31:0] memory[bit[31:0]];

    function new();
        memory.delete();
    endfunction //new()

    function bit[31:0] read (bit[31:0] rd_addr);
        if (!memory.exists(rd_addr)) begin
            memory[rd_addr] = $urandom();
        end
        return memory[rd_addr];        
    endfunction

    function void write (bit[31:0] wt_addr, bit[31:0] data);
        memory[wt_addr] = data;
    endfunction
endclass //dma_ram