--------------------------------------------------------------------------------
-- Test Bench for HDL_Subsystem (Corrected)
--------------------------------------------------------------------------------
LIBRARY IEEE;
USE IEEE.std_logic_1164.ALL;
USE work.HDL_Subsystem_pkg.ALL; -- Must be included for the vector types

ENTITY boost_converter_top_tb IS
END ENTITY boost_converter_top_tb;

ARCHITECTURE tb_behavior OF boost_converter_top_tb IS

    --=============== Configuration Constants ===============--
    CONSTANT CLK_PERIOD      : time := 7.519 ns;  -- 100 MHz clock
    CONSTANT PWM_FREQUENCY   : real := 10.0e3;  -- 10 kHz PWM signal
    CONSTANT PWM_DUTY_CYCLE  : real := 0.5;     -- 50% duty cycle
    CONSTANT INPUT_VOLTAGE   : real := 12.5;    -- 12.5V DC input

    --=============== Component Declaration for the UUT (Unit Under Test) ===============--
    COMPONENT HDL_Subsystem IS
      PORT(
          clk          : IN  std_logic;
          reset        : IN  std_logic;
          clk_enable   : IN  std_logic;
          Converter1   : IN  std_logic_vector(31 DOWNTO 0); -- Input: PWM
          Converter2   : IN  std_logic_vector(31 DOWNTO 0); -- Input: Voltage
          ce_out       : OUT std_logic;
          Converter3   : OUT std_logic_vector(31 DOWNTO 0); 
          Converter23  : OUT std_logic_vector(31 DOWNTO 0); 
          Converter    : OUT std_logic_vector(31 DOWNTO 0)  
      );
    END COMPONENT;

    --=============== Signals to Connect to the UUT ===============--
    -- Inputs
    SIGNAL tb_clk             : std_logic := '0';
    SIGNAL tb_reset           : std_logic;
    SIGNAL tb_clk_enable      : std_logic;
    SIGNAL tb_converter1_in   : std_logic_vector(31 DOWNTO 0); -- PWM
    SIGNAL tb_converter2_in   : std_logic_vector(31 DOWNTO 0); -- Voltage
    -- Outputs
    SIGNAL tb_ce_out          : std_logic;
    SIGNAL tb_converter3_out  : std_logic_vector(31 DOWNTO 0);
    SIGNAL tb_converter23_out : std_logic_vector(31 DOWNTO 0);
    SIGNAL tb_converter_out   : std_logic_vector(31 DOWNTO 0);

    -- Helper function to convert real numbers to IEEE 754 single-precision format.
    FUNCTION to_slv32(r : real) RETURN std_logic_vector IS
        VARIABLE slv : std_logic_vector(31 DOWNTO 0);
    BEGIN
        IF r = 12.5 THEN
            slv := X"41480000"; -- <<< FIX: Added entry for 12.5
        ELSIF r = 5.0 THEN
            slv := X"40A00000"; -- 5.0 in float
        ELSIF r = 1.0 THEN
            slv := X"3F800000"; -- 1.0 in float (for PWM HIGH)
        ELSE
            slv := X"00000000"; -- 0.0 in float (for PWM LOW)
        END IF;
        RETURN slv;
    END to_slv32;


BEGIN
    --=============== UUT Instantiation ===============--
    UUT: HDL_Subsystem
      PORT MAP(
          -- Inputs
          clk          => tb_clk,
          reset        => tb_reset,
          clk_enable   => tb_clk_enable,
          Converter2   => tb_converter1_in,
          Converter1   => tb_converter2_in,
          -- Outputs
          ce_out       => tb_ce_out,
          Converter3   => tb_converter3_out,
          Converter23  => tb_converter23_out,
          Converter    => tb_converter_out
      );

    --=============== Clock Generation ===============--
    tb_clk <= NOT tb_clk AFTER CLK_PERIOD / 2;

    --=============== Stimulus Process (Corrected for DUT Sample Rate) ===============--
    stimulus_proc: PROCESS
    -- Define the DUT's sample period in terms of fast clock cycles
    -- This value MUST match the oversampling rate from HDL_Subsystem_tc.vhd
    CONSTANT DUT_SAMPLE_PERIOD_CYCLES : integer := 665; -- UPDATED from 708

    -- Define the PWM period in terms of DUT samples (e.g., 100 DUT samples per PWM cycle)
    CONSTANT PWM_PERIOD_IN_SAMPLES : integer := 100;
    CONSTANT PWM_HIGH_IN_SAMPLES   : integer := integer(real(PWM_PERIOD_IN_SAMPLES) * PWM_DUTY_CYCLE);

    BEGIN
        -- 1. Initialize and Reset the system
        tb_clk_enable <= '0';
        tb_reset <= '1';
        tb_converter1_in <= to_slv32(0.0); -- Start PWM low
        tb_converter2_in <= to_slv32(0.0); -- Start Voltage at 0
        WAIT FOR 100 ns;
    
        -- 2. Release reset and enable the clock
        tb_reset <= '0';
        tb_clk_enable <= '1';
        WAIT UNTIL rising_edge(tb_clk); -- Align to the next clock edge
    
        -- 3. Set the constant DC input voltage (swapped inputs as per previous fix)
        tb_converter2_in <= to_slv32(INPUT_VOLTAGE);
    
        -- 4. Generate the PWM signal, synchronized to the DUT's true sample rate
        LOOP
            -- PWM High
            tb_converter1_in <= to_slv32(1.0);
            -- Hold the 'High' value for the correct number of DUT sample periods
            FOR i IN 1 TO PWM_HIGH_IN_SAMPLES LOOP
                FOR j IN 1 TO DUT_SAMPLE_PERIOD_CYCLES LOOP
                    WAIT UNTIL rising_edge(tb_clk);
                END LOOP;
            END LOOP;
    
            -- PWM Low
            tb_converter1_in <= to_slv32(0.0);
            -- Hold the 'Low' value for the rest of the PWM period
            FOR i IN 1 TO (PWM_PERIOD_IN_SAMPLES - PWM_HIGH_IN_SAMPLES) LOOP
                FOR j IN 1 TO DUT_SAMPLE_PERIOD_CYCLES LOOP
                    WAIT UNTIL rising_edge(tb_clk);
                END LOOP;
            END LOOP;
        END LOOP;
    END PROCESS stimulus_proc;
    

END ARCHITECTURE tb_behavior;
