# Supermicro X11SAE — Bảng Tra Nhanh Mod NVRAM Qua `RU.efi` (Gỡ Khóa BIOS/CFG, Power Limit, Điện Áp VR, Ép Xung BCLK/ICC)

> Trích lọc từ [X11SAE_VarStore_RU_Guide.md](X11SAE_VarStore_RU_Guide.md) (giải mã trực tiếp từ `Setup IFR.txt`).  
> **Quy ước `RU.efi`:** `Alt` + `=` để chọn VarStore đúng **Tên + GUID** → cột `Pg / Row / Col` dùng **hệ Hex** (`Ctrl+PgDn` theo `Pg`, hàng `00..F0`, cột `00..0F`) → nhấn `Ctrl` + `W` để lưu, `Alt` + `Q` thoát.  
> **Lưu ý an toàn:** Luôn sao lưu biến NVRAM hiện tại (hoặc nhớ rõ vị trí jumper **Clear CMOS** `JBT1` trên X11SAE) trước khi chỉnh BCLK / AC Loadline / Power Limit.

---

## 1. Gỡ Khóa `BIOS Lock`, `CFG Lock` & Các Khóa Hệ Thống

Mở VarStore **`Setup`** — GUID: `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` · Size: `0x1149`

| Mục tiêu | Tên tùy chọn | Offset | RU.efi (`Pg/Row/Col`) | Size | Mặc định | Giá trị khuyến nghị | Tác dụng |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Gỡ khóa Flash BIOS** | **BIOS Lock** | `0x8B9` | `08 / B0 / 09` | 1B | `0x1` (Enabled) | **`0x0` (Disabled)** | Tắt bit `BLE` / `SMM_BWP` để dump & flash BIOS qua FPTW / flashrom trên OS |
| **Kiểm tra khóa SPI** | Flash Protection Range Registers (FPRR) | `0xEE6` | `0E / E0 / 06` | 1B | `0x0` (Disabled) | Giữ **`0x0`** | Đảm bảo không khóa dải SPI PR0–PR4 |
| **Kiểm tra khóa SPI** | BIOS Guard | `0x5AE` | `05 / A0 / 0E` | 1B | `0x0` (Disabled) | Giữ **`0x0`** | Đảm bảo BIOS Guard không chặn ghi SPI |
| **Kiểm tra khóa SPI** | Flash Wear Out Protection | `0x5B2` | `05 / B0 / 02` | 1B | `0x0` (Disabled) | Giữ **`0x0`** | Không chặn ghi flash |
| **Mở thanh ghi P2SB** | Unlock PCH P2SB *(tùy chọn)* | `0xEE5` | `0E / E0 / 05` | 1B | `0x0` (Disabled) | `0x1` nếu cần truy cập thanh ghi PCH từ OS | Bỏ ẩn thiết bị P2SB (`00:1F.1`) |
| **Gỡ khóa CFG Lock** | **CFG Lock** | `0x4FE` | `04 / F0 / 0E` | 1B | `0x1` (Enabled) | **`0x0` (Disabled)** | Mở khóa `MSR 0xE2` (`PMG_CST_CONFIG_CONTROL`) |
| **Gỡ khóa OC Mailbox** | **Overclocking Lock** | `0x5AD` | `05 / A0 / 0D` | 1B | `0x0` (Disabled) | Đảm bảo **`0x0`** | Mở khóa `MSR 0x194` bit 20 để chỉnh Voltage Offset / Ratio qua ThrottleStop / XTU |
| **Gỡ khóa RTC** *(tùy chọn)* | RTC Lock | `0x8B8` | `08 / B0 / 08` | 1B | `0x1` (Enabled) | `0x0` (Disabled) | Mở khóa vùng CMOS/RTC phía trên |
| **Gỡ khóa RAM MC** *(tùy chọn)* | MC Lock | `0x7EE` | `07 / E0 / 0E` | 1B | `0x1` (Enabled) | `0x0` (Disabled) | Không khóa thanh ghi Memory Controller (`MCHBAR`) |

> **Lưu ý khi flash vùng ME / Descriptor:** Tắt `BIOS Lock` (`0x8B9 = 0x0`) mở khóa vùng BIOS. Nếu muốn ghi cả vùng **Flash Descriptor / Intel ME** qua FPTW mà bị báo lỗi quyền ME, cần gạt thêm jumper **ME Manufacturing Mode (`JPME2`)** trên mainboard Supermicro X11SAE (hoặc dùng mạch nạp SPI).

---

## 2. Mở Khóa Power Limit (PL1 / PL2 / PL3 / PL4 / Turbo)

Mở VarStore **`Setup`** — GUID: `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` · Size: `0x1149`

### 2.1. Gỡ toàn bộ khóa Power Limit & Thermal Lock (để chỉnh tự do cả trong BIOS lẫn ThrottleStop / XTU)

| Tên tùy chọn | Offset | RU.efi (`Pg/Row/Col`) | Size | Mặc định | Giá trị khuyến nghị | Ghi chú |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Power Limit 3 Lock** | `0x4E4` | `04 / E0 / 04` | 1B | **`0x1` (Enabled)** | **`0x0` (Disabled)** | **Mặc định đang BẬT — nên tắt!** |
| **Package Power Limit MSR Lock** | `0x4EB` | `04 / E0 / 0B` | 1B | `0x0` (Disabled) | Đảm bảo **`0x0`** | Không khóa `MSR 0x610` (`MSR_PKG_POWER_LIMIT`) |
| **Power Limit 4 Lock** | `0x4EA` | `04 / E0 / 0A` | 1B | `0x0` (Disabled) | Đảm bảo **`0x0`** | Không khóa PL4 |
| **Configurable TDP Lock** | `0x500` | `05 / 00 / 00` | 1B | `0x0` (Disabled) | Đảm bảo **`0x0`** | Không khóa cTDP |
| **PROCHOT Lock** | `0x53B` | `05 / 30 / 0B` | 1B | `0x0` (Disabled) | Đảm bảo **`0x0`** | Không khóa thanh ghi PROCHOT |
| **Tcc Offset Lock Enable** | `0x643` | `06 / 40 / 03` | 1B | `0x0` (Disabled) | Đảm bảo **`0x0`** | Không khóa giới hạn nhiệt TCC |
| **Core/IA TDC Lock** | `0x63B` | `06 / 30 / 0B` | 1B | `0x0` (Disabled) | Đảm bảo **`0x0`** | Không khóa giới hạn dòng nhiệt TDC |

### 2.2. Đặt trực tiếp giới hạn công suất PL1 / PL2 / PL3 / PL4 & Turbo

> **Đơn vị các trường `Power Limit 1 / 2 / 3 / 4` (4 byte Little-Endian):** tính bằng **milliwatt (mW)**, bước nhảy `125 mW` (`0x7D`), tối đa `4.095.875 mW` (`0x3E7F83`). `0x00000000` = Auto/mặc định CPU.
> - **150 W** (`150.000 mW` = `0x000249F0`) → ghi 4 byte: **`F0 49 02 00`**
> - **200 W** (`200.000 mW` = `0x00030D40`) → ghi 4 byte: **`40 0D 03 00`**
> - **250 W** (`250.000 mW` = `0x0003D090`) → ghi 4 byte: **`90 D0 03 00`**
> - **4095 W** *(max)* (`4.095.000 mW` = `0x003E7C18`) → ghi 4 byte: **`18 7C 3E 00`**

| Tên tùy chọn | Offset | RU.efi (`Pg/Row/Col`) | Size | Mặc định | Khuyến nghị | Ghi chú |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Power Limit 1 Override** | `0x4D6` | `04 / D0 / 06` | 1B | `0x0` (Disabled) | **`0x1` (Enabled)** | Bật ghi đè PL1 (Long Duration Power Limit) |
| **Power Limit 1** | `0x4D2` | `04 / D0 / 02` | 4B (LE) | `0x0` | Ví dụ 200W: **`40 0D 03 00`** | Nằm tại `0x4D2`..`0x4D5` |
| **Power Limit 1 Time Window** | `0x4D7` | `04 / D0 / 07` | 1B | `0x0` (Auto) | `0x38` (56s) hoặc `0x80` (128s) | Các giá trị hợp lệ: `0x0`..`0x80` (giây) |
| **Power Limit 2 Override** | `0x4D8` | `04 / D0 / 08` | 1B | `0x1` (Enabled) | Giữ **`0x1` (Enabled)** | Bật ghi đè PL2 (Short Duration Power Limit) |
| **Power Limit 2** | `0x4D9` | `04 / D0 / 09` | 4B (LE) | `0x0` | Ví dụ 250W: **`90 D0 03 00`** | Nằm tại `0x4D9`..`0x4DC` |
| **Power Limit 3 Override** | `0x4DD` | `04 / D0 / 0D` | 1B | `0x0` (Disabled) | Giữ `0x0` *(tắt)* | Hoặc `0x1` + đặt `0x4DE` (4B LE) cao |
| **Power Limit 4 Override** | `0x4E5` | `04 / E0 / 05` | 1B | `0x0` (Disabled) | Giữ `0x0` hoặc `0x1` + `0x4E6 = 0` | `0x4E6`..`0x4E9` (4B LE): đặt `00 00 00 00` = không giới hạn PL4 |
| **Platform PL1 / PL2 Enable** | `0x4EC` / `0x4F2` | `04 / E0 / 0C` · `04 / F0 / 02` | 1B | `0x0` (Disabled) | Giữ **`0x0`** | Tránh bóp công suất mức Platform (PSYS) |
| **Energy Efficient P-state** | `0x4F7` | `04 / F0 / 07` | 1B | `0x1` (Enabled) | **`0x0` (Disabled)** | Giảm tình trạng hạ xung tiết kiệm điện |
| **Energy Efficient Turbo** | `0x666` | `06 / 60 / 06` | 1B | `0x1` (Enabled) | **`0x0` (Disabled)** | Giữ xung Turbo ổn định hơn khi tải |
| **1/2/3/4-Core Ratio Limit** | `0x5A8`..`0x5AB` | `05 / A0 / 08`..`0B` | 1B x 4 | `0x0` (Auto) | `0x0` hoặc hệ số nhân (hex) | Chỉ tăng vượt Turbo gốc nếu CPU là dòng K/unlocked |

---

## 3. Mở Khóa Điện Áp & Giới Hạn Dòng VR (Voltage / IccMax / Loadline)

> **Lưu ý quan trọng về BIOS Supermicro X11SAE (Chipset C236):**  
> Toàn bộ file `Setup IFR.txt` **không chứa module `OverClocking Performance Menu` (FIVR Voltage Offset / Ratio OC trực tiếp trong BIOS)** vì Supermicro đã lược bỏ module OC trên dòng mainboard workstation C236. Tuy nhiên bạn vẫn có **2 cách mở khóa & tinh chỉnh điện áp rất hiệu quả**:
> 1. **Chỉnh Voltage Offset (Core / Cache / SA / iGPU) từ Windows/Linux** bằng **ThrottleStop / Intel XTU**: chỉ cần đảm bảo `Overclocking Lock` (`Setup[0x5AD] = 0x0`) và `CFG Lock` (`Setup[0x4FE] = 0x0`). *(Lưu ý: một số bản microcode vá lỗ hổng Plundervolt của Intel có thể khóa OC Mailbox trên CPU non-K nếu BIOS dùng microcode mới).*
> 2. **Chỉnh trực tiếp phần cứng VRM/SVID trong BIOS qua `Core/IA VR Settings` & `System Agent VR Settings`** (đây là các menu bị ẩn dạng `Orphan` trong VarStore **`Setup`**):

Mở VarStore **`Setup`** — GUID: `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` · Size: `0x1149`

| Domain | Tên tùy chọn | Offset | RU.efi (`Pg/Row/Col`) | Size | Mặc định | Đơn vị & Cách quy đổi (LE) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Chung** | **Voltage Optimization** | `0x688` | `06 / 80 / 08` | 1B | `0x2` (Auto) | `0x0` = Disabled · `0x1` = Enabled · `0x2` = Auto |
| **Core/IA** | VR Config Enable | `0x5D7` | `05 / D0 / 07` | 1B | `0x1` (Enabled) | Giữ **`0x1`** để các thông số Core/IA VR bên dưới có hiệu lực |
| **Core/IA** | **VR Current Limit (`IccMax`)** | `0x61C` | `06 / 10 / 0C` | 2B (LE) | `0x0` (Auto) | Đơn vị **0.25 A** (max `0x1FFF`). Chống EDP/Current Throttling:<br>· `200 A` (`800` = `0x0320`) → **`20 03`**<br>· `255.75 A` (`1023` = `0x03FF`) → **`FF 03`** |
| **Core/IA** | **VR Voltage Limit** | `0x624` | `06 / 20 / 04` | 2B (LE) | `0x0` (Auto) | Trần điện áp SVID tối đa, đơn vị **mV** (max `7999 mV`):<br>· `1400 mV` (`0x0578`) → **`78 05`** · `1500 mV` (`0x05DC`) → **`DC 05`** |
| **Core/IA** | **AC Loadline** | `0x5DC` | `05 / D0 / 0C` | 2B (LE) | `0x0` (Auto) | Đơn vị **0.01 mΩ**. Giảm để **undervolt** tải, tăng để **tăng Vcore** khi OC:<br>· `0.50 mΩ` (`50`) → **`32 00`** · `1.00 mΩ` (`100`) → **`64 00`** · `2.10 mΩ` (`210`) → **`D2 00`** |
| **Core/IA** | **DC Loadline** | `0x5E4` | `05 / E0 / 04` | 2B (LE) | `0x0` (Auto) | Đơn vị **0.01 mΩ** (ảnh hưởng tính toán công suất Package Power của CPU) |
| **Core/IA** | **TDC Enable / TDC Limit** | `0x633` / `0x62C` | `06 / 30 / 03` · `06 / 20 / 0C` | 1B / 2B (LE) | `0x0` / `0x0` | Giữ `TDC Enable = 0x0` (tắt giới hạn dòng nhiệt TDC) |
| **Core/IA** | IMON Slope / Offset / Prefix | `0x60B` / `0x610` / `0x617` | `06 / 00 / 0B` · `06 / 10 / 00` · `06 / 10 / 07` | 1B / 2B / 1B | `0` / `0` / `0` | Nâng cao: giảm `IMON Slope` (VD `50` = `0x32` → báo 50% dòng) giúp vượt Power Limit cứng |
| **System Agent** | VR Config Enable | `0x5D6` | `05 / D0 / 06` | 1B | `0x1` (Enabled) | Giữ **`0x1`** |
| **System Agent** | **VR Current Limit (`IccMax`)** | `0x61A` | `06 / 10 / 0A` | 2B (LE) | `0x0` (Auto) | Đơn vị **0.25 A** (2B LE) |
| **System Agent** | **VR Voltage Limit** | `0x622` | `06 / 20 / 02` | 2B (LE) | `0x0` (Auto) | Đơn vị **mV** (2B LE) |
| **System Agent** | AC / DC Loadline | `0x5DA` / `0x5E2` | `05 / D0 / 0A` · `05 / E0 / 02` | 2B (LE) | `0x0` (Auto) | Đơn vị **0.01 mΩ** (max `6249`) |
| **Thermal** | Disable VR Thermal Alert | `0x53A` | `05 / 30 / 0A` | 1B | `0x0` (Disabled) | Chỉ đặt `0x1` nếu tản nhiệt VRM rất tốt (cẩn thận quá nhiệt VRM!) |

---

## 4. Ép Xung BCLK & Intel ICC

Mở **2 VarStore**: **`IccAdvancedSetupDataVar`** (chính) và **`Setup`** (phụ trợ).

### 4.1. VarStore `IccAdvancedSetupDataVar` — GUID: `64192DCA-D034-49D2-A6DE-65A829EB4C74` · Size: `0x11` (17 bytes)

| Tên tùy chọn | Offset | RU.efi (`Pg/Row/Col`) | Size | Mặc định | Giá trị & Quy đổi (LE) | Tác dụng |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **ICC Locks after EOP** | `0x0E` | `00 / 00 / 0E` | 1B | `0x0` (Default) | **`0x2` (All Unlocked)** (`0x1` = All Locked) | **Quan trọng nhất:** Không khóa các thanh ghi ICC sau POST |
| **ICC Profile** | `0x0D` | `00 / 00 / 0D` | 1B | `0x0` | `0x0`..`0xF` | Chọn cấu hình ICC Profile (nếu ME có nhiều profile) |
| **Clock Frequency (Clock 2 — DMI / BCLK)** | `0x02` | `00 / 00 / 02` | 2B (LE) | `0x0` (Auto 100MHz) | Đơn vị **10 kHz (0.01 MHz)**:<br>· `100.00 MHz` (`10000` = `0x2710`) → **`10 27`**<br>· `102.00 MHz` (`10200` = `0x27D8`) → **`D8 27`**<br>· `102.50 MHz` (`10250` = `0x280A`) → **`0A 28`**<br>· `103.00 MHz` (`10300` = `0x283C`) → **`3C 28`** | Chỉnh xung BCLK/DMI (tăng từng bước nhỏ 0.5–1 MHz!) |
| **Bclk Change Type** | `0x10` | `00 / 10 / 00` | 1B | `0x0` | `0x0` = Permanent (warm reset) · `0x1` = Permanent (no warm reset) · `0x2` = Real Time change | Cách áp dụng thay đổi BCLK |
| **Spread % (Clock 2 — DMI/BCLK)** | `0x05` | `00 / 00 / 05` | 1B | `0x0` | `0x0`..`0xFF` (đơn vị `0.01%`) | Giữ `0x0` để tắt downspread |
| **Clock Frequency (Clock 3 — PCI)** | `0x00` | `00 / 00 / 00` | 2B (LE) | `0x0` | Đơn vị **10 kHz (0.01 MHz)** | Xung PCI Clock 3 — **nên giữ `00 00` (100 MHz)** để không lỗi PCIe/NVMe |
| **Spread % (Clock 3 — PCI)** | `0x04` | `00 / 00 / 04` | 1B | `0x0` | `0x0`..`0xFF` | Giữ `0x0` |

### 4.2. Các tùy chọn phụ trợ BCLK trong VarStore `Setup` (`EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9`)

| Tên tùy chọn | Offset | RU.efi (`Pg/Row/Col`) | Size | Mặc định | Giá trị khuyến nghị | Tác dụng |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **ICC/OC Watchdog Timer** | `0x4A3` | `04 / A0 / 03` | 1B | `0x0` (Disabled) | **`0x1` (Enabled)** | Tự hồi phục xung gốc nếu ép BCLK bị treo POST |
| **PCIe Spread Spectrum Clocking** | `0x72C` | `07 / 20 / 0C` | 1B | `0x0` (Enabled) | **`0x1` (Disabled)** | Tắt Spread Spectrum để BCLK chạy chuẩn `100.00 MHz` thay vì ~`99.75 MHz` |
| **ICC PLL Shutdown** | `0x4A8` | `04 / A0 / 08` | 1B | `0x1` (Enabled) | `0x0` (Disabled) nếu thử OC ICC | Tránh tắt các PLL chưa dùng của ICC |

> **Cảnh báo kỹ thuật quan trọng về ép xung BCLK / ICC trên X11SAE (Chipset C236):**
> 1. **Giới hạn phần cứng / Intel ME:** Trên nền tảng Intel C236 dùng xung nội PCH (không có chip External Clock Generator rời), Intel ME thường giới hạn dải BCLK khoảng **±2% – 3%** (~`102.5 – 102.9 MHz`) hoặc khóa cứng ở `100.00 MHz` tùy cấu hình ME FIT. Nếu BCLK gắn liền với DMI/PCIe, kéo vượt ~`103 MHz` rất dễ gây mất ổn định SSD NVMe/SATA/PCIe hoặc không lên hình (cần Clear CMOS).
> 2. **Cơ chế áp dụng của `IccAdvancedSetupDataVar`:** Một số BIOS AMI chỉ gửi lệnh HECI `ICC_SET_CLOCK_SETTINGS` xuống ME khi người dùng nhấn lưu trong menu Setup UI (thay vì đọc NVRAM mỗi lần POST). Nếu sửa `Clock Frequency` qua `RU.efi` không có hiệu lực, bước cần làm trước tiên là đặt **`ICC Locks after EOP = 0x2`** (`IccAdvancedSetupDataVar[0x0E]`) + **`BIOS Lock = 0x0`** (`Setup[0x8B9]`), sau đó mở ẩn menu `Intel ICC` hoặc kiểm tra/chỉnh dải ICC trực tiếp trong vùng ME bằng FIT / AMIBCP.
