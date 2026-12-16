library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_bms_fsm is
end tb_bms_fsm;

architecture test of tb_bms_fsm is
    signal clk           : std_logic := '0';
    signal reset         : std_logic := '1';
    signal charge_enable : std_logic := '0';
    signal ov            : std_logic := '0';
    signal uv            : std_logic := '0';
    signal oc            : std_logic := '0';
    signal ot            : std_logic := '0';
    signal precharge_ok  : std_logic := '0';
    signal cc_to_cv      : std_logic := '0';
    signal charge_done   : std_logic := '0';
    signal charger_en    : std_logic;
    signal precharge_en  : std_logic;
    signal cc_mode       : std_logic;
    signal cv_mode       : std_logic;
    signal fault_flag    : std_logic;
begin
    clk <= not clk after 5 ns;

    DUT: entity work.bms_fsm
    port map (
        clk => clk, reset => reset, charge_enable => charge_enable,
        ov => ov, uv => uv, oc => oc, ot => ot,
        precharge_ok => precharge_ok, cc_to_cv => cc_to_cv, charge_done => charge_done,
        charger_en => charger_en, precharge_en => precharge_en,
        cc_mode => cc_mode, cv_mode => cv_mode, fault_flag => fault_flag
    );

    stimulus: process
    begin
        -- Reset
        reset <= '1';
        wait for 20 ns;
        reset <= '0';

        -- Start charging
        charge_enable <= '1';
        wait for 20 ns;

        -- Precharge completed
        precharge_ok <= '1';
        wait for 20 ns;

        -- CC to CV
        cc_to_cv <= '1';
        wait for 20 ns;
        cc_to_cv <= '0';

        -- Charging completed
        charge_done <= '1';
        wait for 20 ns;

        -- Inject over voltage fault
        ov <= '1';
        wait for 20 ns;

        assert fault_flag = '1' report "FAULT was not detected!" severity error;
        assert charger_en = '0' report "Charger is not disabled!" severity error;

        report "BMS FSM test completed" severity note;
        wait;
    end process;
end test;