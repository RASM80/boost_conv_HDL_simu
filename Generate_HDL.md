# Generating HDL Code from MATLAB/Simulink for Vivado

This guide outlines the process for generating HDL code from a MATLAB/Simulink model, particularly one containing **Simscape** components. Models with Simscape elements require a specific workflow, as they use physical data types instead of standard signal types.


-----

### Helpful Resources

  * **Primary Document Used:** [Generate HDL Code from Simscape Model](https://www.mathworks.com/help/hdlcoder/ug/generate-hdl-code-from-simscape-model.html)
  * **Also Useful:**
      * [Simscape HDL Workflow Advisor Tips and Guidelines](https://www.mathworks.com/help/hdlcoder/ug/simscape-hdl-workflow-advisor-tips-and-guidelines.html)
      * [sschdladvisor Command Reference](https://www.mathworks.com/help/hdlcoder/ref/sschdladvisor.html)

-----




-----

## Before You Start: Key Considerations

  * **HDL Coder for Simscape:** Models with Simscape blocks require the specialized Simscape HDL workflow. For standard Simulink models with HDL-compatible blocks, the normal HDL Coder is sufficient.
  * **Port Naming is Critical:** In a Simscape model, you'll use **Simulink-PS Converter** and **PS-Simulink Converter** blocks to interface with the physical system. **Crucially, the names of these converter blocks will become the port names in your final HDL code.** Choose descriptive names for these blocks in your model to avoid confusion later.
  * **Check out Model Composer:** It's worth exploring **Model Composer**. It provides a blockset of highly optimized components that are ready for HDL generation. You must launch Model Composer first for its blockset to appear in the Simulink library.

-----

## Step-by-Step HDL Generation Guide

Here are the commands and steps to generate the HDL files using the HDL Workflow Advisor.

### 1\. Open the Example Project

First, open the MathWorks example for a boost converter. This provides a pre-built model to work with.

```matlab
openExample('plantdeployment/OpenTheSimscapeHDLWorkflowAdvisorExample','supportingFile','sschdlexBoostConverterExample')
```

### 2\. Launch the HDL Workflow Advisor

Next, launch the **Simscape HDL Workflow Advisor** for the example model. This tool guides you through the entire generation process.

```matlab
sschdladvisor('sschdlexBoostConverterExample')
```

### 3\. Configure the Generation Settings

Within the HDL Workflow Advisor UI, you'll need to configure a few key settings:

  * **Set Target Device:** Correctly set your target FPGA, including the **device**, **package**, and **speed grade**.
  * **Generate Validation Model:** It's highly recommended to check the **"Generate validation logic for the implementation model"** option. This creates a second Simulink model that compares the performance of your original model against the generated HDL implementation, which is incredibly useful for verification.

After successfully running all tasks in the advisor, two models will be generated:

1.  The primary HDL implementation model.
2.  The validation model to compare the performance of the original model vs. the HDL implementation.

### 4\. Set HDL Code Generation Parameters (Optional)

You can programmatically set parameters for the generated model. This step is useful for scripting and automation.

  * First, save the current HDL parameters.
    ```matlab
    hdlsaveparams('gmStateSpaceHDL_sschdlexBoostConverterExample');
    ```
  * Next, define the output directory for your HDL source files and ensure the validation model generation is turned on. Remember to **choose your own directory path**.
    ```matlab
    HDLmodelname = 'gmStateSpaceHDL_sschdlexBoostConverterExample';
    hdlset_param(HDLmodelname, 'TargetDirectory', 'C:/Temp/hdlsrc');
    hdlset_param(HDLmodelname, 'GenerateValidationModel', 'on');
    ```

### 5\. Generate the Final HDL Code

Finally, execute the `makehdl` command to generate the VHDL or Verilog files. The path provided should point directly to the HDL Subsystem within the generated implementation model.

```matlab
makehdl('gmStateSpaceHDL_HalfWaveRectifier_HDL/Simscape_system/HDL Subsystem');
```

-----

## Simulating in Vivado: Tips & Gotchas

The generated HDL code for this boost converter was simulated successfully in Vivado. The inputs are straightforward, so a simple testbench is sufficient. However, be aware of these potential issues: ( I generated VHDL testbench using AI )

  * **⚠️ Clocking for Oversampling:** If your model uses oversampling, be aware that the testbench might not automatically account for it. I had to manually fix the clocking in my testbench to match the oversampling rate of the model.
  * **⚠️ Port Connections:** Pay close attention to your port connections in the testbench. Because I initially used the default block names (`Simulink-PS Converter`, etc.), I connected the inputs incorrectly. Swapping the connections resolved the issue. This highlights the importance of naming your converter blocks wisely from the start\!