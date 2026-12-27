
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_game_board_auto is
end tb_game_board_auto;

architecture sim of tb_game_board_auto is

    constant CLK_PERIOD : time := 10 ns;

    signal clk         : STD_LOGIC := '0';
    signal reset       : STD_LOGIC := '1';

    signal move_left   : STD_LOGIC := '0';
    signal move_right  : STD_LOGIC := '0';
    signal move_down   : STD_LOGIC := '0';
    signal rotate      : STD_LOGIC := '0';
    signal lock_piece  : STD_LOGIC := '0';
    signal spawn_piece : STD_LOGIC := '0';

    signal piece_type  : STD_LOGIC_VECTOR(2 downto 0) := "010";

    signal piece_x     : INTEGER range 0 to 9;
    signal piece_y     : INTEGER range 0 to 19;

    signal active      : STD_LOGIC;
    signal game_over   : STD_LOGIC;

    signal piece_shape : STD_LOGIC_VECTOR(15 downto 0);
    signal board_out   : STD_LOGIC_VECTOR(199 downto 0);

begin

    --------------------------------------------------
    -- CLOCK 100 MHz
    --------------------------------------------------

    clk <= not clk after CLK_PERIOD / 2;

    --------------------------------------------------
    -- DUT
    --------------------------------------------------

    uut: entity work.game_board
        generic map (
            DROP_INTERVAL_CYCLES => 5
        )
        port map (
            clk         => clk,
            reset       => reset,

            move_left   => move_left,
            move_right  => move_right,
            move_down   => move_down,
            rotate      => rotate,

            lock_piece  => lock_piece,
            spawn_piece => spawn_piece,

            piece_type  => piece_type,

            piece_x     => piece_x,
            piece_y     => piece_y,

            active      => active,
            game_over   => game_over,

            piece_shape => piece_shape,
            board_out   => board_out
        );

    --------------------------------------------------
    -- TEST PROCESS
    --------------------------------------------------

    stimulus: process

        variable locked : BOOLEAN := false;

        -- Cho mot so chu ky clock
        procedure wait_cycles(n : INTEGER) is
        begin
            for i in 1 to n loop
                wait until rising_edge(clk);
                wait for 1 ns;
            end loop;
        end procedure;

    begin

        --------------------------------------------------
        -- TEST 1: KHOI TAO
        --------------------------------------------------

        report "===================================="
            severity note;

        report "TEST 1: KHOI TAO"
            severity note;

        reset <= '1';

        wait for 20 ns;

        wait until falling_edge(clk);
        reset <= '0';

        -- Chu ky dau tien sau reset:
        -- init_pending nap active_shape
        wait_cycles(1);

        assert active = '1'
            report "FAIL: Khoi khong hoat dong!"
            severity failure;

        assert piece_x = 3 and piece_y = 0
            report "FAIL: Vi tri ban dau sai!"
            severity failure;

        assert piece_shape = x"0072"
            report "FAIL: Hinh dang khoi T ban dau sai!"
            severity failure;

        report "PASS: KHOI TAO"
            severity note;


        --------------------------------------------------
        -- TEST 2: TU DONG ROI
        --------------------------------------------------

        report "TEST 2: TU DONG ROI"
            severity note;

        -- DROP_INTERVAL_CYCLES = 5
        -- Can 5 chu ky IDLE sau khi khoi tao
        wait_cycles(5);

        assert piece_y = 1
            report "FAIL: Khoi khong tu dong roi!"
            severity failure;

        assert active = '1'
            report "FAIL: Khoi bi khoa qua som!"
            severity failure;

        report "PASS: TU DONG ROI"
            severity note;


        --------------------------------------------------
        -- TEST 3: TU DONG KHOA
        --------------------------------------------------

        report "TEST 3: TU DONG KHOA"
            severity note;

        locked := false;

        -- Cho khoi roi den day va tu dong khoa
        for i in 1 to 200 loop

            wait_cycles(1);

            if active = '0' then
                locked := true;
                exit;
            end if;

        end loop;

        assert locked
            report "FAIL: Khoi khong tu dong khoa!"
            severity failure;

        report "PASS: TU DONG KHOA"
            severity note;


        --------------------------------------------------
        -- TEST 4: KIEM TRA VI TRI KHOI KHI KHOA
        --------------------------------------------------

        report "TEST 4: VI TRI KHOI"
            severity note;

        assert piece_y = 18
            report "FAIL: Khoi khong dung o vi tri 18!"
            severity failure;

        report "PASS: VI TRI KHOA DUNG"
            severity note;


        --------------------------------------------------
        -- CHO FSM GHI KHOI VA DON HANG
        --------------------------------------------------

        -- LOCK_WRITE: 16 chu ky
        -- SCAN_ROWS: 20 chu ky
        -- CLEAR_TOP: toi da 1 chu ky trong bai test nay
        wait_cycles(60);


        --------------------------------------------------
        -- TEST 5: KIEM TRA DU LIEU BOARD
        --------------------------------------------------

        report "TEST 5: GHI DU LIEU BOARD"
            severity note;

        assert board_out /= (board_out'range => '0')
            report "FAIL: Khoi khong duoc ghi vao board!"
            severity failure;

        report "PASS: GHI DU LIEU BOARD"
            severity note;


        --------------------------------------------------
        -- TEST 6: KIEM TRA GAME OVER
        --------------------------------------------------

        report "TEST 6: GAME OVER"
            severity note;

        assert game_over = '0'
            report "FAIL: Game Over khong mong doi!"
            severity failure;

        report "PASS: GAME OVER"
            severity note;


        --------------------------------------------------
        -- FINISH
        --------------------------------------------------

        report "===================================="
            severity note;

        report "TB_GAME_BOARD_AUTO: ALL TESTS PASS!"
            severity note;

        report "===================================="
            severity note;

        wait;

    end process;

end sim;
