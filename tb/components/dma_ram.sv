class dma_ram;
    bit [7:0] memory[bit[31:0]];

    function new();
        memory.delete();
    endfunction //new()

    function bit[31:0] read (bit[31:0] rd_addr);
        bit[31:0] data;

        data[7:0]= (memory.exists(rd_addr+0))? memory[rd_addr+0]:8'b0;
        data[15:8]= (memory.exists(rd_addr+1))? memory[rd_addr+1]:8'b0;
        data[23:16]= (memory.exists(rd_addr+2))? memory[rd_addr+2]:8'b0;
        data[31:24]= (memory.exists(rd_addr+3))? memory[rd_addr+3]:8'b0;

        return data;        
    endfunction

    function void write (bit[31:0] wt_addr, bit[31:0] data);
        memory[wt_addr+0]= data[7:0];
        memory[wt_addr+1]= data[15:8];
        memory[wt_addr+2]= data[23:16];
        memory[wt_addr+3]= data[31:24];
    endfunction
endclass //dma_ram