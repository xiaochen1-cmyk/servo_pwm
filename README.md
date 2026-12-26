# PWM điều khiển servo (chỉnh góc quay) trên FPGA Arty A7-35T

Báo cáo **Thực tập cơ sở 2** – Khoa Điện tử Vi mạch, Học viện Kỹ thuật Mật mã

- **Sinh viên thực hiện:** Nguyễn Văn Công Anh – DT070103
- **Giảng viên hướng dẫn:** ThS. Nguyễn Thanh Ngọc

## Giới thiệu

Đề tài thiết kế khối IP `servo_pwm` bằng Verilog để tạo tín hiệu PWM điều khiển góc quay servo SG90. Toàn bộ hệ thống chỉ gồm phần cứng, **không dùng CPU, Vitis hay IP có sẵn**. Người dùng chọn góc bằng hai công tắc SW1, SW0 trên bo. Bốn LED LD0–LD3 cho biết góc đang được chọn.

| SW1 SW0 | Góc  | T<sub>on</sub> | high (chu kỳ clock) | Duty   | LED |
|:-------:|:----:|:--------------:|:-------------------:|:------:|:---:|
| 00      | 0°   | 0,500 ms       | 50 000              | 2,50 % | LD0 |
| 01      | 60°  | 1,133 ms       | 113 333             | 5,67 % | LD1 |
| 10      | 120° | 1,767 ms       | 176 666             | 8,83 % | LD2 |
| 11      | 180° | 2,400 ms       | 240 000             | 12,00 %| LD3 |

Các thông số của tín hiệu PWM:
- Chu kỳ 20 ms (50 Hz), tức N = 2 000 000 chu kỳ clock 100 MHz.
- Độ phân giải độ rộng xung là 10 ns.

## Cấu trúc thư mục

```
servo-pwm-fpga/
├── src/
│   ├── servo_pwm.v      # Khối IP tạo PWM (bộ đếm + bộ so sánh)
│   └── top.v            # Module đỉnh: nối công tắc, IP và giải mã LED
├── sim/
│   └── tb_top.v         # Testbench đo tự động Ton, T, duty
├── constraints/
│   └── top.xdc          # Gán chân và khai báo clock 100 MHz
├── images/              # Ảnh mô phỏng, RTL, timing, tài nguyên, mạch thật
├── docs/
│   └── bao_cao_TTCS2.pdf  # Báo cáo hoàn chỉnh
├── video/
│   └── demo_servo.mp4   # Video demo trên phần cứng
└── README.md
```

## Phần cứng và nối dây

- Bo Arty A7-35T (XC7A35T-1LICSG324), clock 100 MHz
- Servo SG90, adapter 5 V và jack DC, tụ 1000 µF, breadboard

| Từ                   | Đến                   |
|----------------------|-----------------------|
| Adapter 5 V (+)      | Dây đỏ servo          |
| Adapter 5 V (−)      | Dây nâu servo         |
| Dây cam servo        | Pmod JA chân 1 (G13)  |
| GND adapter          | Pmod JA chân 5 (GND chung) |
| Tụ 1000 µF           | Song song nguồn 5 V   |

| Cổng           | Chân FPGA        | Thiết bị        |
|----------------|------------------|-----------------|
| clk            | E3               | Dao động 100 MHz|
| rst_n          | C2               | Nút RESET       |
| sw[0], sw[1]   | A8, C11          | SW0, SW1        |
| led[0]–led[3]  | H5, J5, T9, T10  | LD0–LD3         |
| pwm            | G13              | Pmod JA1        |

## Cách chạy lại trên Vivado (2019.2)

1. Tạo RTL Project, chọn part `xc7a35ticsg324-1L`.
2. Thêm các file `src/servo_pwm.v` và `src/top.v` vào Design Sources, rồi đặt `top` làm module đỉnh.
3. Thêm `constraints/top.xdc` vào Constraints.
4. Thêm `sim/tb_top.v` vào Simulation Sources, chạy **Run Behavioral Simulation**, sau đó gõ `restart` và `run all` trong Tcl Console.
5. Lần lượt chạy **Run Synthesis**, **Run Implementation** và **Generate Bitstream**.
6. Mở **Hardware Manager**, chọn **Program Device** để nạp bitstream xuống bo.

## Kết quả

### Mô phỏng

![Kết quả Tcl Console](images/mo_phong_tcl.png)

![Dạng sóng mô phỏng](images/dang_song.png)

### Sơ đồ RTL

![Sơ đồ RTL](images/rtl_schematic.png)

### Timing và tài nguyên

| Thông số | Giá trị |
|----------|---------|
| WNS / WHS | 6,724 ns / 0,237 ns |
| f<sub>max</sub> = 1 / (T − WNS) | ≈ 305 MHz |
| LUT / FF | 44 / 31 (dưới 0,25 % chip) |

![Timing](images/timing.png)

![Utilization](images/utilization.png)

### Chạy trên phần cứng

![Mạch thực tế](images/mach_thuc_te.jpg)

| SW = 00 (0°) | SW = 01 (60°) |
|:---:|:---:|
| ![](images/servo_0.jpg) | ![](images/servo_60.jpg) |
| **SW = 10 (120°)** | **SW = 11 (180°)** |
| ![](images/servo_120.jpg) | ![](images/servo_180.jpg) |

## Video demo

Gạt công tắc SW1, SW0 lần lượt 00 → 01 → 10 → 11: LED LD0 → LD3 sáng tương ứng, servo quay tới 0° → 60° → 120° → 180° và giữ ổn định tại mỗi vị trí.


https://github.com/user-attachments/assets/b349d70f-f6b8-4a7f-b38c-a71ab3f65a10


