virtual class dma_seq;
    dma_tx dma_tx_h;
    mailbox #(dma_tx) seq_drv;
    int n;
    

    function new(mailbox #(dma_tx) seq_drv, int n);
        this.seq_drv= seq_drv;
        this.n= n;
    endfunction

    pure virtual task run();
endclass //dma_seq

class dma_seq_random_basic extends dma_seq;
    function new(mailbox #(dma_tx) seq_drv, int n);
        super.new(seq_drv, n);
    endfunction

    task  run();
        repeat (n) begin
            dma_tx_h= new();
            
            assert(dma_tx_h.randomize() with {rstn==1;})
            else $fatal(1,"Randomized fail.");

            seq_drv.put(dma_tx_h);
        end
    endtask 
endclass //dma_seq_random_basic

class dma_seq_random_rstn extends dma_seq;
    function new(mailbox #(dma_tx) seq_drv, int n);
        super.new(seq_drv, n);
    endfunction

    task automatic run();
        repeat (n) begin
            dma_tx_h= new();
            
            assert(dma_tx_h.randomize())
            else $fatal(1,"Randomized fail.");

            seq_drv.put(dma_tx_h);
        end
    endtask //automatic
endclass //dma_seq_random_rstn

class dma_seq_direct_len extends dma_seq;
    function new(mailbox #(dma_tx) seq_drv, int n);
        super.new(seq_drv, n);
    endfunction

    task automatic run();
        for (int i=0; i<n; i++) begin
            dma_tx_h= new();
            
            assert(dma_tx_h.randomize() with {
                rstn == 1;
                if (i<n/3) 
                    len == 0;
                else if (i<(2*n)/3)
                    len == 1;
                else
                    len == 127;
            })
            else $fatal(1,"Randomized fail.");

            seq_drv.put(dma_tx_h);
        end
    endtask //automatic
endclass //dma_seq_direct_len

class dma_seq_random_back2back extends dma_seq;
    function new(mailbox #(dma_tx) seq_drv, int n);
        super.new(seq_drv, n);
    endfunction

    task automatic run();
        repeat (n) begin
            dma_tx_h= new();
            
            assert(dma_tx_h.randomize())
            else $fatal(1,"Randomized fail.");

            seq_drv.put(dma_tx_h);
        end
    endtask //automatic
endclass //dma_seq_random_rstn