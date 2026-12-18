# Supermicro C9Z390-CGW — Địa Chỉ Mod BIOS (`RU.EFI` & `modGRUBShell.efi`) Cho Đa GPU (Tesla V100 SXM2 + RTX 2060 Super)

> **File nguồn phân tích:** `Super.ROM` (`C9Z390-CG(W) BIOS Date: 06/03/2020 Rev: 1.3`, 32 MB — SHA-256: `3e3170c5a4fd9ac2...`, trùng khớp 100% với `C9Z390C0.603` và `C9Z390C0.rom`).  
> **Module trích xuất:** `Setup` PE32 (FFS GUID `899407d7-99fe-43d8-9a21-79ec328cac21`, 3,865 tùy chọn IFR) đối chiếu trực tiếp với khối NVRAM mặc định nhà sản xuất `StdDefaults` và mã máy các module `PciBus`, `NbPei`, `NbDxe`, `PlatformInitPreMem`.  
> **Mục tiêu phần cứng:** Chạy đồng thời **NVIDIA Tesla V100 SXM2 (16GB / 32GB qua adapter SXM2-to-PCIe)** + **NVIDIA GeForce RTX 2060 Super (8GB)** ổn định trên **Supermicro C9Z390-CGW** (Intel Z390), xử lý triệt để lỗi không nhận V100, treo POST, đen màn hình, lỗi cấp phát 64-bit BAR (`Code 12` / `PCI Out of Resource` / `BAR 1: can't assign`) và lỗi rớt GPU (`Xid 79` / `WHEA`).

---

## Mục Lục

1. [Thông Tin VarStore & Cảnh Báo An Toàn Bắt Buộc](#1-thong-tin-varstore)
2. [Sơ Đồ Khe Cắm PCIe Vật Lý Trên C9Z390-CGW & Cách Cắm Tối Ưu](#2-so-do-khe-cam)
3. [5 Bẫy Giá Trị Đảo Cực / Không Tuần Tự Cần Đặc Biệt Lưu Ý](#3-bay-gia-tri)
4. [Bảng Địa Chỉ Chi Tiết (VarOffset) Theo 6 Nhóm Chức Năng](#4-bang-dia-chi)
   - [Nhóm 1 — Bắt buộc: Cấp phát 64-bit MMIO / BAR lớn cho V100](#nhom-1)
   - [Nhóm 2 — Bắt buộc: Thuần UEFI (Tắt CSM) & Option ROM theo từng khe](#nhom-2)
   - [Nhóm 3 — Quan trọng: Card xuất hình chính (Primary Display / iGPU / Primary PEG)](#nhom-3)
   - [Nhóm 4 — Quan trọng cho adapter SXM2-to-PCIe: CPU PEG Speed, Non-Compliance & Link Training](#nhom-4)
   - [Nhóm 5 — Khuyến nghị mạnh: Tắt ASPM, D3Cold, Spread Spectrum & Clock Gating](#nhom-5)
   - [Nhóm 6 — Tùy chọn nâng cao: Ảo hóa (VT-d / VFIO), P2P, SGX, PCH Slots & Khóa BIOS](#nhom-6)
5. [Hướng Dẫn Chỉnh Sửa Chi Tiết Bằng `RU.EFI` (Kèm Bảng Tọa Độ Trang/Hàng/Cột)](#5-huong-dan-ru-efi)
6. [Hướng Dẫn Chỉnh Sửa Chi Tiết Bằng `modGRUBShell.efi` (Lệnh Copy-Paste & Hoàn Tác)](#6-huong-dan-modgrub)
7. [Checklist Kiểm Tra Sau Khi Boot (Linux & Windows) & Xử Lý Sự Cố Thực Tế](#7-troubleshooting)

---

<a id="1-thong-tin-varstore"></a>
## 1. Thông Tin VarStore & Cảnh Báo An Toàn Bắt Buộc

### ⚠️ Cảnh báo cực kỳ quan trọng: Mainboard có **2 biến NVRAM trùng tên `Setup`**

Qua phân tích trực tiếp khối `StdDefaults` trong `Super.ROM`, BIOS C9Z390-CGW tồn tại **2 biến NVRAM cùng mang tên `Setup`**:

| Biến NVRAM | GUID | Kích thước | Vai trò | Hành động |
| :--- | :--- | :---: | :--- | :--- |
| **`Setup`** *(chính)* | **`ec87d643-eba4-4bb5-a1e5-3f3e36b20da9`** | **`0x17C0` (6,080 byte)** | Toàn bộ cấu hình BIOS Setup (SA, PEG, PCI, CSM, PCH, CPU) | **CHỈ SỬA BIẾN NÀY** |
| `Setup` *(phụ)* | `80e1202e-2697-4264-9cc9-80762c3e5863` | `0x0008` (8 byte) | Biến cấu hình phụ nội bộ | **TUYỆT ĐỐI KHÔNG CHẠM** |

**Hệ quả khi thao tác công cụ:**
- Với **`RU.EFI`**: Khi nhấn `Alt+=` (`UEFI Variable`), bạn sẽ thấy **2 dòng tên `Setup`**. Bắt buộc chọn đúng dòng có **GUID `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9`** và kích thước **`17C0`** (6080 byte).
- Với **`modGRUBShell.efi`**: **BẮT BUỘC dùng lệnh `setup_var_3`** (tự động bỏ qua biến phụ 8 byte và chỉ thao tác trên biến chính `0x17C0`). **KHÔNG** dùng `setup_var` đời cũ vì có thể trỏ nhầm vào biến 8 byte.
- Với **`setup_var.efi`** (chạy trong UEFI Shell, từ `datasone/setup_var.efi`): có thể chỉ định tường minh theo tên hoặc GUID: `setup_var.efi Setup:0x136B=0x01` (nếu bị trùng tên thì dùng tham số `-g ec87d643-eba4-4bb5-a1e5-3f3e36b20da9`).

### Quy tắc an toàn trước khi làm
1. **Tắt Secure Boot trước:** Trong BIOS Setup (`Advanced → Secure Boot`), đặt `Attempt Secure Boot = Disabled` (`SecureBootSetup[0x00] = 0x00`, mặc định nhà sản xuất đã tắt) để boot được `RU.EFI` / `modGRUBShell.efi`.
2. **Định vị sẵn pad Clear CMOS (`JBT1`):** Trên C9Z390-CGW, `JBT1` là **2 pad hàn lộ đồng** gần pin CMOS CR2032. Nếu chỉnh sai dẫn đến không lên hình: tắt máy, **rút hẳn dây nguồn AC**, dùng đầu tua-vít kim loại chạm chập 2 pad `JBT1` khoảng **5–10 giây** (hoặc tháo pin CR2032 60 giây) để đưa toàn bộ NVRAM về `StdDefaults`.
3. **KHÔNG bấm `Load Optimized Defaults` (F3)** trong BIOS Setup sau khi mod, vì thao tác này sẽ ghi đè toàn bộ biến `Setup` về mặc định gốc (`Above 4G = 0`, `CSM = 1`, `ASPM = Auto`...). Chỉnh thứ tự boot rồi `Save & Exit` thì các offset ẩn đã mod **vẫn được giữ nguyên**.
4. **Cài hệ điều hành ở chế độ UEFI (GPT):** Vì bật `Above 4G Decoding` yêu cầu **tắt CSM hoàn toàn**, ổ Windows/Linux của bạn phải boot theo chuẩn **UEFI (phân vùng EFI/GPT)**, không thể boot ổ Legacy/MBR.
5. **Offset chỉ áp dụng cho BIOS `Rev 1.3 (06/03/2020)`:** Nếu sau này bạn flash phiên bản BIOS khác, các địa chỉ `VarOffset` có thể dịch chuyển — không dùng lại bảng này cho bản BIOS khác mà chưa trích xuất lại IFR.

---

<a id="2-so-do-khe-cam"></a>
## 2. Sơ Đồ Khe Cắm PCIe Vật Lý Trên C9Z390-CGW & Cách Cắm Tối Ưu

Tất cả tên khe cắm dưới đây khớp 100% với tên định danh trong BIOS IFR và sách hướng dẫn Supermicro C9Z390-CGW:

| Khe vật lý trên mainboard | Bộ điều khiển | Số lane khi cắm đơn / đa card | Offset Enable RP | Offset Max Speed | Offset ASPM | Offset OPROM |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: |
| **`CPU SLOT6 PCI-E 3.0 X16`** | CPU **PEG0** (`0:1:0`) | **x16** (đơn) → **x8** (khi cắm thêm SLOT3) | `0x09D0` | `0x09D4` | `0x09C8` | `0x175D` |
| **`CPU SLOT3 PCI-E 3.0 X8 (IN X16)`** | CPU **PEG1** (`0:1:1`) | **x8** (để trống SLOT1) → **x4** (nếu cắm SLOT1) | `0x09D1` | `0x09D5` | `0x09C9` | `0x175A` |
| `CPU SLOT1 PCI-E 3.0 X4` | CPU **PEG2** (`0:1:2`) | **x4** (chia 4 lane từ SLOT3 — **NÊN ĐỂ TRỐNG**) | `0x09D2` | `0x09D6` | `0x09CA` | `0x1758` |
| `PCH SLOT2 PCI-E 3.0 X1` | PCH RP19 | x1 qua chipset Z390 | — | — | `0x0CAE` | `0x1759` |
| `PCH SLOT4 PCI-E 3.0 X1` | PCH RP18 | x1 qua chipset Z390 | — | — | `0x0CAD` | `0x175B` |
| `PCH SLOT5 PCI-E 3.0 X1` | PCH RP5 | x1 qua chipset Z390 | — | — | `0x0CA0` | `0x175C` |

### Cách cắm card khuyến nghị cho **Tesla V100 SXM2 + RTX 2060 Super**

- **Kịch bản A (Khuyên dùng — ổn định nhất, dễ lên hình POST nhất):**
  - **`CPU SLOT6` (PEG0, x8):** Cắm **RTX 2060 Super** (card có cổng xuất hình, có UEFI GOP hoàn chỉnh → BIOS tự khởi tạo màn hình ngay ở khe PEG0).
  - **`CPU SLOT3` (PEG1, x8):** Cắm **Tesla V100 SXM2** (card tính toán headless không có cổng xuất hình, tắt OPROM riêng của khe này bằng `0x175A = 0x00` để BIOS bỏ qua tìm VBIOS/GOP trên V100).
  - **`CPU SLOT1` (PEG2):** **ĐỂ TRỐNG** để `SLOT6` và `SLOT3` giữ nguyên băng thông **PCIe 3.0 x8 / x8** nối thẳng CPU.
- **Kịch bản B (Nếu cơ khí/tản nhiệt bắt buộc cắm V100 ở `SLOT6` và 2060S ở `SLOT3`):**
  - Tắt OPROM khe V100 (`0x175D = 0x00`) và ép EFI OPROM cho khe 2060S (`0x175A = 0x02`).
  - Nếu BIOS vẫn treo hoặc không xuất hình từ `SLOT3` khi POST, bật thêm **iGPU** làm màn hình chính (`0x0A9A = 0x00`, `0x0AA0 = 0x01`) và cắm màn hình vào cổng HDMI/DP trên mainboard (cách này còn giải phóng toàn bộ 8 GB VRAM của 2060S + 16/32 GB VRAM của V100 cho AI/CUDA).

---

<a id="3-bay-gia-tri"></a>
## 3. 5 Bẫy Giá Trị Đảo Cực / Không Tuần Tự Cần Đặc Biệt Lưu Ý

Khi kiểm tra IFR của `Super.ROM`, có **5 nhóm offset có mã hóa ngược hoặc không theo thứ tự tự nhiên**. Tuyệt đối đối chiếu kỹ trước khi gõ:

| Offset | Tên tùy chọn | Bẫy dễ gõ nhầm | Mã hóa ĐÚNG trong `Super.ROM` |
| :---: | :--- | :--- | :--- |
| **`0x09E3`** | `PCIe Spread Spectrum Clocking` (CPU PEG) | Tưởng `0x00` là tắt | **`0x00` = Enabled (mặc định)**, **`0x01` = Disabled** |
| **`0x0C5D`** | `PCI Express Clock Gating` (PCH PCIe) | Tưởng `0x00` là tắt | **`0x00` = Enabled (mặc định)**, **`0x01` = Disabled** |
| **`0x1361`** | `Primary PEG` | Tưởng `0x01` là SLOT6 | `0x00` = Auto, **`0x03` = CPU SLOT6**, **`0x01` = CPU SLOT3**, `0x02` = CPU SLOT1 |
| **`0x13A0`** vs **`0x175D`/`0x175A`** | `Video` OpROM vs `CPU SLOT* OPROM` | Mã Legacy/UEFI đảo ngược nhau! | Tại `0x13A0`: **`0x01` = UEFI**, `0x02` = Legacy.<br>Tại `0x175D`/`0x175A`/`0x1758`: `0x01` = Legacy, **`0x02` = EFI**, **`0x00` = Disabled**! |
| **`0x13A2`** vs **`0x139D`** | `Boot Mode Select` vs `Boot option filter` | Mã UEFI khác nhau! | Tại `0x13A2`: `0x00` = LEGACY, **`0x01` = UEFI**, `0x02` = DUAL.<br>Tại `0x139D`: `0x00` = UEFI & Legacy, `0x01` = Legacy only, **`0x02` = UEFI only**. |

---

<a id="4-bang-dia-chi"></a>
## 4. Bảng Địa Chỉ Chi Tiết (VarOffset) Theo 6 Nhóm Chức Năng

> **Tất cả các offset dưới đây đều thuộc VarStore `Setup` (`ec87d643-eba4-4bb5-a1e5-3f3e36b20da9`, 6080 byte) và đều có kích thước `1 byte` (`8 bit`).**  
> Cột **UI BIOS** cho biết mục đó hiện sẵn trong menu BIOS hay **BỊ ẨN** (bắt buộc sửa qua `RU.EFI` / `modGRUBShell.efi`).  
> Cột **Mặc định** là giá trị thực tế trích xuất trực tiếp từ `StdDefaults` của `Super.ROM`.

---

<a id="nhom-1"></a>
### Nhóm 1 — BẮT BUỘC: Cấp Phát 64-bit MMIO / BAR Lớn Cho Tesla V100 (16GB / 32GB HBM2)

> **Tại sao cực kỳ quan trọng?** Tesla V100 SXM2 yêu cầu vùng **64-bit Prefetchable BAR1** khổng lồ (**16 GB** cho bản 16GB hoặc **32 GB** cho bản 32GB), cộng thêm BAR của RTX 2060 Super. Trên C9Z390-CGW tồn tại **2 công tắc Above 4G độc lập**: một ở AMI PCI Bus (`0x136B`, hiện trong UI) và một ở Intel System Agent RC (`0x0A6D`, **BỊ ẨN** trong BIOS!). Phải bật **CẢ HAI** để đảm bảo cả Host Bridge ACPI lẫn PCI Bus đều cấp phát 64-bit BAR trơn tru.

| Offset | Tên tùy chọn trong IFR | UI BIOS | Mặc định (`StdDefaults`) | Các giá trị hợp lệ | Khuyến nghị cho V100 + 2060S | Giải thích kỹ thuật |
| :---: | :--- | :---: | :---: | :--- | :---: | :--- |
| **`0x136B`** | `Above 4G Decoding` | Hiện (`PCIe/PCI/PnP`) | `0x00` (Disabled) | `0x00`=Disabled, `0x01`=Enabled | **`0x01`** (Enabled) | Công tắc chính của `PciBus` DXE cho phép map BAR 64-bit lên vùng địa chỉ >4GB. **Bắt buộc bật.** |
| **`0x0A6D`** | `Above 4GB MMIO BIOS Assignment` | **BỊ ẨN** (`Form 0x2743`) | `0x00` (Disabled) | `0x00`=Disabled, `0x01`=Enabled | **`0x01`** (Enabled) | Công tắc của Intel System Agent RC cấp cửa sổ MMIO >4GB ở tầng Host Bridge. **Bắt buộc bật kèm `0x136B`.** |
| **`0x0AA4`** | `Max TOLUD` | **BỊ ẨN** (`Form 0x2742`) | `0x00` (Dynamic) | `0x00`=Dynamic, `0x01`=1GB, `0x02`=1.25GB, `0x03`=1.5GB, `0x04`=1.75GB, `0x05`=2GB, `0x06`=2.25GB, `0x07`=2.5GB, `0x08`=2.75GB, `0x09`=3GB, `0x0A`=3.25GB, `0x0B`=3.5GB | Giữ **`0x00`** (Dynamic); nếu lỗi **Code 12 / Out of Resource** → thử **`0x07`** (2.5GB) hoặc **`0x05`** (2GB) | Đỉnh vùng RAM thấp dưới 4GB. Hạ TOLUD sẽ nới rộng vùng MMIO 32-bit dưới 4GB (hữu ích khi có nhiều thiết bị PCIe/NVMe + 2 GPU). |
| **`0x0B3E`** | `Memory Remap` | Hiện (`Memory`) | `0x01` (Enabled) | `0x00`=Disabled, `0x01`=Enabled | Giữ **`0x01`** (Enabled) | Remap RAM bị che bởi MMIO lên trên 4GB. Tuyệt đối không tắt. |
| `0x136C` | `SR-IOV Support` *(ẩn khỏi cả IFR, đã xác minh trong `PciBus` `+0xDB98`)* | **BỊ ẨN HOÀN TOÀN** | `0x00` (Disabled) | `0x00`=Disabled, `0x01`=Enabled | Giữ **`0x00`** *(chỉ bật `0x01` nếu dùng VF/SR-IOV)* | V100/2060S bare-metal không cần SR-IOV; để `0x00` tránh tốn thêm không gian bus/MMIO dự phòng. |
| `0x136D` | `BME DMA Mitigation` | **BỊ ẨN** | `0x00` (Disabled) | `0x00`=Disabled, `0x01`=Enabled | Giữ **`0x00`** (Disabled) | Giữ nguyên mặc định để tránh ảnh hưởng Bus Master Enable trên PCIe bridge. |
| `0x137F` | `Don't Reset VC-TC Mapping` | **BỊ ẨN** (`Form 0x280E`) | `0x00` (Disabled) | `0x00`=Disabled, `0x01`=Enabled | Giữ **`0x00`** (Disabled) | Chỉ giữ mặc định trừ khi debug Virtual Channel. |

---

<a id="nhom-2"></a>
### Nhóm 2 — BẮT BUỘC: Thuần UEFI (Tắt CSM) & Option ROM Theo Từng Khe

> **Tại sao cực kỳ quan trọng?** Trên AMI Aptio V Z390, bật `Above 4G Decoding` mà vẫn để `CSM Support = Enabled` và `Video = Legacy` là nguyên nhân hàng đầu gây **treo POST / đen màn hình / mất tác dụng cấp phát 64-bit BAR**. Hơn nữa, mặc định trong `Super.ROM`, **tất cả các khe CPU SLOT6/3/1 đều để `Legacy` (`0x01`)**! Với **Tesla V100 SXM2 (headless, không xuất hình)**, tắt OPROM của đúng khe cắm V100 giúp BIOS không cố tải VBIOS vào V100.

| Offset | Tên tùy chọn trong IFR | UI BIOS | Mặc định (`StdDefaults`) | Các giá trị hợp lệ | Khuyến nghị (Kịch bản A: 2060S ở SLOT6, V100 ở SLOT3) | Giải thích kỹ thuật |
| :---: | :--- | :---: | :---: | :--- | :---: | :--- |
| **`0x1397`** | `CSM Support` | Hiện (`Secure Boot`) | `0x01` (Enabled) | `0x00`=Disabled, `0x01`=Enabled | **`0x00`** (Disabled) | **Bắt buộc tắt CSM** để chạy thuần UEFI và cấp phát Above 4G không bị lỗi. |
| **`0x13A2`** | `Boot Mode Select` | Hiện (`Save & Exit`) | `0x02` (DUAL) | `0x00`=LEGACY, `0x01`=UEFI, `0x02`=DUAL | **`0x01`** (UEFI) | Đồng bộ boot thuần UEFI với `CSM Support = Disabled`. |
| **`0x139D`** | `Boot option filter` | **BỊ ẨN** (`Form 0x281A`) | `0x00` (UEFI & Legacy) | `0x00`=UEFI and Legacy, `0x01`=Legacy only, `0x02`=UEFI only | **`0x02`** (UEFI only) | Chặn nạp Legacy Option ROM dự phòng. |
| **`0x13A0`** | `Video` (Option ROM execution) | Hiện (`PCIe/PCI/PnP`) | `0x02` (Legacy) | `0x00`=Do not launch, `0x01`=UEFI, `0x02`=Legacy | **`0x01`** (UEFI) | Nạp UEFI GOP driver thay vì Legacy VBIOS (chú ý: **`0x01`=UEFI**, ngược với mã slot bên dưới!). |
| **`0x139F`** | `Storage Option ROM/UEFI Driver` | Hiện (`SATA & RST`) | `0x02` (Legacy) | `0x00`=Do not launch, `0x01`=UEFI, `0x02`=Legacy | **`0x01`** (UEFI) | Chuyển Storage OpROM sang UEFI cho đồng bộ thuần UEFI. |
| `0x13A1` | `Other PCI devices` | **BỊ ẨN** (`Form 0x281A`) | `0x01` (UEFI) | `0x00`=Do not launch, `0x01`=UEFI, `0x02`=Legacy | Giữ **`0x01`** (UEFI) | Đã mặc định UEFI. |
| **`0x175D`** | `CPU SLOT6 PCI-E 3.0 X16 OPROM` | Hiện (`PCIe/PCI/PnP`) | `0x01` (Legacy) | `0x00`=Disabled, `0x01`=Legacy, `0x02`=EFI | **`0x02`** (EFI) *(Kịch bản B nếu V100 ở SLOT6 → đặt **`0x00`**)* | Khe cắm **RTX 2060S** chọn `0x02` (EFI) để xuất hình UEFI GOP; khe cắm **V100** chọn `0x00` (Disabled). |
| **`0x175A`** | `CPU SLOT3 PCI-E 3.0 X8 (IN X16) OPROM` | Hiện (`PCIe/PCI/PnP`) | `0x01` (Legacy) | `0x00`=Disabled, `0x01`=Legacy, `0x02`=EFI | **`0x00`** (Disabled) *(Kịch bản B nếu 2060S ở SLOT3 → đặt **`0x02`**)* | Khe cắm **V100 SXM2**: đặt `0x00` để BIOS bỏ qua khởi tạo Option ROM trên card tính toán headless (OS & driver NVIDIA vẫn nhận đầy đủ 100%). |
| `0x1758` | `CPU SLOT1 PCI-E 3.0 X4 OPROM` | Hiện (`PCIe/PCI/PnP`) | `0x01` (Legacy) | `0x00`=Disabled, `0x01`=Legacy, `0x02`=EFI | **`0x00`** (Disabled) | Khe trống nên tắt OPROM để rút ngắn POST và không tốn tài nguyên. |
| **`0x000E`** | `Fast Boot` | Hiện (`Boot Feature`) | `0x00` (Disabled) | `0x00`=Disabled, `0x01`=Enabled | Giữ **`0x00`** (Disabled) | Không bật Fast Boot vì đôi khi bỏ qua bước enumerate lại V100 sau warm reboot. |
| `0x1275` | `VGA Support` *(Fast Boot)* | **BỊ ẨN** (`Form 0x271A`) | `0x01` (EFI Driver) | `0x00`=Auto, `0x01`=EFI Driver | Giữ **`0x01`** (EFI Driver) | Đảm bảo luôn nạp EFI VGA Driver khi khởi động. |
| `0x0002` | `Wait For "F1" If Error` | Hiện (`Boot Feature`) | `0x01` (Enabled) | `0x00`=Disabled, `0x01`=Enabled | Tùy chọn `0x00` nếu chạy máy chủ không màn hình | Tránh máy dừng ở màn hình chờ nhấn F1 khi boot remote/headless. |

---

<a id="nhom-3"></a>
### Nhóm 3 — QUAN TRỌNG: Card Xuất Hình Chính (`Primary Display`, `Internal Graphics`, `Primary PEG`)

| Offset | Tên tùy chọn trong IFR | UI BIOS | Mặc định (`StdDefaults`) | Các giá trị hợp lệ | Khuyến nghị | Giải thích kỹ thuật |
| :---: | :--- | :---: | :---: | :--- | :---: | :--- |
| **`0x0A9A`** | `Primary Display` | Hiện (`Graphics Config`) | `0x03` (Auto) | `0x00`=IGFX, `0x01`=PEG, `0x02`=PCI, `0x03`=Auto, `0x04`=SG | **`0x01`** (PEG — xuất hình bằng 2060S)<br>*hoặc* **`0x00`** (IGFX — xuất hình bằng iGPU) | Khóa rõ thiết bị xuất hình chính tránh BIOS đoán nhầm. Dùng `0x00` (IGFX) nếu CPU có iGPU và bạn muốn **100% VRAM của cả 2060S và V100** dành cho AI/CUDA (hoặc cứu tình huống đen màn hình). |
| **`0x0AA0`** | `Internal Graphics` | Hiện (`Graphics Config`) | `0x02` (Auto) | `0x00`=Disabled, `0x01`=Enabled, `0x02`=Auto | **`0x00`** (Disabled — nếu xuất hình bằng 2060S)<br>*hoặc* **`0x01`** (Enabled — nếu dùng iGPU) | Tắt iGPU (`0x00`) khi xuất hình bằng 2060S giúp **tiết kiệm 256MB+ vùng MMIO dưới 4GB** và tránh xung đột driver đồ họa. Bật `0x01` nếu dùng cổng màn hình trên mainboard. |
| **`0x1361`** | `Primary PEG` | **BỊ ẨN khi tắt CSM** (`Form 0x27FF`) | `0x00` (Auto) | `0x00`=Auto, **`0x03`=CPU SLOT6 (PEG0)**, **`0x01`=CPU SLOT3 (PEG1)**, `0x02`=CPU SLOT1 (PEG2) | **`0x03`** (Kịch bản A: 2060S ở SLOT6)<br>*hoặc* **`0x01`** (Kịch bản B: 2060S ở SLOT3) | Đã xác minh `NbPei` và `NbDxe` đều đọc offset này. Chỉ định thẳng khe nào chứa GPU xuất hình (**chú ý: SLOT6 = `0x03`, SLOT3 = `0x01`**). |
| `0x09B7` | `Aperture Size` *(iGPU)* | Hiện (`Graphics Config`) | `0x01` (256MB) | `0x00`=128MB, `0x01`=256MB, `0x03`=512MB, `0x07`=1024MB, `0x0F`=2048MB | Giữ **`0x01`** (hoặc `0x00` nếu dùng iGPU tối thiểu) | *Mẹo thú vị từ IFR:* Chọn `0x0F` (2048MB) cũng tự động kích hoạt `Above 4GB MMIO` trong Intel SA, nhưng ta đã bật trực tiếp `0x0A6D = 0x01` nên không cần lãng phí 2GB aperture cho iGPU. |
| `0x0A68` | `DVMT Pre-Allocated` | Hiện (`Graphics Config`) | `0x01` (32M) | `0x00`=0M, `0x01`=32M, `0x02`=64M... | Giữ **`0x01`** (32M) | Chỉ dùng khi bật iGPU. |
| `0x0A69` | `DVMT Total Gfx Mem` | Hiện (`Graphics Config`) | `0x02` (256M) | `0x01`=128M, `0x02`=256M, `0x03`=MAX | Giữ **`0x02`** (256M) | Chỉ dùng khi bật iGPU. |
| `0x0B46` | `Skip Scaning of External Gfx Card` | **BỊ ẨN** (`Form 0x2744`) | `0x00` (Disabled) | `0x00`=Disabled, `0x01`=Enabled | **PHẢI giữ `0x00`** (Disabled) | Nếu bật `0x01`, BIOS bỏ qua quét card rời trên PEG/PCH. |

---

<a id="nhom-4"></a>
### Nhóm 4 — QUAN TRỌNG CHO ADAPTER SXM2-TO-PCIE: CPU PEG Speed, Non-Compliance & Link Training

> **Tại sao cực kỳ quan trọng cho V100 SXM2?** V100 SXM2 gắn qua bo chuyển đổi **SXM2-to-PCIe** (thường đi thêm dây riser hoặc đường mạch dài) rất hay gặp 2 lỗi kinh điển: (1) BIOS không thấy card lúc bật nguồn do mạch nguồn phụ trên adapter khởi động chậm hơn xung `PERST#`, hoặc (2) vào OS chạy tải nặng bị `NVRM: Xid 79 (GPU has fallen off the bus)` / `PCIe Bus Error (WHEA)` do suy hao tín hiệu PCIe Gen3. Các offset ẩn dưới đây xử lý đúng 2 vấn đề này!

| Offset | Tên tùy chọn trong IFR | UI BIOS | Mặc định (`StdDefaults`) | Các giá trị hợp lệ | Khuyến nghị cho V100 SXM2 + 2060S | Giải thích kỹ thuật |
| :---: | :--- | :---: | :---: | :--- | :---: | :--- |
| **`0x1363`** | `Detect Non-Compliance Device` *(CPU PEG)* | **BỊ ẨN** (`Form 0x27FE`) | `0x00` (Disabled) | `0x00`=Disabled, `0x01`=Enabled | **`0x01`** (Enabled) | Đã xác minh `NbPei` và `NbDxe` đọc trực tiếp! Tăng độ dung thứ & thời gian chờ link training cho các thiết bị/adapter PCIe không chuẩn như bo **SXM2-to-PCIe**. |
| **`0x09D0`** | `CPU SLOT6 (PEG0) Enable Root Port` | Hiện (`PEG Port Config`) | `0x02` (Auto) | `0x00`=Disabled, `0x01`=Enabled, `0x02`=Auto | **`0x01`** (Enabled) | Ép mở cứng Root Port `PEG0`, tránh BIOS tắt cổng nếu card khởi động chậm. |
| **`0x09D1`** | `CPU SLOT3 (PEG1) Enable Root Port` | Hiện (`PEG Port Config`) | `0x02` (Auto) | `0x00`=Disabled, `0x01`=Enabled, `0x02`=Auto | **`0x01`** (Enabled) | Ép mở cứng Root Port `PEG1` (đặc biệt hữu ích cho **V100 SXM2** cắm ở SLOT3!). |
| `0x09D2` | `CPU SLOT1 (PEG2) Enable Root Port` | Hiện (`PEG Port Config`) | `0x02` (Auto) | `0x00`=Disabled, `0x01`=Enabled, `0x02`=Auto | Giữ `0x02` (Auto) *(hoặc `0x00` nếu để trống)* | Không cắm gì vào SLOT1 để SLOT3 giữ đủ 8 lane. |
| **`0x09D4`** | `CPU SLOT6 (PEG0) Max Link Speed` | Hiện (`PEG Port Config`) | `0x00` (Auto) | `0x00`=Auto, `0x01`=Gen1, `0x02`=Gen2, `0x03`=Gen3 | **`0x03`** (Gen3) *(hạ **`0x02`** Gen2 nếu V100 ở SLOT6 bị rớt bus/WHEA)* | Khóa tốc độ tránh thương lượng tốc độ thất bại. |
| **`0x09D5`** | `CPU SLOT3 (PEG1) Max Link Speed` | Hiện (`PEG Port Config`) | `0x00` (Auto) | `0x00`=Auto, `0x01`=Gen1, `0x02`=Gen2, `0x03`=Gen3 | **`0x03`** (Gen3) trước; **nếu V100 SXM2 không lên / lỗi WHEA / Xid 79 → ép `0x02` (Gen2)** | **Công cụ cứu cánh số 1 cho adapter SXM2-to-PCIe!** Nếu bo chuyển đổi suy hao tín hiệu ở Gen3 (8 GT/s), hạ xuống Gen2 (5 GT/s) thường làm V100 chạy ổn định 100% mà gần như không ảnh hưởng tốc độ inference/training trên VRAM HBM2. |
| `0x09D6` | `CPU SLOT1 (PEG2) Max Link Speed` | Hiện (`PEG Port Config`) | `0x00` (Auto) | `0x00`=Auto, `0x01`=Gen1, `0x02`=Gen2, `0x03`=Gen3 | Giữ `0x00` | Chỉ dùng nếu cắm thêm thiết bị ở SLOT1. |
| **`0x09DC`** | `PEG0 (SLOT6) Power Down Unused Lanes` | **BỊ ẨN** (`Form 0x274A`) | `0x01` (Auto) | `0x00`=Disabled, `0x01`=Auto | **`0x00`** (Disabled) | Ngăn BIOS ngắt nguồn các lane chưa kịp train xong khi dùng adapter SXM2 / riser. |
| **`0x09DD`** | `PEG1 (SLOT3) Power Down Unused Lanes` | **BỊ ẨN** (`Form 0x274A`) | `0x01` (Auto) | `0x00`=Disabled, `0x01`=Auto | **`0x00`** (Disabled) | Tương tự cho `CPU SLOT3` (khe V100 SXM2). |
| `0x09D8` | `PEG0 (SLOT6) Max Link Width` | **BỊ ẨN** (`Form 0x274A`) | `0x00` (Auto) | `0x00`=Auto, `0x01`=Force X1, `0x02`=Force X2, `0x03`=Force X4, `0x04`=Force X8 | Giữ **`0x00`** (Auto) | Main tự chia x8/x8 khi cắm đủ 2 khe; chỉ ép `0x04` (Force X8) nếu cần debug. |
| `0x09D9` | `PEG1 (SLOT3) Max Link Width` | **BỊ ẨN** (`Form 0x274A`) | `0x00` (Auto) | `0x00`=Auto, `0x01`=Force X1, `0x02`=Force X2, `0x03`=Force X4 | Giữ **`0x00`** (Auto) | **Không sửa** (nếu đặt khác 0 sẽ bóp SLOT3 xuống tối đa x4!). |
| `0x09F0` | `PEG0 (SLOT6) Max Payload Size` | **BỊ ẨN** (`Form 0x274A`) | `0xFF` (Auto) | `0xFF`=Auto, `0x00`=128B, `0x01`=256B | Giữ **`0xFF`** (Auto) *(thử `0x01` = 256B hoặc `0x00` = 128B khi debug)* | Z390 CPU hỗ trợ MPS 128B/256B; Auto tự thương lượng khớp cả 2 đầu. |
| `0x09F1` | `PEG1 (SLOT3) Max Payload Size` | **BỊ ẨN** (`Form 0x274A`) | `0xFF` (Auto) | `0xFF`=Auto, `0x00`=128B, `0x01`=256B | Giữ **`0xFF`** (Auto) | Tương tự cho `CPU SLOT3`. |
| `0x09EC` / `0x09ED` | `PEG0` / `PEG1 De-emphasis Control` | **BỊ ẨN** (`Form 0x274A`) | `0x01` (-3.5 dB) | `0x00`=-6 dB, `0x01`=-3.5 dB | Giữ `0x01` *(chỉ thử `0x00` nếu dùng riser dài bị lỗi tín hiệu Gen2/3)* | Tinh chỉnh độ suy hao tín hiệu vi sai PCIe trên mạch dài. |
| `0x09E8` / `0x09E9` | `PEG0` / `PEG1 Gen3 Eq Phase 2` | **BỊ ẨN** (`Form 0x274A`) | `0x02` (Auto) | `0x00`=Disabled, `0x01`=Enabled, `0x02`=Auto | Giữ `0x02` *(chỉ thử `0x00` khi debug Gen3 không train được)* | Cân bằng tín hiệu Gen3 giai đoạn 2. |
| `0x09E4` / `0x09E5` | `PEG0` / `PEG1 Gen3 Eq Phase 3 Method` | **BỊ ẨN** (`Form 0x274A`) | `0x00` (Auto) | `0x00`=Auto, `0x01`=Adaptive HW, `0x02`=Adaptive SW, `0x03`=Static, `0x04`=Disabled | Giữ `0x00` *(thử `0x03` Static hoặc `0x04` Disabled nếu Gen3 treo ở POST)* | Cân bằng tín hiệu Gen3 giai đoạn 3. |
| `0x0A39` | `Allow PERST# GPIO Usage` | **BỊ ẨN** (`Form 0x274A`) | `0x01` (Enabled) | `0x00`=Disabled, `0x01`=Enabled | Giữ `0x01` *(chỉ thử `0x00` nếu V100 mất kết nối sau reset SW EQ)* | Cho phép BIOS phát xung reset PERST# qua GPIO khi dò margin Gen3. |
| `0x0A4B` / `0x0A4C` | `PEG0` / `PEG1 Slot Power Limit Value` | **BỊ ẨN** (`Form 0x274A`) | `0x4B` (75 W) | `0x00`..`0xFF` (nhân Scale `0x0A47`/`0x0A48` = `0x00` tức 1.0x) | Giữ **`0x4B`** (75 W) | Đã đạt mức tối đa 75W theo chuẩn khe PCIe x16; V100 SXM2 lấy nguồn chính qua đầu nguồn rời trên adapter. |

---

<a id="nhom-5"></a>
### Nhóm 5 — KHUYẾN NGHỊ MẠNH: Tắt ASPM, D3Cold, Spread Spectrum & Clock Gating

> **Tại sao nên tắt hết nhóm tiết kiệm điện PCIe này?** Tesla V100 SXM2 được thiết kế cho máy chủ HGX/DGX (không hỗ trợ tốt các trạng thái ngủ sâu tiết kiệm điện máy bàn như `ASPM L0s/L1`, `D3Cold/RTD3`, `Clock Gating` hay `OBFF`). Bật các chế độ này rất dễ gây lỗi **rớt GPU khi idle hoặc khi vừa load model AI (`Xid 79`)**, tăng độ trễ DMA và gây giật trên GPU thứ cấp.

| Offset | Tên tùy chọn trong IFR | UI BIOS | Mặc định (`StdDefaults`) | Các giá trị hợp lệ | Khuyến nghị | Giải thích kỹ thuật |
| :---: | :--- | :---: | :---: | :--- | :---: | :--- |
| **`0x09C8`** | `PEG0 (SLOT6) ASPM` | **BỊ ẨN** (`Form 0x274A`) | `0x04` (Auto) | `0x00`=Disabled, `0x01`=L0s, `0x02`=L1, `0x03`=L0sL1, `0x04`=Auto | **`0x00`** (Disabled) | Tắt hoàn toàn trạng thái tiết kiệm điện link PCIe trên `CPU SLOT6`. |
| **`0x09C9`** | `PEG1 (SLOT3) ASPM` | **BỊ ẨN** (`Form 0x274A`) | `0x04` (Auto) | `0x00`=Disabled, `0x01`=L0s, `0x02`=L1, `0x03`=L0sL1, `0x04`=Auto | **`0x00`** (Disabled) | Tắt hoàn toàn ASPM trên `CPU SLOT3` (**cực quan trọng cho V100 SXM2**). |
| `0x09CA` | `PEG2 (SLOT1) ASPM` | **BỊ ẨN** (`Form 0x274A`) | `0x04` (Auto) | `0x00`=Disabled..`0x04`=Auto | **`0x00`** (Disabled) | Tắt đồng bộ trên cả PEG2. |
| `0x0A38` | `Program PCIe ASPM after OpROM` | **BỊ ẨN** (`Form 0x274A`) | `0x00` (Disabled) | `0x00`=Disabled, `0x01`=Enabled | Giữ **`0x00`** (Disabled) | Không cần lập trình lại ASPM sau OpROM. |
| **`0x0A96`** | `DMI Link ASPM Control` *(phía CPU/SA)* | **BỊ ẨN** (`Form 0x2745`) | `0x03` (L0sL1) | `0x00`=Disabled, `0x01`=L0s, `0x02`=L1, `0x03`=L0sL1 | **`0x00`** (Disabled) | Giữ kết nối CPU ↔ PCH luôn thức, ổn định DMA/I/O. |
| **`0x1083`** | `DMI Link ASPM Control` *(phía PCH)* | Hiện (`PCH-IO Config`) | `0x04` (Auto) | `0x00`=Disabled, `0x01`=L0s, `0x02`=L1, `0x03`=L0sL1, `0x04`=Auto | **`0x00`** (Disabled) | Đồng bộ tắt DMI ASPM ở phía PCH. |
| `0x001D` | `Native ASPM` *(ACPI)* | **BỊ ẨN** (`Form 0x2720`) | `0x00` (Disabled) | `0x00`=Disabled (BIOS controlled), `0x01`=Enabled (OS controlled), `0x02`=Auto | Giữ **`0x00`** (Disabled) | Giữ quyền kiểm soát ASPM ở BIOS để Windows/Linux không tự bật lại ASPM. |
| `0x001C` | `Native PCIE Enable` *(ACPI)* | **BỊ ẨN** (`Form 0x2720`) | `0x01` (Enabled) | `0x00`=Disabled, `0x01`=Enabled | Giữ **`0x01`** (Enabled) | Cho phép OS quản lý chuẩn PCIe Capability / AER. |
| **`0x09F4`** / **`0x09F5`** | `PEG0` / `PEG1 LTR` *(Latency Tolerance Reporting)* | **BỊ ẨN** (`Form 0x274A`) | `0x01` (Enabled) | `0x00`=Disabled, `0x01`=Enabled | **`0x00`** (Disabled) | Tắt cơ chế gom độ trễ để giữ phản hồi PCIe tối đa cho 2 GPU. |
| **`0x09F8`** / **`0x09F9`** | `PEG0` / `PEG1 OBFF` *(Optimized Buffer Flush/Fill)* | **BỊ ẨN** (`Form 0x274A`) | `0x01` (Enabled) | `0x00`=Disabled, `0x01`=Enabled | **`0x00`** (Disabled) | Tắt OBFF (cơ chế tiết kiệm năng lượng không cần thiết trên workstation đa GPU). |
| **`0x09E3`** | `PCIe Spread Spectrum Clocking` *(CPU PEG)* | **BỊ ẨN** (`Form 0x274A`) | `0x00` (Enabled) | **`0x00`=Enabled, `0x01`=Disabled** ⚠️ *(ĐẢO CỰC!)* | **`0x01`** (Disabled) | Tắt trải phổ xung clock PCIe trên PEG → đồng hồ 100 MHz sạch hơn, giảm jitter rõ rệt cho adapter SXM2! |
| **`0x0BAB`** | `PCIe PLL SSC` *(PCH)* | Hiện (`PCH-IO Config`) | `0xFF` (Auto) | `0xFF`=Auto, `0x00`=0.0%, `0x01`=0.1%..`0x14`=2.0% | **`0x00`** (0.0%) | Tắt Spread Spectrum phía PCH đồng bộ với `0x09E3`. |
| **`0x0C5D`** | `PCI Express Clock Gating` *(PCH)* | **BỊ ẨN** (`Form 0x275D`) | `0x00` (Enabled) | **`0x00`=Enabled, `0x01`=Disabled** ⚠️ *(ĐẢO CỰC!)* | **`0x01`** (Disabled) | Giữ xung nhịp PCIe cấp liên tục không ngắt nhịp khi idle. |
| **`0x043C`** | `ACPI D3Cold Support` *(RTD3)* | **BỊ ẨN** (`Form 0x277C`) | `0x01` (Enabled) | `0x00`=Disabled, `0x01`=Enabled | **`0x00`** (Disabled) | Ngăn OS đưa thiết bị PCIe phụ về trạng thái cắt nguồn D3Cold. |
| `0x1370` / `0x1371` | `PERR#` / `SERR# Generation` | **BỊ ẨN** (`Form 0x280E`) | `0x00` (Disabled) | `0x00`=Disabled, `0x01`=Enabled | Giữ **`0x00`** (Disabled) | Tránh sập NMI / reset cứng nếu adapter SXM2 phát sinh lỗi parity/system error nhẹ. |

---

<a id="nhom-6"></a>
### Nhóm 6 — TÙY CHỌN NÂNG CAO: Ảo Hóa (`VT-d` / VFIO), P2P, SGX, PCH Slots & Khóa BIOS

| Offset | Tên tùy chọn trong IFR | UI BIOS | Mặc định (`StdDefaults`) | Các giá trị hợp lệ | Khuyến nghị | Giải thích kỹ thuật |
| :---: | :--- | :---: | :---: | :--- | :---: | :--- |
| **`0x0A6C`** | `VT-d` *(Intel IOMMU)* | Hiện (`SA Config`) | `0x01` (Enabled) | `0x00`=Disabled, `0x01`=Enabled | **Proxmox / VFIO / WSL2:** Giữ **`0x01`**<br>**Bare-metal AI / CUDA:** Giữ `0x01` (Linux thêm `iommu=pt`), hoặc thử **`0x00`** nếu gặp lỗi DMA/P2P | Bắt buộc bật cho GPU Passthrough; trên bare-metal nếu thấy lỗi DMA remapping hoặc suy giảm băng thông PCIe có thể thử tắt. |
| `0x0783` | `Intel (VMX) Virtualization Technology` | Hiện (`CPU Config`) | `0x01` (Enabled) | `0x00`=Disabled, `0x01`=Enabled | Giữ **`0x01`** (Enabled) | Cần cho KVM/Proxmox/WSL2/Docker. |
| **`0x07AF`** | `SW Guard Extensions (SGX)` | Hiện (`CPU Config`) | `0x02` (SW Controlled) | `0x00`=Disabled, `0x01`=Enabled, `0x02`=Software Controlled | **`0x00`** (Disabled) | Ngăn SGX chiếm vùng nhớ PRMRR không cần thiết cho máy tính toán AI. |
| `0x0C60` | `Peer Memory Write Enable` | **BỊ ẨN** (`Form 0x275D`) | `0x00` (Disabled) | `0x00`=Disabled, `0x01`=Enabled | Tùy chọn **`0x01`** (Enabled) | Bật ghi bộ nhớ ngang hàng (Peer-to-Peer) trên tầng PCH PCIe. |
| `0x050F` | `MSI enabled` *(FADT)* | **BỊ ẨN** (`Form 0x2720`) | `0x01` (Enabled) | `0x00`=Disabled, `0x01`=Enabled | **PHẢI giữ `0x01`** (Enabled) | Driver NVIDIA bắt buộc MSI/MSI-X để hoạt động. |
| `0x0BA3` | `BIOS Lock` *(tham khảo mở khóa)* | **BỊ ẨN** (`Form 0x2767`) | `0x01` (Enabled) | `0x00`=Disabled, `0x01`=Enabled | Chỉ đổi `0x00` nếu muốn dump/flash BIOS mod bằng FPT | Mở khóa ghi vùng SPI BIOS. |
| `0x070D` | `CFG Lock` *(tham khảo mở khóa)* | **BỊ ẨN** (`Form 0x273D`) | `0x01` (Enabled) | `0x00`=Disabled, `0x01`=Enabled | Chỉ đổi `0x00` nếu cần mở khóa MSR `0xE2` (Hackintosh / undervolt) | Không ảnh hưởng trực tiếp đa GPU. |

#### Bảng phụ: Tắt ASPM & L1 Substates cho các khe PCH / M.2 *(chỉ cần nếu cắm riser ở khe PCH x1 hoặc muốn tắt sạch ASPM toàn hệ thống)*

| Khe cắm | Offset ASPM (`0x00`=Disabled, mặc định `0x04`=Auto) | Offset L1 Substates (`0x00`=Disabled, mặc định `0x02`=L1.1&L1.2) |
| :--- | :---: | :---: |
| `PCH SLOT5` (x1) | `0x0CA0` | `0x0E08` |
| `PCH SLOT4` (x1) | `0x0CAD` | `0x0E15` |
| `PCH SLOT2` (x1) | `0x0CAE` | `0x0E16` |
| `M.2-M1` (NVMe) | `0x0CA3` | `0x0E0B` |
| `M.2-M2` (NVMe) | `0x0CAF` | `0x0E17` |

---

<a id="5-huong-dan-ru-efi"></a>
## 5. Hướng Dẫn Chỉnh Sửa Chi Tiết Bằng `RU.EFI`

### Các bước thao tác chuẩn trong `RU.EFI`
1. Chép `RU.EFI` vào USB định dạng **FAT32** (có thể đặt tại `\EFI\BOOT\BOOTX64.EFI` hoặc gọi trực tiếp từ Built-in UEFI Shell bằng phím `F11`).
2. Khởi động vào `RU.EFI` → nhấn `Enter` qua màn hình giới thiệu.
3. Nhấn **`Alt + =`** để mở danh sách `UEFI Variable`.
4. Dùng mũi tên / `PgDn` tìm dòng **`Setup`**, **kiểm tra kỹ 2 thông số bên dưới màn hình:**
   - **GUID:** `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9`
   - **Size:** `17C0` (6,080 byte)  
   *(Bỏ qua biến `Setup` khác chỉ dài `0008` byte có GUID `80E1202E-...`!)*
5. Nhấn **`Enter`** để mở bảng hex 256 byte/trang:
   - **`Ctrl + PgDn`** / **`Ctrl + PgUp`**: Chuyển trang theo bước **`0x0100`** (trang `0000`, `0100`, ..., `0900`, `0A00`, ..., `1700`).
   - **Phím mũi tên**: Di chuyển đến đúng **Hàng (Row)** và **Cột (Col)** theo bảng tọa độ dưới đây.
   - **Gõ 2 ký tự hex mới** → nhấn **`Enter`** để xác nhận ô đó.
6. Sau khi chỉnh xong toàn bộ các ô cần thiết, nhấn **`Ctrl + W`** để **ghi (Write) vào NVRAM** (thấy thông báo lưu thành công không báo lỗi `Write protected` / `Error`).
7. Nhấn **`Alt + X`** để thoát `RU.EFI` (hoặc `Ctrl + Alt + Del` để reboot).

### Bảng Tra Nhanh Tọa Độ `RU.EFI` (Trang / Hàng / Cột) — Cấu Hình Chuẩn Kịch Bản A (2060S ở `SLOT6` + V100 ở `SLOT3`)

> Cách đọc tọa độ: Ví dụ Offset `0x136B` → chuyển sang trang **`1300`**, tìm hàng **`60`**, cột **`0B`**.

| Nhóm | Offset | Trang (`Ctrl+PgDn`) | Hàng (Row) | Cột (Col) | Tên tùy chọn | Mặc định (phải thấy) | Sửa thành | Ghi chú |
| :--- | :---: | :---: | :---: | :---: | :--- | :---: | :---: | :--- |
| **G1** | `0x043C` | `0400` | `30` | `0C` | ACPI D3Cold Support | `01` | **`00`** | Tắt RTD3/D3Cold |
| **G1** | `0x07AF` | `0700` | `A0` | `0F` | SW Guard Extensions (SGX) | `02` | **`00`** | Tắt SGX (giải phóng PRMRR) |
| **G2** | `0x09C8` | `0900` | `C0` | `08` | PEG0 (SLOT6) ASPM | `04` | **`00`** | Tắt ASPM SLOT6 |
| **G2** | `0x09C9` | `0900` | `C0` | `09` | PEG1 (SLOT3) ASPM | `04` | **`00`** | Tắt ASPM SLOT3 (V100) |
| **G2** | `0x09CA` | `0900` | `C0` | `0A` | PEG2 (SLOT1) ASPM | `04` | **`00`** | Tắt ASPM SLOT1 |
| **G2** | `0x09D0` | `0900` | `D0` | `00` | PEG0 (SLOT6) Enable Root Port | `02` | **`01`** | Ép mở SLOT6 |
| **G2** | `0x09D1` | `0900` | `D0` | `01` | PEG1 (SLOT3) Enable Root Port | `02` | **`01`** | Ép mở SLOT3 (V100) |
| **G2** | `0x09D4` | `0900` | `D0` | `04` | PEG0 (SLOT6) Max Link Speed | `00` | **`03`** | Gen3 (`02` nếu hạ Gen2) |
| **G2** | `0x09D5` | `0900` | `D0` | `05` | PEG1 (SLOT3) Max Link Speed | `00` | **`03`** | Gen3 (**đổi `02` nếu V100 lỗi Gen3!**) |
| **G2** | `0x09DC` | `0900` | `D0` | `0C` | PEG0 Power Down Unused Lanes | `01` | **`00`** | Không tắt lane dự phòng |
| **G2** | `0x09DD` | `0900` | `D0` | `0D` | PEG1 Power Down Unused Lanes | `01` | **`00`** | Không tắt lane dự phòng |
| **G2** | `0x09E3` | `0900` | `E0` | `03` | PCIe Spread Spectrum (PEG) | `00` | **`01`** | ⚠️ Đảo cực: **`01`=Disabled** |
| **G2** | `0x09F4` | `0900` | `F0` | `04` | PEG0 LTR | `01` | **`00`** | Tắt LTR SLOT6 |
| **G2** | `0x09F5` | `0900` | `F0` | `05` | PEG1 LTR | `01` | **`00`** | Tắt LTR SLOT3 |
| **G2** | `0x09F8` | `0900` | `F0` | `08` | PEG0 OBFF | `01` | **`00`** | Tắt OBFF SLOT6 |
| **G2** | `0x09F9` | `0900` | `F0` | `09` | PEG1 OBFF | `01` | **`00`** | Tắt OBFF SLOT3 |
| **G2** | `0x0A6C` | `0A00` | `60` | `0C` | VT-d (Intel IOMMU) | `01` | **`00`** | Tắt VT-d cho bare-metal (không chạy Proxmox/VFIO) |
| **BẮT BUỘC** | **`0x0A6D`** | `0A00` | `60` | `0D` | **Above 4GB MMIO BIOS Assignment** | `00` | **`01`** | **SA RC Above 4G (BỊ ẨN)** |
| **G2** | `0x0A96` | `0A00` | `90` | `06` | DMI Link ASPM (SA) | `03` | **`00`** | Tắt DMI ASPM phía SA |
| **G1** | **`0x0A9A`** | `0A00` | `90` | `0A` | Primary Display | `03` | **`01`** | `01`=PEG (`00`=IGFX nếu dùng iGPU) |
| **G1** | **`0x0AA0`** | `0A00` | `A0` | `00` | Internal Graphics | `02` | **`00`** | `00`=Disabled (`01`=Enabled nếu dùng iGPU) |
| **Debug** | `0x0AA4` | `0A00` | `A0` | `04` | Max TOLUD | `00` | **`00`** | Giữ `00`; nếu Code 12 → **`07`** (2.5G) / **`05`** (2G) |
| **G2** | `0x0BAB` | `0B00` | `A0` | `0B` | PCIe PLL SSC (PCH) | `FF` | **`00`** | `00`=0.0% (Tắt SSC) |
| **G2** | `0x0C5D` | `0C00` | `50` | `0D` | PCI Express Clock Gating | `00` | **`01`** | ⚠️ Đảo cực: **`01`=Disabled** |
| **G2** | `0x1083` | `1000` | `80` | `03` | DMI Link ASPM (PCH) | `04` | **`00`** | Tắt DMI ASPM phía PCH |
| **G1** | `0x1361` | `1300` | `60` | `01` | Primary PEG | `00` | **`03`** | `03`=SLOT6 (`01`=SLOT3 nếu Kịch bản B) |
| **G2** | **`0x1363`** | `1300` | `60` | `03` | **Detect Non-Compliance Device** | `00` | **`01`** | **Cực tốt cho adapter SXM2!** |
| **BẮT BUỘC** | **`0x136B`** | `1300` | `60` | `0B` | **Above 4G Decoding** | `00` | **`01`** | **AMI PCI Bus Above 4G** |
| **BẮT BUỘC** | **`0x1397`** | `1300` | `90` | `07` | **CSM Support** | `01` | **`00`** | **Tắt CSM (Pure UEFI)** |
| **BẮT BUỘC** | **`0x139D`** | `1300` | `90` | `0D` | Boot option filter | `00` | **`02`** | `02`=UEFI only |
| **BẮT BUỘC** | `0x139F` | `1300` | `90` | `0F` | Storage Option ROM | `02` | **`01`** | `01`=UEFI |
| **BẮT BUỘC** | **`0x13A0`** | `1300` | `A0` | `00` | **Video Option ROM** | `02` | **`01`** | `01`=UEFI |
| **BẮT BUỘC** | **`0x13A2`** | `1300` | `A0` | `02` | **Boot Mode Select** | `02` | **`01`** | `01`=UEFI |
| **BẮT BUỘC** | `0x1758` | `1700` | `50` | `08` | CPU SLOT1 OPROM | `01` | **`00`** | Tắt OPROM khe trống |
| **BẮT BUỘC** | **`0x175A`** | `1700` | `50` | `0A` | **CPU SLOT3 OPROM (V100)** | `01` | **`00`** | `00`=Disabled *(Kịch bản B → `02`)* |
| **BẮT BUỘC** | **`0x175D`** | `1700` | `50` | `0D` | **CPU SLOT6 OPROM (2060S)** | `01` | **`02`** | `02`=EFI *(Kịch bản B → `00`)* |

---

<a id="6-huong-dan-modgrub"></a>
## 6. Hướng Dẫn Chỉnh Sửa Chi Tiết Bằng `modGRUBShell.efi`

> **Lưu ý:** Luôn sử dụng **`setup_var_3`** (tự bỏ qua biến phụ 8 byte và chỉ đọc/ghi vào biến chính `Setup` `0x17C0` GUID `ec87d643-eba4-4bb5-a1e5-3f3e36b20da9`).  
> Khi chạy lần đầu, nếu màn hình in `Too small variable detected, ignoring.` rồi tìm tới `var guid: ec87d643-eba4-4bb5 - a1-e5-3f-3e-36-b2-0d-a9` là **HOÀN TOÀN CHÍNH XÁC**.

### Bước 0 — Đọc kiểm chứng đúng biến `Setup` trước khi ghi (chỉ đọc)

```text
setup_var_3 0x136B
setup_var_3 0x0A6D
setup_var_3 0x1397
setup_var_3 0x13A0
setup_var_3 0x13A2
setup_var_3 0x175D
setup_var_3 0x175A
setup_var_3 0x1363
```

**Giá trị mặc định gốc (nếu chưa từng chỉnh trong BIOS) phải khớp:**
- `0x136B` → `0x00` (`Above 4G Decoding` = Disabled)
- `0x0A6D` → `0x00` (`Above 4GB MMIO BIOS Assignment` = Disabled)
- `0x1397` → `0x01` (`CSM Support` = Enabled)
- `0x13A0` → `0x02` (`Video` OpROM = Legacy)
- `0x13A2` → `0x02` (`Boot Mode Select` = DUAL)
- `0x175D` → `0x01` (`CPU SLOT6 OPROM` = Legacy)
- `0x175A` → `0x01` (`CPU SLOT3 OPROM` = Legacy)
- `0x1363` → `0x00` (`Detect Non-Compliance Device` = Disabled)

---

### Giai đoạn 1 (BẮT BUỘC) — Bật Above 4G Kép + Thuần UEFI + Cấu Hình OPROM & Display

#### Áp dụng cho **Kịch bản A (Khuyên dùng: RTX 2060S ở `SLOT6`, V100 SXM2 ở `SLOT3`)**:

```text
# 1. Bat Above 4G kep (AMI PCI Bus + Intel SA RC) & dam bao Memory Remap
setup_var_3 0x136B 0x01
setup_var_3 0x0A6D 0x01
setup_var_3 0x0B3E 0x01

# 2. Tat CSM & chuyen thuan UEFI
setup_var_3 0x1397 0x00
setup_var_3 0x13A2 0x01
setup_var_3 0x139D 0x02
setup_var_3 0x13A0 0x01
setup_var_3 0x139F 0x01
setup_var_3 0x000E 0x00

# 3. OPROM tung khe: SLOT6 (2060S)=EFI (0x02), SLOT3 (V100)=Disabled (0x00), SLOT1=Disabled
setup_var_3 0x175D 0x02
setup_var_3 0x175A 0x00
setup_var_3 0x1758 0x00

# 4. Card xuat hinh chinh: PEG (2060S o SLOT6), tat iGPU tiet kiem MMIO duoi 4G
setup_var_3 0x0A9A 0x01
setup_var_3 0x0AA0 0x00
setup_var_3 0x1361 0x03
```

#### Nếu dùng **Kịch bản B (V100 SXM2 ở `SLOT6`, RTX 2060S ở `SLOT3`)**, chỉ thay 4 dòng cuối của bước 3 & 4 thành:

```text
# SLOT6 (V100)=Disabled (0x00), SLOT3 (2060S)=EFI (0x02), Primary PEG = SLOT3 (0x01)
setup_var_3 0x175D 0x00
setup_var_3 0x175A 0x02
setup_var_3 0x1361 0x01
```

#### Nếu muốn **xuất hình bằng iGPU trên mainboard** *(giải phóng 100% VRAM cả 2060S lẫn V100 cho AI/CUDA, hoặc cứu lỗi đen màn hình)*, thay bước 4 thành:

```text
setup_var_3 0x0A9A 0x00
setup_var_3 0x0AA0 0x01
```

---

### Giai đoạn 2 (KHUYẾN NGHỊ MẠNH) — Ổn Định Adapter SXM2-to-PCIe & Tắt Toàn Bộ Tiết Kiệm Điện PCIe

```text
# 1. Ho tro adapter SXM2-to-PCIe & ep mo cung Root Port PEG0/PEG1
setup_var_3 0x1363 0x01
setup_var_3 0x09D0 0x01
setup_var_3 0x09D1 0x01
setup_var_3 0x09DC 0x00
setup_var_3 0x09DD 0x00

# 2. Khoa toc do PCIe Gen3 (neu V100 bi WHEA/Xid 79, doi khe V100 thanh 0x02 = Gen2)
setup_var_3 0x09D4 0x03
setup_var_3 0x09D5 0x03

# 3. Tat ASPM, LTR, OBFF tren PEG & DMI
setup_var_3 0x09C8 0x00
setup_var_3 0x09C9 0x00
setup_var_3 0x09CA 0x00
setup_var_3 0x09F4 0x00
setup_var_3 0x09F5 0x00
setup_var_3 0x09F8 0x00
setup_var_3 0x09F9 0x00
setup_var_3 0x0A96 0x00
setup_var_3 0x1083 0x00

# 4. Tat Spread Spectrum (CHU Y DAO CUC 0x09E3=0x01), Clock Gating (DAO CUC 0x0C5D=0x01), D3Cold, SGX & VT-d
setup_var_3 0x09E3 0x01
setup_var_3 0x0BAB 0x00
setup_var_3 0x0C5D 0x01
setup_var_3 0x043C 0x00
setup_var_3 0x07AF 0x00
setup_var_3 0x0A6C 0x00
```

Xong xuôi gõ:
```text
reboot
```

---

### Giai đoạn 3 (TÙY CHỌN TROUBLESHOOTING) — Chỉ Dùng Khi Gặp Sự Cố Cụ Thể

```text
# Tinh huong 1: V100 SXM2 (o SLOT3) khong nhan / loi WHEA / Xid 79 -> Ha PEG1 xuong PCIe Gen2
setup_var_3 0x09D5 0x02

# (Neu V100 cam o SLOT6 thi ha PEG0 xuong Gen2:)
# setup_var_3 0x09D4 0x02

# Tinh huong 2: Van bi Code 12 (Windows) / PCI Out of Resource / BAR khong du vung MMIO duoi 4G
# -> Thu Max TOLUD = 2.5 GB (0x07), neu chua du thu 2.0 GB (0x05)
setup_var_3 0x0AA4 0x07
# setup_var_3 0x0AA4 0x05

# Tinh huong 3: Bare-metal Linux/Windows bi cham DMA hoac xung dot IOMMU -> Tat VT-d
# (KHONG tat neu dung Proxmox / VFIO Passthrough!)
# setup_var_3 0x0A6C 0x00

# Tinh huong 4: Bat Peer Memory Write (tuy chon)
# setup_var_3 0x0C60 0x01
```

---

### Chạy hàng loạt 1 lệnh bằng bộ file `.cfg` đã tạo sẵn trong `grub_scripts/`

Tôi đã xuất sẵn bộ 8 file chuẩn **ASCII + Unix LF (`\n`)** trong thư mục `grub_scripts/`:

**Nhóm Kịch bản A — Xuất hình qua RTX 2060S (`SLOT6`) + V100 (`SLOT3`), tắt iGPU:**
- `grub_scripts/z390_multigpu_mod.cfg` — Áp dụng **toàn bộ Giai đoạn 1 + Giai đoạn 2** (38 offset: Above 4G kép, thuần UEFI/tắt CSM, SLOT6=2060S EFI, SLOT3=V100 Disabled, Primary Display=PEG, tắt iGPU, bật Detect Non-Compliance, mở cứng PEG0/PEG1, khóa Gen3, tắt toàn bộ ASPM/LTR/OBFF/SSC/Clock Gating/D3Cold/SGX và **tắt VT-d `0x0A6C=0x00`**). Không tự reboot để bạn xem log trước.
- `grub_scripts/z390_multigpu_test.cfg` — Tự bật `set pager=1` dừng từng trang (`--MORE--`, nhấn `Space`/`Enter` để lật) đọc kiểm tra lại toàn bộ offset kèm giá trị mong đợi.

**Nhóm Kịch bản B — Xuất hình qua Intel iGPU (mainboard) + chạy thuần V100 (tháo 2060S):**
- `grub_scripts/z390_igpu_v100_mod.cfg` — Bản đầy đủ 39 offset cho chế độ **iGPU Display (`0x0A9A=0x00`, `0x0AA0=0x01`, `0x0B46=0x00`) + V100** (tắt OPROM cả `SLOT6`/`SLOT3`/`SLOT1`, dùng được khi cắm V100 ở **SLOT6 x16** lẫn **SLOT3 x8**).
- `grub_scripts/z390_igpu_v100_test.cfg` — Đọc kiểm tra lại toàn bộ 40 offset của chế độ iGPU + V100.
- `grub_scripts/z390_switch_to_igpu.cfg` — Chuyển nhanh 7 lệnh từ chế độ 2060S sang xuất hình qua **iGPU** (giữ nguyên toàn bộ Above 4G/UEFI/PEG/ASPM/VT-d đã mod).
- `grub_scripts/z390_switch_to_2060s.cfg` — Chuyển nhanh 6 lệnh ngược lại sang xuất hình qua **RTX 2060S (`SLOT6`)** và tắt iGPU.

**Nhóm Troubleshooting & Hoàn tác:**
- `grub_scripts/z390_multigpu_fix.cfg` — Các tinh chỉnh xử lý sự cố (đang comment `#` sẵn: hạ SLOT3 `0x09D5=0x02` hoặc SLOT6 `0x09D4=0x02` về Gen2, hạ `Max TOLUD` về 2.5GB/2GB, chỉnh De-emphasis/Static Eq cho riser dài, bật lại VT-d nếu sau này cần, bật Peer Memory Write, hoặc bật lại iGPU khẩn cấp).
- `grub_scripts/z390_multigpu_revert.cfg` — Hoàn tác toàn bộ 42 offset về đúng mặc định gốc `StdDefaults` trong `Super.ROM` mà không cần Clear CMOS `JBT1`.

---

### Hướng dẫn tìm đúng phân vùng USB trong `modGRUBShell.efi` (cho máy cắm nhiều ổ NVMe/SATA)

*(Các lệnh `search -f`, `search -l`, `ls -lh`, `set pager=1`, `source`, `halt`, `reboot` đều đã được xác nhận có sẵn trong `modGRUBShell.efi`.)*

> **Chuẩn bị trước trên Windows:** Format USB ở định dạng **FAT32** (MBR hay GPT đều được — **không dùng exFAT** vì GRUB không đọc được), đặt nhãn ổ USB ngắn dễ nhớ (ví dụ **`BIOSUSB`**), và copy các file `.cfg` trực tiếp vào **thư mục gốc USB** (`X:\z390_*.cfg`).

#### Cách 1 — Nhanh nhất: Kiểm tra ngay `$root` hiện tại (nhiều máy tự trỏ sẵn vào USB vừa boot)
```text
echo $root
ls /
```
Nếu `ls /` hiện ngay các file `z390_*.cfg` thì bạn chạy thẳng `source /ten_file.cfg` luôn, không cần tìm nữa.

#### Cách 2 — Tự động tìm xuyên qua mọi ổ cứng bằng `search` (khuyên dùng khi cắm nhiều ổ)
- **Tìm theo tên file `.cfg`:**
  ```text
  search -f /z390_multigpu_mod.cfg --set=root
  echo $root
  ls /
  ```
  *(Đổi `/z390_multigpu_mod.cfg` thành đúng file bạn muốn chạy, ví dụ `/z390_switch_to_igpu.cfg`. Nếu bạn để file trong thư mục con `grub_scripts` thì phải gõ đủ `/grub_scripts/z390_switch_to_igpu.cfg`.)*
- **Hoặc tìm theo nhãn (Label) của USB** *(nếu bạn đã đặt tên ổ USB trên Windows là `BIOSUSB`)*:
  ```text
  search -l BIOSUSB --set=root
  echo $root
  ls /
  ```

#### Cách 3 — Dò thủ công bằng `ls -lh` (khi cắm 4–10 ổ NVMe/SSD/HDD)
1. Bật phân trang trước để danh sách ổ không bị trôi quá màn hình, rồi liệt kê chi tiết toàn bộ phân vùng:
   ```text
   set pager=1
   ls -lh
   ```
   *(Nhấn `Space` hoặc `Enter` để lật trang khi thấy `--MORE--`, nhấn `q` để thoát sớm.)*
2. Nhận diện đúng phân vùng USB dựa trên **3 dấu hiệu**:
   - **Filesystem:** `fat` *(ổ Windows là `ntfs`, Linux là `ext2`)*.
   - **Total size:** khớp dung lượng USB (ví dụ `14 GiB`, `29 GiB`, `58 GiB`) — **tránh nhầm** với phân vùng EFI System của ổ Windows (cũng là `fat` nhưng chỉ `100 MiB`–`500 MiB`).
   - **Label:** khớp nhãn ổ USB của bạn (ví dụ `Label "BIOSUSB"`).
3. Kiểm tra đúng nội dung phân vùng đó **(lưu ý BẮT BUỘC có dấu `/` ở cuối, và có thể bấm `Tab` để tự điền tên file)**:
   ```text
   ls (hd3,msdos1)/
   ```
   *(Thay `(hd3,msdos1)` bằng đúng tên phân vùng bạn thấy ở bước 2, ví dụ `(hd4,gpt1)`.)*
4. Gán `$root` và chạy script:
   ```text
   set root=(hd3,msdos1)
   source /z390_multigpu_mod.cfg
   source /z390_multigpu_test.cfg
   ```
   *(Hoặc chạy thẳng không cần `set root`: `source (hd3,msdos1)/z390_multigpu_mod.cfg`.)*
5. Cuối cùng gõ **`reboot`** (để khởi động lại ngay) hoặc **`halt`** (để tắt hẳn máy tháo/lắp card trước khi bật lại).

> **Các lỗi hay gặp khi tìm USB trong GRUB:**
> - Gõ `ls (hd3,msdos1)` **thiếu dấu `/` ở cuối** → GRUB chỉ hiện thông tin phân vùng, không hiện danh sách file. Phải gõ **`ls (hd3,msdos1)/`**.
> - Để file trong thư mục con `grub_scripts/` nhưng lại gõ `search -f /z390_...` → báo `no such device`. Phải gõ đúng đường dẫn tương đối từ gốc USB.
> - Lưu file `.cfg` bằng định dạng CRLF trên Windows → GRUB báo lỗi cú pháp. Khi tự sửa `fix.cfg`, luôn giữ **Unix LF (`\n`)**.

---

### Bộ Lệnh Hoàn Tác Về Mặc Định Gốc `StdDefaults` (Không Cần Clear CMOS)

```text
setup_var_3 0x136B 0x00
setup_var_3 0x0A6D 0x00
setup_var_3 0x0AA4 0x00
setup_var_3 0x1397 0x01
setup_var_3 0x13A2 0x02
setup_var_3 0x139D 0x00
setup_var_3 0x13A0 0x02
setup_var_3 0x139F 0x02
setup_var_3 0x175D 0x01
setup_var_3 0x175A 0x01
setup_var_3 0x1758 0x01
setup_var_3 0x0A9A 0x03
setup_var_3 0x0AA0 0x02
setup_var_3 0x1361 0x00
setup_var_3 0x1363 0x00
setup_var_3 0x09D0 0x02
setup_var_3 0x09D1 0x02
setup_var_3 0x09D4 0x00
setup_var_3 0x09D5 0x00
setup_var_3 0x09DC 0x01
setup_var_3 0x09DD 0x01
setup_var_3 0x09C8 0x04
setup_var_3 0x09C9 0x04
setup_var_3 0x09CA 0x04
setup_var_3 0x09F4 0x01
setup_var_3 0x09F5 0x01
setup_var_3 0x09F8 0x01
setup_var_3 0x09F9 0x01
setup_var_3 0x0A96 0x03
setup_var_3 0x1083 0x04
setup_var_3 0x09E3 0x00
setup_var_3 0x0BAB 0xFF
setup_var_3 0x0C5D 0x00
setup_var_3 0x043C 0x01
setup_var_3 0x07AF 0x02
setup_var_3 0x0A6C 0x01
setup_var_3 0x0C60 0x00
reboot
```

---

<a id="7-troubleshooting"></a>
## 7. Checklist Kiểm Tra Sau Khi Boot (Linux & Windows) & Xử Lý Sự Cố Thực Tế

### 1. Kiểm tra trên Linux (Ubuntu / Debian / Proxmox)
```bash
# 1. Xac nhan ca 2 GPU duoc nhan va cap du BAR 64-bit (V100 phai thay Region 1: 16G hoac 32G 64-bit prefetchable)
lspci -nnvv -d 10de: | grep -E "NVIDIA|LnkSta:|Region [0-3]:"

# 2. Kiem tra loi cap phat BAR / PCIe AER / Xid trong kernel log
dmesg | grep -iE "BAR |nvidia|NVRM|Xid|AER|PCIe"

# 3. Kiem tra trang thai GPU & toc do PCIe thuc te
nvidia-smi
nvidia-smi topo -m
```
- **Tham số GRUB Linux khuyên dùng** (`/etc/default/grub` → `GRUB_CMDLINE_LINUX_DEFAULT`, sau đó chạy `sudo update-grub`):
  - Bare-metal AI: `pcie_aspm=off pci=realloc` (thêm `iommu=pt` nếu giữ `VT-d = Enabled`).
  - Proxmox / VFIO Passthrough: `intel_iommu=on iommu=pt pcie_aspm=off`.
- **Kiểm tra `LnkSta:`** của V100: phải đạt `Speed 8GT/s, Width x8` (nếu chạy Gen3) hoặc `Speed 5GT/s, Width x8` (nếu đã ép Gen2). Nếu chỉ hiện `Width x1` / `x4` → kiểm tra lại chân cắm adapter SXM2 hoặc khe `SLOT1` có đang cắm gì không.

### 2. Kiểm tra trên Windows 10 / 11
- **Lỗi `Code 12` (This device cannot find enough free resources):** Kiểm tra lại bạn đã bật **CẢ HAI** `0x136B = 0x01` và `0x0A6D = 0x01` chưa, đã tắt CSM (`0x1397 = 0x00`) chưa, và thử hạ `Max TOLUD` (`0x0AA4`) về `0x07` (2.5 GB) hoặc `0x05` (2 GB).
- **Driver chung cho V100 (Volta) + RTX 2060 Super (Turing):** Cả Volta và Turing đều chạy tốt trên cùng một bộ **NVIDIA Data Center / Game Ready / Studio Driver nhánh R535 / R550 / R560** (không cần cài driver khác nhau). Nên bật **TCC mode** riêng cho Tesla V100 để tránh Windows WDDM timeout/TDR:
  ```powershell
  nvidia-smi -i <ID_cua_V100> -dm 1
  ```
  *(Rồi khởi động lại máy; để RTX 2060 Super ở WDDM mode `-dm 0` để xuất hình).*

### 3. Lưu ý phần cứng sống còn cho **Tesla V100 SXM2** (rất hay bị nhầm thành lỗi BIOS!)
1. **Đầu cấp nguồn trên adapter SXM2-to-PCIe:** Nhiều bo chuyển đổi SXM2 dùng **đầu nguồn CPU EPS 8-pin** (khác cực tính hoàn toàn với đầu **PCIe 8-pin VGA**!). Bắt buộc kiểm tra kỹ ký hiệu in trên PCB adapter trước khi cắm dây PSU; cắm nhầm gây ngắn mạch bảo vệ PSU hoặc cháy bo!
2. **Làm mát chủ động:** V100 SXM2 có TDP **250W–300W** và nguyên bản dùng tản nhiệt thụ động trong server 1U/2U. Nếu tản nhiệt không đủ (nhiệt độ GPU vượt ~85–90°C), V100 sẽ tự ngắt cứng khỏi bus PCIe gây lỗi **`Xid 79`** dù cấu hình BIOS đã hoàn toàn chuẩn.
3. **Nguồn công suất thực (PSU):** Tổng tải đỉnh V100 SXM2 (300W) + RTX 2060S (175W) + CPU Intel Z390 (125–200W) yêu cầu PSU chất lượng từ **850W–1000W trở lên**, kéo **dây nguồn riêng biệt** từ PSU cho từng đầu cấp nguồn của V100 và 2060S (không daisy-chain chung 1 dây).
