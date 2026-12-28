# Đề tài: Thiết kế game Tetris VGA trên FPGA

## 1. Giới thiệu
Dự án xây dựng trò chơi Tetris chạy trên FPGA
Digilent Arty A7-35T bằng VHDL.

## 2. Công cụ và thiết bị
- FPGA: Digilent Arty A7-35T
- FPGA part: xc7a35ticsg324-1L
- IDE: Vivado 2022.2
- Display: Pmod VGA RGB444
- Language: VHDL

## 3. Các chức năng
- Hiển thị trò chơi qua VGA.
- Điều khiển các khối Tetromino.
- Di chuyển và xoay khối.
- Tự động rơi và Hard Drop.
- Khóa khối và xóa hàng.
- Đồng bộ và chống dội nút nhấn.

## 4. Cấu trúc mã nguồn
- src/: Các module VHDL và testbench:

clk_gen.vhd

vga_ctrl.vhd

game_board.vhd

top.vhd

tb_clk_gen.vhd

tb_vga_ctrl.vhd

tb_game_board.vhd

tb_game_board_auto.vhd

tb_top.vhd

- constraints/: Tệp ràng buộc XDC:
arty_a7.xdc

## 5. Điều khiển
- BTN0: Di chuyển phải.
- BTN1: Di chuyển trái.
- BTN2: Hard Drop.
- BTN3: Xoay khối.
- SW0: Reset.

Video kết quả thực nghiệm: https://drive.google.com/drive/folders/1BYXSPgIfoSPj3unkuTX_uhbWzUExR8Y2?usp=sharing
