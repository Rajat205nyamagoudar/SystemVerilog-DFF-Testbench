// 1. TRANSACTION
class transaction;
  rand bit din;    
  bit dout;        
  
  function transaction copy();
    copy = new();   
    copy.din = this.din;  
    copy.dout = this.dout;  
  endfunction
  
  function void display(input string tag);
    $display("[%0s] : DIN : %0b DOUT : %0b", tag, din, dout); 
  endfunction
endclass
 
// 2. GENERATOR
class generator;
  transaction tr;  
  mailbox #(transaction) mbx;      
  mailbox #(transaction) mbxref;   
  event sconext; 
  event done;    
  int count;     
 
  function new(mailbox #(transaction) mbx, mailbox #(transaction) mbxref);
    this.mbx = mbx;  
    this.mbxref = mbxref; 
    tr = new(); 
  endfunction
  
  task run();
    repeat(count) begin
      assert(tr.randomize) else $error("[GEN] : RANDOMIZATION FAILED");
      mbx.put(tr.copy); 
      mbxref.put(tr.copy); 
      tr.display("GEN"); 
      @(sconext); 
    end
    ->done; 
  endtask
endclass
 
// 3. DRIVER
class driver;
  transaction tr; 
  mailbox #(transaction) mbx; 
  virtual dff_if vif; 
  
  function new(mailbox #(transaction) mbx);
    this.mbx = mbx; 
  endfunction
  
  task reset();
    vif.rst <= 1'b1; 
    repeat(5) @(posedge vif.clk); 
    vif.rst <= 1'b0; 
    @(posedge vif.clk); 
    $display("[DRV] : RESET DONE"); 
  endtask
  
  task run();
    forever begin
      mbx.get(tr); 
      vif.din <= tr.din; 
      @(posedge vif.clk); 
      tr.display("DRV"); 
      vif.din <= 1'b0; 
      @(posedge vif.clk); 
    end
  endtask
endclass

// 4. MONITOR
class mointer;
  transaction tr;
  mailbox #(transaction) mbx;
  virtual dff_if i_o;
  
  function new(mailbox #(transaction) mbx);
    this.mbx=mbx;
  endfunction
  
  task run();
    forever begin
      tr = new(); 
      repeat(2)@(posedge i_o.clk);
      tr.dout = i_o.dout;
      mbx.put(tr);
      tr.display("Mon");
    end
  endtask
endclass

// 5. SCOREBOARD
class Scoreboard;
  mailbox #(transaction)mbx;
  mailbox #(transaction)mbxref;
  transaction tr;
  transaction trref;
  
  event sconext; 

  function new(mailbox #(transaction)mbx,mailbox #(transaction)mbxref);
    this.mbx=mbx;
    this.mbxref=mbxref;
  endfunction
  
  task run();
    forever begin
      mbx.get(tr);
      mbxref.get(trref);
      tr.display("Sco");
      trref.display("ref");
      
      if (tr.dout==trref.din)
        $display("the data matched");
      else
        $display("mismatched");
        
      ->sconext;
    end
  endtask
endclass

// 6. ENVIRONMENT
class nature;
  transaction tr;
  event next;
  
  generator gen;
  driver drv;    
  mointer mon;   
  Scoreboard sco;
  
  mailbox #(transaction) gtmx;
  mailbox #(transaction) mtsx;
  mailbox #(transaction) gtsx;
  virtual dff_if i_o;
  
  function new( virtual dff_if i_o);
    gtmx=new();
    mtsx=new();
    gtsx=new();
    
    gen=new(gtmx,gtsx);
    drv=new(gtmx);
    mon=new(mtsx);
    sco=new(mtsx,gtsx);
    
    this.i_o=i_o;
    drv.vif=this.i_o; 
    mon.i_o=this.i_o;
    
    gen.sconext=next;
    sco.sconext=next; 
  endfunction
  
  task pre_test();
    drv.reset();
  endtask
  
  task test();
    fork
      gen.run(); 
      drv.run(); 
      mon.run(); 
      sco.run(); 
    join_any
  endtask
  
  task post_test();
    wait(gen.done.triggered); 
    $finish(); 
  endtask
  
  task run();
    pre_test(); 
    test(); 
    post_test(); 
  endtask
endclass

// 7. TOP-LEVEL MODULE
module tb;
  dff_if vif(); 
 
  dff dut(vif); 
  
  initial begin
    vif.clk <= 0; 
  end
  
  always #10 vif.clk <= ~vif.clk; 
  
  nature env; 
 
  initial begin
    env = new(vif); 
    env.gen.count = 30; 
    env.run(); 
  end
  
  initial begin
    $dumpfile("dump.vcd"); 
    $dumpvars; 
  end
endmodule
