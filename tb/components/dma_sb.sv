class dma_sb;
    mailbox #(dma_tx) mon_sb;
    dma_tx expected_value;

    function new(mailbox #(dma_tx) mon_sb);
        this.mon_sb= mon_sb;  
        expected_value= new();
    endfunction //new()

    task automatic ref_model();
        
    endtask //automatic

    task automatic comparator();
        
    endtask //automatic

    task automatic run();
        mon_sb.get()
    endtask //automatic
endclass //dma_sb