# Hướng dẫn nạp project vào Quartus

Project Quartus đã có sẵn trong thư mục này. Bạn chỉ cần mở ra, chọn đúng chip FPGA rồi biên dịch.

| File | Nội dung |
|---|---|
| `arm_single_cycle.qpf` | file project, mở bằng Quartus |
| `arm_single_cycle.qsf` | cấu hình: top-level `top` + 12 file trong `../rtl/` |
| `memfile.dat` | chương trình nạp vào imem khi tổng hợp (mặc định là chương trình mẫu của sách, Figure 7.60) |

## 1. Mở project
- Mở Quartus, chọn **File → Open Project…**, rồi chọn `quartus/arm_single_cycle.qpf`.
- Các file RTL đã được khai báo sẵn. Bạn có thể kiểm tra ở **Project → Add/Remove Files in Project**.
- **Không** thêm các file trong `tb/` vào project. Testbench chỉ dùng để mô phỏng; Quartus không tổng hợp được `$display` hay `#delay`.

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
`rtl/imem.sv` đọc `memfile.dat` trong **thư mục project**, tức thư mục này. Muốn nạp chương trình khác, chép `program.hex` của test đó đè lên `memfile.dat` rồi biên dịch lại. Ví dụ (Windows, đứng ở thư mục gốc `ARM_Verification`):
```
copy tests\test_branch\program.hex quartus\memfile.dat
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

## 6. Mô phỏng
Mô phỏng vẫn chạy ModelSim **riêng** trong thư mục `sim/` (xem `README.md` ở thư mục gốc):
```
cd sim
do run.do test_branch
do run_all.do
```
Cách này đơn giản hơn chạy ModelSim từ trong Quartus (NativeLink), và testbench đã được viết sẵn cho cách này.
