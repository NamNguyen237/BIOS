# Supermicro X11SAE — Hướng Dẫn Chi Tiết Mod BIOS NVRAM Bằng `modGRUBShell.efi`

> **Áp dụng cho:** Supermicro X11SAE (Chipset Intel C236) — giải mã từ `Setup IFR.txt`.  
> **Mục tiêu:** Gỡ khóa `BIOS Lock` & `CFG Lock`, mở khóa `Power Limit` (`PL1/PL2/PL3/PL4`), mở khóa giới hạn dòng/điện áp VR (`IccMax`, `Loadline`, `VR Voltage Limit`), mở khóa & ép xung `BCLK / Intel ICC`.  
> **Phù hợp cho cả trường hợp HIỆN TẠI CHƯA CÓ Ổ WINDOWS:** hướng dẫn chia rõ **Giai đoạn 1** (làm hết phần an toàn ngay trên `modGRUBShell.efi` + kiểm tra lưu NVRAM sau reboot) và **Giai đoạn 2** (kiểm tra phần cứng + kéo BCLK / chỉnh điện áp nâng cao sau khi có Windows hoặc USB WinPE).

---

## Mục Lục Nhanh
0. [Chạy hàng loạt 1 lệnh bằng Script `.cfg` (khuyên dùng & dễ khôi phục về sau)](#chay-script)
1. [Chuẩn bị & Quy tắc an toàn bắt buộc](#chuan-bi)
2. [Giai đoạn 1 — Mod & Test ngay trên `modGRUBShell.efi` (chưa cần ổ Win)](#giai-doan-1)
   - [Bước 0: Xác nhận đúng VarStore `Setup` & hiểu mẫu log chuẩn](#buoc-0)
   - [Bước 1: Gỡ khóa `BIOS Lock`, `CFG Lock` & `Overclocking Lock`](#buoc-1)
   - [Bước 2: Mở khóa `Power Limit` (PL1 / PL2 / PL3 / PL4 / Turbo)](#buoc-2)
   - [Bước 3: Mở giới hạn dòng VR `IccMax` (phần an toàn)](#buoc-3)
   - [Bước 4A: Mở khóa ICC & tắt Spread Spectrum (chưa kéo xung BCLK)](#buoc-4a)
   - [Bước 5: Reboot & Xác nhận NVRAM bền vững (khi chưa có ổ Win)](#buoc-5)
3. [Giai đoạn 2 — Test thực tế phần cứng & Ép xung nâng cao (khi có Windows / WinPE)](#giai-doan-2)
   - [Bước 6: Checklist kiểm tra phần cứng trong Windows / WinPE](#buoc-6)
   - [Bước 7: Kéo xung BCLK từng nấc & Tinh chỉnh điện áp VR nâng cao](#buoc-7)
4. [Xử lý sự cố & Lệnh hoàn tác nhanh](#xu-ly-su-co)

---

<a id="chay-script"></a>
## Chạy Hàng Loạt 1 Lệnh Bằng Script `.cfg` Trong `modGRUBShell.efi`

`modGRUBShell.efi` chính là GRUB2 EFI, nên hỗ trợ chạy file kịch bản `.cfg` (tương tự `.sh`/`.bat`) qua lệnh **`source`** (hoặc **`configfile`**). Tôi đã tạo sẵn 4 file chuẩn Unix LF/ASCII trong thư mục `grub_scripts/`:

- `grub_scripts/x11sae_mod.cfg` — chạy **1 phát toàn bộ Giai đoạn 1 an toàn** (Bước 1 + 2 + 3 + 4A trong `Setup`, dùng 100% `setup_var_3`).
- `grub_scripts/x11sae_test.cfg` — chạy **1 phát đọc kiểm tra toàn bộ** (tự bật `pager=1` dừng từng màn hình `--MORE--` để bạn đối chiếu từng byte).
- `grub_scripts/x11sae_icc.cfg` — mở khóa `IccAdvancedSetupDataVar` (`setup_var_cv`) & để sẵn mẫu các nấc BCLK `101 / 102 / 102.5 MHz` (đang comment `#`).
- `grub_scripts/x11sae_revert.cfg` — hoàn tác toàn bộ các offset đã sửa về mặc định gốc mà không cần Clear CMOS.

### Cách chạy trên `modGRUBShell.efi`
1. Chép cả 4 file `.cfg` vào **thư mục gốc của USB FAT32** (cùng USB chứa `modGRUBShell.efi`).
2. Boot vào `modGRUBShell.efi`, tìm đúng phân vùng USB:
   ```text
   ls
   ```
   Kiểm tra phân vùng nào chứa file (thử `ls (hd0,gpt1)/` hoặc `ls (hd0,msdos1)/` — thấy hiện `x11sae_mod.cfg` là đúng).  
   *(Mẹo tự động: gõ `search --file /x11sae_mod.cfg --set=root` để GRUB tự trỏ `root` vào USB).*
3. Chạy áp dụng toàn bộ Giai đoạn 1:
   ```text
   source (hd0,gpt1)/x11sae_mod.cfg
   ```
   *(Thay `(hd0,gpt1)` bằng đúng phân vùng USB của bạn; nếu đã chạy `search --set=root` thì chỉ cần gõ `source /x11sae_mod.cfg`. Nếu `source` không có, thay bằng `configfile` hoặc dấu chấm `.`)*
4. Chạy kiểm tra lại (nhấn `Space` hoặc `Enter` để lật từng trang `--MORE--`):
   ```text
   source (hd0,gpt1)/x11sae_test.cfg
   ```
5. Thử mở khóa ICC *(nếu bản `modGRUBShell.efi` có `setup_var_cv`)*:
   ```text
   source (hd0,gpt1)/x11sae_icc.cfg
   ```
6. Xong xuôi gõ:
   ```text
   reboot
   ```

> **Lưu ý khi chỉnh sửa các file `.cfg` sau này trên Windows:** Luôn lưu định dạng **Unix LF (`\n`)** (trong VS Code nhìn góc dưới bên phải chọn `LF`, không dùng `CRLF`), tránh GRUB đọc dính ký tự `\r` ở cuối dòng lệnh.  
> **Phương án dự phòng nếu bản `modGRUBShell.efi` bị lược bỏ lệnh `source`/`configfile`/`ls`:** Dùng **UEFI Shell (`Shell.efi`) + `setup_var.efi`** (từ `datasone/setup_var.efi`), khi đó bạn chạy batch bằng file `.nsh` (tương tự `.bat` của UEFI Shell) hoàn toàn tự động.

---

<a id="chuan-bi"></a>
## Chuẩn Bị & Quy Tắc An Toàn Bắt Buộc

1. **Tạo USB boot `modGRUBShell.efi`:**
   - Format USB dạng **FAT32**, tạo thư mục `\EFI\BOOT\`, chép `modGRUBShell.efi` vào và đổi tên thành `BOOTX64.EFI` (hoặc gọi từ UEFI Shell / OpenCore).
   - Trong BIOS Setup, tắt **Secure Boot** nếu đang bật để boot được file `.efi` không ký.
   - *(Khuyên chép sẵn thêm vào USB để dùng khi cần: `VerifyMsrE2.efi` để test `CFG Lock` không cần Win, và `setup_var.efi` từ `datasone/setup_var.efi` phòng trường hợp bản `modGRUBShell.efi` của bạn không có lệnh `setup_var_cv`).*
2. **Tại sao bắt buộc dùng `setup_var_3` (KHÔNG dùng `setup_var`) trên X11SAE:**
   - Mainboard X11SAE có **2 biến NVRAM trùng tên `Setup`**:
     - Biến chính (cần sửa): GUID `ec87d643-eba4-4bb5-a1e5-3f3e36b20da9`, dài **4425 byte (`0x1149`)**.
     - Biến phụ: GUID `80e1202e-2697-4264-9cc9-80762c3e5863`, dài chỉ **7 byte (`0x7`)**.
   - Lệnh **`setup_var_3`** tự động bỏ qua biến phụ 7 byte (`Too small variable detected, ignoring.`) và chỉ đọc/ghi đúng biến chính `0x1149`.
3. **Quy tắc vàng sau khi mod:**
   - Toàn bộ cấu hình lưu trong **NVRAM trên mainboard**, không phụ thuộc ổ cứng Windows — bạn cài Windows hay đổi ổ cứng sau này đều vẫn giữ nguyên.
   - **KHÔNG bấm `Load Optimized Defaults` (F3)** trong BIOS Setup sau khi mod, vì thao tác này sẽ reset toàn bộ NVRAM về mặc định (`BIOS Lock = 1`, `CFG Lock = 1`...). Nếu bạn vào BIOS để chỉnh thứ tự boot cài Win rồi bấm Save thì các offset ẩn đã mod **vẫn giữ nguyên**.
4. **Chuẩn bị phương án cứu máy:** Xác định trước vị trí pad/jumper **Clear CMOS (`JBT1`)** hoặc pin **CR2032** trên mainboard X11SAE (rút nguồn điện, giữ chập `JBT1` hoặc tháo pin 30–60 giây để đưa mọi biến NVRAM về mặc định nếu kéo BCLK/Loadline quá tay).

---

<a id="giai-doan-1"></a>
## Giai Đoạn 1 — Mod & Test Ngay Trên `modGRUBShell.efi` (Chưa Cần Ổ Win)

> Giai đoạn 1 gồm toàn bộ các tinh chỉnh **an toàn tuyệt đối** (không gây lỗi cài Windows, không gây mất ổ NVMe). Bạn làm tuần tự **Bước 0 → 1 → 2 → 3 → 4A → 5**, mỗi bước đều có lệnh test đọc lại ngay tại chỗ.

---

<a id="buoc-0"></a>
### Bước 0 — Xác nhận đúng VarStore `Setup` & hiểu mẫu log chuẩn

Gõ kiểm tra đọc (chỉ đọc, chưa ghi gì):
```text
setup_var_3 0x8B9
setup_var_3 0x4FE
setup_var_3 0x5AD
setup_var_3 0x4E4
setup_var_3 0x4EB
```

**Kết quả mặc định giả định phải khớp:**
| Lệnh đọc | Kết quả mặc định trên X11SAE | Ý nghĩa |
| :--- | :---: | :--- |
| `setup_var_3 0x8B9` | `offset 0x8b9 is: 0x01` | `BIOS Lock` đang **BẬT** |
| `setup_var_3 0x4FE` | `offset 0x4fe is: 0x01` | `CFG Lock` đang **BẬT** |
| `setup_var_3 0x5AD` | `offset 0x5ad is: 0x00` | `Overclocking Lock` đang **TẮT** |
| `setup_var_3 0x4E4` | `offset 0x4e4 is: 0x01` | `Power Limit 3 Lock` đang **BẬT** |
| `setup_var_3 0x4EB` | `offset 0x4eb is: 0x00` | `Package Power Limit MSR Lock` đang **TẮT** |

**Mẫu màn hình chuẩn khi GHI và ĐỌC thành công:**
```text
grub> setup_var_3 0x8B9 0x00
Looking for Setup variable...
var name: Setup, var size: 12, var guid: ec87d643-eba4-4bb5 - a1-e5-3f-3e-36-b2-0d-a9

--> GUID does not match expected GUID, taking it nevertheless...
expected a different size of the Setup variable (got 4425 (0x1149) bytes). Continue with care...
successfully obtained "Setup" variable from VSS (got 4425 (0x1149) bytes).
setting offset 0x8b9 to 0x00
var name: Setup, var size: 12, var guid: 80e1202e-2697-4264 - 9c-c9-80-76-2c-3e-58-63
...
Too small variable detected, ignoring.

grub> setup_var_3 0x8B9
...
successfully obtained "Setup" variable from VSS (got 4425 (0x1149) bytes).
offset 0x8b9 is: 0x00
```
- **Bình thường (cứ bỏ qua):** 2 dòng `GUID does not match...` / `expected a different size...` (do tool gốc viết cho InsydeH2O) và dòng `Too small variable detected, ignoring.` (bỏ qua biến phụ 7 byte).
- **Lỗi cần dừng lại:** xuất hiện `error: can't set variable using efi (...)` (ví dụ `Write Protected`, `Security Violation`) hoặc đọc lại ngay vẫn ra `0x01`.

---

<a id="buoc-1"></a>
### Bước 1 — Gỡ khóa `BIOS Lock`, `CFG Lock` & `Overclocking Lock`

#### 1.1. Lệnh ghi
```text
# Các khóa chính (nên chạy đủ cả 6 lệnh):
setup_var_3 0x8B9 0x00
setup_var_3 0x4FE 0x00
setup_var_3 0x5AD 0x00
setup_var_3 0xEE6 0x00
setup_var_3 0x5AE 0x00
setup_var_3 0x5B2 0x00
```
- `0x8B9 = 0x00`: **BIOS Lock** → Disabled *(tắt `BLE` & `SMM_BWP` để mở quyền đọc/ghi vùng BIOS qua FPTW / flashrom)*.
- `0x4FE = 0x00`: **CFG Lock** → Disabled *(mở khóa `MSR 0xE2`)*.
- `0x5AD = 0x00`: **Overclocking Lock** → Disabled *(mở khóa `MSR 0x194` bit 20 cho phép chỉnh Voltage/OC)*.
- `0xEE6 = 0x00`: **FPRR** → Disabled · `0x5AE = 0x00`: **BIOS Guard** → Disabled · `0x5B2 = 0x00`: **Flash Wear Out Protection** → Disabled *(đảm bảo không còn lớp bảo vệ ghi SPI phụ nào)*.

*(Tùy chọn thêm — chỉ chạy nếu bạn muốn mở sâu thanh ghi phần cứng từ OS):*
```text
setup_var_3 0x8B8 0x00
setup_var_3 0xEE5 0x01
setup_var_3 0x7EE 0x00
```
- `0x8B8 = 0x00`: **RTC Lock** = Disabled · `0xEE5 = 0x01`: **Unlock PCH P2SB** = Enabled · `0x7EE = 0x00`: **MC Lock** = Disabled.

#### 1.2. Test ngay trong `modGRUBShell.efi`
```text
setup_var_3 0x8B9
setup_var_3 0x4FE
setup_var_3 0x5AD
setup_var_3 0xEE6
setup_var_3 0x5AE
setup_var_3 0x5B2
```
**Thành công giả định:**
| Lệnh test | Kết quả phải trả về | Trạng thái |
| :--- | :---: | :--- |
| `setup_var_3 0x8B9` | `offset 0x8b9 is: 0x00` | `BIOS Lock` = **Disabled** |
| `setup_var_3 0x4FE` | `offset 0x4fe is: 0x00` | `CFG Lock` = **Disabled** |
| `setup_var_3 0x5AD` | `offset 0x5ad is: 0x00` | `Overclocking Lock` = **Disabled** |
| `0xEE6` / `0x5AE` / `0x5B2` | `0x00` / `0x00` / `0x00` | `FPRR`, `BIOS Guard`, `Flash Wear Out` = **Disabled** |

---

<a id="buoc-2"></a>
### Bước 2 — Mở khóa `Power Limit` (PL1 / PL2 / PL3 / PL4 / Turbo)

#### 2.1. Lệnh ghi

**A. Gỡ toàn bộ khóa Power Limit & Thermal Lock:**
```text
setup_var_3 0x4E4 0x00
setup_var_3 0x4EB 0x00
setup_var_3 0x4EA 0x00
setup_var_3 0x500 0x00
setup_var_3 0x53B 0x00
setup_var_3 0x643 0x00
setup_var_3 0x63B 0x00
```
- `0x4E4` (**Power Limit 3 Lock**, mặc định đang **BẬT `0x01`** → bắt buộc đổi về `0x00`!).
- `0x4EB` (`Package Power Limit MSR Lock`), `0x4EA` (`PL4 Lock`), `0x500` (`cTDP Lock`), `0x53B` (`PROCHOT Lock`), `0x643` (`Tcc Offset Lock`), `0x63B` (`Core/IA TDC Lock`) → đều `0x00`.

**B. Đặt trực tiếp PL1 / PL2 & giữ xung Turbo ổn định:**
Ví dụ mức an toàn rộng rãi cho workstation X11SAE: **PL1 = 200 W**, **Time Window = 56s**, **PL2 = 250 W** *(tách sẵn 4 byte Little-Endian, đơn vị mW, bước 125 mW)*:
```text
# Bật PL1 Override & đặt PL1 = 200W (200000 mW = 0x00030D40 -> LE: 40 0D 03 00)
setup_var_3 0x4D6 0x01
setup_var_3 0x4D2 0x40
setup_var_3 0x4D3 0x0D
setup_var_3 0x4D4 0x03
setup_var_3 0x4D5 0x00
setup_var_3 0x4D7 0x38

# Bật PL2 Override & đặt PL2 = 250W (250000 mW = 0x0003D090 -> LE: 90 D0 03 00)
setup_var_3 0x4D8 0x01
setup_var_3 0x4D9 0x90
setup_var_3 0x4DA 0xD0
setup_var_3 0x4DB 0x03
setup_var_3 0x4DC 0x00

# Tắt Platform PL1/PL2 (PSYS) & tắt giảm xung tiết kiệm điện
setup_var_3 0x4EC 0x00
setup_var_3 0x4F2 0x00
setup_var_3 0x4F7 0x00
setup_var_3 0x666 0x00
```

**Bảng quy đổi nếu bạn muốn đổi sang mức Watt khác** *(ghi 4 byte lần lượt vào `0x4D2..0x4D5` cho PL1, hoặc `0x4D9..0x4DC` cho PL2)*:
| Công suất | Giá trị (mW / Hex) | Byte 0 (`+0`) | Byte 1 (`+1`) | Byte 2 (`+2`) | Byte 3 (`+3`) |
| :--- | :--- | :---: | :---: | :---: | :---: |
| **150 W** | `150000` (`0x000249F0`) | `0xF0` | `0x49` | `0x02` | `0x00` |
| **200 W** | `200000` (`0x00030D40`) | `0x40` | `0x0D` | `0x03` | `0x00` |
| **250 W** | `250000` (`0x0003D090`) | `0x90` | `0xD0` | `0x03` | `0x00` |
| **4095 W (Max)** | `4095000` (`0x003E7C18`) | `0x18` | `0x7C` | `0x3E` | `0x00` |

> **PL1 Time Window (`0x4D7`):** `0x38` = 56 giây · `0x80` = 128 giây (max).

#### 2.2. Test ngay trong `modGRUBShell.efi`
```text
setup_var_3 0x4E4
setup_var_3 0x4EB
setup_var_3 0x4D6
setup_var_3 0x4D2
setup_var_3 0x4D3
setup_var_3 0x4D4
setup_var_3 0x4D5
setup_var_3 0x4D7
setup_var_3 0x4D8
setup_var_3 0x4D9
setup_var_3 0x4DA
setup_var_3 0x4DB
setup_var_3 0x4DC
setup_var_3 0x4F7
setup_var_3 0x666
```
**Thành công giả định:**
| Lệnh test | Kết quả phải trả về | Trạng thái |
| :--- | :---: | :--- |
| `0x4E4` / `0x4EB` | `0x00` / `0x00` | `PL3 Lock` & `MSR PL Lock` = **Disabled** |
| `0x4D6` | `0x01` | `PL1 Override` = **Enabled** |
| `0x4D2` / `0x4D3` / `0x4D4` / `0x4D5` | `0x40` / `0x0d` / `0x03` / `0x00` | `PL1` = **200 W** |
| `0x4D7` | `0x38` | `PL1 Time Window` = **56s** |
| `0x4D8` | `0x01` | `PL2 Override` = **Enabled** |
| `0x4D9` / `0x4DA` / `0x4DB` / `0x4DC` | `0x90` / `0xd0` / `0x03` / `0x00` | `PL2` = **250 W** |
| `0x4F7` / `0x666` | `0x00` / `0x00` | Tắt `Energy Efficient P-state` & `Turbo` |

---

<a id="buoc-3"></a>
### Bước 3 — Mở giới hạn dòng VR `IccMax` (phần an toàn)

> **Lưu ý về điện áp trên X11SAE:** BIOS X11SAE (C236) không có menu FIVR Voltage Offset trực tiếp. Ở Giai đoạn 1 bạn chỉ cần mở giới hạn dòng `IccMax` (chống EDP/Current throttling, cực an toàn). Còn tinh chỉnh điện áp bằng ThrottleStop/XTU hoặc chỉnh `AC Loadline` / `VR Voltage Limit` hãy để sang **Bước 7** khi đã có Windows để đo Vcore & stress test.

#### 3.1. Lệnh ghi
```text
# Đảm bảo Core/IA VR Config Enable = Bật và TDC = Tắt
setup_var_3 0x5D7 0x01
setup_var_3 0x633 0x00

# Mở Core/IA VR Current Limit (IccMax) = 255.75A (1023 = 0x03FF -> LE: FF 03)
# (Hoặc 200A = 800 = 0x0320 -> thay bằng 0x20 và 0x03)
setup_var_3 0x61C 0xFF
setup_var_3 0x61D 0x03
```

#### 3.2. Test ngay trong `modGRUBShell.efi`
```text
setup_var_3 0x5D7
setup_var_3 0x633
setup_var_3 0x61C
setup_var_3 0x61D
```
**Thành công giả định:**
| Lệnh test | Kết quả phải trả về | Trạng thái |
| :--- | :---: | :--- |
| `0x5D7` / `0x633` | `0x01` / `0x00` | `Core/IA VR Config` = **On**, `TDC` = **Off** |
| `0x61C` / `0x61D` | `0xff` / `0x03` | `Core/IA IccMax` = **255.75 A** (`0x03FF`) |

---

<a id="buoc-4a"></a>
### Bước 4A — Mở khóa ICC & tắt Spread Spectrum (chưa kéo xung BCLK)

> Ở Giai đoạn 1 (khi chưa có ổ Win), bạn **chỉ mở khóa ICC và tắt Spread Spectrum**, giữ nguyên xung BCLK ở `0x00` (Auto 100.00 MHz) để đảm bảo cài Windows và nhận ổ NVMe 100% ổn định. Kéo BCLK lên `101–103 MHz` sẽ làm ở **Bước 7**.

#### 4A.1. Lệnh ghi phần `Setup`
```text
setup_var_3 0x4A3 0x01
setup_var_3 0x72C 0x01
setup_var_3 0x4A8 0x00
```
- `0x4A3 = 0x01`: **ICC/OC Watchdog Timer** = Enabled *(tự cứu về xung gốc nếu sau này kéo BCLK treo POST)*.
- `0x72C = 0x01`: **PCIe Spread Spectrum Clocking** = Disabled *(BCLK chạy tròn 100.00 MHz thay vì ~99.75 MHz)*.
- `0x4A8 = 0x00`: **ICC PLL Shutdown** = Disabled.

#### 4A.2. Kiểm tra & mở khóa VarStore `IccAdvancedSetupDataVar`
```text
# 1) Đọc thử để kiểm tra bản modGRUBShell.efi có lệnh setup_var_cv không:
setup_var_cv IccAdvancedSetupDataVar 0x0E 0x01

# 2) Nếu lệnh trên đọc ra được (thường là 0x00), ghi mở khóa ICC sau POST (All Unlocked = 0x02):
setup_var_cv IccAdvancedSetupDataVar 0x0E 0x01 0x02
setup_var_cv IccAdvancedSetupDataVar 0x10 0x01 0x00
```
- Nếu báo **`can't find command 'setup_var_cv'`**: hoàn toàn không sao, cứ bỏ qua phần 4A.2 và làm tiếp Bước 5. Sau này muốn chỉnh `IccAdvancedSetupDataVar`, tải **`setup_var.efi`** (từ `datasone/setup_var.efi`) chép vào USB UEFI Shell và chạy:
  ```text
  setup_var.efi IccAdvancedSetupDataVar:0x0E=0x02
  setup_var.efi IccAdvancedSetupDataVar:0x10=0x00
  ```

#### 4A.3. Test ngay trong `modGRUBShell.efi`
```text
setup_var_3 0x4A3
setup_var_3 0x72C
setup_var_3 0x4A8
setup_var_cv IccAdvancedSetupDataVar 0x0E 0x01
```
**Thành công giả định:**
| Lệnh test | Kết quả phải trả về | Trạng thái |
| :--- | :---: | :--- |
| `0x4A3` / `0x72C` / `0x4A8` | `0x01` / `0x01` / `0x00` | `OC Watchdog` On, `Spread Spectrum` Off, `PLL Shutdown` Off |
| `IccAdvancedSetupDataVar 0x0E` | `offset 0x0e is: 0x02` | `ICC Locks after EOP` = **All Unlocked** *(nếu có `setup_var_cv`)* |

---

<a id="buoc-5"></a>
### Bước 5 — Reboot & Xác Nhận NVRAM Bền Vững (Khi Chưa Có Ổ Win)

#### 5.1. Khởi động lại
```text
reboot
```

#### 5.2. Kiểm tra NVRAM không bị BIOS tự reset sau khi POST
Sau khi máy khởi động lại thành công (lên hình bình thường), boot lại vào `modGRUBShell.efi` **1 lần nữa** và đọc kiểm tra nhanh 6 offset đại diện:
```text
setup_var_3 0x8B9
setup_var_3 0x4FE
setup_var_3 0x4E4
setup_var_3 0x4D6
setup_var_3 0x4D2
setup_var_3 0x61C
```
- **Thành công giả định sau reboot:** lần lượt trả về **`0x00`**, **`0x00`**, **`0x00`**, **`0x01`**, **`0x40`**, **`0xff`**.
- Nếu cả 6 đều giữ nguyên → **NVRAM đã lưu bền vững 100%**, bạn có thể yên tâm tắt máy, chờ gắn ổ cứng và cài Windows bất cứ lúc nào *(nhớ không bấm F3 `Load Optimized Defaults` trong BIOS)*.

#### 5.3. (Tùy chọn) Test phần cứng sớm ngay bằng USB khi chưa có ổ Win
Nếu muốn xác nhận BIOS đã áp dụng vào thanh ghi phần cứng **ngay trước khi mua/gắn ổ Win**:
- **Test `CFG Lock` bằng USB UEFI Shell:** chép `VerifyMsrE2.efi` (trong bộ công cụ OpenCore) vào USB và chạy từ UEFI Shell → thấy dòng **`This firmware has UNLOCKED MSR 0xE2 register!`** là `CFG Lock` đã tắt thật ở cấp CPU.
- **Test đủ cả `BIOS Lock`, `Power Limit`, `IccMax`, `BCLK` bằng USB WinPE:** tạo 1 USB **Hiren's BootCD PE** hoặc **Anhdv Boot**, boot vào WinPE rồi chạy trực tiếp các bước kiểm tra ở **Bước 6** bên dưới (`FPTW64`, `HWiNFO64`, `ThrottleStop`, `CPU-Z`) mà không cần ổ cứng!

---

<a id="giai-doan-2"></a>
## Giai Đoạn 2 — Test Thực Tế Phần Cứng & Ép Xung Nâng Cao (Khi Có Windows / WinPE)

---

<a id="buoc-6"></a>
### Bước 6 — Checklist kiểm tra phần cứng trong Windows / WinPE

#### 6.1. Kiểm tra `BIOS Lock` (mở khóa flash vùng BIOS)
Mở **Command Prompt (Run as Administrator)** trong thư mục **Intel FPT (ME 11 cho Skylake/Kaby Lake)**:
```cmd
FPTW64.exe -i
FPTW64.exe -d backup_bios.bin -bios
```
- **Thành công giả định:**
  - Dump ra `backup_bios.bin` và báo **`FPT Operation Successful.`** (hãy cất kỹ file `backup_bios.bin` này làm bản sao lưu gốc!).
  - Kiểm tra trong **RWEverything → PCI → Bus 0, Dev 31, Func 5, Offset `0xDC` (`BIOS_CNTL`)**:
    - **Bit 1 (`BLE`) = `0`** và **Bit 5 (`SMM_BWP`) = `0`**.
  - Khi flash vùng BIOS (`FPTW64.exe -f mod.bin -bios`) không còn lỗi `Error 280`.
  - *(Lưu ý: nếu chạy `FPTW64 -d full.bin` bị `Error 26` ở vùng ME là bình thường do Flash Descriptor khóa vùng ME — chỉ cần gạt jumper `JPME2` nếu bạn cần đọc/ghi cả vùng ME/FD; còn vùng `-bios` đã mở).*

#### 6.2. Kiểm tra `CFG Lock` & `Overclocking Lock`
- **RWEverything → CPU MSR:**
  - MSR **`0x000000E2`** (`PMG_CST_CONFIG_CONTROL`): **Bit 15 = `0`** *(trước khi mod là `1`)*.
  - MSR **`0x00000194`** (`FLEX_RATIO`): **Bit 20 = `0`**.
- **ThrottleStop → nút FIVR:**
  - Góc trên bên phải **không còn chữ `Locked`**, có thể tick **Unlock Adjustable Voltage** để undervolt/overvolt Core, Cache, System Agent, iGPU *(xem mục Xử lý sự cố nếu vẫn thấy `Locked` do microcode vá Plundervolt)*.

#### 6.3. Kiểm tra Power Limit (`PL1/PL2/PL3`) & Dòng VR (`IccMax`)
Mở **HWiNFO64 (Sensors)** + **ThrottleStop (TPL & Limit Reasons)**, chạy stress test **Cinebench R23** hoặc **Prime95**:
- **ThrottleStop → TPL:** ô **`Lock`** tại `MSR Power Limit Controls` **không bị tick khóa**; `Long Power PL1` = **`200`**, `Short Power PL2` = **`250`**.
- **HWiNFO64 → Sensors:**
  - `CPU Package Power Limit 1 (Long)` = **`200.0 W`** · `Limit 2 (Short)` = **`250.0 W`**.
  - Khi full load: `Power Limit Exceeded` = **`No`**, `Current/EDP Limit Throttling` = **`No`**.
- **ThrottleStop → Limit Reasons:** không nháy đỏ **`PL1`**, **`PL2`**, **`EDP OTHER`** khi tải nặng.

#### 6.4. Kiểm tra Bus Clock (Spread Spectrum)
- Mở **CPU-Z** hoặc **HWiNFO64 → Bus Clock**: hiển thị tròn **`100.0 MHz`** (thay vì `99.7–99.8 MHz`).

---

<a id="buoc-7"></a>
### Bước 7 — Kéo xung BCLK từng nấc & Tinh chỉnh điện áp VR nâng cao

> Chỉ thực hiện bước này **sau khi Bước 6 đã chạy ổn định trên Windows** để bạn test được ngay ổ NVMe/PCIe, nhiệt độ Vcore và lỗi WHEA sau từng thay đổi.

#### 7.1. Ép xung BCLK từng bước nhỏ (`IccAdvancedSetupDataVar`)
Boot vào `modGRUBShell.efi` (hoặc UEFI Shell với `setup_var.efi`), **chỉ tăng mỗi lần 0.5 – 1.0 MHz**, ví dụ bắt đầu từ **`101.00 MHz` → `102.00 MHz` → tối đa `102.50–103.00 MHz`**:

```text
# Ví dụ nấc 1: 101.00 MHz (10100 = 0x2774 -> LE: 0x74 ở 0x02, 0x27 ở 0x03)
setup_var_cv IccAdvancedSetupDataVar 0x02 0x01 0x74
setup_var_cv IccAdvancedSetupDataVar 0x03 0x01 0x27

# Đọc kiểm tra lại ngay:
setup_var_cv IccAdvancedSetupDataVar 0x02 0x01
setup_var_cv IccAdvancedSetupDataVar 0x03 0x01
# -> Phải trả về: 0x74 và 0x27

reboot
```

**Bảng byte các nấc BCLK (`0x02` & `0x03` trong `IccAdvancedSetupDataVar`):**
| Nấc thử | Xung BCLK | Giá trị (`10 kHz` / Hex) | Offset `0x02` (Low) | Offset `0x03` (High) | Mức độ an toàn trên C236 |
| :--- | :--- | :--- | :---: | :---: | :--- |
| Mặc định | **Auto (100 MHz)** | `0` (`0x0000`) | `0x00` | `0x00` | An toàn 100% |
| Nấc 1 | **101.00 MHz** | `10100` (`0x2774`) | `0x74` | `0x27` | Rất an toàn — nên thử đầu tiên |
| Nấc 2 | **102.00 MHz** | `10200` (`0x27D8`) | `0xD8` | `0x27` | Ổn định trên đa số hệ thống |
| Nấc 3 | **102.50 MHz** | `10250` (`0x280A`) | `0x0A` | `0x28` | Kiểm tra kỹ NVMe/PCIe & WHEA |
| Nấc 4 | **103.00 MHz** | `10300` (`0x283C`) | `0x3C` | `0x28` | Sát trần C236 nội — dễ lỗi PCIe/NVMe |

*(Nếu dùng `setup_var.efi` trong UEFI Shell thay cho `setup_var_cv`: `setup_var.efi IccAdvancedSetupDataVar:0x02=0x74` và `setup_var.efi IccAdvancedSetupDataVar:0x03=0x27`.)*

**Kiểm tra sau mỗi nấc trên Windows:**
- `CPU-Z` / `HWiNFO64`: `Bus Clock` tăng đúng mức đặt (`~101.0` / `~102.0 MHz`), xung CPU tăng theo `Ratio × BCLK`.
- Chạy test ổ đĩa (CrystalDiskMark) + Cinebench 10 phút: **`Windows Hardware Errors (WHEA) = 0`**, không rớt ổ NVMe/SATA/GPU.
- **Nếu `Bus Clock` vẫn giữ nguyên `100.0 MHz` dù NVRAM đã ghi đúng:** nghĩa là BIOS/ME bỏ qua biến `IccAdvancedSetupDataVar` khi boot. Nhờ Bước 1 đã tắt `BIOS Lock`, bạn có thể lấy file `backup_bios.bin` (dump ở Bước 6.1) dùng **AMIBCP** mở hiện menu `Intel ICC` trong BIOS hoặc dùng **Intel FIT** kiểm tra/mở dải ICC trong vùng ME.

#### 7.2. Tinh chỉnh Điện áp VRM phần cứng (`VR Voltage Limit` & `AC Loadline`)
Chỉ chỉnh nếu bạn muốn giới hạn trần áp hoặc undervolt/overvolt từ phần cứng SVID (đặc biệt hữu ích nếu CPU non-K không kéo được Voltage Offset trong ThrottleStop):
```text
# 1) Core/IA VR Voltage Limit (trần áp SVID tối đa, đơn vị mV, 2B LE — mặc định 00 00 = Auto):
#    1400 mV (0x0578) -> 0x624 = 0x78, 0x625 = 0x05
#    1450 mV (0x05AA) -> 0x624 = 0xAA, 0x625 = 0x05
#    1500 mV (0x05DC) -> 0x624 = 0xDC, 0x625 = 0x05
setup_var_3 0x624 0xAA
setup_var_3 0x625 0x05

# 2) Core/IA AC Loadline (đơn vị 0.01 mOhm, 2B LE — mặc định 00 00 = Auto ~2.10 mOhm):
#    Giảm AC Loadline = giảm Vcore khi tải (undervolt phần cứng); Tăng = tăng Vcore khi tải
#    1.50 mOhm (150 = 0x0096) -> 0x5DC = 0x96, 0x5DD = 0x00  (undervolt nhẹ)
#    1.00 mOhm (100 = 0x0064) -> 0x5DC = 0x64, 0x5DD = 0x00  (undervolt vừa)
#    0.50 mOhm (50  = 0x0032) -> 0x5DC = 0x32, 0x5DD = 0x00  (undervolt mạnh — test kỹ!)
setup_var_3 0x5DC 0x64
setup_var_3 0x5DD 0x00

# Test đọc lại ngay:
setup_var_3 0x624
setup_var_3 0x625
setup_var_3 0x5DC
setup_var_3 0x5DD
```
*(Thành công giả định: `0x624=0xaa`, `0x625=0x05`, `0x5DC=0x64`, `0x5DD=0x00`. Vào Windows kiểm tra `Vcore` lúc full load trong HWiNFO64 và stress test 15–30 phút không BSOD / không lỗi WHEA).*

---

<a id="xu-ly-su-co"></a>
## Xử Lý Sự Cố & Lệnh Hoàn Tác Nhanh

### 1. Các lỗi thường gặp & cách xử lý
| Triệu chứng | Nguyên nhân | Cách khắc phục |
| :--- | :--- | :--- |
| Máy không lên hình / tự tắt bật lại liên tục sau khi kéo BCLK hoặc giảm AC Loadline | Quá ngưỡng chịu đựng của PCIe/BCLK hoặc Vcore quá thấp | Tắt nguồn, rút dây điện, **Clear CMOS** (chập `JBT1` hoặc tháo pin CR2032 60 giây), bật lại rồi chạy lại **Giai đoạn 1** |
| `setup_var_cv` báo `can't find command` | Bản `modGRUBShell.efi` cũ không có lệnh `setup_var_cv` | Dùng bản mới hơn từ `datasone/grub-mod-setup_var`, hoặc dùng `setup_var.efi` trong UEFI Shell (`setup_var.efi IccAdvancedSetupDataVar:0x0E=0x02`) |
| `FPTW64 -f mod.bin -bios` báo `Error 280` | `BIOS Lock` (`0x8B9`) chưa tắt hoặc bị reset | Kiểm tra lại `setup_var_3 0x8B9` phải = `0x00` và `0xEE6` (FPRR) = `0x00` |
| `FPTW64 -d full.bin` báo `Error 26` ở vùng ME | Flash Descriptor khóa đọc/ghi vùng ME | Chỉ cần dump/flash riêng vùng BIOS (`-bios`); nếu muốn ghi cả ME/FD cần gạt jumper **`JPME2`** trên mainboard X11SAE |
| `ThrottleStop → FIVR` vẫn ghi `Locked` dù `CFG Lock = 0` và `OC Lock = 0` | Microcode Intel mới vá lỗ hổng **Plundervolt** khóa OC Mailbox trên CPU non-K | Có 2 cách: (1) dùng `AC Loadline` ở mục 7.2 để undervolt từ SVID, hoặc (2) dump BIOS ra (`FPTW64 -d backup_bios.bin -bios`, vì `BIOS Lock` đã mở) để hạ microcode rồi flash lại |

### 2. Lệnh hoàn tác nhanh từng phần về mặc định (không cần Clear CMOS)
```text
# Hoàn tác BCLK về Auto (100 MHz):
setup_var_cv IccAdvancedSetupDataVar 0x02 0x01 0x00
setup_var_cv IccAdvancedSetupDataVar 0x03 0x01 0x00

# Hoàn tác AC Loadline & VR Voltage Limit về Auto:
setup_var_3 0x5DC 0x00
setup_var_3 0x5DD 0x00
setup_var_3 0x624 0x00
setup_var_3 0x625 0x00

# Hoàn tác Power Limit về Auto:
setup_var_3 0x4D6 0x00
setup_var_3 0x4D2 0x00
setup_var_3 0x4D3 0x00
setup_var_3 0x4D4 0x00
setup_var_3 0x4D5 0x00
setup_var_3 0x4D9 0x00
setup_var_3 0x4DA 0x00
setup_var_3 0x4DB 0x00
setup_var_3 0x4DC 0x00

# Hoàn tác IccMax về Auto:
setup_var_3 0x61C 0x00
setup_var_3 0x61D 0x00

# Bật lại BIOS Lock & CFG Lock (nếu muốn về zin):
setup_var_3 0x8B9 0x01
setup_var_3 0x4FE 0x01
```
