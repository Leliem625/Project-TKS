# BÁO CÁO PROJECT CUỐI KỲ
# DESIGN VERIFICATION OF AN ARM SINGLE-CYCLE PROCESSOR

**Học phần:** Thiết kế số và vi xử lý
**Sinh viên thực hiện:** ...  **MSSV:** ...  **Lớp:** ...
**Giảng viên hướng dẫn:** ...
**Loại báo cáo:** Báo cáo cá nhân
**Công cụ:** SystemVerilog, ModelSim Intel FPGA 10.5b, Quartus

---

## MỤC LỤC
- Danh mục hình
- Danh mục bảng
- Danh mục từ viết tắt (DUT, ISA, ALU, PC, NZCV, TB...)

---

## CHƯƠNG 1. GIỚI THIỆU
### 1.1 Bối cảnh và mục tiêu
- Kiểm chứng CPU có sẵn: không thiết kế lại, mà xây dựng môi trường verification.
- Mục tiêu: chứng minh CPU đúng với 7 lệnh bằng mô phỏng, log, waveform và coverage.
### 1.2 Phạm vi
- Chương 5, Chương 6 và Chương 7 (đến hết Single-Cycle) của Harris & Harris.
- Không thuộc phạm vi: Multicycle, Pipelined.
### 1.3 Công cụ và môi trường
- ModelSim 10.5b, không dùng UVM; Quartus dùng để tổng hợp.
### 1.4 Phạm vi công việc cá nhân
- Liệt kê các phần do bản thân thực hiện: phân tích, test plan, các khối testbench, test case, chạy mô phỏng, debug.
- Liệt kê các file mình viết hoặc chỉnh sửa.

---

## CHƯƠNG 2. PHÂN TÍCH KIẾN TRÚC *(sản phẩm 1: tập lệnh, datapath, controller, luồng thực thi)*
### 2.1 Kiến thức nền tảng liên quan
- **Ch.5:** ALU (bộ cộng/trừ, cờ NZCV), flip-flop có enable/reset, register file, bộ nhớ.
- **Ch.6:** hợp ngữ, mã máy, các chế độ địa chỉ.
### 2.2 Tập lệnh cần kiểm chứng (7 lệnh)
- Bảng: lệnh, cú pháp, chức năng, định dạng (DP / Memory / Branch).
- Mã hóa 32 bit: hình vẽ các trường cond, op, funct, I, cmd, S, Rn, Rd, Src2, imm12, imm24.
- Ghi chú quy ước:
  - BEQ = `CMP` + `B` có điều kiện EQ (ARM không có BEQ 2 thanh ghi như MIPS);
  - R15 đọc ra PC+8;
  - đích nhánh = PC + 8 + imm24×4.
### 2.3 Datapath (Figure 7.13)
- Hình datapath, mô tả từng khối: PC, imem, regfile, extend, ALU, dmem và các MUX.
- Đường đi dữ liệu của từng loại lệnh: DP-reg, DP-imm, LDR, STR, B.
### 2.4 Controller
- Decoder: bảng Main Decoder (Op, Funct → RegSrc, ImmSrc, ALUSrc, MemtoReg, RegW, MemW, Branch, ALUOp).
- ALU Decoder: bảng ALUControl, FlagW.
- PC Logic (PCS) và Conditional Logic (CondEx, thanh ghi Flags).
### 2.5 Luồng thực thi một chu kỳ
- Trình tự trong một chu kỳ: PC → imem → decode → regfile/ALU → dmem → PCNext → cạnh lên.
- Vì sao single-cycle cần imem/dmem tách riêng và đọc tổ hợp.
- Hành vi reset: chỉ PC và Flags có reset, còn regfile và dmem không có.
### 2.6 Danh sách tín hiệu quan sát
- Bảng tín hiệu và đường dẫn phân cấp, ví dụ `dut.arm.dp.Result`, `dut.arm.c.cl.Flags`, `PCNext`, `MemWrite`, `DataAdr`, `WriteData`, `ReadData`.

---

## CHƯƠNG 3. VERIFICATION PLAN / TEST PLAN *(sản phẩm 2)*
### 3.1 Chiến lược kiểm chứng
- Directed test kết hợp so sánh lockstep với Reference Model, theo từng lệnh.
- Ba lớp kiểm tra:
  1. so sánh từng lệnh;
  2. so sánh trạng thái cuối;
  3. so với giá trị tính tay trong `expect.txt`.
### 3.2 Ma trận truy vết yêu cầu
| Yêu cầu đề (Phần III) | Test case | Coverage bin | Bằng chứng |
|---|---|---|---|
| ADD/SUB: toán hạng 0, bằng nhau, âm/dương, biên | test_add_sub | operand.*, alu.* | log + coverage |
| AND/OR: toàn 0, toàn 1, xen kẽ | test_logic | operand.all_ones, alternating | |
| LD: ≥2 địa chỉ, dữ liệu 0 và mẫu khác | test_memory | mem.LDR_4plus_addr | |
| ST: ghi nhiều địa chỉ, ghi đè, đọc lại | test_memory | mem.STR_overwrite, LDR_after_STR | |
| BEQ taken / not-taken | test_branch, test_cond | branch.BEQ_taken / not_taken | |
| Integration | test_integration, test_book | | |
| Reset / sequential | test_reset | reset.mid_run | |
### 3.3 Bảng test case chi tiết
Mỗi test case ghi: **ID, mục tiêu, dữ liệu vào, chuỗi lệnh, kết quả kỳ vọng, tín hiệu quan sát, tiêu chí PASS/FAIL.**
- 3.3.1 test_add_sub
- 3.3.2 test_logic
- 3.3.3 test_memory
- 3.3.4 test_branch
- 3.3.5 test_cond (đủ 14 điều kiện)
- 3.3.6 test_pc (đọc/ghi R15)
- 3.3.7 test_reset (reset giữa chừng: `RESET_AT`)
- 3.3.8 test_integration
- 3.3.9 test_book (chương trình mẫu Figure 7.60)
### 3.4 Kế hoạch coverage
- Danh sách 96 bin theo nhóm: instr, src2, setflags, branch, cond, alu, operand, mem, rd, r15, reset.
- Đối chiếu với 5 mục coverage tối thiểu của đề.

---

## CHƯƠNG 4. KIẾN TRÚC MÔI TRƯỜNG KIỂM CHỨNG *(sản phẩm 3)*
### 4.1 Sơ đồ tổng thể
- Hình khối: tests → Driver → DUT → Monitor → Scoreboard ← Reference Model; Coverage; Report.
- Hình Figure 7.13 có đánh dấu các điểm Monitor lấy mẫu.
### 4.2 Transaction `cpu_tr_t` (tb_pkg.sv)
- Bảng các trường: pc, instr, flags, reg_we, rd, wd, mem_we, mem_addr, mem_wdata, pc_next...
### 4.3 tb_top.sv
- Vòng lặp chính, điều kiện dừng (HALT `EAFFFFFE`, MAX_CYCLES, quá 50 lỗi), các plusarg (+TEST, +VERBOSE...).
### 4.4 Driver
- Sinh clock/reset; nạp program.hex/data.hex bằng `$readmemh`; đọc config (RESET_AT, MAX_CYCLES).
### 4.5 Monitor
- Vì sao lấy mẫu ở **negedge**: mạch tổ hợp đã ổn định, chưa tới cạnh lên ghi.
### 4.6 Reference Model *(sản phẩm 4)*
- Mô hình ISS độc lập theo đặc tả ARM, không đọc tín hiệu nội bộ của DUT.
- Cách tính cờ C/V: số học 33 bit và 64 bit có dấu, C = NOT borrow.
- Mô hình hóa chu kỳ reset (lệnh ở địa chỉ 0 chạy trong lúc reset).
### 4.7 Scoreboard *(sản phẩm 5)*
- So sánh bằng `!==` để bắt cả giá trị X.
- check_final, check_expect, ghi summary.txt.
### 4.8 Coverage
- Dùng mảng bộ đếm (vì ModelSim Starter không hỗ trợ covergroup).
### 4.9 Tương thích ModelSim 10.5b
- `-suppress 7061`, cách dùng `$stop`/`$finish`, tự tìm thư mục tests.

---

## CHƯƠNG 5. KẾT QUẢ MÔ PHỎNG *(sản phẩm 4: .do, log, waveform, coverage)*
### 5.1 Hướng dẫn chạy lại
- Tóm tắt `cd sim` → `do run_all.do` (chi tiết trong README.md).
### 5.2 Kết quả PASS/FAIL
| Test | Số lệnh | Số lỗi | Kết quả |
|---|---|---|---|
- Kèm ảnh chụp transcript và nội dung `results/summary.txt`.
### 5.3 Waveform tiêu biểu (mỗi hình có chú thích)
- ADD/SUB ghi thanh ghi;
- STR (MemWrite = 1) rồi LDR đọc lại;
- BEQ taken và not-taken (PCSrc, PCNext);
- reset giữa chừng.
### 5.4 Coverage summary
- Bảng bin, số lần trúng và tỉ lệ (96/96); trích từ `*_coverage.txt`.
### 5.5 Kết quả tổng hợp trên Quartus (tùy chọn)
- Số LE, Fmax, RTL Viewer.

---

## CHƯƠNG 6. TỔNG KẾT: LỖI PHÁT HIỆN, DEBUG, GIỚI HẠN *(sản phẩm 6)*
### 6.1 Lỗi phát hiện và cách debug
| # | Hiện tượng | Nguyên nhân | Cách phát hiện (log/waveform) | Cách sửa |
|---|---|---|---|---|
- Ví dụ thực tế:
  - lệnh đầu tiên chạy trong lúc reset;
  - thanh ghi khởi đầu là X;
  - lỗi tương thích ModelSim 7061;
  - expect parser đọc nhầm dòng RESET_AT.
### 6.2 Đánh giá chất lượng testbench (bug injection / mutation)
- Cố tình cài lỗi vào ALU/decoder và cho thấy testbench báo FAIL (23/23 lỗi bị bắt).
### 6.3 Giới hạn
- Chỉ dùng directed test, không có random;
- bộ nhớ 64 word;
- không kiểm tra thanh ghi dịch qua thanh ghi (register-shifted register), byte load/store.
### 6.4 Hướng cải tiến
- Random constrained test, SVA assertion, covergroup (bản ModelSim đầy đủ), UVM, mở rộng sang multicycle/pipeline.

---

## CHƯƠNG 7. ĐÁNH GIÁ CÁ NHÂN
### 7.1 Kiến thức thu được
- Hiểu sâu hơn về datapath/controller và tư duy kiểm chứng: stimulus, reference, so sánh, coverage.
### 7.2 Khó khăn gặp phải và cách vượt qua
### 7.3 Tự đánh giá
Mức độ hoàn thành so với tiêu chí nghiệm thu tối thiểu (Phần V.4 của đề):

| Tiêu chí nghiệm thu | Đạt? | Bằng chứng |
|---|---|---|
| Chạy lại được từ hướng dẫn | | README, run_all.do |
| Kiểm tra đủ 7 lệnh | | coverage instr.* |
| BEQ taken / not-taken | | branch.BEQ_* |
| Kiểm tra LD/ST | | test_memory |
| Có chương trình tích hợp | | test_integration |
| Scoreboard tự động PASS/FAIL | | summary.txt |
| Có log / waveform / coverage | | results/ |

## KẾT LUẬN

## TÀI LIỆU THAM KHẢO
1. S. L. Harris, D. M. Harris, *Digital Design and Computer Architecture – ARM Edition*, Morgan Kaufmann.
2. ARM Architecture Reference Manual (ARMv4/v5, phần Data-processing và Load/Store).

## PHỤ LỤC
- A. Cây thư mục project
- B. Mã nguồn testbench (hoặc dẫn link repo)
- C. Chương trình assembly và hex của từng test
- D. Log đầy đủ / summary.txt
- E. README hướng dẫn chạy
