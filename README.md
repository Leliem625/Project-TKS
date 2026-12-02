# ARM Single-Cycle – Design Verification

Project cuối kỳ môn Thiết kế số và Vi xử lý. Đối tượng kiểm chứng là CPU ARM single-cycle trong sách Harris & Harris, Chương 7. CPU hỗ trợ các lệnh ADD, SUB, AND, ORR (có S và điều kiện), LDR, STR và B/BEQ.

## Cấu trúc

```
ARM_Verification/
├── rtl/                    CPU (HDL Example 7.1–7.15)
│   ├── top.sv  arm.sv  imem.sv  dmem.sv
│   ├── controller/         controller.sv  decoder.sv  condlogic.sv
│   └── datapath/           datapath.sv  alu.sv  regfile.sv  extend.sv  building_blocks.sv
├── tb/                     Testbench
│   ├── tb_pkg.sv           hằng số, struct transaction, hàm dịch ngược lệnh
│   ├── tb_top.sv           nối DUT với các khối, vòng lặp so sánh từng lệnh
│   ├── driver.sv           clock, reset, nạp chương trình vào imem/dmem
│   ├── monitor.sv          lấy mẫu tín hiệu DUT ở cạnh xuống, ghi log
│   ├── reference_model.sv  mô hình tập lệnh ARM độc lập với RTL
│   ├── scoreboard.sv       so sánh DUT với model, báo PASS/FAIL
│   └── coverage.sv         functional coverage (96 bin)
├── tests/<tên_test>/
│   ├── program.s           chương trình hợp ngữ
│   ├── program.hex         mã máy → imem
│   ├── data.hex            dữ liệu ban đầu → dmem (64 word)
│   └── expect.txt          kết quả kỳ vọng tính tay
├── sim/                    run.do  wave.do  view.do  memfile.dat
└── quartus/                project Quartus + memfile.dat + README.md (hướng dẫn Quartus)
```

## Chạy mô phỏng (ModelSim)

Trong cửa sổ Transcript của ModelSim:
```
cd C:/duong_dan/ARM_Verification/sim
do run.do                  ;# chạy TẤT CẢ 9 test + bảng tổng kết, lưu waveform từng test
do run.do test_branch      ;# chỉ chạy 1 test (tên thư mục trong tests/)
do view.do test_branch     ;# mở lại waveform đã lưu của 1 test
```
Không mở giao diện: `vsim -c -do "do run.do; quit -f"`

## Chạy trên macOS / Linux (Icarus Verilog, không cần ModelSim)

Trong Terminal (không phải ModelSim):
```
cd ARM_Verification/sim
./run.sh                   # chạy test_add_sub
./run.sh test_branch       # chạy 1 test
./run.sh all               # chạy tất cả 9 test + bảng tổng kết
```

Kết quả (cả hai cách) nằm trong `sim/results/`:
- `summary.txt`: mỗi test 1 dòng PASS/FAIL;
- `<test>_trace.log`: từng lệnh CPU đã chạy (PC, mã lệnh, hợp ngữ, NZCV, thanh ghi/bộ nhớ được ghi);
- `<test>_coverage.txt`: coverage của test đó.
- `waveforms/<test>.wlf`: waveform của từng test (chỉ ModelSim, do `run.do` tạo). Xem bằng `do view.do <test>`.

Một test **PASS** khi thỏa cả ba điều kiện:
1. mọi lệnh khớp reference model;
2. thanh ghi R0–R14, bộ nhớ và cờ NZCV cuối test khớp;
3. mọi giá trị trong `expect.txt` khớp.

## Các test

| Test | Kiểm tra |
|---|---|
| test_book | Chương trình mẫu của sách (Figure 7.60): ghi 7 vào địa chỉ 100 |
| test_add_sub | ADD/SUB: thanh ghi, số tức thời, 0, bằng nhau, số âm, tràn; 9 trường hợp cờ NZCV |
| test_logic | AND/ORR: bit xen kẽ, toàn 0/toàn 1; ANDS/ORRS chỉ đổi N, Z |
| test_memory | LDR/STR: word đầu/cuối, đọc sau ghi, ghi đè, có điều kiện, offset lớn |
| test_branch | BEQ nhảy / không nhảy, B, nhánh tới / lùi, vòng lặp |
| test_cond | Cả 15 mã điều kiện ở 5 trạng thái cờ |
| test_pc | R15 = PC + 8, ghi vào PC, LDR PC |
| test_reset | Reset giữa chừng: PC = 0, cờ = 0, thanh ghi và bộ nhớ giữ nguyên |
| test_integration | Chương trình xử lý mảng dùng đủ 7 lệnh |

Kết quả: **9/9 PASS** và **coverage 96/96 bin (100%)**.

## Ghi chú
- **Quartus:** xem hướng dẫn chi tiết ở [`quartus/README.md`](quartus/README.md). Tóm tắt: `quartus/arm_single_cycle.qpf` đã khai báo các file trong `rtl/`. `imem.sv` nạp `memfile.dat` (chương trình mẫu của sách) từ thư mục project, nên `quartus/memfile.dat` đã có sẵn. Muốn nạp chương trình khác thì chép `tests/<test>/program.hex` đè lên `memfile.dat`.
- **Thanh ghi:** register file không có reset, nên mỗi chương trình phải khởi tạo thanh ghi trước khi dùng. Ví dụ `AND R0, R0, #0` ra 0; còn `SUB R0, R0, R0` vẫn ra X.
- **Viết test mới:** tạo `tests/test_xxx/program.hex` (mỗi dòng 1 lệnh hex, kết thúc bằng `EAFFFFFE` = `done: B done`). Thêm `data.hex` (64 dòng, có thể toàn 0) và `expect.txt` (nếu cần), theo mẫu các test có sẵn. Rồi chạy `do run.do test_xxx`.
