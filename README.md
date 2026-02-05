Valid-Ready Pipeline Stage (Verilog)

Overview



This project implements a parameterized single-stage pipeline register using a valid-ready handshake protocol.

The design supports backpressure handling, flush control, and bubble-free forwarding, similar to datapath stages used in CPU pipelines, AXI-Stream interfaces, and NoC routers.



Features



* Parameterized data width
* Backpressure handling
* Flush support (pipeline squashing)
* No combinational ready-valid loop
* 1-cycle throughput under steady-state operation



Verification



* A self-checking Verilog testbench verifies:
* No data loss
* No duplication
* In-order delivery
* Correct flush handling
* Randomized stalls and valid gaps
* The verification environment uses a FIFO scoreboard reference model and latency monitor to validate correctness independent of timing.



Performance Monitoring



The testbench measures:



* Minimum latency
* Maximum latency
* Average latency



This characterizes throughput behavior under randomized backpressure conditions.



Simulation



Run using ModelSim / Questa:



do sim/run.do



Example Output

TEST PASSED sent=742 received=742

Latency: min=1 max=18 avg=4.27



Waveform



Applications



* CPU pipeline register stages
* AXI-Stream datapaths
* Network-on-Chip routers
* 5G packet processing pipelines



Repository Structure



valid-ready-pipeline-verilog/

│

├── rtl/        # synthesizable RTL

├── tb/         # self-checking verification testbench

├── sim/        # simulation script

├── docs/       # waveform and documentation assets

└── README.md



