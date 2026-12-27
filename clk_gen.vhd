
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity clk_gen is
    Port (
        clk100 : in  STD_LOGIC;
        reset  : in  STD_LOGIC;
        pix_en : out STD_LOGIC
    );
end clk_gen;

architecture Behavioral of clk_gen is
    signal count : integer range 0 to 3 := 0;
begin

    process(clk100, reset)
    begin
        if reset = '1' then
            count <= 0;
            pix_en <= '0';

        elsif rising_edge(clk100) then
            if count = 3 then
                count <= 0;
                pix_en <= '1';
            else
                count <= count + 1;
                pix_en <= '0';
            end if;
        end if;
    end process;

end Behavioral;
