
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity digital_filter is
    Port (
        clk       : in std_logic;
        reset     : in std_logic;
        data_in   : in integer;
        data_out  : out integer
    );
end digital_filter;

architecture Behavioral of digital_filter is

    signal s1, s2, s3, s4 : integer := 0;

begin

    process(clk, reset)
    begin

        if reset = '1' then

            s1 <= 0;
            s2 <= 0;
            s3 <= 0;
            s4 <= 0;

        elsif rising_edge(clk) then

            s4 <= s3;
            s3 <= s2;
            s2 <= s1;
            s1 <= data_in;

        end if;

    end process;

    data_out <= (s1 + s2 + s3 + s4) / 4;

end Behavioral;
