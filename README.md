# Hướng dẫn chạy project ARM Single-Cycle Verification

## Yêu cầu
- Windows, ModelSim Intel FPGA 10.5b (Starter Edition hoặc bản đầy đủ).
- Đặt thư mục project ở đường dẫn **không có dấu tiếng Việt và không có dấu cách**, ví dụ `C:/ARM_Verification`.

## Bước 1: Mở ModelSim và chuyển vào thư mục `sim`
Mở ModelSim, rồi gõ vào cửa sổ **Transcript**:
```
cd C:/ARM_Verification/sim
```
Đường dẫn phải dùng dấu `/`, không dùng `\`. Cũng có thể chọn thư mục bằng menu **File → Change Directory…**.

## Bước 2: Chạy toàn bộ test
```
do run.do
```
Script tự làm các việc sau:
1. biên dịch RTL và testbench;
2. chạy lần lượt 9 test;
3. in bảng tổng kết PASS/FAIL trong Transcript;
4. lưu waveform của từng test.

Kết quả mong đợi ở cuối Transcript:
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

COVERAGE TONG: 96 / 96 bin -> results/coverage_summary.txt
```
Sau khi chạy xong, cửa sổ Wave hiện waveform của test cuối cùng.

## Bước 3: Chạy một test riêng
```
do run.do test_branch
```
Tên test hợp lệ: `test_book`, `test_add_sub`, `test_logic`, `test_memory`, `test_branch`, `test_cond`, `test_pc`, `test_reset`, `test_integration`.

## Bước 4: Xem waveform của một test đã chạy
```
do view.do test_memory
```
Lệnh này mở lại waveform đã lưu trong `results/waveforms/test_memory.wlf`.

## Kết quả được lưu ở đâu
Tất cả nằm trong `sim/results/`:

| File | Nội dung |
|---|---|
| `summary.txt` | bảng PASS/FAIL, mỗi test 1 dòng |
| `coverage_summary.txt` | coverage gộp của cả 9 test (96 bin) |
| `simulation.log` | toàn bộ Transcript của lần chạy `do run.do` |
| `<test>_trace.log` | log từng lệnh CPU đã chạy: PC, mã lệnh, hợp ngữ, cờ NZCV, giá trị ghi |
| `<test>_coverage.txt` | coverage của test đó |
| `waveforms/<test>.wlf` | waveform của test đó |

## Xử lý sự cố
| Hiện tượng | Cách xử lý |
|---|---|
| `couldn't change working directory` khi `cd` | Đổi `\` thành `/`. Nếu đường dẫn có dấu cách, bọc trong ngoặc nhọn: `cd {C:/My Folder/ARM_Verification/sim}`. |
| `'do' is not recognized...` trong Command Prompt | Lệnh `do` phải gõ trong cửa sổ Transcript của ModelSim, không gõ trong Command Prompt. |
| Waveform chỉ hiện vài chu kỳ | Bấm **Zoom Full** trên thanh công cụ Wave, hoặc gõ `wave zoom full`. |
| Lỗi `(vsim-7061)` khi tự gõ lệnh `vsim` | Thêm cờ `-suppress 7061`, giống trong `run.do`. |

## Chạy không cần giao diện (tùy chọn)
Mở Command Prompt trong thư mục `sim` và gõ:
```
vsim -c -do "do run.do; quit -f"
```

## Chạy bằng Quartus (tùy chọn)
Xem [`quartus/README.md`](quartus/README.md).
