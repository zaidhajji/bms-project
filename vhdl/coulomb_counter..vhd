
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity coulomb_counter is
    Port (
        clk       : in std_logic;
        reset     : in std_logic;
        update    : in std_logic;

        charge_in : in integer;
        charge_out: in integer;

        soc       : out integer
    );
end coulomb_counter;

architecture Behavioral of coulomb_counter is

    signal soc_reg : integer range 0 to 100 := 50;

begin

    process(clk, reset)
        variable next_soc : integer;
    begin

        if reset = '1' then

            soc_reg <= 50;

        elsif rising_edge(clk) then

            if update = '1' then

                next_soc := soc_reg + charge_in - charge_out;

                if next_soc > 100 then
                    soc_reg <= 100;

                elsif next_soc < 0 then
                    soc_reg <= 0;

                else
                    soc_reg <= next_soc;

                end if;

            end if;

        end if;

    end process;

    soc <= soc_reg;

end Behavioral;
