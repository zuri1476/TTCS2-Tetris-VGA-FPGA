
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity vga_ctrl is
    Port (
        clk      : in  STD_LOGIC;
        reset    : in  STD_LOGIC;
        pix_en   : in  STD_LOGIC;

        hsync    : out STD_LOGIC;
        vsync    : out STD_LOGIC;
        video_on : out STD_LOGIC;

        x        : out STD_LOGIC_VECTOR(9 downto 0);
        y        : out STD_LOGIC_VECTOR(9 downto 0)
    );
end vga_ctrl;

architecture Behavioral of vga_ctrl is

    signal h_count : integer range 0 to 799 := 0;
    signal v_count : integer range 0 to 524 := 0;

begin

    -- Bo dem toa do VGA
    process(clk, reset)
    begin
        if reset = '1' then
            h_count <= 0;
            v_count <= 0;

        elsif rising_edge(clk) then
            if pix_en = '1' then

                if h_count = 799 then
                    h_count <= 0;

                    if v_count = 524 then
                        v_count <= 0;
                    else
                        v_count <= v_count + 1;
                    end if;

                else
                    h_count <= h_count + 1;
                end if;

            end if;
        end if;
    end process;

    -- Xuat toa do pixel
    x <= std_logic_vector(to_unsigned(h_count, 10));
    y <= std_logic_vector(to_unsigned(v_count, 10));

    -- Dong bo ngang: muc thap tu 656 den 751
    hsync <= '0' when
        (h_count >= 656 and h_count <= 751)
        else '1';

    -- Dong bo doc: muc thap tai dong 490 va 491
    vsync <= '0' when
        (v_count >= 490 and v_count <= 491)
        else '1';

    -- Vung hien thi 640 x 480
    video_on <= '1' when
        (h_count < 640 and v_count < 480)
        else '0';

end Behavioral;
