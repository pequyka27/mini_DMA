class dma_sb;
    mailbox #(dma_tx) mon_sb;

    dma_ram dma_ram_h;
    dma_tx expected_value;
    dma_tx get_value;

    function new(mailbox #(dma_tx) mon_sb, dma_ram dma_ram_h);
        this.mon_sb= mon_sb;  
        this.dma_ram_h= dma_ram_h;
        expected_value= new();
    endfunction //new()

    task automatic ref_model();
        
    endtask //automatic

    task automatic comparator();
        
    endtask //automatic

    task automatic run();
        mon_sb.get(get_value);
    endtask //automatic
endclass //dma_sb