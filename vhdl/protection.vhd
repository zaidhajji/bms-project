library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity protection is
    Port (
        clk        : in  std_logic;
        reset      : in  std_logic;
        voltage_mv : in  integer;
        current_ma : in  integer;
        temp_c     : in  integer;
        ov         : out std_logic;
        uv         : out std_logic;
        oc         : out std_logic;
        ot         : out std_logic
    );
end protection;

architecture Behavioral of protection is
    constant V_OV_TH  : integer := 4250;
    constant V_UV_TH  : integer := 2800;
    constant I_OC_TH  : integer := 2000;
    constant T_OT_TH  : integer := 45;
    constant V_OV_HYS : integer := 50;
    constant V_UV_HYS : integer := 100;
    constant I_OC_HYS : integer := 100;
    constant T_OT_HYS : integer := 5;
    signal ov_r, uv_r, oc_r, ot_r : std_logic := '0';
begin
    process(clk, reset)
    begin
        if reset = '1' then
            ov_r <= '0'; uv_r <= '0'; oc_r <= '0'; ot_r <= '0';
        elsif rising_edge(clk) then
            if voltage_mv > V_OV_TH then ov_r <= '1';
            elsif voltage_mv < V_OV_TH - V_OV_HYS then ov_r <= '0'; end if;
            if voltage_mv < V_UV_TH then uv_r <= '1';
            elsif voltage_mv > V_UV_TH + V_UV_HYS then uv_r <= '0'; end if;
            if current_ma > I_OC_TH then oc_r <= '1';
            elsif current_ma < I_OC_TH - I_OC_HYS then oc_r <= '0'; end if;
            if temp_c > T_OT_TH then ot_r <= '1';
            elsif temp_c < T_OT_TH - T_OT_HYS then ot_r <= '0'; end if;
        end if;
    end process;
    ov <= ov_r; uv <= uv_r; oc <= oc_r; ot <= ot_r;
end Behavioral;