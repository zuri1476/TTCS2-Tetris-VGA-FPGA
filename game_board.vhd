
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity game_board is
    generic (
        DROP_INTERVAL_CYCLES : positive := 50_000_000
    );
    Port (
        clk         : in  STD_LOGIC;
        reset       : in  STD_LOGIC;

        move_left   : in  STD_LOGIC;
        move_right  : in  STD_LOGIC;
        move_down   : in  STD_LOGIC;
        rotate      : in  STD_LOGIC;
        lock_piece  : in  STD_LOGIC;
        spawn_piece : in  STD_LOGIC;

        piece_type  : in  STD_LOGIC_VECTOR(2 downto 0);

        piece_x     : out INTEGER range 0 to 9;
        piece_y     : out INTEGER range 0 to 19;

        active      : out STD_LOGIC;
        game_over   : out STD_LOGIC;

        piece_shape : out STD_LOGIC_VECTOR(15 downto 0);
        board_out   : out STD_LOGIC_VECTOR(199 downto 0)
    );
end game_board;

architecture Behavioral of game_board is

    type board_t is array (0 to 19)
        of STD_LOGIC_VECTOR(9 downto 0);

    -- HARD_DROP la trang thai rieng, xu ly tung chu ky clock.
    type state_t is (
        IDLE,
        HARD_DROP,
        LOCK_WRITE,
        SCAN_ROWS,
        CLEAR_TOP,
        WAIT_SPAWN
    );

    signal state : state_t := IDLE;

    signal board : board_t :=
        (others => (others => '0'));

    signal px : INTEGER range 0 to 9 := 3;
    signal py : INTEGER range 0 to 19 := 0;

    signal active_shape : STD_LOGIC_VECTOR(15 downto 0)
        := x"0033";

    signal piece_active : STD_LOGIC := '1';
    signal game_over_reg : STD_LOGIC := '0';

    signal drop_counter :
        INTEGER range 0 to DROP_INTERVAL_CYCLES - 1 := 0;

    signal lock_index : INTEGER range 0 to 15 := 0;
    signal scan_row   : INTEGER range 0 to 19 := 19;
    signal dest_row   : INTEGER range 0 to 19 := 19;
    signal clear_row  : INTEGER range 0 to 20 := 20;

    signal init_pending : STD_LOGIC := '1';

    ------------------------------------------------------------
    -- LAY HINH DANG TETROMINO
    ------------------------------------------------------------
    function get_shape(
        kind : STD_LOGIC_VECTOR(2 downto 0)
    ) return STD_LOGIC_VECTOR is
    begin
        case kind is
            when "000" => return x"00F0"; -- I
            when "001" => return x"0033"; -- O
            when "010" => return x"0072"; -- T
            when "011" => return x"0036"; -- S
            when "100" => return x"0063"; -- Z
            when "101" => return x"0071"; -- J
            when "110" => return x"0074"; -- L
            when others => return x"0033";
        end case;
    end function;

    ------------------------------------------------------------
    -- XOAY KHOI 90 DO
    ------------------------------------------------------------
    function rotate_shape(
        shape : STD_LOGIC_VECTOR(15 downto 0)
    ) return STD_LOGIC_VECTOR is

        variable result_shape :
            STD_LOGIC_VECTOR(15 downto 0) := (others => '0');

    begin
        for r in 0 to 3 loop
            for c in 0 to 3 loop
                result_shape(r * 4 + c) :=
                    shape((3 - c) * 4 + r);
            end loop;
        end loop;

        return result_shape;
    end function;

    ------------------------------------------------------------
    -- KIEM TRA KHA NANG DAT KHOI
    ------------------------------------------------------------
    function can_place(
        b     : board_t;
        shape : STD_LOGIC_VECTOR(15 downto 0);
        x_pos : INTEGER;
        y_pos : INTEGER
    ) return BOOLEAN is

        variable col : INTEGER;
        variable row : INTEGER;

    begin
        for r in 0 to 3 loop
            for c in 0 to 3 loop

                if shape(r * 4 + c) = '1' then

                    col := x_pos + c;
                    row := y_pos + r;

                    if col < 0 or col >= 10 or
                       row < 0 or row >= 20 then
                        return false;
                    end if;

                    if b(row)(col) = '1' then
                        return false;
                    end if;

                end if;

            end loop;
        end loop;

        return true;
    end function;

begin

    ------------------------------------------------------------
    -- OUTPUT
    ------------------------------------------------------------
    piece_x     <= px;
    piece_y     <= py;
    active      <= piece_active;
    game_over   <= game_over_reg;
    piece_shape <= active_shape;

    ------------------------------------------------------------
    -- XUAT BAN CHOI 200 BIT
    ------------------------------------------------------------
    gen_rows:
    for r in 0 to 19 generate

        gen_cols:
        for c in 0 to 9 generate

            board_out(r * 10 + c) <= board(r)(c);

        end generate;

    end generate;

    ------------------------------------------------------------
    -- MAIN FSM PROCESS
    ------------------------------------------------------------
    process(clk, reset)

        variable nx : INTEGER;
        variable ny : INTEGER;

        variable new_shape :
            STD_LOGIC_VECTOR(15 downto 0);

        variable col : INTEGER;
        variable row : INTEGER;

        variable d_next : INTEGER range 0 to 20;

    begin

        if reset = '1' then

            board <= (others => (others => '0'));

            px <= 3;
            py <= 0;

            active_shape <= x"0033";

            piece_active <= '1';
            game_over_reg <= '0';

            drop_counter <= 0;

            state <= IDLE;

            lock_index <= 0;
            scan_row <= 19;
            dest_row <= 19;
            clear_row <= 20;

            init_pending <= '1';

        elsif rising_edge(clk) then

            ----------------------------------------------------
            -- KHOI TAO HINH DANG SAU RESET
            ----------------------------------------------------
            if init_pending = '1' then

                active_shape <= get_shape(piece_type);
                init_pending <= '0';

            else

                case state is

                    ------------------------------------------------
                    -- IDLE: DI CHUYEN KHOI
                    ------------------------------------------------
                    when IDLE =>

                        if piece_active = '1' then

                            nx := px;
                            ny := py;

                            -- DI CHUYEN TRAI
                            if move_left = '1' then

                                nx := px - 1;

                                if can_place(board, active_shape, nx, py) then
                                    px <= nx;
                                end if;

                                drop_counter <= 0;

                            -- DI CHUYEN PHAI
                            elsif move_right = '1' then

                                nx := px + 1;

                                if can_place(board, active_shape, nx, py) then
                                    px <= nx;
                                end if;

                                drop_counter <= 0;

                            -- BAT DAU HARD DROP
                            elsif move_down = '1' then

                                -- Chuyen sang FSM HARD_DROP.
                                -- Khong khoa khoi ngay tai day.
                                -- Khoi van active trong qua trinh roi.
                                drop_counter <= 0;
                                state <= HARD_DROP;

                            -- XOAY KHOI
                            elsif rotate = '1' then

                                new_shape := rotate_shape(active_shape);

                                if can_place(board, new_shape, px, py) then
                                    active_shape <= new_shape;
                                end if;

                                drop_counter <= 0;

                            -- KHOA KHOI THU CONG
                            elsif lock_piece = '1' then

                                piece_active <= '0';
                                lock_index <= 0;
                                state <= LOCK_WRITE;

                                drop_counter <= 0;

                            -- TU DONG ROI
                            elsif drop_counter = DROP_INTERVAL_CYCLES - 1 then

                                drop_counter <= 0;
                                ny := py + 1;

                                if can_place(board, active_shape, px, ny) then

                                    py <= ny;

                                else

                                    piece_active <= '0';
                                    lock_index <= 0;
                                    state <= LOCK_WRITE;

                                end if;

                            else

                                drop_counter <= drop_counter + 1;

                            end if;

                        else

                            state <= WAIT_SPAWN;

                        end if;

                    ------------------------------------------------
                    -- HARD_DROP:
                    -- KIEM TRA TUNG HANG MOI CHU KY CLOCK
                    ------------------------------------------------
                    when HARD_DROP =>

                        ny := py + 1;

                        if can_place(board, active_shape, px, ny) then

                            -- Neu con cho trong, roi them mot hang.
                            py <= ny;

                        else

                            -- Khong the roi them:
                            -- Khoa khoi va chuyen sang ghi board.
                            piece_active <= '0';
                            lock_index <= 0;
                            state <= LOCK_WRITE;

                        end if;

                        drop_counter <= 0;

                    ------------------------------------------------
                    -- LOCK_WRITE: GHI 16 O CUA KHOI
                    ------------------------------------------------
                    when LOCK_WRITE =>

                        if active_shape(lock_index) = '1' then

                            col := px + (lock_index mod 4);
                            row := py + (lock_index / 4);

                            if col >= 0 and col < 10 and
                               row >= 0 and row < 20 then

                                board(row)(col) <= '1';

                            end if;

                        end if;

                        if lock_index = 15 then

                            scan_row <= 19;
                            dest_row <= 19;

                            state <= SCAN_ROWS;

                        else

                            lock_index <= lock_index + 1;

                        end if;

                    ------------------------------------------------
                    -- SCAN_ROWS: KIEM TRA TUNG HANG
                    ------------------------------------------------
                    when SCAN_ROWS =>

                        d_next := dest_row;

                        if board(scan_row) /= "1111111111" then

                            board(dest_row) <= board(scan_row);

                            if dest_row = 0 then
                                d_next := 20;
                            else
                                d_next := dest_row - 1;
                            end if;

                        end if;

                        if scan_row = 0 then

                            clear_row <= d_next;
                            state <= CLEAR_TOP;

                        else

                            scan_row <= scan_row - 1;

                            if d_next <= 19 then
                                dest_row <= d_next;
                            end if;

                        end if;

                    ------------------------------------------------
                    -- CLEAR_TOP: XOA CAC HANG TRONG PHIA TREN
                    ------------------------------------------------
                    when CLEAR_TOP =>

                        if clear_row = 20 then

                            state <= WAIT_SPAWN;

                        else

                            board(clear_row) <= (others => '0');

                            if clear_row = 0 then

                                clear_row <= 20;
                                state <= WAIT_SPAWN;

                            else

                                clear_row <= clear_row - 1;

                            end if;

                        end if;

                    ------------------------------------------------
                    -- WAIT_SPAWN: CHO KHOI MOI
                    ------------------------------------------------
                    when WAIT_SPAWN =>

                        if spawn_piece = '1' and game_over_reg = '0' then

                            new_shape := get_shape(piece_type);

                            if can_place(board, new_shape, 3, 0) then

                                px <= 3;
                                py <= 0;

                                active_shape <= new_shape;
                                piece_active <= '1';

                                drop_counter <= 0;
                                state <= IDLE;

                            else

                                game_over_reg <= '1';

                            end if;

                        end if;

                end case;

            end if;

        end if;

    end process;

end Behavioral;
