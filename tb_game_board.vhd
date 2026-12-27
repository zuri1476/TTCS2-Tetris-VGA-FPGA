
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_game_board is
end tb_game_board;

architecture sim of tb_game_board is

    constant CLK_PERIOD : time := 10 ns;

    signal clk         : STD_LOGIC := '0';
    signal reset       : STD_LOGIC := '0';

    signal move_left   : STD_LOGIC := '0';
    signal move_right  : STD_LOGIC := '0';
    signal move_down   : STD_LOGIC := '0';
    signal rotate      : STD_LOGIC := '0';
    signal lock_piece  : STD_LOGIC := '0';
    signal spawn_piece : STD_LOGIC := '0';

    signal piece_type  : STD_LOGIC_VECTOR(2 downto 0) := "001";

    signal piece_x     : INTEGER range 0 to 9;
    signal piece_y     : INTEGER range 0 to 19;

    signal active      : STD_LOGIC;
    signal game_over   : STD_LOGIC;

    signal piece_shape : STD_LOGIC_VECTOR(15 downto 0);
    signal board_out   : STD_LOGIC_VECTOR(199 downto 0);

begin

    ------------------------------------------------------------
    -- CLOCK
    ------------------------------------------------------------
    clk <= not clk after CLK_PERIOD / 2;

    ------------------------------------------------------------
    -- DEVICE UNDER TEST
    ------------------------------------------------------------
    uut : entity work.game_board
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

    ------------------------------------------------------------
    -- TEST PROCESS
    ------------------------------------------------------------
    stimulus : process

        --------------------------------------------------------
        -- TAO XUNG DIEU KHIEN
        --------------------------------------------------------
        procedure pulse(signal s : out STD_LOGIC) is
        begin
            s <= '1';

            wait until rising_edge(clk);
            wait until falling_edge(clk);

            s <= '0';

            wait until rising_edge(clk);
            wait until falling_edge(clk);
        end procedure;

        --------------------------------------------------------
        -- CHO MOT SO CHU KY CLOCK
        --------------------------------------------------------
        procedure wait_cycles(n : INTEGER) is
        begin
            for i in 1 to n loop
                wait until rising_edge(clk);
            end loop;

            wait until falling_edge(clk);
        end procedure;

        --------------------------------------------------------
        -- RESET DUT
        --------------------------------------------------------
        procedure reset_dut is
        begin
            reset <= '1';

            wait for 25 ns;
            wait until falling_edge(clk);

            reset <= '0';

            wait until rising_edge(clk);
            wait for 1 ns;
        end procedure;

        --------------------------------------------------------
        -- DI CHUYEN TRAI n LAN
        --------------------------------------------------------
        procedure left_n(n : INTEGER) is
        begin
            for i in 1 to n loop
                pulse(move_left);
            end loop;
        end procedure;

        --------------------------------------------------------
        -- DI CHUYEN PHAI n LAN
        --------------------------------------------------------
        procedure right_n(n : INTEGER) is
        begin
            for i in 1 to n loop
                pulse(move_right);
            end loop;
        end procedure;

        --------------------------------------------------------
        -- HARD DROP TUAN TU
        -- DOI DEN KHI KHOI R?I XONG VA TU KHOA
        --------------------------------------------------------
        procedure hard_drop_to(expected_y : INTEGER) is
        begin

            assert active = '1'
                report "FAIL: Khong co khoi dang hoat dong"
                severity failure;

            -- Kich hoat Hard Drop
            pulse(move_down);

            -- HARD_DROP FSM xu ly toi da 25 chu ky
            for i in 1 to 25 loop

                exit when active = '0';

                wait until rising_edge(clk);
                wait for 1 ns;

            end loop;

            -- Kiem tra khoi da tu dong khoa
            assert active = '0'
                report "FAIL: Hard Drop khong tu dong khoa khoi"
                severity failure;

            -- Kiem tra vi tri cuoi cung
            assert piece_y = expected_y
                report "FAIL: Hard Drop den sai vi tri"
                severity failure;

            -- Cho LOCK_WRITE, SCAN_ROWS va CLEAR_TOP hoan tat
            wait_cycles(60);

            -- Kiem tra khoi da duoc ghi vao board
            assert board_out /= (board_out'range => '0')
                report "FAIL: Khoi khong duoc ghi vao board"
                severity failure;

        end procedure;

        --------------------------------------------------------
        -- SINH KHOI MOI
        --------------------------------------------------------
        procedure spawn_new is
        begin

            assert active = '0'
                report "FAIL: Piece van active truoc khi spawn"
                severity failure;

            pulse(spawn_piece);

            assert active = '1'
                report "FAIL: Khong sinh duoc khoi moi"
                severity failure;

            assert piece_x = 3 and piece_y = 0
                report "FAIL: Vi tri khoi moi sai"
                severity failure;

        end procedure;

        variable old_shape : STD_LOGIC_VECTOR(15 downto 0);

        variable expected_board :
            STD_LOGIC_VECTOR(199 downto 0);

    begin

        --------------------------------------------------------
        -- TEST 1: INITIALIZATION
        --------------------------------------------------------
        report "TEST 1: INITIALIZATION"
            severity note;

        piece_type <= "001";
        reset_dut;

        assert active = '1'
            report "FAIL: Khoi khong duoc khoi tao"
            severity failure;

        assert piece_x = 3 and piece_y = 0
            report "FAIL: Vi tri khoi ban dau sai"
            severity failure;

        assert board_out = (board_out'range => '0')
            report "FAIL: Board khong rong sau reset"
            severity failure;

        report "PASS: INITIALIZATION"
            severity note;


        --------------------------------------------------------
        -- TEST 2: MOVEMENT AND HARD DROP
        --------------------------------------------------------
        report "TEST 2: MOVEMENT AND HARD DROP"
            severity note;

        -- Di chuyen trai
        pulse(move_left);

        assert piece_x = 2
            report "FAIL: Move left failed"
            severity failure;

        -- Di chuyen phai
        pulse(move_right);

        assert piece_x = 3
            report "FAIL: Move right failed"
            severity failure;

        -- Hard Drop khoi O xuong day board
        -- Vi tri cuoi cung: y = 18
        hard_drop_to(18);

        report "PASS: MOVEMENT AND HARD DROP"
            severity note;


        --------------------------------------------------------
        -- TEST 3: ROTATION
        --------------------------------------------------------
        report "TEST 3: ROTATION"
            severity note;

        piece_type <= "000";
        reset_dut;

        old_shape := piece_shape;

        pulse(rotate);

        assert piece_shape /= old_shape
            report "FAIL: Rotation result is incorrect"
            severity failure;

        report "PASS: ROTATION"
            severity note;


        --------------------------------------------------------
        -- TEST 4: HARD DROP, LOCK AND SPAWN
        --------------------------------------------------------
        report "TEST 4: HARD DROP, LOCK AND SPAWN"
            severity note;

        piece_type <= "001";
        reset_dut;

        -- Hard Drop khoi O
        hard_drop_to(18);

        -- Sinh khoi tiep theo
        spawn_new;

        report "PASS: HARD DROP, LOCK AND SPAWN"
            severity note;


        --------------------------------------------------------
        -- TEST 5: AUTOMATIC DROP AND AUTO LOCK
        --------------------------------------------------------
        report "TEST 5: AUTOMATIC DROP AND AUTO LOCK"
            severity note;

        piece_type <= "001";
        reset_dut;

        -- DROP_INTERVAL_CYCLES = 5
        -- Cho khoi tu dong roi, cham day va khoa
        wait for 1600 ns;

        assert active = '0'
            report "FAIL: Khoi khong tu dong khoa"
            severity failure;

        assert board_out /= (board_out'range => '0')
            report "FAIL: Khoi tu dong khong duoc ghi vao board"
            severity failure;

        report "PASS: AUTOMATIC DROP AND AUTO LOCK"
            severity note;


        --------------------------------------------------------
        -- TEST 6: LINE CLEAR - TWO ROWS
        --------------------------------------------------------
        report "TEST 6: LINE CLEAR - TWO ROWS"
            severity note;

        piece_type <= "001";
        reset_dut;

        -- Khoi O thu nhat: cot 0
        -- Roi xuong hang 18 va 19
        left_n(3);
        hard_drop_to(18);

        -- Khoi O thu hai: cot 0
        -- Nam tren khoi thu nhat
        spawn_new;
        left_n(3);
        hard_drop_to(16);

        -- Khoi O thu ba: cot 2
        spawn_new;
        left_n(1);
        hard_drop_to(18);

        -- Khoi O thu tu: cot 4
        spawn_new;
        right_n(1);
        hard_drop_to(18);

        -- Khoi O thu nam: cot 6
        spawn_new;
        right_n(3);
        hard_drop_to(18);

        -- Khoi O thu sau: cot 8
        spawn_new;
        right_n(5);
        hard_drop_to(18);

        -- Hai hang duoi cung duoc xoa.
        -- Khoi O o phia tren duoc don xuong.
        expected_board := (others => '0');

        -- Hang 18
        expected_board(180) := '1';
        expected_board(181) := '1';

        -- Hang 19
        expected_board(190) := '1';
        expected_board(191) := '1';

        wait for 1 ns;

        assert board_out = expected_board
            report "FAIL: Xoa hang hoac don hang khong dung"
            severity failure;

        assert game_over = '0'
            report "FAIL: Game Over bat thuong"
            severity failure;

        report "PASS: LINE CLEAR - TWO ROWS"
            severity note;


        --------------------------------------------------------
        -- ALL TESTS COMPLETED
        --------------------------------------------------------
        report "===================================="
            severity note;

        report "TB_GAME_BOARD: ALL TESTS PASSED!"
            severity note;

        report "===================================="
            severity note;

        wait;

    end process;

end sim;
