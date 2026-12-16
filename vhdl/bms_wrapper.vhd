library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity bms_wrapper is
    Port (
        -- On ne garde QUE les ports qui doivent aller sur des broches physiques
        -- Pour ta démo, tu as juste besoin de l'horloge et du reset
        clk   : in  std_logic;
        reset : in  std_logic;
        
        -- Sorties vers LEDs (optionnel, pour voir que ça tourne)
        led_fault : out std_logic
    );
end bms_wrapper;

architecture Structural of bms_wrapper is
    -- Signaux internes pour connecter bms_top
    signal charge_enable_s : std_logic := '1'; -- On force la charge pour la démo
    signal voltage_s       : integer := 3700;
    signal current_s       : integer := 500;
    signal temp_s          : integer := 25;
    signal precharge_ok_s  : std_logic := '0';
    signal cc_to_cv_s      : std_logic := '0';
    signal charge_done_s   : std_logic := '0';
    
    -- Sorties de bms_top qui ne vont PAS sur des broches
    signal soc_s, v_f_s, i_f_s, t_f_s : integer;
    signal charger_en_s, precharge_en_s, cc_s, cv_s, fault_s : std_logic;
begin

    -- Instanciation de ton BMS
    U_BMS: entity work.bms_top
    port map (
        clk           => clk,
        reset         => reset,
        charge_enable => charge_enable_s,
        voltage_mv    => voltage_s,
        current_ma    => current_s,
        temp_c        => temp_s,
        precharge_ok  => precharge_ok_s,
        cc_to_cv      => cc_to_cv_s,
        charge_done   => charge_done_s,
        charger_en    => charger_en_s,
        precharge_en  => precharge_en_s,
        cc_mode       => cc_s,
        cv_mode       => cv_s,
        fault_flag    => fault_s,
        soc_out       => soc_s,
        v_filt        => v_f_s,
        i_filt        => i_f_s,
        t_filt        => t_f_s
    );

    -- On connecte juste le fault_flag à une LED pour voir que ça marche
    led_fault <= fault_s;

end Structural;