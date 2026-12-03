# Hướng dẫn nạp project vào Quartus

Project Quartus đã có sẵn trong thư mục này. Bạn chỉ cần mở ra, chọn đúng chip FPGA rồi biên dịch.

| File | Nội dung |
|---|---|
| `arm_single_cycle.qpf` | file project, mở bằng Quartus |
| `arm_single_cycle.qsf` | cấu hình: top-level `top` + 12 file thiết kế trong `project/` (thư mục cha `../`) |
| `memfile.dat` | chương trình nạp vào imem khi tổng hợp (mặc định là chương trình mẫu của sách, Figure 7.60) |

## 1. Mở project
- Mở Quartus, chọn **File → Open Project…**, rồi chọn `quartus/arm_single_cycle.qpf`.
- Các file RTL đã được khai báo sẵn. Bạn có thể kiểm tra ở **Project → Add/Remove Files in Project**.
- **Không** thêm các file trong `testbench/` vào project. Testbench chỉ dùng để mô phỏng; Quartus không tổng hợp được `$display` hay `#delay`.

## 2. Chọn chip FPGA
Project chưa chọn chip. Vào **Assignments → Device…** và chọn đúng chip trên board của bạn:

| Board | Chip |
|---|---|
| DE10-Lite | `10M50DAF484C7G` |
| DE2-115 | `EP4CE115F29C7` |
| DE1-SoC | `5CSEMA5F31C6` |

Nếu không có board và chỉ cần biên dịch để lấy báo cáo, chọn chip nào có nhiều chân, ví dụ Cyclone IV `EP4CE115F29C7`.

## 3. Biên dịch
- Bấm **Processing → Start Compilation** (Ctrl+L).
- Xem **Compilation Report**:
  - **Flow Summary**: số Logic Elements và số thanh ghi đã dùng.
  - **Timing Analyzer → Fmax**: tần số tối đa của CPU. Với single-cycle, Fmax thấp vì mọi lệnh phải xong trong 1 chu kỳ. Con số này rất hợp để đưa vào báo cáo.
- Muốn xem mạch đã tổng hợp: **Tools → Netlist Viewers → RTL Viewer**. Bạn sẽ thấy controller và datapath giống Figure 7.13 trong sách.

## 4. Đổi chương trình trong imem
`project/imem.sv` đọc `memfile.dat` trong **thư mục project Quartus**, tức thư mục này. Muốn nạp chương trình khác, chép `program.hex` của test đó đè lên `memfile.dat` rồi biên dịch lại. Ví dụ (Windows, đứng ở thư mục gốc của repo):
```
copy testbench\tests\test_branch\program.hex project\quartus\memfile.dat
```

## 5. Lưu ý về số chân
`top` có 67 chân ra: `clk`, `reset`, `WriteData[31:0]`, `DataAdr[31:0]`, `MemWrite`.

**Chỉ biên dịch để lấy báo cáo:** đánh dấu các bus 32 bit là chân ảo để Quartus không đòi gán chân. Mở **Tools → Tcl Console** và gõ:
```
set_instance_assignment -name VIRTUAL_PIN ON -to WriteData[*]
set_instance_assignment -name VIRTUAL_PIN ON -to DataAdr[*]
```

**Nạp lên board thật:** board không có đủ 64 LED, nên cần một module bọc ngoài `top`:
- nối `clk` vào nút nhấn (để chạy từng lệnh), hoặc vào clock board qua bộ chia tần;
- nối `reset` vào switch;
- hiển thị vài bit `DataAdr`/`WriteData` lên LED hoặc LED 7 đoạn.

Sau đó gán chân bằng **Assignments → Pin Planner**, rồi nạp bằng **Tools → Programmer**: chọn USB-Blaster và file `.sof` trong `output_files/`.

## 6. Mô phỏng bằng ModelSim mở từ Quartus

Testbench **đã được khai báo sẵn** trong `arm_single_cycle.qsf`: test bench tên `tb_top`, instance `dut`, 7 file trong `testbench/` theo đúng thứ tự (`tb_pkg.sv` đứng đầu). Bạn chỉ cần chọn trình mô phỏng rồi chạy.

**Bước 1: chọn ModelSim** (làm một lần)
- Vào **Assignments → Settings → EDA Tool Settings → Simulation**.
- Ở **Tool name**, chọn bản ModelSim đi kèm Quartus của bạn:
  - `ModelSim-Altera`, hoặc
  - `ModelSim-Intel FPGA Starter Edition`, hoặc
  - `Questa Intel FPGA` (Quartus 21 trở lên).
- **Format for output netlist**: `SystemVerilog HDL`.
- Ở mục **NativeLink settings**, kiểm tra đã chọn **Compile test bench: `tb_top`**. Bấm **Test Benches…** sẽ thấy `tb_top` với 7 file.
- Nếu Quartus chưa biết ModelSim nằm ở đâu: **Tools → Options → EDA Tool Options**, điền đường dẫn thư mục chứa `vsim.exe`, ví dụ `C:/intelFPGA_lite/20.1/modelsim_ase/win32aloem`.

**Bước 2: chạy**
- Bấm **Processing → Start → Start Analysis & Elaboration** (Ctrl+K) một lần.
- Bấm **Tools → Run Simulation Tool → RTL Simulation**.
- Quartus mở ModelSim, biên dịch RTL và testbench, rồi chạy **test_add_sub** (test mặc định). Kết quả PASS/FAIL hiện trong cửa sổ Transcript. Mô phỏng dừng bằng `$stop` để bạn xem waveform.

**Bước 3: chạy test khác ngay trong cửa sổ ModelSim vừa mở**

Gõ vào Transcript:
```
vsim -suppress 7061 -voptargs=+acc work.tb_top +TEST=test_branch
do ../../../../testbench/wave.do
run -all
wave zoom full
```
Thay `test_branch` bằng tên bất kỳ thư mục nào trong `testbench/tests/`.

**Ghi chú**
- Quartus chạy ModelSim trong thư mục `project/quartus/simulation/modelsim/`. Testbench tự tìm thư mục `testbench/tests/` (thử `testbench/tests/`, rồi `../../../../testbench/tests/`…). Nếu không tạo được `results/`, file kết quả được ghi ngay trong thư mục đang chạy.
- Nếu ModelSim báo lỗi `(vopt-7061)` hoặc `(vsim-7061) Variable 'RAM' driven in an always_ff block…`: đây là do testbench nạp `data.hex` thẳng vào `dmem`. Gõ lệnh ở Bước 3 với thêm `-suppress 7061`: `vsim -suppress 7061 -voptargs=+acc work.tb_top +TEST=test_add_sub` (`run.do` ở thư mục gốc đã có sẵn cờ này).
- **Không** thêm các file `testbench/*.sv` bằng *Project → Add Files*. Như vậy Quartus sẽ đem testbench đi tổng hợp và báo lỗi. Testbench chỉ được khai báo trong mục Test Benches như trên.

## 7. Mô phỏng riêng (không qua Quartus)
Bạn vẫn có thể chạy ModelSim **riêng** ở thư mục gốc của repo (xem `README_RUN.md`):
```
cd C:/Project-TKS
do run.do               ;# chạy tất cả 9 test
do run.do test_branch   ;# chạy 1 test
```
