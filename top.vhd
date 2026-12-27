
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity top is
    Port (
        clk100    : in  STD_LOGIC;
        reset     : in  STD_LOGIC;
        btn       : in  STD_LOGIC_VECTOR(3 downto 0);

        vga_hsync : out STD_LOGIC;
        vga_vsync : out STD_LOGIC;
        vga_red   : out STD_LOGIC_VECTOR(3 downto 0);
        vga_green : out STD_LOGIC_VECTOR(3 downto 0);
        vga_blue  : out STD_LOGIC_VECTOR(3 downto 0)
    );
end top;

architecture Behavioral of top is

    --------------------------------------------------------------
    -- BUTTON DEBOUNCE: 10 ms at 100 MHz
    --------------------------------------------------------------
    constant DEBOUNCE_CYCLES : positive := 1_000_000;

    type debounce_array_t is array (0 to 3) of
        integer range 0 to DEBOUNCE_CYCLES - 1;

    signal btn_meta   : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
    signal btn_sync   : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
    signal btn_stable : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
    signal btn_prev   : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
    signal btn_pulse  : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');

    signal debounce_count : debounce_array_t := (others => 0);

    --------------------------------------------------------------
    -- VGA TIMING SIGNALS
    --------------------------------------------------------------
    signal pix_en   : STD_LOGIC;
    signal video_on : STD_LOGIC;

    signal x : STD_LOGIC_VECTOR(9 downto 0);
    signal y : STD_LOGIC_VECTOR(9 downto 0);

    signal hsync : STD_LOGIC;
    signal vsync : STD_LOGIC;

    --------------------------------------------------------------
    -- GAME CONTROL
    --------------------------------------------------------------
    signal move_left  : STD_LOGIC;
    signal move_right : STD_LOGIC;
    signal move_down  : STD_LOGIC;
    signal rotate     : STD_LOGIC;

    signal spawn_piece : STD_LOGIC := '0';

    signal piece_type  : STD_LOGIC_VECTOR(2 downto 0) := "001";
    signal piece_index : INTEGER range 0 to 6 := 0;

    signal active_d : STD_LOGIC := '1';

    --------------------------------------------------------------
    -- GAME BOARD OUTPUTS
    --------------------------------------------------------------
    signal piece_x     : INTEGER range 0 to 9;
    signal piece_y     : INTEGER range 0 to 19;

    signal active      : STD_LOGIC;
    signal game_over   : STD_LOGIC;

    signal piece_shape : STD_LOGIC_VECTOR(15 downto 0);
    signal board_out   : STD_LOGIC_VECTOR(199 downto 0);

    --------------------------------------------------------------
    -- VGA RENDERER CONFIGURATION
    --------------------------------------------------------------
    constant CELL_SIZE : INTEGER := 20;
    constant BOARD_X   : INTEGER := 220;
    constant BOARD_Y   : INTEGER := 40;

    --------------------------------------------------------------
    -- TETROMINO SEQUENCE
    --------------------------------------------------------------
    function kind_from_index(index : INTEGER)
        return STD_LOGIC_VECTOR is
    begin
        case index is
            when 0      => return "001"; -- O
            when 1      => return "010"; -- T
            when 2      => return "000"; -- I
            when 3      => return "011"; -- S
            when 4      => return "100"; -- Z
            when 5      => return "101"; -- J
            when others => return "110"; -- L
        end case;
    end function;

begin

    --------------------------------------------------------------
    -- BUTTON MAPPING
    --------------------------------------------------------------
    move_right <= btn_pulse(0); -- BTN0: Move right
    move_left  <= btn_pulse(1); -- BTN1: Move left
    move_down  <= btn_pulse(2); -- BTN2: Move down
    rotate     <= btn_pulse(3); -- BTN3: Rotate 90 degrees

    --------------------------------------------------------------
    -- BUTTON SYNCHRONIZATION AND DEBOUNCE
    --------------------------------------------------------------
    process(clk100, reset)
    begin
        if reset = '1' then

            btn_meta       <= (others => '0');
            btn_sync       <= (others => '0');
            btn_stable     <= (others => '0');
            btn_prev       <= (others => '0');
            btn_pulse      <= (others => '0');

            debounce_count <= (others => 0);

        elsif rising_edge(clk100) then

            btn_meta  <= btn;
            btn_sync  <= btn_meta;

            btn_pulse <= (others => '0');

            for i in 0 to 3 loop

                if btn_sync(i) = btn_stable(i) then

                    debounce_count(i) <= 0;

                else

                    if debounce_count(i) = DEBOUNCE_CYCLES - 1 then

                        btn_stable(i) <= btn_sync(i);
                        debounce_count(i) <= 0;

                    else

                        debounce_count(i) <= debounce_count(i) + 1;

                    end if;

                end if;

                -- Generate one pulse on button press
                if btn_stable(i) = '1' and btn_prev(i) = '0' then
                    btn_pulse(i) <= '1';
                end if;

                btn_prev(i) <= btn_stable(i);

            end loop;

        end if;
    end process;

    --------------------------------------------------------------
    -- VGA CLOCK GENERATOR
    --------------------------------------------------------------
    U1: entity work.clk_gen
        port map (
            clk100 => clk100,
            reset  => reset,
            pix_en => pix_en
        );

    --------------------------------------------------------------
    -- VGA TIMING CONTROLLER
    --------------------------------------------------------------
    U2: entity work.vga_ctrl
        port map (
            clk      => clk100,
            reset    => reset,
            pix_en   => pix_en,
            hsync    => hsync,
            vsync    => vsync,
            video_on => video_on,
            x        => x,
            y        => y
        );

    vga_hsync <= hsync;
    vga_vsync <= vsync;

    --------------------------------------------------------------
    -- GAME BOARD
    --------------------------------------------------------------
    U3: entity work.game_board
        port map (
            clk         => clk100,
            reset       => reset,

            move_left   => move_left,
            move_right  => move_right,
            move_down   => move_down,
            rotate      => rotate,

            lock_piece  => '0',
            spawn_piece => spawn_piece,

            piece_type  => piece_type,

            piece_x     => piece_x,
            piece_y     => piece_y,

            active      => active,
            game_over   => game_over,

            piece_shape => piece_shape,
            board_out   => board_out
        );

    --------------------------------------------------------------
    -- AUTOMATIC PIECE SPAWN
    -- O -> T -> I -> S -> Z -> J -> L -> repeat
    --------------------------------------------------------------
    process(clk100, reset)
    begin

        if reset = '1' then

            spawn_piece <= '0';
            active_d    <= '1';

            piece_index <= 0;
            piece_type  <= kind_from_index(0);

        elsif rising_edge(clk100) then

            spawn_piece <= '0';
            active_d <= active;

            -- Select next Tetromino after current piece locks
            if active_d = '1' and active = '0' then

                if piece_index = 6 then

                    piece_index <= 0;
                    piece_type <= kind_from_index(0);

                else

                    piece_index <= piece_index + 1;
                    piece_type <= kind_from_index(piece_index + 1);

                end if;

            end if;

            -- Wait until game_board is ready to spawn
            if active = '0' and game_over = '0' then
                spawn_piece <= '1';
            end if;

        end if;

    end process;

    --------------------------------------------------------------
    -- RGB444 RENDERER FOR DIGILENT PMOD VGA
    --------------------------------------------------------------
    process(x, y, video_on, board_out, piece_shape,
            piece_x, piece_y, active)

        variable x_pixel : INTEGER;
        variable y_pixel : INTEGER;

        variable col       : INTEGER;
        variable row       : INTEGER;

        variable local_x   : INTEGER;
        variable local_y   : INTEGER;

        variable board_idx : INTEGER;
        variable shape_idx : INTEGER;

        variable filled : BOOLEAN;

        variable red_value   : STD_LOGIC_VECTOR(3 downto 0);
        variable green_value : STD_LOGIC_VECTOR(3 downto 0);
        variable blue_value  : STD_LOGIC_VECTOR(3 downto 0);

    begin

        red_value   := x"0";
        green_value := x"0";
        blue_value  := x"0";

        if video_on = '1' then

            x_pixel := to_integer(unsigned(x));
            y_pixel := to_integer(unsigned(y));

            if x_pixel >= BOARD_X and
               x_pixel < BOARD_X + 10 * CELL_SIZE and
               y_pixel >= BOARD_Y and
               y_pixel < BOARD_Y + 20 * CELL_SIZE then

                col := (x_pixel - BOARD_X) / CELL_SIZE;
                row := (y_pixel - BOARD_Y) / CELL_SIZE;

                local_x := (x_pixel - BOARD_X) mod CELL_SIZE;
                local_y := (y_pixel - BOARD_Y) mod CELL_SIZE;

                board_idx := row * 10 + col;

                filled := (board_out(board_idx) = '1');

                -- Display currently falling Tetromino
                if active = '1' and
                   col >= piece_x and col < piece_x + 4 and
                   row >= piece_y and row < piece_y + 4 then

                    shape_idx :=
                        (row - piece_y) * 4 + (col - piece_x);

                    if piece_shape(shape_idx) = '1' then
                        filled := true;
                    end if;

                end if;

                -- Draw occupied cells
                if filled then

                    if local_x = 0 or local_y = 0 then

                        red_value   := x"0";
                        green_value := x"0";
                        blue_value  := x"0";

                    else

                        -- Cyan
                        red_value   := x"0";
                        green_value := x"F";
                        blue_value  := x"F";

                    end if;

                -- Draw empty cell grid
                elsif local_x = 0 or local_y = 0 then

                    -- Green grid
                    red_value   := x"0";
                    green_value := x"3";
                    blue_value  := x"0";

                end if;

            end if;

        end if;

        vga_red   <= red_value;
        vga_green <= green_value;
        vga_blue  <= blue_value;

    end process;

end Behavioral;
