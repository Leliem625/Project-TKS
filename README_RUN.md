# README_RUN – Hướng dẫn chạy project ARM Single-Cycle Verification

Project kiểm chứng CPU ARM single-cycle (Harris & Harris, Chương 7) bằng testbench SystemVerilog theo mô hình Driver – Monitor – Reference Model – Scoreboard. Chạy trên **Windows** với **ModelSim Intel FPGA 10.5b**.

## 1. Yêu cầu
- Windows có cài **ModelSim Intel FPGA Starter Edition 10.5b** (đi kèm Quartus Prime Lite), hoặc bản ModelSim đầy đủ.
- Không cần cài thêm gì khác.

## 2. Lấy project về máy
Chọn một trong hai cách:

**Cách 1 – Git:**
```
git clone https://github.com/Leliem625/Project-TKS.git C:/Project-TKS
```

**Cách 2 – File ZIP:** trên trang GitHub bấm **Code → Download ZIP**, giải nén ra `C:/`.

Đặt thư mục ở đường dẫn **không có dấu tiếng Việt và không có dấu cách**, ví dụ `C:/Project-TKS`. Không đặt trong OneDrive hoặc thư mục có tên như `Tài liệu`, `Máy tính`.

Cấu trúc cần thấy sau khi lấy về:
```
Project-TKS/
├── project/     mã nguồn thiết kế (CPU) + quartus/
├── testbench/   testbench, tests/, wave.do, view.do
├── run.do       script chạy mô phỏng   <- chạy ở thư mục gốc này
└── README_RUN.md, README_TESTBENCH.md
```

## 3. Mở ModelSim và chuyển vào thư mục gốc của project
1. Mở **ModelSim - Intel FPGA Starter Edition 10.5b** từ menu Start.
2. Trong cửa sổ **Transcript** (khung dưới cùng), gõ:
   ```
   cd C:/Project-TKS
   ```
   Hoặc dùng menu **File → Change Directory…** và chọn thư mục gốc (thư mục chứa `run.do`).
3. Kiểm tra lại bằng lệnh `pwd` và `ls`: phải thấy `run.do`, `project`, `testbench`.

Lưu ý: đường dẫn dùng dấu `/`, **không** dùng `\`. Nếu đường dẫn có dấu cách thì bọc trong ngoặc nhọn: `cd {C:/My Folder/Project-TKS}`.

## 4. Chạy toàn bộ 9 test
Gõ vào Transcript:
```
do run.do
```
Script `run.do` tự làm lần lượt:
1. tạo thư viện `work`, biên dịch thiết kế (`project/`) và testbench (`testbench/`);
2. xóa bảng kết quả của lần chạy trước;
3. chạy 9 test: `test_book`, `test_add_sub`, `test_logic`, `test_memory`, `test_branch`, `test_cond`, `test_pc`, `test_reset`, `test_integration`;
4. lưu waveform của từng test vào `results/waveforms/`;
5. in bảng tổng kết PASS/FAIL ở cuối Transcript.

Toàn bộ chỉ mất vài giây. Sau khi chạy xong, cửa sổ **Wave** hiện dạng sóng của test cuối (`test_integration`).

### Kết quả mong đợi
Cuối Transcript phải có bảng sau (ModelSim tự thêm dấu `#` ở đầu mỗi dòng):
```
======================= TONG KET =======================
PASS  test_book              lenh=20    expect=9   loi=0    gap lenh done: B done
PASS  test_add_sub           lenh=44    expect=24  loi=0    gap lenh done: B done
PASS  test_logic             lenh=31    expect=20  loi=0    gap lenh done: B done
PASS  test_memory            lenh=49    expect=32  loi=0    gap lenh done: B done
PASS  test_branch            lenh=53    expect=9   loi=0    gap lenh done: B done
PASS  test_cond              lenh=135   expect=12  loi=0    gap lenh done: B done
PASS  test_pc                lenh=16    expect=11  loi=0    gap lenh done: B done
PASS  test_reset             lenh=20    expect=9   loi=0    gap lenh done: B done
PASS  test_integration       lenh=103   expect=18  loi=0    gap lenh done: B done
```
Ý nghĩa các cột:
- `lenh`: số lệnh CPU đã chạy và đã được so sánh với Reference Model;
- `expect`: số giá trị tính tay trong `testbench/tests/<test>/expect.txt` đã được kiểm tra;
- `loi`: số lỗi, phải bằng 0;
- cột cuối: lý do dừng. `gap lenh done: B done` nghĩa là chương trình đã chạy hết.

Kéo Transcript lên sẽ thấy khối kết quả riêng của từng test, ví dụ:
```
==================================================================
  TEST test_add_sub           : PASS
  so lenh da so sanh : 44   (chu ky: 44, dung vi: gap lenh done: B done)
  ky vong @expect    : 24 dong
  so loi             : 0
  log tung lenh      : results/test_add_sub_trace.log
==================================================================
  coverage (test nay) : 60 / 96 bin = 62%   -> results/test_add_sub_coverage.txt
```
Sau mỗi test, ModelSim in thêm dòng `** Note: $stop` và `Break in Module tb_top`. Đây là **bình thường**: testbench dùng `$stop` để giữ mô phỏng cho việc xem waveform, sau đó `run.do` tự chuyển sang test kế tiếp.

## 5. Chạy một test riêng
```
do run.do test_branch
```
Thay `test_branch` bằng tên một thư mục bất kỳ trong `testbench/tests/`. Bảng tổng kết lúc này chỉ có 1 dòng của test vừa chạy.

## 6. Xem waveform
- Ngay sau `do run.do`, cửa sổ Wave hiện test cuối cùng đã chạy.
- Mở lại waveform đã lưu của một test khác, không cần chạy lại mô phỏng:
  ```
  do testbench/view.do test_memory
  ```
- Các tín hiệu được thêm sẵn (theo `testbench/wave.do`): clk, reset, PC, Instr, tín hiệu điều khiển (RegWrite, ALUSrc, ALUControl, MemtoReg, PCSrc, Flags, CondEx), SrcA, SrcB, ALUResult, Result, PCNext, MemWrite, DataAdr, WriteData, ReadData, register file, PC và cờ của Reference Model, số lệnh đã so sánh và số lỗi của Scoreboard.
- Nếu sóng chỉ hiện vài chu kỳ: bấm **Zoom Full** trên thanh công cụ Wave, hoặc gõ `wave zoom full`.

## 7. Kết quả được lưu ở đâu
Tất cả nằm trong `results/` ở thư mục gốc (thư mục tự sinh):

| File | Nội dung |
|---|---|
| `summary.txt` | bảng PASS/FAIL của lần chạy `do run.do` gần nhất, mỗi test 1 dòng |
| `<test>_trace.log` | log từng lệnh CPU đã chạy: PC, mã lệnh, hợp ngữ, cờ NZCV, thanh ghi hoặc ô nhớ được ghi, PC kế tiếp |
| `<test>_coverage.txt` | số lần trúng của 96 bin coverage trong test đó |
| `waveforms/<test>.wlf` | waveform của test đó, mở bằng `do testbench/view.do <test>` |

Một test **PASS** khi thỏa cả ba điều kiện:
1. mọi lệnh khớp Reference Model (PC, lệnh, cờ, thanh ghi được ghi, ô nhớ được ghi, PC kế tiếp);
2. thanh ghi R0–R14, toàn bộ 64 ô bộ nhớ dữ liệu và cờ NZCV cuối test khớp Reference Model;
3. mọi giá trị trong `expect.txt` khớp.

## 8. Chạy không mở giao diện (tùy chọn)
Mở **Command Prompt** (cần thư mục chứa `vsim.exe` nằm trong PATH), rồi gõ:
```
cd C:\Project-TKS
vsim -c -do "do run.do; quit -f"
```
Kết quả in ra ngay trong Command Prompt; waveform vẫn được lưu vào `results/waveforms/`.

## 9. Xử lý sự cố
| Hiện tượng | Cách xử lý |
|---|---|
| `couldn't change working directory` khi `cd` | Đổi `\` thành `/`; bọc đường dẫn có dấu cách trong `{ }`; hoặc chuyển project ra đường dẫn không dấu như `C:/Project-TKS`. |
| `'do' is not recognized…` | Lệnh `do` phải gõ trong cửa sổ **Transcript** của ModelSim, không gõ trong Command Prompt. |
| `couldn't read file "run.do"` | Chưa `cd` vào thư mục gốc (thư mục chứa `run.do`). Gõ `pwd` để kiểm tra. |
| `[DRIVER] LOI: khong mo duoc testbench/tests/...` | Sai tên test, hoặc không chạy từ thư mục gốc. |
| Lỗi `(vsim-7061)` khi tự gõ lệnh `vsim` | Thêm cờ `-suppress 7061` như trong `run.do`. Lỗi này xuất hiện vì testbench nạp dữ liệu thẳng vào bộ nhớ dữ liệu của CPU. |
| Waveform chỉ hiện vài chu kỳ | Bấm **Zoom Full** hoặc gõ `wave zoom full`. |
| Bảng tổng kết chỉ có `test_add_sub` | Mô phỏng được chạy ngoài `run.do` (ví dụ từ Quartus) mà không chọn test, nên testbench chạy test mặc định `test_add_sub`. Chọn test bằng `+TEST=<tên>` hoặc dùng `do run.do`. |

## 10. Chạy bằng Quartus (tùy chọn)
Biên dịch RTL và gọi ModelSim từ Quartus: xem [`project/quartus/README.md`](project/quartus/README.md).
