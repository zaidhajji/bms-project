library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity bms_fsm is
    Port (
        clk           : in  std_logic;
        reset         : in  std_logic;
        charge_enable : in  std_logic;
        ov, uv, oc, ot: in  std_logic;
        precharge_ok  : in  std_logic;
        cc_to_cv      : in  std_logic;
        charge_done   : in  std_logic;
        charger_en    : out std_logic;
        precharge_en  : out std_logic;
        cc_mode       : out std_logic;
        cv_mode       : out std_logic;
        fault_flag    : out std_logic
    );
end bms_fsm;

architecture Behavioral of bms_fsm is
    type state_t is (IDLE, PRECHARGE, CC, CV, DONE, FAULT);
    signal state, next_state : state_t := IDLE;
begin

    -- Registre d'état
    process(clk, reset)
    begin
        if reset = '1' then
            state <= IDLE;
        elsif rising_edge(clk) then
            state <= next_state;
        end if;
    end process;

    -- Logique de transition
    process(state, charge_enable, ov, uv, oc, ot,
            precharge_ok, cc_to_cv, charge_done)
    begin
        next_state <= state;
        case state is
            when IDLE =>
                if charge_enable = '1' then
                    next_state <= PRECHARGE;
                end if;
            when PRECHARGE =>
                if precharge_ok = '1' then
                    next_state <= CC;
                end if;
            when CC =>
                if cc_to_cv = '1' then
                    next_state <= CV;
                end if;
            when CV =>
                if charge_done = '1' then
                    next_state <= DONE;
                end if;
            when DONE =>
                if charge_enable = '0' then
                    next_state <= IDLE;
                end if;
            when FAULT =>
                if charge_enable = '0' then
                    next_state <= IDLE;
                end if;
        end case;

        -- FAULT prioritaire (hardware)
        if (ov or uv or oc or ot) = '1' then
            next_state <= FAULT;
        end if;
    end process;

    -- Sorties (registered, comme exigé par le PDF)
    process(clk, reset)
    begin
        if reset = '1' then
            charger_en   <= '0';
            precharge_en <= '0';
            cc_mode      <= '0';
            cv_mode      <= '0';
            fault_flag   <= '0';
        elsif rising_edge(clk) then
            charger_en   <= '0';
            precharge_en <= '0';
            cc_mode      <= '0';
            cv_mode      <= '0';
            fault_flag   <= '0';
            case next_state is
                when PRECHARGE =>
                    charger_en   <= '1';
                    precharge_en <= '1';
                when CC =>
                    charger_en <= '1';
                    cc_mode    <= '1';
                when CV =>
                    charger_en <= '1';
                    cv_mode    <= '1';
                when FAULT =>
                    fault_flag <= '1';
                when others => null;
            end case;
        end if;
    end process;

end Behavioral;