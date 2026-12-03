# README_TESTBENCH – Mô tả testbench và các test

Testbench (thư mục `testbench/`) kiểm chứng CPU ARM single-cycle (`project/`) theo mô hình **Driver – Monitor – Reference Model – Scoreboard**, viết bằng SystemVerilog, không dùng UVM, chạy được trên ModelSim Intel FPGA 10.5b. Cách chạy xem `README_RUN.md`.

## 1. Kiến trúc
```
        testbench/tests/<test>/program.hex, data.hex, expect.txt
                 |                         |
                 v                         v
   Driver ---> DUT (project/top) --> Monitor  Reference Model (ISS doc lap)
  (clk, reset,                      |               |
   nap imem/dmem)              dut_tr (cpu_tr_t)  exp_tr (cpu_tr_t)
                                    |               |
                                    +--> Scoreboard <--+ ---> results/summary.txt
                                                |
                                            Coverage ---> results/<test>_coverage.txt
```
Mỗi chu kỳ clock CPU thực thi một lệnh. Ở **cạnh xuống** của clock (khi mạch tổ hợp đã ổn định, chưa tới cạnh lên ghi kết quả), testbench:
1. Monitor lấy kết quả của DUT cho lệnh hiện tại;
2. Reference Model tự tính kết quả kỳ vọng của cùng lệnh đó theo đặc tả ARM;
3. Scoreboard so sánh hai kết quả;
4. Coverage ghi nhận lệnh vừa chạy.

## 2. Các file trong `testbench/`
| File | Vai trò |
|---|---|
| `tb_pkg.sv` | Hằng số (lệnh dừng `0xEAFFFFFE`, `MAX_CYCLES = 5000`, bộ nhớ 64 word), struct transaction `cpu_tr_t`, hàm phân loại lệnh và dịch ngược mã máy ra hợp ngữ để in log |
| `tb_top.sv` | Khởi tạo DUT và các khối, đọc tham số dòng lệnh, reset 2 chu kỳ, vòng lặp so sánh từng lệnh, gọi kiểm tra cuối và báo cáo |
| `driver.sv` | Tạo clock 10 ns và reset; nạp `program.hex` vào `dut.imem.RAM`, `data.hex` vào `dut.dmem.RAM` bằng `$readmemh`; đọc cấu hình `RESET_AT`, `MAX_CYCLES` trong `expect.txt` |
| `monitor.sv` | Lấy mẫu PC, Instr, RegWrite, Result, MemWrite, DataAdr, WriteData, ReadData, PCNext, Flags thành transaction; ghi `results/<test>_trace.log` |
| `reference_model.sv` | Mô hình tập lệnh (ISS) độc lập: bộ nhớ, 15 thanh ghi, PC, NZCV riêng; tự giải mã và thực thi từng lệnh. Cờ C, V tính bằng số học 33 bit và 64 bit có dấu, khác cách ALU dùng cổng logic |
| `scoreboard.sv` | So sánh bằng `!==` (bắt được cả giá trị X), kiểm tra trạng thái cuối và `expect.txt`, in kết quả và ghi `results/summary.txt` |
| `coverage.sv` | 96 bin coverage chức năng (mảng bộ đếm, vì bản Starter không có `covergroup`), ghi `results/<test>_coverage.txt` |

## 3. Tiêu chí PASS
Một test PASS khi qua cả ba lớp kiểm tra:
1. **Từng lệnh:** PC, Instr, cờ NZCV, thanh ghi được ghi (số thanh ghi và giá trị), ô nhớ được ghi (địa chỉ và dữ liệu) và PCNext đều khớp Reference Model.
2. **Trạng thái cuối:** 15 thanh ghi R0–R14, 64 ô bộ nhớ dữ liệu và cờ NZCV khớp Reference Model.
3. **Giá trị tính tay:** mọi dòng trong `expect.txt` khớp DUT.

Test dừng khi gặp lệnh `done: B done` (`0xEAFFFFFE`, nhảy tại chỗ). Test bị coi là FAIL nếu chạy quá `MAX_CYCLES` chu kỳ hoặc có lỗi; testbench dừng sớm khi có quá 50 lỗi.

## 4. Danh sách test (`testbench/tests/`)
| Test | Kiểm tra | Kết quả cuối chính |
|---|---|---|
| `test_book` | Chương trình mẫu Figure 7.60 của giáo trình, dùng đủ loại lệnh | Mem[0x64] = 7 |
| `test_add_sub` | ADD/SUB: toán hạng 0, bằng nhau, số âm, immediate lớn nhất; cờ tràn, nhớ, mượn, Z, N | R14 = 0x7F (đủ 7 kiểm tra cờ) |
| `test_logic` | AND/ORR: bit xen kẽ, toàn 0, toàn 1; ANDS/ORRS chỉ đổi N, Z | Mem[0x20] = 0, Mem[0x24] = 0xFFFFFFFF |
| `test_memory` | LDR/STR: word đầu/cuối, ghi rồi đọc lại, ghi đè, có điều kiện, offset > 255 | Mem[0xC0..0xCC] = 4, 3, 2, 1 |
| `test_branch` | BEQ taken/not-taken, B, nhánh tới/lùi, vòng lặp | R10 = 0, R11 = 8 |
| `test_cond` | Đủ 15 mã điều kiện, mỗi mã có cả trường hợp đúng và sai | 10 word tại 0x80–0xA4 |
| `test_pc` | Đọc R15 = PC + 8; ghi R15 bằng ADD, LDR, có điều kiện | R1 = 0x10, Mem[0x40] = 0x1C |
| `test_reset` | Reset giữa chừng: PC, cờ về 0; thanh ghi, bộ nhớ giữ nguyên | Mem[0x40] = 2 |
| `test_integration` | Xử lý mảng 6 phần tử bằng đủ 7 lệnh | tổng = 0x80000027, R13 = 0x60 |

Kết quả: 9/9 PASS; gộp cả 9 test đạt 96/96 bin coverage.

## 5. Cấu trúc một thư mục test
| File | Nội dung |
|---|---|
| `program.s` | Chương trình hợp ngữ, để người đọc hiểu test |
| `program.hex` | Mã máy, mỗi dòng 1 lệnh 32 bit dạng hex, đúng 64 dòng (dòng thừa ghi `00000000`); nạp vào bộ nhớ lệnh |
| `data.hex` | Dữ liệu ban đầu của bộ nhớ dữ liệu, đúng 64 dòng hex (bắt buộc có, có thể toàn 0) |
| `expect.txt` | Giá trị kỳ vọng tính tay và cấu hình |

Cú pháp `expect.txt` (mỗi dòng một mục):
```
R 2 00000007        thanh ghi R2 phai bang 0x00000007 (so thanh ghi viet thap phan)
M 00000064 00000007 o nho dia chi 0x64 phai bang 0x00000007
F 8                 co NZCV cuoi cung (hex, 8 = 1000: N = 1)
RESET_AT 9 3        (tuy chon) sau lenh thu 9, bat reset trong 3 chu ky
MAX_CYCLES 2000     (tuy chon) doi gioi han so chu ky
```

## 6. Thêm một test mới
1. Tạo thư mục `testbench/tests/test_xxx/`.
2. Viết `program.s`, rồi viết `program.hex` (64 dòng) với lệnh cuối là `EAFFFFFE`.
3. Lệnh đầu tiên phải cho cùng kết quả dù chạy nhiều lần, ví dụ `SUB R0, R15, R15` hoặc `AND R0, R0, #0`, vì CPU thực thi lệnh ở địa chỉ 0 trong lúc reset và thanh ghi không có reset.
4. Tạo `data.hex` (64 dòng) và `expect.txt`.
5. Chạy `do run.do test_xxx`. Muốn đưa vào lượt chạy chung thì thêm tên test vào danh sách `ALL_TESTS` trong `run.do`.

## 7. Tham số dòng lệnh của testbench
| Tham số | Ý nghĩa |
|---|---|
| `+TEST=<tên>` | Chọn test; mặc định `test_add_sub` |
| `+APPEND` | Nối kết quả vào `summary.txt` thay vì ghi đè (`run.do` dùng khi chạy nhiều test) |
| `+VERBOSE` | In từng lệnh ra Transcript |
| `+OUTDIR=<thư mục>` | Nơi ghi kết quả; mặc định `results` |
| `+TESTDIR=<thư mục>` | Thư mục chứa các test; mặc định testbench tự tìm `testbench/tests/` |
| `+VCD` | Ghi thêm file dạng sóng VCD |

## 8. File kết quả (`results/` ở thư mục gốc)
| File | Nội dung |
|---|---|
| `summary.txt` | Mỗi test 1 dòng PASS/FAIL |
| `<test>_trace.log` | Từng lệnh đã chạy: PC, mã máy, hợp ngữ, NZCV, thanh ghi/ô nhớ được ghi, PCNext |
| `<test>_coverage.txt` | Số lần trúng của 96 bin coverage |
| `waveforms/<test>.wlf` | Dạng sóng ModelSim, mở bằng `do testbench/view.do <test>` |
