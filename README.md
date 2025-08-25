# Boost Converter HDL Generation and Simulation

This project demonstrates the complete workflow for generating synthesizable HDL code from a boost converter model built in MATLAB/Simulink with **Simscape Electrical**, and then simulating the exported VHDL in Vivado using a custom testbench ([TB.vhd file](HDL_src/boost_conv_model.srcs/sim_1/new/boost_conv_tb.vhd)).

File directories:
 - Source files: [HDL_model](HDL_src/boost_conv_model.srcs/sources_1)
  - Testbench: [testbench dir](HDL_src/boost_conv_model.srcs/sim_1/new)


The process covers:
- Building and configuring a Simscape-based boost converter in Simulink.
- Using the Simscape HDL Workflow Advisor to generate VHDL code, including tips for port naming and oversampling.
- Exporting the HDL files and integrating them into a Vivado project.
- Running behavioral simulation in Vivado with a custom VHDL testbench.

## Workflow Overview

1. **Model in Simulink/Simscape**  
   ![Simulink Model](pictures/boost_conv_simulink_model.png)

2. **Configure and Generate HDL**  
   Use the Simscape HDL Workflow Advisor to generate HDL code, ensuring correct port naming and oversampling settings.

3. **Simulate in Vivado**  
   Import the generated VHDL into Vivado, set up the simulation environment, and run the testbench.  
   ![Vivado Simulation](pictures/vivado_simulation.png)

4. **Analyze Results**  
   Compare the Simulink and HDL simulation outputs for validation.
   (There are some differences in my results between generated HDL model and simulink model, which require more tuning with the testbench for more accurate result or a better settings with HDL coder) 
   ![Simulink Scope Output](pictures/simulink_scope.png)

## Key Tips

- **Port Naming:** The names of Simulink-PS and PS-Simulink Converter blocks become the HDL port names. Use descriptive names to avoid confusion.
- **Oversampling:** If your model uses oversampling, ensure your testbench clocking matches the sample rate of the generated HDL.
- **Validation:** Enable generation of a validation model in the Workflow Advisor to compare Simulink and HDL results.

For a detailed step-by-step for HDL code generation using matlab hdl code advisor guide, see [Generate_HDL.md](Generate_HDL.md)