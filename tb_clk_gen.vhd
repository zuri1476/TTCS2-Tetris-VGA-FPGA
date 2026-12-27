
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_clk_gen is
end tb_clk_gen;

architecture sim of tb_clk_gen is

    signal clk100 : STD_LOGIC := '0';
    signal reset  : STD_LOGIC := '1';
    signal pix_en : STD_LOGIC;

begin

    uut: entity work.clk_gen
        port map (
            clk100 => clk100,
            reset  => reset,
            pix_en => pix_en
        );

    -- Clock 100 MHz, chu ky 10 ns
    clk100 <= not clk100 after 5 ns;

    stimulus: process
        variable pulse_count : integer := 0;
        variable cycle_count : integer := 0;
    begin
        reset <= '1';
        wait for 20 ns;

        reset <= '0';

        for i in 1 to 40 loop
            wait until rising_edge(clk100);
            wait for 1 ns;

            cycle_count := cycle_count + 1;

            if pix_en = '1' then
                pulse_count := pulse_count + 1;

                assert cycle_count mod 4 = 0
                    report "pix_en sai chu ky!"
                    severity error;
            end if;
        end loop;

        assert pulse_count = 10
            report "So xung pix_en khong dung!"
            severity error;

        report "TB clk_gen: PASS"
            severity note;

        wait;
    end process;

end sim;
