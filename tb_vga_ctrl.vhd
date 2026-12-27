
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_vga_ctrl is
end tb_vga_ctrl;

architecture sim of tb_vga_ctrl is

    signal clk      : STD_LOGIC := '0';
    signal reset    : STD_LOGIC := '1';
    signal pix_en   : STD_LOGIC := '0';

    signal hsync    : STD_LOGIC;
    signal vsync    : STD_LOGIC;
    signal video_on : STD_LOGIC;

    signal x : STD_LOGIC_VECTOR(9 downto 0);
    signal y : STD_LOGIC_VECTOR(9 downto 0);

begin

    uut: entity work.vga_ctrl
        port map (
            clk      => clk,
            reset    => reset,
            pix_en   => pix_en,
            hsync    => hsync,
            vsync    => vsync,
            video_on => video_on,
            x        => x,
            y        => y
        );

    clk <= not clk after 5 ns;

    stimulus: process

        variable hs_low_count : integer := 0;
        variable vs_low_count : integer := 0;
        variable visible_count : integer := 0;

    begin
        -- Reset
        reset <= '1';
        pix_en <= '0';
        wait for 20 ns;

        reset <= '0';
        pix_en <= '1';

        -- Kiem tra mot frame: 800 x 525 pixel
        for i in 0 to 419999 loop

            wait until rising_edge(clk);
            wait for 1 ns;

            if hsync = '0' then
                hs_low_count := hs_low_count + 1;
            end if;

            if vsync = '0' then
                vs_low_count := vs_low_count + 1;
            end if;

            if video_on = '1' then
                visible_count := visible_count + 1;
            end if;

        end loop;

        -- Kiem tra HSYNC
        assert hs_low_count = 50400
            report "HSYNC width khong dung!"
            severity error;

        -- Kiem tra VSYNC
        assert vs_low_count = 1600
            report "VSYNC width khong dung!"
            severity error;

        -- Kiem tra vung hien thi
        assert visible_count = 307200
            report "Vung hien thi khong dung!"
            severity error;

        report "TB vga_ctrl: PASS"
            severity note;

        wait;
    end process;

end sim;
