# ARM Single-Cycle – Design Verification

Project cuối kỳ môn Thiết kế số và Vi xử lý: kiểm chứng CPU ARM single-cycle (Harris & Harris, Chương 7) với 7 lệnh ADD, SUB, AND, OR, LD, ST, BEQ, bằng testbench SystemVerilog theo mô hình Driver – Monitor – Reference Model – Scoreboard, chạy trên ModelSim Intel FPGA 10.5b.

## Tài liệu
| File | Nội dung |
|---|---|
| [`README_RUN.md`](README_RUN.md) | Hướng dẫn chạy mô phỏng từng bước trên Windows / ModelSim |
| [`README_TESTBENCH.md`](README_TESTBENCH.md) | Mô tả testbench, danh sách test, cách thêm test mới |
| [`project/quartus/README.md`](project/quartus/README.md) | Biên dịch RTL bằng Quartus (tùy chọn) |

## Chạy nhanh
Trong cửa sổ Transcript của ModelSim:
```
cd C:/Project-TKS
do run.do
```
Kết quả mong đợi: bảng TONG KET 9 test đều PASS.

## Cấu trúc (theo yêu cầu nộp bài)
```
Project-TKS/
├── project/                mã nguồn thiết kế: CPU ARM single-cycle (HDL Example 7.1–7.15)
│   ├── top.sv  arm.sv  imem.sv  dmem.sv
│   ├── controller/         controller.sv  decoder.sv  condlogic.sv
│   ├── datapath/           datapath.sv  alu.sv  regfile.sv  extend.sv  building_blocks.sv
│   └── quartus/            project Quartus + README (tùy chọn)
├── testbench/              môi trường kiểm thử
│   ├── tb_pkg.sv  tb_top.sv
│   ├── driver.sv  monitor.sv  reference_model.sv  scoreboard.sv  coverage.sv
│   ├── tests/              9 test, mỗi test: program.s  program.hex  data.hex  expect.txt
│   └── wave.do  view.do  memfile.dat
├── run.do                  script chạy mô phỏng (chạy ở thư mục gốc)
├── README.md               file này
├── README_RUN.md           hướng dẫn chạy
└── README_TESTBENCH.md     mô tả testbench và các test
```
