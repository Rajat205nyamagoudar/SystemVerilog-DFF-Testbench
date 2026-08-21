// The Interface (Bundle of Wires)
interface dff_if;
  logic clk;
  logic rst;
  logic din;
  logic dout;
endinterface

// The Hardware Design (D-Flip Flop)
module dff(dff_if vif);
  always @(posedge vif.clk) begin
    if (vif.rst == 1'b1)
      vif.dout <= 1'b0;
    else
      vif.dout <= vif.din;
  end
endmodule
