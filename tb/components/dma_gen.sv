class dma_gen;
    dma_tx dma_tx_h;
    mailbox #(dma_tx) seq_drv;


    function new(mailbox #(dma_tx) seq_drv);
        this.seq_drv = seq_drv;
    endfunction

    task automatic run_random_basic(int n);
        repeat (n) begin
            dma_tx_h= new();
            
            assert(dma_tx_h.randomize() with {rstn==1;})
            else $fatal(1,"Randomized fail.");

            seq_drv.put(dma_tx_h);
        end
        
    endtask //automatic

    task automatic run_random_rstn(int n);
        repeat (n) begin
            dma_tx_h= new();
            
            assert(dma_tx_h.randomize())
            else $fatal(1,"Randomized fail.");

            seq_drv.put(dma_tx_h);
        end
    endtask //automatic

    task automatic run_direct_len(int n);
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
    
endclass //dma_gen