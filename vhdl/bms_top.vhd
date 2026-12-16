library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity bms_top is
    Port (
        clk           : in  std_logic;
        reset         : in  std_logic;
        charge_enable : in  std_logic;
        voltage_mv    : in  integer;
        current_ma    : in  integer;
        temp_c        : in  integer;
        precharge_ok  : in  std_logic;
        cc_to_cv      : in  std_logic;
        charge_done   : in  std_logic;
        charger_en    : out std_logic;
        precharge_en  : out std_logic;
        cc_mode       : out std_logic;
        cv_mode       : out std_logic;
        fault_flag    : out std_logic;
        soc_out       : out integer;
        v_filt        : out integer;
        i_filt        : out integer;
        t_filt        : out integer
    );
end bms_top;

architecture Structural of bms_top is
    signal ov_sig, uv_sig, oc_sig, ot_sig : std_logic;
    signal v_f, i_f, t_f : integer;
    signal charge_in, charge_out : integer;
begin

    F_V: entity work.digital_filter
        port map (clk=>clk, reset=>reset, data_in=>voltage_mv, data_out=>v_f);

    F_I: entity work.digital_filter
        port map (clk=>clk, reset=>reset, data_in=>current_ma, data_out=>i_f);

    F_T: entity work.digital_filter
        port map (clk=>clk, reset=>reset, data_in=>temp_c, data_out=>t_f);

    v_filt <= v_f;
    i_filt <= i_f;
    t_filt <= t_f;

    U1: entity work.protection
        port map (
            clk        => clk,
            reset      => reset,
            voltage_mv => v_f,
            current_ma => i_f,
            temp_c     => t_f,
            ov         => ov_sig,
            uv         => uv_sig,
            oc         => oc_sig,
            ot         => ot_sig
        );

    U2: entity work.bms_fsm
        port map (
            clk           => clk,
            reset         => reset,
            charge_enable => charge_enable,
            ov            => ov_sig,
            uv            => uv_sig,
            oc            => oc_sig,
            ot            => ot_sig,
            precharge_ok  => precharge_ok,
            cc_to_cv      => cc_to_cv,
            charge_done   => charge_done,
            charger_en    => charger_en,
            precharge_en  => precharge_en,
            cc_mode       => cc_mode,
            cv_mode       => cv_mode,
            fault_flag    => fault_flag
        );

    charge_in  <= i_f / 100 when i_f > 0 else 0;
    charge_out <= (-i_f) / 100 when i_f < 0 else 0;

    U3: entity work.coulomb_counter
        port map (
            clk        => clk,
            reset      => reset,
            update     => '1',
            charge_in  => charge_in,
            charge_out => charge_out,
            soc        => soc_out
        );

end Structural;