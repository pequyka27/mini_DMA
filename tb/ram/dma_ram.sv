class dma_ram;
    bit [7:0] memory[bit[31:0]];

    function new();
        memory.delete();
    endfunction //new()

    function bit[31:0] read (bit[31:0] rd_addr);
        bit[31:0] data;
        if (!memory.exists(rd_addr)) begin
            data = $urandom();
            this.write(rd_addr, data);
            return data;
        end else begin
            for (int i=0; i<4; i++)     
                data[(i*8) +:8]= memory[rd_addr+i];
        end
            
        return data;        
    endfunction

    function void write (bit[31:0] wt_addr, bit[31:0] data);
        for (int i=0; i<4; i++) begin
            memory[wt_addr+i]= data[(i*8) +:8];
        end
    endfunction
endclass //dma_ram