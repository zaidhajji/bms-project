library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_bms_top_new is
end tb_bms_top_new;

architecture Behavioral of tb_bms_top_new is

    -- INPUT SIGNALS
    signal clk           : std_logic := '0';
    signal reset         : std_logic := '1';

    signal charge_enable : std_logic := '0';

    signal voltage_mv    : integer := 3700;
    signal current_ma    : integer := 500;
    signal temp_c        : integer := 25;

    signal precharge_ok  : std_logic := '0';
    signal cc_to_cv      : std_logic := '0';
    signal charge_done   : std_logic := '0';

    -- OUTPUT SIGNALS
    signal charger_en    : std_logic;
    signal precharge_en  : std_logic;
    signal cc_mode       : std_logic;
    signal cv_mode       : std_logic;
    signal fault_flag    : std_logic;

begin

    -- CLOCK GENERATION: 10 ns period (100 MHz)
    clk <= not clk after 5 ns;

    -- DEVICE UNDER TEST (DUT)
    DUT: entity work.bms_top
    port map (
        clk           => clk,
        reset         => reset,
        charge_enable => charge_enable,

        voltage_mv    => voltage_mv,
        current_ma    => current_ma,
        temp_c        => temp_c,

        precharge_ok  => precharge_ok,
        cc_to_cv      => cc_to_cv,
        charge_done   => charge_done,

        charger_en    => charger_en,
        precharge_en  => precharge_en,
        cc_mode       => cc_mode,
        cv_mode       => cv_mode,
        fault_flag    => fault_flag
    );

    -- TEST SEQUENCE
    process
    begin

        -- ============================================
        -- TEST 1: RESET
        -- ============================================
        report "TEST 1: RESET";
        reset <= '1';
        charge_enable <= '0';
        wait for 30 ns;

        reset <= '0';
        wait for 20 ns;

        -- ============================================
        -- TEST 2: NORMAL CHARGING START
        -- ============================================
        report "TEST 2: NORMAL CHARGING";
        voltage_mv <= 3700;
        current_ma <= 500;
        temp_c <= 25;
        charge_enable <= '1';
        precharge_ok <= '0';
        wait for 100 ns;

        -- ============================================
        -- TEST 3: PRECHARGE COMPLETED → CC
        -- ============================================
        report "TEST 3: PRECHARGE COMPLETED";
        precharge_ok <= '1';
        wait for 50 ns;

        -- ============================================
        -- TEST 4: CC → CV
        -- ============================================
        report "TEST 4: CC TO CV";
        cc_to_cv <= '1';
        wait for 20 ns;
        cc_to_cv <= '0';
        wait for 50 ns;

        -- ============================================
        -- TEST 5: CHARGING COMPLETED → DONE
        -- ============================================
        report "TEST 5: CHARGING COMPLETED";
        charge_done <= '1';
        wait for 20 ns;
        charge_done <= '0';
        wait for 50 ns;

        -- ============================================
        -- TEST 6: OVER VOLTAGE (OV)
        -- ============================================
        report "TEST 6: OVER VOLTAGE";
        reset <= '1';
        wait for 20 ns;
        reset <= '0';
        voltage_mv <= 4300;
        current_ma <= 500;
        temp_c <= 25;
        charge_enable <= '1';
        wait for 60 ns;

        -- ============================================
        -- TEST 7: UNDER VOLTAGE (UV)
        -- ============================================
        report "TEST 7: UNDER VOLTAGE";
        reset <= '1';
        wait for 20 ns;
        reset <= '0';
        voltage_mv <= 2700;
        wait for 60 ns;

        -- ============================================
        -- TEST 8: OVER CURRENT (OC)
        -- ============================================
        report "TEST 8: OVER CURRENT";
        reset <= '1';
        wait for 20 ns;
        reset <= '0';
        voltage_mv <= 3700;
        current_ma <= 2200;
        temp_c <= 25;
        wait for 60 ns;

        -- ============================================
        -- TEST 9: OVER TEMPERATURE (OT)
        -- ============================================
        report "TEST 9: OVER TEMPERATURE";
        reset <= '1';
        wait for 20 ns;
        reset <= '0';
        voltage_mv <= 3700;
        current_ma <= 500;
        temp_c <= 50;
        wait for 60 ns;

        -- ============================================
        -- END
        -- ============================================
        report "ALL TEST SCENARIOS FINISHED"
            severity note;

        wait;

    end process;

end Behavioral;