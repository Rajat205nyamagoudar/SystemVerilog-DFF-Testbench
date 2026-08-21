# SystemVerilog D-Flip Flop Testbench

This repository contains a complete Object-Oriented SystemVerilog testbench for a D-Flip Flop (DFF). 

### Files Included:
* **`design.sv`**: Contains the physical hardware module (`dff`) and the bundle of wires (`dff_if`).
* **`testbench.sv`**: Contains the complete testing environment, including:
  * **Generator:** Creates randomized test cases.
  * **Driver:** Translates software packets into physical hardware signals.
  * **Monitor:** Spies on the hardware output and records it.
  * **Scoreboard:** Compares the actual hardware output to the expected output.
  * **Environment:** The manager that connects everything together using mailboxes and events.
