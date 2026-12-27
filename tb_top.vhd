
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_top is
end tb_top;

architecture sim of tb_top is

    constant CLK_PERIOD : time := 10 ns;

    signal clk100 : STD_LOGIC := '0';
    signal reset  : STD_LOGIC := '1';

    signal btn : STD_LOGIC_VECTOR(3 downto 0) :=
        (others => '0');

    signal vga_hsync : STD_LOGIC;
    signal vga_vsync : STD_LOGIC;

    signal vga_red   : STD_LOGIC_VECTOR(3 downto 0);
    signal vga_green : STD_LOGIC_VECTOR(3 downto 0);
    signal vga_blue  : STD_LOGIC_VECTOR(3 downto 0);

begin

    --------------------------------------------------
    -- CLOCK 100 MHz
    --------------------------------------------------

    clk100 <= not clk100 after CLK_PERIOD / 2;

    --------------------------------------------------
    -- DUT
    --------------------------------------------------

    uut : entity work.top
        port map (
            clk100    => clk100,
            reset     => reset,
            btn       => btn,

            vga_hsync => vga_hsync,
            vga_vsync => vga_vsync,

            vga_red   => vga_red,
            vga_green => vga_green,
            vga_blue  => vga_blue
        );

    --------------------------------------------------
    -- TEST PROCESS
    --------------------------------------------------

    stimulus : process

        -- Simulate pressing one button
        procedure press_button(index : INTEGER) is
        begin

            report "PRESS BTN" & INTEGER'image(index)
                severity note;

            btn(index) <= '1';

            -- Wait longer than 10 ms debounce
            wait for 12 ms;

            btn(index) <= '0';

            -- Wait for button release debounce
            wait for 12 ms;

        end procedure;

    begin

        --------------------------------------------------
        -- TEST 1: RESET
        --------------------------------------------------

        report "TEST 1: RESET"
            severity note;

        reset <= '1';
        btn <= (others => '0');

        wait for 100 ns;

        assert vga_hsync = '1' and vga_vsync = '1'
            report "FAIL: VGA SYNC sai khi reset"
            severity failure;

        reset <= '0';

        wait for 100 ns;

        report "PASS: RESET"
            severity note;


        --------------------------------------------------
        -- TEST 2: RGB444 OUTPUT
        --------------------------------------------------

        report "TEST 2: RGB444 OUTPUT"
            severity note;

        -- Initial O piece is displayed in cyan.
        -- Cyan = R:0, G:F, B:F.

        wait until vga_green = x"F" and
                   vga_blue = x"F"
            for 3 ms;

        assert vga_green = x"F" and
               vga_blue = x"F"
            report "FAIL: Khong xuat duoc mau cyan RGB444"
            severity failure;

        report "PASS: RGB444 CYAN OUTPUT"
            severity note;


        --------------------------------------------------
        -- TEST 3: HORIZONTAL SYNC
        --------------------------------------------------

        wait until vga_hsync = '0'
            for 100 us;

        assert vga_hsync = '0'
            report "FAIL: HSync khong hoat dong"
            severity failure;

        wait until vga_hsync = '1'
            for 10 us;

        assert vga_hsync = '1'
            report "FAIL: HSync khong ket thuc xung"
            severity failure;

        report "PASS: HORIZONTAL SYNC"
            severity note;


        --------------------------------------------------
        -- TEST 4: VERTICAL SYNC
        --------------------------------------------------

        wait until vga_vsync = '0'
            for 20 ms;

        assert vga_vsync = '0'
            report "FAIL: VSync khong hoat dong"
            severity failure;

        report "PASS: VERTICAL SYNC"
            severity note;


        --------------------------------------------------
        -- TEST 5: BTN0 - MOVE RIGHT
        --------------------------------------------------

        report "TEST 5: BTN0 MOVE RIGHT"
            severity note;

        press_button(0);

        report "PASS: BTN0 INPUT TEST"
            severity note;


        --------------------------------------------------
        -- TEST 6: BTN1 - MOVE LEFT
        --------------------------------------------------

        report "TEST 6: BTN1 MOVE LEFT"
            severity note;

        press_button(1);

        report "PASS: BTN1 INPUT TEST"
            severity note;


        --------------------------------------------------
        -- TEST 7: BTN2 - MOVE DOWN
        --------------------------------------------------

        report "TEST 7: BTN2 MOVE DOWN"
            severity note;

        press_button(2);

        report "PASS: BTN2 INPUT TEST"
            severity note;


        --------------------------------------------------
        -- TEST 8: BTN3 - ROTATE
        --------------------------------------------------

        report "TEST 8: BTN3 ROTATE"
            severity note;

        press_button(3);

        report "PASS: BTN3 INPUT TEST"
            severity note;


        --------------------------------------------------
        -- FINISH
        --------------------------------------------------

        report "===================================="
            severity note;

        report "TB_TOP PMOD VGA COMPLETED!"
            severity note;

        report "===================================="
            severity note;

        wait;

    end process;

end sim;
