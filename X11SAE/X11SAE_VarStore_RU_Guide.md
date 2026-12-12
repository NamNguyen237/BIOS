# Supermicro X11SAE — Danh Sách Toàn Bộ VarStore & Tùy Chọn Mod BIOS (NVRAM / RU.efi)

> **Nguồn giải mã:** `Setup IFR.txt` (Form Set: `Setup`, GUID: `7B59104A-C00D-4158-87FF-F04D6396A915`)  
> **Thống kê tổng quát:** **68 VarStore** · **3,156 tùy chọn/biến** (**2,943** tùy chọn có tên + **213** biến nội bộ không tên) · **204 Form** (60 hiển thị, **144 menu/form bị ẩn**).

## Hướng Dẫn Nhanh Sử Dụng Với `RU.efi`

1. **Mở biến NVRAM trong `RU.efi`:** Nhấn `Alt` + `=` (UEFI Variable) → tìm đúng **Tên VarStore** (quan trọng nhất là **`Setup`**) và đối chiếu đúng **GUID** + **Kích thước (Size)** trong bảng Mục 1.
2. **Định vị byte theo cột `RU.efi (Pg / Row / Col)`:**
   - Mỗi trang hex trong `RU.efi` hiển thị `0x100` (256) byte, đánh số hàng `00..F0` và cột `00..0F`.
   - Định dạng `Pg / Row / Col` dùng **hệ Hex** giống hệt giao diện `RU.efi` — ví dụ Offset `0x1030` → **`10 / 30 / 00`**: nhấn `Ctrl+PgDn` tới trang `10` (base `1000`, tức trang thứ 16 thập phân), dòng `30`, cột `00`.
3. **Chú ý thứ tự byte Little-Endian (khi `Size` > 1 byte):**
   - Giá trị `2B (LE)`, `4B (LE)`, `8B (LE)` lưu **byte thấp trước, byte cao sau**. Ví dụ ghi `0x012C` (300) vào trường 2 byte thì nhập `2C` ở Offset `N` và `01` ở Offset `N+1`.
   - `Checkbox`: `0x00` = Tắt (Unchecked), `0x01` = Bật (Checked).
   - `String` / `Password`: lưu mã **UTF-16LE** (2 byte/ký tự + `00 00` kết thúc).
4. **Lưu thay đổi:** Nhấn `Ctrl` + `W` trong `RU.efi` để ghi vào NVRAM, sau đó `Alt` + `Q` thoát và khởi động lại.
5. **Lưu ý biến NVRAM vs biến Volatile / Read-Only:**
   - Các VarStore nhóm **NVRAM** (`Setup`, `AMITSESetup`, `CpuSmm`, `MeSetupStorage`, `IccAdvancedSetupDataVar`, `NetworkStackVar`, `SecureBootSetup`, `UsbSupport`, `Timeout`, `PNP0501_*_NV`, `NewOptionPolicy`) lưu bền vững trong NVRAM để mod.
   - Các VarStore nhóm **Volatile / Nội bộ / Read-Only** (`SetupVolatileData`, `SetupCpuFeatures`, `CpuSetupVolatileData`, `*_VV`, `SecureBoot`, `SetupMode`, `UsbMassDevValid`...) chỉ để BIOS kiểm tra điều kiện lúc chạy hoặc bị ghi đè khi reboot — không nên sửa nhầm.

## 1. Bảng Tổng Hợp Toàn Bộ 68 VarStore

| VarStoreId | Tên VarStore (`RU.efi`) | GUID | Size (Hex / Bytes) | Tùy chọn (Có tên / Nội bộ) | Phân loại | Ghi chú |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x01` | [`Setup`](#vs-0x01) | `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` | `0x1149` (4425B) | **2908** (2867 / 41) | NVRAM (Chính) | Biến cấu hình BIOS chính — hầu hết các tùy chọn mod nằm ở đây |
| `0x02` | `PlatformLang` | `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` | `0x2` (2B) | 0 *(không có mục IFR)* | NVRAM (UEFI Global) | Ngôn ngữ hệ thống UEFI (không có câu hỏi IFR riêng) |
| `0x03` | `PlatformLangCodes` | `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` | `0x2` (2B) | 0 *(không có mục IFR)* | Read-Only (UEFI Global) | Danh sách ngôn ngữ hỗ trợ |
| `0x04` | [`SystemAccess`](#vs-0x04) | `E770BB69-BCB4-4D04-9E97-23FF9456FEAC` | `0x1` (1B) | **1** (0 / 1) | Volatile / Nội bộ | Quyền truy cập Setup (Admin/User hiện tại) |
| `0x05` | [`AMICallback`](#vs-0x05) | `9CF0F18E-7C7D-49DE-B5AA-BBBAD6B21007` | `0x2` (2B) | **1** (0 / 1) | Volatile / Nội bộ | Biến callback nội bộ của AMI Setup |
| `0x06` | [`AMITSESetup`](#vs-0x06) | `C811FA38-42C8-4579-A9BB-60E94EDDFB34` | `0x52` (82B) | **4** (4 / 0) | NVRAM | Cấu hình AMI TSE (Quiet Boot, mật khẩu Admin/User) |
| `0x07` | [`BootManager`](#vs-0x07) | `B4909CF3-7B93-4751-9BD8-5BA8220B9BB2` | `0x2` (2B) | **1** (0 / 1) | Volatile / Nội bộ | Dữ liệu nội bộ Boot Manager |
| `0x08` | [`Timeout`](#vs-0x08) | `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` | `0x2` (2B) | **1** (1 / 0) | NVRAM (UEFI Global) | Thời gian chờ Boot Menu (giây) |
| `0x09` | `BootOrder` | `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` | `0x2` (2B) | 0 *(không có mục IFR)* | NVRAM (UEFI Global) | Thứ tự ưu tiên Boot UEFI |
| `0x0A` | [`AddBootOption`](#vs-0x0a) | `19D96D3F-6A6A-47D2-B195-7B2432DA3BE2` | `0x11C` (284B) | **3** (2 / 1) | NVRAM / Tạm | Cấu trúc thêm mục Boot mới trong Setup |
| `0x0B` | [`DelBootOption`](#vs-0x0b) | `F6C73719-F34C-479C-B32F-277FCBBCFE4F` | `0x2` (2B) | **1** (1 / 0) | NVRAM / Tạm | Chọn mục Boot để xóa trong Setup |
| `0x0C` | `LegacyDev` | `A56074DB-65FE-45F7-BD21-2D2BDD8E9652` | `0x2` (2B) | 0 *(không có mục IFR)* | Nội bộ | Danh sách thiết bị Legacy |
| `0x0D` | `LegacyGroup` | `A56074DB-65FE-45F7-BD21-2D2BDD8E9652` | `0x2` (2B) | 0 *(không có mục IFR)* | Nội bộ | Nhóm thiết bị Legacy |
| `0x0E` | `LegacyDevOrder` | `A56074DB-65FE-45F7-BD21-2D2BDD8E9652` | `0x2` (2B) | 0 *(không có mục IFR)* | NVRAM | Thứ tự ưu tiên thiết bị Legacy |
| `0x0F` | [`BootNowCount`](#vs-0x0f) | `052E6EB0-F240-42C5-8309-45874545C6B4` | `0x2` (2B) | **1** (0 / 1) | Volatile / Nội bộ | Số lượng mục Boot hiện có |
| `0x10` | [`Shell`](#vs-0x10) | `C57AD6B7-0515-40A8-9D21-551652854E37` | `0x2` (2B) | **1** (0 / 1) | Volatile / Nội bộ | Trạng thái UEFI Shell |
| `0x11` | [`DynamicPageCount`](#vs-0x11) | `B63BF800-F267-4F55-9217-E97FB3B69846` | `0x2` (2B) | **1** (0 / 1) | Volatile / Nội bộ | Số trang động trong Setup |
| `0x12` | [`DriverHlthEnable`](#vs-0x12) | `0885F288-418C-4BE1-A6AF-8BAD61DA08FE` | `0x2` (2B) | **1** (0 / 1) | Volatile / Nội bộ | Trạng thái bật Driver Health |
| `0x13` | [`DriverHealthCount`](#vs-0x13) | `7459A7D4-6533-4480-BBA7-79E25A4443C9` | `0x2` (2B) | **1** (0 / 1) | Volatile / Nội bộ | Số lượng Driver Health |
| `0x14` | [`DrvHealthCtrlCnt`](#vs-0x14) | `58279C2D-FB19-466E-B42E-CD437016DC25` | `0x2` (2B) | **1** (0 / 1) | Volatile / Nội bộ | Số lượng Controller của Driver Health |
| `0x15` | [`SetupPlatformData`](#vs-0x15) | `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` | `0xA` (10B) | **1** (0 / 1) | Volatile / Nội bộ | Dữ liệu nền tảng phần cứng (Board/Platform) |
| `0x16` | `PNP0700_0_VV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x9` (9B) | 0 *(không có mục IFR)* | Volatile (Super IO) | Trạng thái tạm/phát hiện cho thiết bị Super IO (PNP0700_0_VV) — ghi đè khi reboot |
| `0x17` | `PNP0700_0_NV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x3` (3B) | 0 *(không có mục IFR)* | NVRAM (Super IO) | Cấu hình lưu NVRAM cho thiết bị Super IO (PNP0700_0_NV) |
| `0x18` | `PNP0400_0_VV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x9` (9B) | 0 *(không có mục IFR)* | Volatile (Super IO) | Trạng thái tạm/phát hiện cho thiết bị Super IO (PNP0400_0_VV) — ghi đè khi reboot |
| `0x19` | `PNP0400_0_NV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x3` (3B) | 0 *(không có mục IFR)* | NVRAM (Super IO) | Cấu hình lưu NVRAM cho thiết bị Super IO (PNP0400_0_NV) |
| `0x1A` | `PNP0510_0_VV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x9` (9B) | 0 *(không có mục IFR)* | Volatile (Super IO) | Trạng thái tạm/phát hiện cho thiết bị Super IO (PNP0510_0_VV) — ghi đè khi reboot |
| `0x1B` | `PNP0510_0_NV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x3` (3B) | 0 *(không có mục IFR)* | NVRAM (Super IO) | Cấu hình lưu NVRAM cho thiết bị Super IO (PNP0510_0_NV) |
| `0x1C` | [`PNP0501_0_VV`](#vs-0x1c) | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x9` (9B) | **1** (0 / 1) | Volatile (Super IO) | Trạng thái tạm/phát hiện cho thiết bị Super IO (PNP0501_0_VV) — ghi đè khi reboot |
| `0x1D` | [`PNP0501_0_NV`](#vs-0x1d) | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x3` (3B) | **2** (2 / 0) | NVRAM (Super IO) | Cấu hình lưu NVRAM cho thiết bị Super IO (PNP0501_0_NV) |
| `0x1E` | [`PNP0501_1_VV`](#vs-0x1e) | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x9` (9B) | **1** (0 / 1) | Volatile (Super IO) | Trạng thái tạm/phát hiện cho thiết bị Super IO (PNP0501_1_VV) — ghi đè khi reboot |
| `0x1F` | [`PNP0501_1_NV`](#vs-0x1f) | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x3` (3B) | **3** (3 / 0) | NVRAM (Super IO) | Cấu hình lưu NVRAM cho thiết bị Super IO (PNP0501_1_NV) |
| `0x20` | `PNP0501_C_VV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x9` (9B) | 0 *(không có mục IFR)* | Volatile (Super IO) | Trạng thái tạm/phát hiện cho thiết bị Super IO (PNP0501_C_VV) — ghi đè khi reboot |
| `0x21` | `PNP0501_C_NV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x3` (3B) | 0 *(không có mục IFR)* | NVRAM (Super IO) | Cấu hình lưu NVRAM cho thiết bị Super IO (PNP0501_C_NV) |
| `0x22` | [`PNP0501_D_VV`](#vs-0x22) | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x9` (9B) | **1** (0 / 1) | Volatile (Super IO) | Trạng thái tạm/phát hiện cho thiết bị Super IO (PNP0501_D_VV) — ghi đè khi reboot |
| `0x23` | [`PNP0501_D_NV`](#vs-0x23) | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x3` (3B) | **2** (2 / 0) | NVRAM (Super IO) | Cấu hình lưu NVRAM cho thiết bị Super IO (PNP0501_D_NV) |
| `0x24` | `PNP0501_E_VV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x9` (9B) | 0 *(không có mục IFR)* | Volatile (Super IO) | Trạng thái tạm/phát hiện cho thiết bị Super IO (PNP0501_E_VV) — ghi đè khi reboot |
| `0x25` | `PNP0501_E_NV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x3` (3B) | 0 *(không có mục IFR)* | NVRAM (Super IO) | Cấu hình lưu NVRAM cho thiết bị Super IO (PNP0501_E_NV) |
| `0x26` | `PNP0501_F_VV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x9` (9B) | 0 *(không có mục IFR)* | Volatile (Super IO) | Trạng thái tạm/phát hiện cho thiết bị Super IO (PNP0501_F_VV) — ghi đè khi reboot |
| `0x27` | `PNP0501_F_NV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x3` (3B) | 0 *(không có mục IFR)* | NVRAM (Super IO) | Cấu hình lưu NVRAM cho thiết bị Super IO (PNP0501_F_NV) |
| `0x28` | [`SerialPortsEnabledVar`](#vs-0x28) | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x4` (4B) | **4** (0 / 4) | Volatile / Nội bộ | Cờ cổng Serial đang bật (COM1..4) |
| `0x29` | `DebuggerSerialPortsEnabledVar` | `97CA1A5B-B760-4D1F-A54B-D19092032C90` | `0x1` (1B) | 0 *(không có mục IFR)* | Volatile / Nội bộ | Cờ cổng Serial Debugger |
| `0x2A` | `NBPlatformData` | `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` | `0x11` (17B) | 0 *(không có mục IFR)* | Volatile / Nội bộ | Dữ liệu nền tảng North Bridge |
| `0x2B` | [`SetupVolatileData`](#vs-0x2b) | `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` | `0x75` (117B) | **58** (0 / 58) | Volatile / Nội bộ | Biến tạm phát hiện phần cứng lúc boot (BoardId, SKU, CPU...) — ghi đè khi reboot |
| `0x2C` | [`SetupCpuFeatures`](#vs-0x2c) | `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` | `0x27` (39B) | **24** (0 / 24) | Volatile / Nội bộ | Cờ tính năng CPU phát hiện lúc boot (VT-x, TXT, Turbo, SGX...) — chỉ đọc |
| `0x2D` | [`CpuSetupVolatileData`](#vs-0x2d) | `B08F97FF-E6E8-4193-A997-5E9E9B0ADB32` | `0xA` (10B) | **8** (0 / 8) | Volatile / Nội bộ | Dữ liệu tạm CPU lúc boot (số nhân, xung...) — ghi đè khi reboot |
| `0x2E` | [`CpuSmm`](#vs-0x2e) | `90D93E09-4E91-4B3D-8C77-C82FF10E3C81` | `0x6` (6B) | **6** (6 / 0) | NVRAM | Cấu hình CPU SMM Enhancement |
| `0x2F` | [`MeSetupStorage`](#vs-0x2f) | `5432122D-D034-49D2-A6DE-65A829EB4C74` | `0xB` (11B) | **10** (6 / 4) | NVRAM | Lưu trữ trạng thái cấu hình Intel ME (MeState, MngState, PTT...) |
| `0x30` | `SetupAmtFeatures` | `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` | `0x1` (1B) | 0 *(không có mục IFR)* | Volatile / Nội bộ | Cờ tính năng Intel AMT phát hiện lúc boot |
| `0x31` | [`IccAdvancedSetupDataVar`](#vs-0x31) | `64192DCA-D034-49D2-A6DE-65A829EB4C74` | `0x11` (17B) | **15** (7 / 8) | NVRAM | Cấu hình Intel ICC (Integrated Clock Controller / BCLK) |
| `0x32` | [`DriverManager`](#vs-0x32) | `C0B4FB05-15E5-4588-9FE9-B3D39C067715` | `0x2` (2B) | **1** (0 / 1) | Volatile / Nội bộ | Dữ liệu nội bộ Driver Manager |
| `0x33` | [`DriverOrder`](#vs-0x33) | `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` | `0x2` (2B) | **1** (1 / 0) | NVRAM (UEFI Global) | Thứ tự nạp UEFI Driver |
| `0x34` | [`AmiGopPolicySetupData`](#vs-0x34) | `C143929C-BF5D-423B-999B-0F2DD2B61FF7` | `0x2` (2B) | **1** (0 / 1) | Volatile / Nội bộ | Dữ liệu chính sách AMI GOP |
| `0x35` | [`NBGopPlatformData`](#vs-0x35) | `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` | `0x2` (2B) | **2** (0 / 2) | Volatile / Nội bộ | Dữ liệu nền tảng NB GOP |
| `0x36` | [`NewOptionPolicy`](#vs-0x36) | `69ECC1BE-A981-446D-8EB6-AF0E53D06CE8` | `0x1` (1B) | **1** (1 / 0) | NVRAM | Chính sách vị trí thêm Boot Option mới |
| `0x37` | [`NetworkStackVar`](#vs-0x37) | `D1405D16-7AFC-4695-BB12-41459D3695A2` | `0x6` (6B) | **10** (10 / 0) | NVRAM | Cấu hình Network Stack / PXE (IPv4, IPv6, Wait time) |
| `0x38` | [`SecureBootSetup`](#vs-0x38) | `7B59104A-C00D-4158-87FF-F04D6396A915` | `0x7` (7B) | **3** (3 / 0) | NVRAM | Cấu hình chế độ Secure Boot (Standard / Custom) |
| `0x39` | [`SecureVarPresent`](#vs-0x39) | `7B59104A-C00D-4158-87FF-F04D6396A915` | `0x6` (6B) | **6** (0 / 6) | Volatile / Nội bộ | Cờ báo tồn tại khóa Secure Boot (PK/KEK/db/dbx) |
| `0x3A` | [`VendorKeys`](#vs-0x3a) | `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` | `0x1` (1B) | **1** (0 / 1) | Read-Only (UEFI Global) | Trạng thái Vendor Keys |
| `0x3B` | [`SetupMode`](#vs-0x3b) | `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` | `0x1` (1B) | **1** (0 / 1) | Read-Only (UEFI Global) | Trạng thái Secure Boot Setup Mode (0=User, 1=Setup) |
| `0x3C` | [`SecureBoot`](#vs-0x3c) | `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` | `0x1` (1B) | **1** (0 / 1) | Read-Only (UEFI Global) | Trạng thái Secure Boot đang kích hoạt (0=Off, 1=On) |
| `0x3D` | [`AuditMode`](#vs-0x3d) | `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` | `0x1` (1B) | **1** (0 / 1) | Read-Only (UEFI Global) | Trạng thái Secure Boot Audit Mode |
| `0x3E` | [`DeployedMode`](#vs-0x3e) | `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` | `0x1` (1B) | **1** (0 / 1) | Read-Only (UEFI Global) | Trạng thái Secure Boot Deployed Mode |
| `0x3F` | [`UsbMassDevNum`](#vs-0x3f) | `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` | `0x2` (2B) | **1** (0 / 1) | Volatile / Nội bộ | Số thiết bị USB Mass Storage đang gắn |
| `0x40` | [`UsbMassDevValid`](#vs-0x40) | `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` | `0x10` (16B) | **16** (0 / 16) | Volatile / Nội bộ | Cờ hợp lệ cho từng thiết bị USB Mass Storage (0..15) |
| `0x41` | [`UsbControllerNum`](#vs-0x41) | `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` | `0x4` (4B) | **4** (0 / 4) | Volatile / Nội bộ | Số lượng bộ điều khiển USB (EHCI/XHCI...) |
| `0x42` | [`UsbSupport`](#vs-0x42) | `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` | `0x21` (33B) | **27** (27 / 0) | NVRAM | Cấu hình USB Legacy, XHCI Hand-off, Port, Mass Storage |
| `0x43` | [`FixedBoot`](#vs-0x43) | `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` | `0x200` (512B) | **1** (0 / 1) | NVRAM | Cấu hình Fixed Boot Order |
| `0x44` | [`FixedBootGroup`](#vs-0x44) | `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` | `0xF` (15B) | **15** (0 / 15) | NVRAM / Nội bộ | Nhóm thiết bị Fixed Boot (dùng cho điều kiện hiển thị) |

## 2. Tổng Hợp Các Menu / Form Bị Ẩn Trong BIOS Setup

Trên Supermicro X11SAE, nhiều menu con trong `Advanced` / `Chipset` bị ẩn bằng `Suppress If True` (ví dụ `Security Configuration` chứa `BIOS Lock`, `HD Audio`, `ME Debug`, nhiều cổng PCIe, `Extra options`...), và đặc biệt có **37 Form không được gắn liên kết (`Orphan`)** — bao gồm các mục rất hay dùng để mod BIOS như **`Power & Performance`**, **`View/Configure CPU Lock Options` (`CFG Lock`, `Overclocking Lock`)**, **`CPU VR Settings`**, **`Thermal Configuration`**, **`DPTF`**, **`Intel ICC`**, **`CSM Configuration`**, **`USB Configuration`**. Các biến của chúng vẫn nằm trong VarStore (`Setup`, `UsbSupport`, `IccAdvancedSetupDataVar`...) và có thể chỉnh trực tiếp bằng `RU.efi`.

### 2.1. Các Cụm Form Không Liên Kết (37 Form Ẩn Hoàn Toàn)

- **SmcInBand** (`0x2719`)
- [Trusted Computing NO TCG](#form-0x271b) (`0x271B`) — **1 tùy chọn `Setup`**
- [Demo Board](#form-0x2739) (`0x2739`) — **1 tùy chọn `Setup`**
- [SMART Settings](#form-0x273a) (`0x273A`) — **1 tùy chọn `Setup`**
- [Runtime Error Logging Settings](#form-0x273b) (`0x273B`) — **8 tùy chọn `Setup`**
- **NCT6776 Super IO Configuration** (`0x2746`)
- **AST2400SEC Super IO Configuration** (`0x2756`)
  - **Serial Port 2 Configuration** (`0x2758`) + 2 tùy chọn tại [`PNP0501_D_NV`](#vs-0x23)
- **Intel TXT Information** (`0x2771`)
- [Intel RC ACPI Settings](#form-0x2776) (`0x2776`) — **26 tùy chọn `Setup`**
  - [PEP Constraints Configuration](#form-0x2777) (`0x2777`) — **16 tùy chọn `Setup`**
- **Power & Performance** (`0x2784`)
  - [CPU - Power Management Control](#form-0x2785) (`0x2785`) — **33 tùy chọn `Setup`**
    - [View/Configure Turbo Options](#form-0x2787) (`0x2787`) — **2 tùy chọn `Setup`**
    - [Config TDP Configurations](#form-0x278f) (`0x278F`) — **15 tùy chọn `Setup`**
    - [CPU VR Settings](#form-0x2788) (`0x2788`) — **4 tùy chọn `Setup`**
    - [Custom P-state Table](#form-0x2786) (`0x2786`) — **41 tùy chọn `Setup`**
    - [Power Limit 3 Settings](#form-0x278e) (`0x278E`) — **5 tùy chọn `Setup`**
    - [View/Configure CPU Lock Options](#form-0x2790) (`0x2790`) — **2 tùy chọn `Setup`**
      - [Acoustic Noise Settings](#form-0x2789) (`0x2789`) — **7 tùy chọn `Setup`**
      - [System Agent VR Settings](#form-0x278a) (`0x278A`) — **17 tùy chọn `Setup`**
      - [Core/IA VR Settings](#form-0x278b) (`0x278B`) — **17 tùy chọn `Setup`**
      - [GT-UnSliced VR Settings](#form-0x278c) (`0x278C`) — **17 tùy chọn `Setup`**
      - [GT-Sliced VR Settings](#form-0x278d) (`0x278D`) — **17 tùy chọn `Setup`**
- **Thermal Configuration** (`0x27F2`)
  - [Platform Thermal Configuration](#form-0x27f4) (`0x27F4`) — **22 tùy chọn `Setup`**
  - [DPTF Configuration](#form-0x27f5) (`0x27F5`) — **143 tùy chọn `Setup`**
    - [Policy Configuration](#form-0x27f6) (`0x27F6`) — **29 tùy chọn `Setup`**
- [Platform Settings](#form-0x27f7) (`0x27F7`) — **75 tùy chọn `Setup`**
- [Realsense 3D Camera Settings](#form-0x27f8) (`0x27F8`) — **10 tùy chọn `Setup`**
- [RTD3 settings](#form-0x27f9) (`0x27F9`) — **29 tùy chọn `Setup`**
- [Intel ICC](#form-0x2802) (`0x2802`) — **2 tùy chọn `Setup`** + 7 tùy chọn tại [`IccAdvancedSetupDataVar`](#vs-0x31)
- [AMI Graphic Output Protocol Policy](#form-0x280a) (`0x280A`) — **10 tùy chọn `Setup`**
- **Network Stack Configuration** (`0x281B`) + 5 tùy chọn tại [`NetworkStackVar`](#vs-0x37)
- [CSM Configuration](#form-0x281c) (`0x281C`) — **8 tùy chọn `Setup`**
- **USB Configuration** (`0x283D`) + 27 tùy chọn tại [`UsbSupport`](#vs-0x42)
- [WHEA Configuration](#form-0x283f) (`0x283F`) — **1 tùy chọn `Setup`**

### 2.2. Các Form Bị Ẩn Qua `Suppress If True` Từ Cây Menu Chính (`Advanced`, `Chipset`, ...)

- [Setup > Advanced > Serial Port Console Redirection > Legacy Console Redirection Settings](#form-0x275f) (`0x275F`) — **1 tùy chọn `Setup`**
- [Setup > Advanced > PCH-FW Configuration > PTT Configuration](#form-0x27ef) (`0x27EF`) — **2 tùy chọn `Setup`**
- [Setup > Advanced > PCH-FW Configuration > Firmware Update Configuration](#form-0x27f0) (`0x27F0`) — **1 tùy chọn `Setup`**
- [Setup > Advanced > PCH-FW Configuration > ME Debug Configuration](#form-0x27f1) (`0x27F1`) — **12 tùy chọn `Setup`**
- [Setup > Advanced > AMT Configuration > CIRA Configuration](#form-0x27fc) (`0x27FC`) — **2 tùy chọn `Setup`**
- [Setup > Advanced > AMT Configuration > ASF Configuration](#form-0x27fd) (`0x27FD`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > AMT Configuration > Secure Erase Configuration](#form-0x27fe) (`0x27FE`) — **2 tùy chọn `Setup`**
- [Setup > Advanced > AMT Configuration > OEM Flags Settings](#form-0x27ff) (`0x27FF`) — **5 tùy chọn `Setup`**
- [Setup > Advanced > AMT Configuration > MEBx Resolution Settings](#form-0x2800) (`0x2800`) — **3 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SB Porting Configuration](#form-0x2720) (`0x2720`) — **2 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 1 > Extra options](#form-0x2721) (`0x2721`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 2 > Extra options](#form-0x2722) (`0x2722`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 3 > Extra options](#form-0x2723) (`0x2723`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 4 > Extra options](#form-0x2724) (`0x2724`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 5 > Extra options](#form-0x2725) (`0x2725`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCH SLOT5 PCI-E 3.0 X1 > Extra options](#form-0x2726) (`0x2726`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCH SLOT3 PCI-E 3.0 X1 > Extra options](#form-0x2727) (`0x2727`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCH SLOT7 PCI-E 3.0 X1 > Extra options](#form-0x2728) (`0x2728`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > M.2 PCI-E 3.0 X4 > Extra options](#form-0x2729) (`0x2729`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 10 > Extra options](#form-0x272a) (`0x272A`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 11 > Extra options](#form-0x272b) (`0x272B`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 12 > Extra options](#form-0x272c) (`0x272C`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 13 > Extra options](#form-0x272d) (`0x272D`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 14 > Extra options](#form-0x272e) (`0x272E`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 15 > Extra options](#form-0x272f) (`0x272F`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 16 > Extra options](#form-0x2730) (`0x2730`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 17 > Extra options](#form-0x2731) (`0x2731`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 18 > Extra options](#form-0x2732) (`0x2732`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 19 > Extra options](#form-0x2733) (`0x2733`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 20 > Extra options](#form-0x2734) (`0x2734`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 21 > Extra options](#form-0x2735) (`0x2735`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 22 > Extra options](#form-0x2736) (`0x2736`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 23 > Extra options](#form-0x2737) (`0x2737`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 24 > Extra options](#form-0x2738) (`0x2738`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > System Agent (SA) Configuration > PEG Port Configuration > PEG Port Feature Configuration](#form-0x276f) (`0x276F`) — **1 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > System Agent (SA) Configuration > Graphics Configuration > External Gfx Card Primary Display Configuration](#form-0x2770) (`0x2770`) — **2 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > System Agent (SA) Configuration > DMI/OPI Configuration > Gen3 Root Port Preset value for each Lane](#form-0x2799) (`0x2799`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > System Agent (SA) Configuration > DMI/OPI Configuration > Gen3 Endpoint Preset value for each Lane](#form-0x279a) (`0x279A`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > System Agent (SA) Configuration > DMI/OPI Configuration > Gen3 Endpoint Hint value for each Lane](#form-0x279b) (`0x279B`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > System Agent (SA) Configuration > DMI/OPI Configuration > Gen3 RxCTLE Control](#form-0x279c) (`0x279C`) — **2 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > System Agent (SA) Configuration > PEG Port Configuration > Gen3 Root Port Preset value for each Lane](#form-0x279e) (`0x279E`) — **16 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > System Agent (SA) Configuration > PEG Port Configuration > Gen3 Endpoint Preset value for each Lane](#form-0x279f) (`0x279F`) — **16 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > System Agent (SA) Configuration > PEG Port Configuration > Gen3 Endpoint Hint value for each Lane](#form-0x27a0) (`0x27A0`) — **16 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > System Agent (SA) Configuration > PEG Port Configuration > Gen3 RxCTLE Control](#form-0x27a1) (`0x27A1`) — **9 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration > Memory Training Algorithms](#form-0x27a5) (`0x27A5`) — **37 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration > Memory Thermal Configuration](#form-0x27a6) (`0x27A6`) — **5 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration > Memory Thermal Configuration > Memory Power and Thermal Throttling](#form-0x27a7) (`0x27A7`) — **10 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration > Memory Thermal Configuration > Memory Power and Thermal Throttling > Dram Power Meter](#form-0x27a8) (`0x27A8`) — **22 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration > Memory Thermal Configuration > Memory Power and Thermal Throttling > Memory Thermal Reporting](#form-0x27a9) (`0x27A9`) — **19 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration > Memory Thermal Configuration > Memory Power and Thermal Throttling > Memory RAPL](#form-0x27ab) (`0x27AB`) — **11 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > USB Configuration](#form-0x27af) (`0x27AF`) — **30 tùy chọn `Setup`**
- [Setup > Advanced > SATA And RST Configuration > Software Feature Mask Configuration](#form-0x27b1) (`0x27B1`) — **13 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Gen3 Eq Lanes](#form-0x27b2) (`0x27B2`) — **51 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 1](#form-0x27b3) (`0x27B3`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 2](#form-0x27b4) (`0x27B4`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 3](#form-0x27b5) (`0x27B5`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 4](#form-0x27b6) (`0x27B6`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 5](#form-0x27b7) (`0x27B7`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 10](#form-0x27bc) (`0x27BC`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 11](#form-0x27bd) (`0x27BD`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 12](#form-0x27be) (`0x27BE`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 13](#form-0x27bf) (`0x27BF`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 14](#form-0x27c0) (`0x27C0`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 15](#form-0x27c1) (`0x27C1`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 16](#form-0x27c2) (`0x27C2`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 17](#form-0x27c3) (`0x27C3`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 18](#form-0x27c4) (`0x27C4`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 19](#form-0x27c5) (`0x27C5`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 20](#form-0x27c6) (`0x27C6`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 21](#form-0x27c7) (`0x27C7`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 22](#form-0x27c8) (`0x27C8`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 23](#form-0x27c9) (`0x27C9`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 24](#form-0x27ca) (`0x27CA`) — **36 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > HD Audio Configuration](#form-0x27cb) (`0x27CB`) — **6 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > HD Audio Configuration > HD Audio Advanced Configuration](#form-0x27cc) (`0x27CC`) — **6 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > HD Audio Configuration > HD Audio DSP Features Configuration](#form-0x27cd) (`0x27CD`) — **33 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > Security Configuration](#form-0x27ce) (`0x27CE`) — **2 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration](#form-0x27cf) (`0x27CF`) — **19 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > SerialIO timing parameters](#form-0x27d0) (`0x27D0`) — **16 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO I2C0 Settings](#form-0x27d1) (`0x27D1`) — **6 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO I2C1 Settings](#form-0x27d2) (`0x27D2`) — **7 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO I2C2 Settings](#form-0x27d3) (`0x27D3`) — **1 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO I2C3 Settings](#form-0x27d4) (`0x27D4`) — **1 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO I2C4 Settings](#form-0x27d5) (`0x27D5`) — **1 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO I2C5 Settings](#form-0x27d6) (`0x27D6`) — **1 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO SPI0 Settings](#form-0x27d7) (`0x27D7`) — **1 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO SPI1 Settings](#form-0x27d8) (`0x27D8`) — **3 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO UART0 Settings](#form-0x27d9) (`0x27D9`) — **4 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO UART1 Settings](#form-0x27da) (`0x27DA`) — **1 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO UART2 Settings](#form-0x27db) (`0x27DB`) — **1 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > GPIO Configuration](#form-0x27dc) (`0x27DC`) — **1 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration](#form-0x27dd) (`0x27DD`) — **33 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SCS Configuration](#form-0x27de) (`0x27DE`) — **5 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > ISH Configuration](#form-0x27df) (`0x27DF`) — **16 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > TraceHub Configuration Menu](#form-0x27e0) (`0x27E0`) — **3 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > Pch Thermal Throttling Control](#form-0x27e1) (`0x27E1`) — **30 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Link options](#form-0x27e2) (`0x27E2`) — **39 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Link options](#form-0x27e3) (`0x27E3`) — **39 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Link options](#form-0x27e4) (`0x27E4`) — **39 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Link options](#form-0x27e5) (`0x27E5`) — **39 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Control Logic options](#form-0x27e6) (`0x27E6`) — **26 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Control Logic options](#form-0x27e7) (`0x27E7`) — **26 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Control Logic options](#form-0x27e8) (`0x27E8`) — **26 tùy chọn `Setup`**
- [Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Control Logic options](#form-0x27e9) (`0x27E9`) — **26 tùy chọn `Setup`**

## 3. Chi Tiết Toàn Bộ Tùy Chọn Theo Từng VarStore

<a id="vs-0x01"></a>
### VarStore `0x01`: `Setup`

- **GUID:** `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9`
- **Size:** `0x1149` (4,425 bytes — `RU.efi` từ trang `00` tới trang `11`, hàng `40`, cột `08`)
- **Tổng số mục:** **2,908** (2,867 tùy chọn có tên thuộc 166 Form + 41 biến nội bộ không tên)

<details>
<summary><strong>Mục lục nhanh 166 Form chứa tùy chọn trong VarStore <code>Setup</code> (nhấn để mở rộng)</strong></summary>

| FormId | Đường dẫn Menu / Form | Số tùy chọn | Trạng thái Menu |
| :--- | :--- | :---: | :--- |
| `0x2712` | [Setup > Advanced](#form-0x2712) | 2 | Hiển thị |
| `0x271A` | [Setup > Advanced > Boot Feature](#form-0x271a) | 13 | Hiển thị |
| `0x271B` | [[Menu Ẩn / Không liên kết] > Trusted Computing NO TCG](#form-0x271b) | 1 | Menu ẩn (Orphan) |
| `0x271C` | [Setup > Advanced > Trusted Computing](#form-0x271c) | 8 | Ẩn có ĐK |
| `0x271D` | [Setup > Advanced > Trusted Computing](#form-0x271d) | 16 | Ẩn có ĐK |
| `0x271E` | [Setup > Advanced > ACPI Settings](#form-0x271e) | 6 | Hiển thị |
| `0x2739` | [[Menu Ẩn / Không liên kết] > Demo Board](#form-0x2739) | 1 | Menu ẩn (Orphan) |
| `0x273A` | [[Menu Ẩn / Không liên kết] > SMART Settings](#form-0x273a) | 1 | Menu ẩn (Orphan) |
| `0x273B` | [[Menu Ẩn / Không liên kết] > Runtime Error Logging Settings](#form-0x273b) | 8 | Menu ẩn (Orphan) |
| `0x274C` | [Setup > Advanced > HW Monitor](#form-0x274c) | 1 | Hiển thị |
| `0x275D` | [Setup > Advanced > Serial Port Console Redirection](#form-0x275d) | 5 | Hiển thị |
| `0x275E` | [Setup > Advanced > Serial Port Console Redirection > EMS Console Redirection Settings](#form-0x275e) | 4 | Hiển thị |
| `0x275F` | [Setup > Advanced > Serial Port Console Redirection > Legacy Console Redirection Settings](#form-0x275f) | 1 | Menu ẩn (`SuppressIf True`) |
| `0x2760` | [Setup > Advanced > Serial Port Console Redirection > COM1 Console Redirection Settings](#form-0x2760) | 12 | Ẩn có ĐK |
| `0x2761` | [Setup > Advanced > Serial Port Console Redirection > COM2 Console Redirection Settings](#form-0x2761) | 12 | Ẩn có ĐK |
| `0x2762` | [Setup > Advanced > Serial Port Console Redirection > COM3 Console Redirection Settings](#form-0x2762) | 12 | Ẩn có ĐK |
| `0x276A` | [Setup > Advanced > Serial Port Console Redirection > AMT SOL Console Redirection Settings](#form-0x276a) | 12 | Ẩn có ĐK |
| `0x2776` | [[Menu Ẩn / Không liên kết] > Intel RC ACPI Settings](#form-0x2776) | 26 | Menu ẩn (Orphan) |
| `0x2777` | [[Menu Ẩn / Không liên kết] > Intel RC ACPI Settings > PEP Constraints Configuration](#form-0x2777) | 16 | Menu ẩn (Orphan) |
| `0x277B` | [Setup > Advanced > CPU Configuration](#form-0x277b) | 57 | Hiển thị |
| `0x2785` | [[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control](#form-0x2785) | 33 | Menu ẩn (Orphan) |
| `0x2786` | [[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > Custom P-state Table](#form-0x2786) | 41 | Menu ẩn (Orphan) |
| `0x2787` | [[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > View/Configure Turbo Options](#form-0x2787) | 2 | Menu ẩn (Orphan) |
| `0x2788` | [[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > CPU VR Settings](#form-0x2788) | 4 | Menu ẩn (Orphan) |
| `0x2789` | [[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > CPU VR Settings > Acoustic Noise Settings](#form-0x2789) | 7 | Menu ẩn (Orphan) |
| `0x278A` | [[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > CPU VR Settings > System Agent VR Settings](#form-0x278a) | 17 | Menu ẩn (Orphan) |
| `0x278B` | [[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > CPU VR Settings > Core/IA VR Settings](#form-0x278b) | 17 | Menu ẩn (Orphan) |
| `0x278C` | [[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > CPU VR Settings > GT-UnSliced VR Settings](#form-0x278c) | 17 | Menu ẩn (Orphan) |
| `0x278D` | [[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > CPU VR Settings > GT-Sliced VR Settings](#form-0x278d) | 17 | Menu ẩn (Orphan) |
| `0x278E` | [[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > Power Limit 3 Settings](#form-0x278e) | 5 | Menu ẩn (Orphan) |
| `0x278F` | [[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > Config TDP Configurations](#form-0x278f) | 15 | Menu ẩn (Orphan) |
| `0x2790` | [[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > View/Configure CPU Lock Options](#form-0x2790) | 2 | Menu ẩn (Orphan) |
| `0x27EB` | [Setup > Advanced > PCH-FW Configuration](#form-0x27eb) | 5 | Hiển thị |
| `0x27EF` | [Setup > Advanced > PCH-FW Configuration > PTT Configuration](#form-0x27ef) | 2 | Menu ẩn (`SuppressIf True`) |
| `0x27F0` | [Setup > Advanced > PCH-FW Configuration > Firmware Update Configuration](#form-0x27f0) | 1 | Menu ẩn (`SuppressIf True`) |
| `0x27F1` | [Setup > Advanced > PCH-FW Configuration > ME Debug Configuration](#form-0x27f1) | 12 | Menu ẩn (`SuppressIf True`) |
| `0x27F3` | [Setup > Advanced > CPU Configuration > Cpu Thermal Configuration](#form-0x27f3) | 11 | Hiển thị |
| `0x27F4` | [[Menu Ẩn / Không liên kết] > Thermal Configuration > Platform Thermal Configuration](#form-0x27f4) | 22 | Menu ẩn (Orphan) |
| `0x27F5` | [[Menu Ẩn / Không liên kết] > Thermal Configuration > DPTF Configuration](#form-0x27f5) | 143 | Menu ẩn (Orphan) |
| `0x27F6` | [[Menu Ẩn / Không liên kết] > Thermal Configuration > DPTF Configuration > Policy Configuration](#form-0x27f6) | 29 | Menu ẩn (Orphan) |
| `0x27F7` | [[Menu Ẩn / Không liên kết] > Platform Settings](#form-0x27f7) | 75 | Menu ẩn (Orphan) |
| `0x27F8` | [[Menu Ẩn / Không liên kết] > Realsense 3D Camera Settings](#form-0x27f8) | 10 | Menu ẩn (Orphan) |
| `0x27F9` | [[Menu Ẩn / Không liên kết] > RTD3 settings](#form-0x27f9) | 29 | Menu ẩn (Orphan) |
| `0x27FB` | [Setup > Advanced > AMT Configuration](#form-0x27fb) | 7 | Hiển thị |
| `0x27FC` | [Setup > Advanced > AMT Configuration > CIRA Configuration](#form-0x27fc) | 2 | Menu ẩn (`SuppressIf True`) |
| `0x27FD` | [Setup > Advanced > AMT Configuration > ASF Configuration](#form-0x27fd) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x27FE` | [Setup > Advanced > AMT Configuration > Secure Erase Configuration](#form-0x27fe) | 2 | Menu ẩn (`SuppressIf True`) |
| `0x27FF` | [Setup > Advanced > AMT Configuration > OEM Flags Settings](#form-0x27ff) | 5 | Menu ẩn (`SuppressIf True`) |
| `0x2800` | [Setup > Advanced > AMT Configuration > MEBx Resolution Settings](#form-0x2800) | 3 | Menu ẩn (`SuppressIf True`) |
| `0x2802` | [[Menu Ẩn / Không liên kết] > Intel ICC](#form-0x2802) | 2 | Menu ẩn (Orphan) |
| `0x280A` | [[Menu Ẩn / Không liên kết] > AMI Graphic Output Protocol Policy](#form-0x280a) | 10 | Menu ẩn (Orphan) |
| `0x2816` | [Setup > Advanced > PCIe/PCI/PnP Configuration](#form-0x2816) | 27 | Hiển thị |
| `0x281C` | [[Menu Ẩn / Không liên kết] > CSM Configuration](#form-0x281c) | 8 | Menu ẩn (Orphan) |
| `0x283F` | [[Menu Ẩn / Không liên kết] > WHEA Configuration](#form-0x283f) | 1 | Menu ẩn (Orphan) |
| `0x2720` | [Setup > Advanced > Chipset > PCH-IO Configuration > SB Porting Configuration](#form-0x2720) | 2 | Menu ẩn (`SuppressIf True`) |
| `0x2721` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 1 > Extra options](#form-0x2721) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x2722` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 2 > Extra options](#form-0x2722) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x2723` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 3 > Extra options](#form-0x2723) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x2724` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 4 > Extra options](#form-0x2724) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x2725` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 5 > Extra options](#form-0x2725) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x2726` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCH SLOT5 PCI-E 3.0 X1 > Extra options](#form-0x2726) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x2727` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCH SLOT3 PCI-E 3.0 X1 > Extra options](#form-0x2727) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x2728` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCH SLOT7 PCI-E 3.0 X1 > Extra options](#form-0x2728) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x2729` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > M.2 PCI-E 3.0 X4 > Extra options](#form-0x2729) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x272A` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 10 > Extra options](#form-0x272a) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x272B` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 11 > Extra options](#form-0x272b) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x272C` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 12 > Extra options](#form-0x272c) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x272D` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 13 > Extra options](#form-0x272d) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x272E` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 14 > Extra options](#form-0x272e) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x272F` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 15 > Extra options](#form-0x272f) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x2730` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 16 > Extra options](#form-0x2730) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x2731` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 17 > Extra options](#form-0x2731) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x2732` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 18 > Extra options](#form-0x2732) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x2733` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 19 > Extra options](#form-0x2733) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x2734` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 20 > Extra options](#form-0x2734) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x2735` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 21 > Extra options](#form-0x2735) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x2736` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 22 > Extra options](#form-0x2736) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x2737` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 23 > Extra options](#form-0x2737) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x2738` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 24 > Extra options](#form-0x2738) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x276F` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > PEG Port Configuration > PEG Port Feature Configuration](#form-0x276f) | 1 | Menu ẩn (`SuppressIf True`) |
| `0x2770` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > Graphics Configuration > External Gfx Card Primary Display Configuration](#form-0x2770) | 2 | Menu ẩn (`SuppressIf True`) |
| `0x2791` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration](#form-0x2791) | 42 | Hiển thị |
| `0x2792` | [Setup > Advanced > Chipset > System Agent (SA) Configuration](#form-0x2792) | 14 | Hiển thị |
| `0x2795` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > Graphics Configuration](#form-0x2795) | 28 | Hiển thị |
| `0x2798` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > DMI/OPI Configuration](#form-0x2798) | 10 | Hiển thị |
| `0x2799` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > DMI/OPI Configuration > Gen3 Root Port Preset value for each Lane](#form-0x2799) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x279A` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > DMI/OPI Configuration > Gen3 Endpoint Preset value for each Lane](#form-0x279a) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x279B` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > DMI/OPI Configuration > Gen3 Endpoint Hint value for each Lane](#form-0x279b) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x279C` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > DMI/OPI Configuration > Gen3 RxCTLE Control](#form-0x279c) | 2 | Menu ẩn (`SuppressIf True`) |
| `0x279D` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > PEG Port Configuration](#form-0x279d) | 72 | Ẩn có ĐK |
| `0x279E` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > PEG Port Configuration > Gen3 Root Port Preset value for each Lane](#form-0x279e) | 16 | Menu ẩn (`SuppressIf True`) |
| `0x279F` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > PEG Port Configuration > Gen3 Endpoint Preset value for each Lane](#form-0x279f) | 16 | Menu ẩn (`SuppressIf True`) |
| `0x27A0` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > PEG Port Configuration > Gen3 Endpoint Hint value for each Lane](#form-0x27a0) | 16 | Menu ẩn (`SuppressIf True`) |
| `0x27A1` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > PEG Port Configuration > Gen3 RxCTLE Control](#form-0x27a1) | 9 | Menu ẩn (`SuppressIf True`) |
| `0x27A2` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > Graphics Configuration > LCD Control](#form-0x27a2) | 8 | Ẩn có ĐK |
| `0x27A3` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > Graphics Configuration > Intel(R) Ultrabook Event Support](#form-0x27a3) | 6 | Ẩn có ĐK |
| `0x27A4` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > GT - Power Management Control](#form-0x27a4) | 2 | Hiển thị |
| `0x27A5` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration > Memory Training Algorithms](#form-0x27a5) | 37 | Menu ẩn (`SuppressIf True`) |
| `0x27A6` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration > Memory Thermal Configuration](#form-0x27a6) | 5 | Menu ẩn (`SuppressIf True`) |
| `0x27A7` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration > Memory Thermal Configuration > Memory Power and Thermal Throttling](#form-0x27a7) | 10 | Menu ẩn (`SuppressIf True`) |
| `0x27A8` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration > Memory Thermal Configuration > Memory Power and Thermal Throttling > Dram Power Meter](#form-0x27a8) | 22 | Menu ẩn (`SuppressIf True`) |
| `0x27A9` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration > Memory Thermal Configuration > Memory Power and Thermal Throttling > Memory Thermal Reporting](#form-0x27a9) | 19 | Menu ẩn (`SuppressIf True`) |
| `0x27AB` | [Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration > Memory Thermal Configuration > Memory Power and Thermal Throttling > Memory RAPL](#form-0x27ab) | 11 | Menu ẩn (`SuppressIf True`) |
| `0x27AC` | [Setup > Advanced > Chipset > PCH-IO Configuration](#form-0x27ac) | 37 | Hiển thị |
| `0x27AE` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration](#form-0x27ae) | 8 | Hiển thị |
| `0x27AF` | [Setup > Advanced > Chipset > PCH-IO Configuration > USB Configuration](#form-0x27af) | 30 | Menu ẩn (`SuppressIf True`) |
| `0x27B0` | [Setup > Advanced > SATA And RST Configuration](#form-0x27b0) | 100 | Hiển thị |
| `0x27B1` | [Setup > Advanced > SATA And RST Configuration > Software Feature Mask Configuration](#form-0x27b1) | 13 | Menu ẩn (`SuppressIf True`) |
| `0x27B2` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Gen3 Eq Lanes](#form-0x27b2) | 51 | Menu ẩn (`SuppressIf True`) |
| `0x27B3` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 1](#form-0x27b3) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27B4` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 2](#form-0x27b4) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27B5` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 3](#form-0x27b5) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27B6` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 4](#form-0x27b6) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27B7` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 5](#form-0x27b7) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27B8` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCH SLOT5 PCI-E 3.0 X1](#form-0x27b8) | 37 | Ẩn có ĐK |
| `0x27B9` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCH SLOT3 PCI-E 3.0 X1](#form-0x27b9) | 37 | Ẩn có ĐK |
| `0x27BA` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCH SLOT7 PCI-E 3.0 X1](#form-0x27ba) | 37 | Ẩn có ĐK |
| `0x27BB` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > M.2 PCI-E 3.0 X4](#form-0x27bb) | 37 | Ẩn có ĐK |
| `0x27BC` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 10](#form-0x27bc) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27BD` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 11](#form-0x27bd) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27BE` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 12](#form-0x27be) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27BF` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 13](#form-0x27bf) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27C0` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 14](#form-0x27c0) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27C1` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 15](#form-0x27c1) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27C2` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 16](#form-0x27c2) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27C3` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 17](#form-0x27c3) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27C4` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 18](#form-0x27c4) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27C5` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 19](#form-0x27c5) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27C6` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 20](#form-0x27c6) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27C7` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 21](#form-0x27c7) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27C8` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 22](#form-0x27c8) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27C9` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 23](#form-0x27c9) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27CA` | [Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 24](#form-0x27ca) | 36 | Menu ẩn (`SuppressIf True`) |
| `0x27CB` | [Setup > Advanced > Chipset > PCH-IO Configuration > HD Audio Configuration](#form-0x27cb) | 6 | Menu ẩn (`SuppressIf True`) |
| `0x27CC` | [Setup > Advanced > Chipset > PCH-IO Configuration > HD Audio Configuration > HD Audio Advanced Configuration](#form-0x27cc) | 6 | Menu ẩn (`SuppressIf True`) |
| `0x27CD` | [Setup > Advanced > Chipset > PCH-IO Configuration > HD Audio Configuration > HD Audio DSP Features Configuration](#form-0x27cd) | 33 | Menu ẩn (`SuppressIf True`) |
| `0x27CE` | [Setup > Advanced > Chipset > PCH-IO Configuration > Security Configuration](#form-0x27ce) | 2 | Menu ẩn (`SuppressIf True`) |
| `0x27CF` | [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration](#form-0x27cf) | 19 | Menu ẩn (`SuppressIf True`) |
| `0x27D0` | [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > SerialIO timing parameters](#form-0x27d0) | 16 | Menu ẩn (`SuppressIf True`) |
| `0x27D1` | [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO I2C0 Settings](#form-0x27d1) | 6 | Menu ẩn (`SuppressIf True`) |
| `0x27D2` | [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO I2C1 Settings](#form-0x27d2) | 7 | Menu ẩn (`SuppressIf True`) |
| `0x27D3` | [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO I2C2 Settings](#form-0x27d3) | 1 | Menu ẩn (`SuppressIf True`) |
| `0x27D4` | [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO I2C3 Settings](#form-0x27d4) | 1 | Menu ẩn (`SuppressIf True`) |
| `0x27D5` | [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO I2C4 Settings](#form-0x27d5) | 1 | Menu ẩn (`SuppressIf True`) |
| `0x27D6` | [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO I2C5 Settings](#form-0x27d6) | 1 | Menu ẩn (`SuppressIf True`) |
| `0x27D7` | [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO SPI0 Settings](#form-0x27d7) | 1 | Menu ẩn (`SuppressIf True`) |
| `0x27D8` | [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO SPI1 Settings](#form-0x27d8) | 3 | Menu ẩn (`SuppressIf True`) |
| `0x27D9` | [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO UART0 Settings](#form-0x27d9) | 4 | Menu ẩn (`SuppressIf True`) |
| `0x27DA` | [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO UART1 Settings](#form-0x27da) | 1 | Menu ẩn (`SuppressIf True`) |
| `0x27DB` | [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO UART2 Settings](#form-0x27db) | 1 | Menu ẩn (`SuppressIf True`) |
| `0x27DC` | [Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > GPIO Configuration](#form-0x27dc) | 1 | Menu ẩn (`SuppressIf True`) |
| `0x27DD` | [Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration](#form-0x27dd) | 33 | Menu ẩn (`SuppressIf True`) |
| `0x27DE` | [Setup > Advanced > Chipset > PCH-IO Configuration > SCS Configuration](#form-0x27de) | 5 | Menu ẩn (`SuppressIf True`) |
| `0x27DF` | [Setup > Advanced > Chipset > PCH-IO Configuration > ISH Configuration](#form-0x27df) | 16 | Menu ẩn (`SuppressIf True`) |
| `0x27E0` | [Setup > Advanced > Chipset > PCH-IO Configuration > TraceHub Configuration Menu](#form-0x27e0) | 3 | Menu ẩn (`SuppressIf True`) |
| `0x27E1` | [Setup > Advanced > Chipset > PCH-IO Configuration > Pch Thermal Throttling Control](#form-0x27e1) | 30 | Menu ẩn (`SuppressIf True`) |
| `0x27E2` | [Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Link options](#form-0x27e2) | 39 | Menu ẩn (`SuppressIf True`) |
| `0x27E3` | [Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Link options](#form-0x27e3) | 39 | Menu ẩn (`SuppressIf True`) |
| `0x27E4` | [Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Link options](#form-0x27e4) | 39 | Menu ẩn (`SuppressIf True`) |
| `0x27E5` | [Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Link options](#form-0x27e5) | 39 | Menu ẩn (`SuppressIf True`) |
| `0x27E6` | [Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Control Logic options](#form-0x27e6) | 26 | Menu ẩn (`SuppressIf True`) |
| `0x27E7` | [Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Control Logic options](#form-0x27e7) | 26 | Menu ẩn (`SuppressIf True`) |
| `0x27E8` | [Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Control Logic options](#form-0x27e8) | 26 | Menu ẩn (`SuppressIf True`) |
| `0x27E9` | [Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Control Logic options](#form-0x27e9) | 26 | Menu ẩn (`SuppressIf True`) |
| `0x2826` | [Setup > Security > Secure Boot](#form-0x2826) | 1 | Hiển thị |
| `0x2715` | [Setup > Boot](#form-0x2715) | 43 | Hiển thị |

</details>

<a id="form-0x2712"></a>
#### Form `0x2712`: Advanced

> **Đường dẫn:** `Setup > Advanced` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 2

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x1125` | `11 / 20 / 05` | 1B | OOB event log | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x9` |
| `0x1148` | `11 / 40 / 08` | 1B | Early Video Logo | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0xA` |

<a id="form-0x271a"></a>
#### Form `0x271A`: Boot Feature

> **Đường dẫn:** `Setup > Advanced > Boot Feature` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 13

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xE` | `00 / 00 / 0E` | 2B (LE) | SMCBiosActionFlag | One Of | **`0x0` = 0** · `0x1` = 1 · `0x2` = 2 | `0x0` (0) | Hiển thị | `0x1C` |
| `0x10` | `00 / 10 / 00` | 1B | SumBbsSupportFlag | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x30` (48) | Hiển thị | `0x1D` |
| `0x1030` | `10 / 30 / 00` | 1B | AddOn ROM Display Mode | One Of | **`0x1` = Force BIOS** · `0x0` = Keep Current | `0x1` (Force BIOS) | Hiển thị, Chung offset (2 mục) | `0x1F` |
| `0x0` | `00 / 00 / 00` | 1B | Bootup NumLock State | One Of | **`0x1` = On** · `0x0` = Off | `0x1` (On) | Hiển thị, Chung offset (2 mục) | `0x20` |
| `0x1` | `00 / 00 / 01` | 1B | Wait For "F1" If Error | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Hiển thị | `0x21` |
| `0x1031` | `10 / 30 / 01` | 1B | INT19 Trap Response | One Of | **`0x1` = Immediate** · `0x0` = Postponed | `0x1` (Immediate) | Hiển thị, Chung offset (2 mục) | `0x22` |
| `0x4` | `00 / 00 / 04` | 1B | Re-try Boot | One Of | **`0x0` = Disabled** · `0x1` = Legacy Boot · `0x2` = EFI Boot | `0x0` (Disabled) | Hiển thị | `0x23` |
| `0xC` | `00 / 00 / 0C` | 1B | Install Windows 7 USB Support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Hiển thị | `0x24` |
| `0x5` | `00 / 00 / 05` | 1B | Watch Dog Function | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Hiển thị | `0x25` |
| `0x6` | `00 / 00 / 06` | 1B | Watch Dog Function Count Down Time | One Of | **`0x5` = 5 Minutes** · `0xA` = 10 Minutes · `0xF` = 15 Minutes | `0x5` (5 Minutes) | Ẩn cứng | `0x26` |
| `0x3` | `00 / 00 / 03` | 1B | Power Button Function | One Of | **`0x1` = Instant Off** · `0x0` = 4 Seconds Override | `0x1` (Instant Off) | Hiển thị | `0x27` |
| `0x1146` | `11 / 40 / 06` | 1B | AC Loss Policy Depend on | One Of | **`0x0` = BIOS** · `0x1` = IPMI | `0x0` (BIOS) | Ẩn cứng | `0x28` |
| `0x1147` | `11 / 40 / 07` | 1B | Restore on AC Power Loss | One Of | `0x0` = Stay Off · `0x1` = Power On · **`0x2` = Last State** | `0x2` (Last State) | Hiển thị | `0x29` |

<a id="form-0x271b"></a>
#### Form `0x271B`: Trusted Computing NO TCG *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Trusted Computing NO TCG` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 1

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF09` | `0F / 00 / 09` | 1B | Security Device Support | One Of | `0x0` = Disable · **`0x1` = Enable** | `0x1` (Enable) | Menu ẩn (Orphan), Chung offset (4 mục) | `0x2A` |

<a id="form-0x271c"></a>
#### Form `0x271C`: Trusted Computing

> **Đường dẫn:** `Setup > Advanced > Trusted Computing` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 8

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF09` | `0F / 00 / 09` | 1B | Security Device Support | One Of | `0x0` = Disable · **`0x1` = Enable** | `0x1` (Enable) | Ẩn có ĐK, Mờ có ĐK, Chung offset (4 mục) | `0x2B` |
| `0xF04` | `0F / 00 / 04` | 1B | TPM State | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK, Mờ có ĐK, Chung offset (2 mục) | `0x2C` |
| `0xF05` | `0F / 00 / 05` | 1B | Pending operation | One Of | **`0x0` = None** · `0x5` = TPM Clear | `0x0` (None) | Ẩn có ĐK, Mờ có ĐK, Chung offset (3 mục) | `0x2D` |
| `0xF09` | `0F / 00 / 09` | 1B | Security Device Support | One Of | `0x0` = Disable · **`0x1` = Enable** | `0x1` (Enable) | Ẩn có ĐK, Mờ có ĐK, Chung offset (4 mục) | `0x2E` |
| `0xF04` | `0F / 00 / 04` | 1B | TCM State | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK, Mờ có ĐK, Chung offset (2 mục) | `0x2F` |
| `0xF05` | `0F / 00 / 05` | 1B | Pending operation | One Of | **`0x0` = None** · `0x5` = TPM Clear | `0x0` (None) | Ẩn có ĐK, Mờ có ĐK, Chung offset (3 mục) | `0x30` |
| `0xF16` | `0F / 10 / 06` | 1B | Device Select | One Of | `0x0` = TPM 1.2 · `0x1` = TPM 2.0 · **`0x2` = Auto** | `0x2` (Auto) | Ẩn có ĐK, Chung offset (2 mục) | `0x31` |
| `0x597` | `05 / 90 / 07` | 1B | TXT Support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK, Chung offset (3 mục) | `0x32` |

<a id="form-0x271d"></a>
#### Form `0x271D`: Trusted Computing

> **Đường dẫn:** `Setup > Advanced > Trusted Computing` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 16

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF09` | `0F / 00 / 09` | 1B | Security Device Support | One Of | `0x0` = Disable · **`0x1` = Enable** | `0x1` (Enable) | Ẩn có ĐK, Chung offset (4 mục) | `0x33` |
| `0xF1D` | `0F / 10 / 0D` | 1B | SHA-1 PCR Bank | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK | `0x34` |
| `0xF1E` | `0F / 10 / 0E` | 1B | SHA256 PCR Bank | One Of | `0x0` = Disabled · **`0x2` = Enabled** | `0x2` (Enabled) | Ẩn có ĐK | `0x35` |
| `0xF1F` | `0F / 10 / 0F` | 1B | SHA384 PCR Bank | One Of | **`0x0` = Disabled** · `0x4` = Enabled | `0x0` (Disabled) / MFG: `0x4` | Ẩn có ĐK | `0x36` |
| `0xF20` | `0F / 20 / 00` | 1B | SHA512 PCR Bank | One Of | **`0x0` = Disabled** · `0x8` = Enabled | `0x0` (Disabled) / MFG: `0x8` | Ẩn có ĐK | `0x37` |
| `0xF21` | `0F / 20 / 01` | 1B | SM3_256 PCR Bank | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) / MFG: `0x1` | Ẩn có ĐK | `0x38` |
| `0xF05` | `0F / 00 / 05` | 1B | Pending operation | One Of | **`0x0` = None** · `0x1` = TPM Clear | `0x0` (None) | Ẩn có ĐK, Chung offset (3 mục) | `0x39` |
| `0xF12` | `0F / 10 / 02` | 1B | Platform Hierarchy | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK | `0x3A` |
| `0xF13` | `0F / 10 / 03` | 1B | Storage Hierarchy | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK | `0x3B` |
| `0xF14` | `0F / 10 / 04` | 1B | Endorsement Hierarchy | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK | `0x3C` |
| `0xF11` | `0F / 10 / 01` | 1B | TPM2.0 UEFI Spec Version | One Of | `0x1` = TCG_1_2 · **`0x2` = TCG_2** | `0x2` (TCG_2) | Ẩn có ĐK | `0x3D` |
| `0xF23` | `0F / 20 / 03` | 1B | Physical Presence Spec Version | One Of | **`0x0` = 1.2** · `0x1` = 1.3 | `0x0` (1.2) | Ẩn cứng | `0x3E` |
| `0xF15` | `0F / 10 / 05` | 1B | TPM 20 InterfaceType | One Of | **`0x0` = CRB** · `0x1` = TIS | `0x0` (CRB) | Ẩn cứng, Mờ cứng (GrayOut) | `0x3F` |
| `0xF17` | `0F / 10 / 07` | 1B | PH Randomization | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x40` |
| `0xF16` | `0F / 10 / 06` | 1B | Device Select | One Of | `0x0` = TPM 1.2 · `0x1` = TPM 2.0 · **`0x2` = Auto** | `0x2` (Auto) | Ẩn có ĐK, Chung offset (2 mục) | `0x41` |
| `0x597` | `05 / 90 / 07` | 1B | TXT Support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK, Chung offset (3 mục) | `0x42` |

<a id="form-0x271e"></a>
#### Form `0x271E`: ACPI Settings

> **Đường dẫn:** `Setup > Advanced > ACPI Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 6

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF25` | `0F / 20 / 05` | 2B (LE) | ACPI Sleep State | One Of | `0x0` = Suspend Disabled · **`0x2` = S3 (Suspend to RAM)** | `0x2` (S3 (Suspend to RAM)) | Ẩn có ĐK, Mờ có ĐK | `0x43` |
| `0xF27` | `0F / 20 / 07` | 1B | Lock Legacy Resources | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Ẩn cứng, Mờ có ĐK | `0x44` |
| `0xF29` | `0F / 20 / 09` | 1B | S3 Video Repost | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng, Mờ có ĐK | `0x45` |
| `0xF2B` | `0F / 20 / 0B` | 1B | PCI AER Support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK, Mờ có ĐK | `0x46` |
| `0x8BA` | `08 / B0 / 0A` | 1B | High Precision Timer | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK, Mờ có ĐK, Chung offset (2 mục) | `0x47` |
| `0x1039` | `10 / 30 / 09` | 1B | WHEA Support | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Hiển thị, Chung offset (2 mục) | `0x48` |

<a id="form-0x2739"></a>
#### Form `0x2739`: Demo Board *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Demo Board` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 1

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xFA5` | `0F / A0 / 05` | 1B | CRB Test | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn (Orphan) | `0x49` |

<a id="form-0x273a"></a>
#### Form `0x273A`: SMART Settings *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > SMART Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 1

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xFA6` | `0F / A0 / 06` | 1B | SMART Self Test | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Menu ẩn (Orphan), Mờ có ĐK | `0x4A` |

<a id="form-0x273b"></a>
#### Form `0x273B`: Runtime Error Logging Settings *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Runtime Error Logging Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 8

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xFA7` | `0F / A0 / 07` | 1B | Runtime Error Logging System Enabling | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x4B` |
| `0xFA8` | `0F / A0 / 08` | 1B | Memory Error Enabling | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0x4C` |
| `0xFA9` | `0F / A0 / 09` | 1B | PCI/PCI Error Enabling | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0x4D` |
| `0xFAA` | `0F / A0 / 0A` | 1B | Corrected Error Enable | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0x4E` |
| `0xFAB` | `0F / A0 / 0B` | 1B | Uncorrected Error Enable | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0x4F` |
| `0xFAC` | `0F / A0 / 0C` | 1B | Fatal Error Enable | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0x50` |
| `0xFAD` | `0F / A0 / 0D` | 1B | Enable SERR propagation | One Of | **`0x1` = Yes** · `0x0` = No | `0x1` (Yes) | Menu ẩn (Orphan), Mờ có ĐK | `0x51` |
| `0xFAE` | `0F / A0 / 0E` | 1B | Enable PERR propagation | One Of | **`0x1` = Yes** · `0x0` = No | `0x1` (Yes) | Menu ẩn (Orphan), Mờ có ĐK | `0x52` |

<a id="form-0x274c"></a>
#### Form `0x274C`: HW Monitor

> **Đường dẫn:** `Setup > Advanced > HW Monitor` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 1

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xFAF` | `0F / A0 / 0F` | 1B | Fan Speed Control Mode | One Of | **`0x0` = Standard** · `0x1` = Full Speed | `0x0` (Standard) | Hiển thị | `0x5A` |

<a id="form-0x275d"></a>
#### Form `0x275D`: Serial Port Console Redirection

> **Đường dẫn:** `Setup > Advanced > Serial Port Console Redirection` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 5

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xFCD` | `0F / C0 / 0D` | 1B | COM1 Console Redirection | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Ẩn có ĐK | `0x5E` |
| `0xFCE` | `0F / C0 / 0E` | 1B | COM2 Console Redirection | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) / MFG: `0x1` | Ẩn có ĐK | `0x60` |
| `0xFCF` | `0F / C0 / 0F` | 1B | COM3 Console Redirection | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Ẩn có ĐK | `0x62` |
| `0xFD0` | `0F / D0 / 00` | 1B | AMT SOL Console Redirection | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) / MFG: `0x1` | Ẩn có ĐK | `0x64` |
| `0xFED` | `0F / E0 / 0D` | 1B | EMS Console Redirection | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Hiển thị | `0x67` |

<a id="form-0x275e"></a>
#### Form `0x275E`: EMS Console Redirection Settings

> **Đường dẫn:** `Setup > Advanced > Serial Port Console Redirection > EMS Console Redirection Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xFEE` | `0F / E0 / 0E` | 1B | Out-of-Band Mgmt Port | One Of | **`0x0` = COM1** · `0x1` = COM2 · `0x2` = BMC SOL · `0x3` = *(trống)* | `0x0` (COM1) | Hiển thị | `0x69` |
| `0xFEF` | `0F / E0 / 0F` | 1B | Terminal Type | One Of | `0x0` = VT100 · `0x1` = VT100+ · **`0x2` = VT-UTF8** · `0x3` = ANSI | `0x2` (VT-UTF8) | Mờ có ĐK | `0x6A` |
| `0xFF0` | `0F / F0 / 00` | 1B | Bits per second | One Of | `0x3` = 9600 · `0x4` = 19200 · `0x6` = 57600 · **`0x7` = 115200** | `0x7` (115200) | Mờ có ĐK | `0x6B` |
| `0xFF1` | `0F / F0 / 01` | 1B | Flow Control | One Of | **`0x0` = None** · `0x1` = Hardware RTS/CTS · `0x2` = Software Xon/Xoff | `0x0` (None) | Mờ có ĐK | `0x6C` |

<a id="form-0x275f"></a>
#### Form `0x275F`: Legacy Console Redirection Settings *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Serial Port Console Redirection > Legacy Console Redirection Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 1

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xFF5` | `0F / F0 / 05` | 1B | Legacy Serial Redirection Port | One Of | **`0x0` = COM1** · `0x1` = COM2 · `0x2` = BMC SOL · `0x3` = *(trống)* | `0x0` (COM1) | Menu ẩn | `0x6D` |

<a id="form-0x2760"></a>
#### Form `0x2760`: COM1 Console Redirection Settings

> **Đường dẫn:** `Setup > Advanced > Serial Port Console Redirection > COM1 Console Redirection Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 12

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xFD1` | `0F / D0 / 01` | 1B | COM1 Terminal Type | One Of | `0x0` = VT100 · **`0x1` = VT100+** · `0x2` = VT-UTF8 · `0x3` = ANSI | `0x1` (VT100+) | Ẩn có ĐK | `0x6E` |
| `0xFB9` | `0F / B0 / 09` | 1B | COM1 Bits per second | One Of | `0x3` = 9600 · `0x4` = 19200 · `0x5` = 38400 · `0x6` = 57600 · **`0x7` = 115200** | `0x7` (115200) | Ẩn có ĐK | `0x6F` |
| `0xFBD` | `0F / B0 / 0D` | 1B | COM1 Data Bits | One Of | `0x7` = 7 · **`0x8` = 8** | `0x8` (8) | Ẩn có ĐK | `0x70` |
| `0xFC1` | `0F / C0 / 01` | 1B | COM1 Parity | One Of | **`0x1` = None** · `0x2` = Even · `0x3` = Odd · `0x4` = Mark · `0x5` = Space | `0x1` (None) | Ẩn có ĐK | `0x71` |
| `0xFC5` | `0F / C0 / 05` | 1B | COM1 Stop Bits | One Of | **`0x1` = 1** · `0x3` = 2 | `0x1` (1) | Ẩn có ĐK | `0x72` |
| `0xFC9` | `0F / C0 / 09` | 1B | COM1 Flow Control | One Of | **`0x0` = None** · `0x1` = Hardware RTS/CTS | `0x0` (None) | Ẩn có ĐK | `0x73` |
| `0xFD5` | `0F / D0 / 05` | 1B | COM1 VT-UTF8 Combo Key Support | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Ẩn có ĐK | `0x74` |
| `0xFD9` | `0F / D0 / 09` | 1B | COM1 Recorder Mode | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Ẩn có ĐK | `0x75` |
| `0xFDD` | `0F / D0 / 0D` | 1B | COM1 Resolution 100x31 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Ẩn có ĐK | `0x76` |
| `0xFE1` | `0F / E0 / 01` | 1B | COM1 Legacy OS Redirection Resolution | One Of | `0x0` = 80x24 · **`0x1` = 80x25** | `0x1` (80x25) | Ẩn có ĐK | `0x77` |
| `0xFE5` | `0F / E0 / 05` | 1B | COM1 Putty KeyPad | One Of | **`0x1` = VT100** · `0x2` = LINUX · `0x4` = XTERMR6 · `0x8` = SCO · `0x10` = ESCN · `0x20` = VT400 | `0x1` (VT100) | Ẩn có ĐK | `0x78` |
| `0xFE9` | `0F / E0 / 09` | 1B | COM1 Redirection After BIOS POST | One Of | **`0x0` = Always Enable** · `0x1` = BootLoader | `0x0` (Always Enable) | Ẩn có ĐK | `0x79` |

<a id="form-0x2761"></a>
#### Form `0x2761`: COM2 Console Redirection Settings

> **Đường dẫn:** `Setup > Advanced > Serial Port Console Redirection > COM2 Console Redirection Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 12

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xFD2` | `0F / D0 / 02` | 1B | COM2 Terminal Type | One Of | `0x0` = VT100 · **`0x1` = VT100+** · `0x2` = VT-UTF8 · `0x3` = ANSI | `0x1` (VT100+) | Ẩn có ĐK | `0x7A` |
| `0xFBA` | `0F / B0 / 0A` | 1B | COM2 Bits per second | One Of | `0x3` = 9600 · `0x4` = 19200 · `0x5` = 38400 · `0x6` = 57600 · **`0x7` = 115200** | `0x7` (115200) | Ẩn có ĐK | `0x7B` |
| `0xFBE` | `0F / B0 / 0E` | 1B | COM2 Data Bits | One Of | `0x7` = 7 · **`0x8` = 8** | `0x8` (8) | Ẩn có ĐK | `0x7C` |
| `0xFC2` | `0F / C0 / 02` | 1B | COM2 Parity | One Of | **`0x1` = None** · `0x2` = Even · `0x3` = Odd · `0x4` = Mark · `0x5` = Space | `0x1` (None) | Ẩn có ĐK | `0x7D` |
| `0xFC6` | `0F / C0 / 06` | 1B | COM2 Stop Bits | One Of | **`0x1` = 1** · `0x3` = 2 | `0x1` (1) | Ẩn có ĐK | `0x7E` |
| `0xFCA` | `0F / C0 / 0A` | 1B | COM2 Flow Control | One Of | **`0x0` = None** · `0x1` = Hardware RTS/CTS | `0x0` (None) | Ẩn có ĐK | `0x7F` |
| `0xFD6` | `0F / D0 / 06` | 1B | COM2 VT-UTF8 Combo Key Support | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Ẩn có ĐK | `0x80` |
| `0xFDA` | `0F / D0 / 0A` | 1B | COM2 Recorder Mode | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Ẩn có ĐK | `0x81` |
| `0xFDE` | `0F / D0 / 0E` | 1B | COM2 Resolution 100x31 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Ẩn có ĐK | `0x82` |
| `0xFE2` | `0F / E0 / 02` | 1B | COM2 Legacy OS Redirection Resolution | One Of | `0x0` = 80x24 · **`0x1` = 80x25** | `0x1` (80x25) | Ẩn có ĐK | `0x83` |
| `0xFE6` | `0F / E0 / 06` | 1B | COM2 Putty KeyPad | One Of | **`0x1` = VT100** · `0x2` = LINUX · `0x4` = XTERMR6 · `0x8` = SCO · `0x10` = ESCN · `0x20` = VT400 | `0x1` (VT100) | Ẩn có ĐK | `0x84` |
| `0xFEA` | `0F / E0 / 0A` | 1B | COM2 Redirection After BIOS POST | One Of | **`0x0` = Always Enable** · `0x1` = BootLoader | `0x0` (Always Enable) | Ẩn có ĐK | `0x85` |

<a id="form-0x2762"></a>
#### Form `0x2762`: COM3 Console Redirection Settings

> **Đường dẫn:** `Setup > Advanced > Serial Port Console Redirection > COM3 Console Redirection Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 12

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xFD3` | `0F / D0 / 03` | 1B | COM3 Terminal Type | One Of | `0x0` = VT100 · **`0x1` = VT100+** · `0x2` = VT-UTF8 · `0x3` = ANSI | `0x1` (VT100+) | Ẩn có ĐK | `0x86` |
| `0xFBB` | `0F / B0 / 0B` | 1B | COM3 Bits per second | One Of | `0x3` = 9600 · `0x4` = 19200 · `0x5` = 38400 · `0x6` = 57600 · **`0x7` = 115200** | `0x7` (115200) | Ẩn có ĐK | `0x87` |
| `0xFBF` | `0F / B0 / 0F` | 1B | COM3 Data Bits | One Of | `0x7` = 7 · **`0x8` = 8** | `0x8` (8) | Ẩn có ĐK | `0x88` |
| `0xFC3` | `0F / C0 / 03` | 1B | COM3 Parity | One Of | **`0x1` = None** · `0x2` = Even · `0x3` = Odd · `0x4` = Mark · `0x5` = Space | `0x1` (None) | Ẩn có ĐK | `0x89` |
| `0xFC7` | `0F / C0 / 07` | 1B | COM3 Stop Bits | One Of | **`0x1` = 1** · `0x3` = 2 | `0x1` (1) | Ẩn có ĐK | `0x8A` |
| `0xFCB` | `0F / C0 / 0B` | 1B | COM3 Flow Control | One Of | **`0x0` = None** · `0x1` = Hardware RTS/CTS | `0x0` (None) | Ẩn có ĐK | `0x8B` |
| `0xFD7` | `0F / D0 / 07` | 1B | COM3 VT-UTF8 Combo Key Support | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Ẩn có ĐK | `0x8C` |
| `0xFDB` | `0F / D0 / 0B` | 1B | COM3 Recorder Mode | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Ẩn có ĐK | `0x8D` |
| `0xFDF` | `0F / D0 / 0F` | 1B | COM3 Resolution 100x31 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Ẩn có ĐK | `0x8E` |
| `0xFE3` | `0F / E0 / 03` | 1B | COM3 Legacy OS Redirection Resolution | One Of | `0x0` = 80x24 · **`0x1` = 80x25** | `0x1` (80x25) | Ẩn có ĐK | `0x8F` |
| `0xFE7` | `0F / E0 / 07` | 1B | COM3 Putty KeyPad | One Of | **`0x1` = VT100** · `0x2` = LINUX · `0x4` = XTERMR6 · `0x8` = SCO · `0x10` = ESCN · `0x20` = VT400 | `0x1` (VT100) | Ẩn có ĐK | `0x90` |
| `0xFEB` | `0F / E0 / 0B` | 1B | COM3 Redirection After BIOS POST | One Of | **`0x0` = Always Enable** · `0x1` = BootLoader | `0x0` (Always Enable) | Ẩn có ĐK | `0x91` |

<a id="form-0x276a"></a>
#### Form `0x276A`: AMT SOL Console Redirection Settings

> **Đường dẫn:** `Setup > Advanced > Serial Port Console Redirection > AMT SOL Console Redirection Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 12

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xFD4` | `0F / D0 / 04` | 1B | AMT SOL Terminal Type | One Of | `0x0` = VT100 · **`0x1` = VT100+** · `0x2` = VT-UTF8 · `0x3` = ANSI | `0x1` (VT100+) | Ẩn có ĐK | `0x92` |
| `0xFBC` | `0F / B0 / 0C` | 1B | AMT SOL Bits per second | One Of | `0x3` = 9600 · `0x4` = 19200 · `0x5` = 38400 · `0x6` = 57600 · **`0x7` = 115200** | `0x7` (115200) | Ẩn có ĐK | `0x93` |
| `0xFC0` | `0F / C0 / 00` | 1B | AMT SOL Data Bits | One Of | `0x7` = 7 · **`0x8` = 8** | `0x8` (8) | Ẩn có ĐK | `0x94` |
| `0xFC4` | `0F / C0 / 04` | 1B | AMT SOL Parity | One Of | **`0x1` = None** · `0x2` = Even · `0x3` = Odd · `0x4` = Mark · `0x5` = Space | `0x1` (None) | Ẩn có ĐK | `0x95` |
| `0xFC8` | `0F / C0 / 08` | 1B | AMT SOL Stop Bits | One Of | **`0x1` = 1** · `0x3` = 2 | `0x1` (1) | Ẩn có ĐK | `0x96` |
| `0xFCC` | `0F / C0 / 0C` | 1B | AMT SOL Flow Control | One Of | **`0x0` = None** · `0x1` = Hardware RTS/CTS | `0x0` (None) | Ẩn có ĐK | `0x97` |
| `0xFD8` | `0F / D0 / 08` | 1B | AMT SOL VT-UTF8 Combo Key Support | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Ẩn có ĐK | `0x98` |
| `0xFDC` | `0F / D0 / 0C` | 1B | AMT SOL Recorder Mode | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Ẩn có ĐK | `0x99` |
| `0xFE0` | `0F / E0 / 00` | 1B | AMT SOL Resolution 100x31 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Ẩn có ĐK | `0x9A` |
| `0xFE4` | `0F / E0 / 04` | 1B | AMT SOL Legacy OS Redirection Resolution | One Of | `0x0` = 80x24 · **`0x1` = 80x25** | `0x1` (80x25) | Ẩn có ĐK | `0x9B` |
| `0xFE8` | `0F / E0 / 08` | 1B | AMT SOL Putty KeyPad | One Of | **`0x1` = VT100** · `0x2` = LINUX · `0x4` = XTERMR6 · `0x8` = SCO · `0x10` = ESCN · `0x20` = VT400 | `0x1` (VT100) | Ẩn có ĐK | `0x9C` |
| `0xFEC` | `0F / E0 / 0C` | 1B | AMT SOL Redirection After BIOS POST | One Of | **`0x0` = Always Enable** · `0x1` = BootLoader | `0x0` (Always Enable) | Ẩn có ĐK | `0x9D` |

<a id="form-0x2776"></a>
#### Form `0x2776`: Intel RC ACPI Settings *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Intel RC ACPI Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 26

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x16` | `00 / 10 / 06` | 1B | PTID Support | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Menu ẩn (Orphan) | `0x9E` |
| `0x22` | `00 / 20 / 02` | 1B | PECI Access Method | One Of | **`0x0` = Direct I/O** · `0x1` = ACPI | `0x0` (Direct I/O) | Menu ẩn (Orphan) | `0x9F` |
| `0x14` | `00 / 10 / 04` | 1B | Native PCIE Enable | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0xA0` |
| `0x15` | `00 / 10 / 05` | 1B | Native ASPM | One Of | **`0x2` = Auto** · `0x1` = Enabled · `0x0` = Disabled | `0x2` (Auto) | Menu ẩn (Orphan) | `0xA1` |
| `0x6C9` | `06 / C0 / 09` | 1B | BDAT ACPI Table Support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0xA2` |
| `0x1D` | `00 / 10 / 0D` | 1B | Wake system from S5 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0xA3` |
| `0x1F` | `00 / 10 / 0F` | 1B | Wake up hour | Numeric | Khoảng `0x0`..`0x17` (0..23), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0xA4` |
| `0x20` | `00 / 20 / 00` | 1B | Wake up minute | Numeric | Khoảng `0x0`..`0x3B` (0..59), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0xA5` |
| `0x21` | `00 / 20 / 01` | 1B | Wake up second | Numeric | Khoảng `0x0`..`0x3B` (0..59), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0xA6` |
| `0x17` | `00 / 10 / 07` | 1B | ACPI Debug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0xA7` |
| `0x23` | `00 / 20 / 03` | 1B | Low Power S0 Idle Capability | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0xA8` |
| `0x3C` | `00 / 30 / 0C` | 1B | 10sec Power Button OVR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0xA9` |
| `0x33` | `00 / 30 / 03` | 1B | EC Notification | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0xAA` |
| `0x34` | `00 / 30 / 04` | 1B | EC CS Debug Light | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0xAB` |
| `0x35` | `00 / 30 / 05` | 1B | EC Low Power Mode | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0xAC` |
| `0x36` | `00 / 30 / 06` | 1B | EC Debug LED | One Of | `0x1` = Disabled · **`0x0` = Enabled** | `0x0` (Enabled) | Menu ẩn (Orphan) | `0xAD` |
| `0x37` | `00 / 30 / 07` | 1B | EC Base CS Pwr Policy | One Of | `0x1` = Battery Saver · **`0x0` = Fully Functional** | `0x0` (Fully Functional) | Menu ẩn (Orphan) | `0xAE` |
| `0x38` | `00 / 30 / 08` | 1B | Sensor Standby | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0xAF` |
| `0x39` | `00 / 30 / 09` | 1B | CS PL1 Limit | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0xB0` |
| `0x3A` | `00 / 30 / 0A` | 2B (LE) | CS PL1 Value | Numeric | Khoảng `0xBB8`..`0x4E20` (3000..20000), Step `0x7D` [Dec] | `0x1194` (4500) | Menu ẩn (Orphan) | `0xB1` |
| `0x3D` | `00 / 30 / 0D` | 1B | Lpit Recidency Counter | One Of | **`0x0` = SLP S0** · `0x1` = C10 | `0x0` (SLP S0) | Menu ẩn (Orphan) | `0xB3` |
| `0x3E` | `00 / 30 / 0E` | 1B | Intel Ready Mode Technology | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0xB4` |
| `0x12` | `00 / 10 / 02` | 1B | HW Notification | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0xB5` |
| `0x13` | `00 / 10 / 03` | 1B | Intel RMT State | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0xB6` |
| `0x1C` | `00 / 10 / 0C` | 1B | PCI Delay Optimization | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0xB7` |
| `0xF03` | `0F / 00 / 03` | 1B | ZpODD Support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0xB8` |

<a id="form-0x2777"></a>
#### Form `0x2777`: PEP Constraints Configuration *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Intel RC ACPI Settings > PEP Constraints Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 16

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x24` | `00 / 20 / 04` | 1B | PEP CPU | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0xB9` |
| `0x25` | `00 / 20 / 05` | 1B | PEP Graphics | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0xBA` |
| `0x26` | `00 / 20 / 06` | 1B | PEP SATA | One Of | `0x0` = No Constraint · **`0x1` = Storage Controller** | `0x1` (Storage Controller) | Menu ẩn (Orphan) | `0xBB` |
| `0x27` | `00 / 20 / 07` | 1B | PEP UART | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0xBC` |
| `0x28` | `00 / 20 / 08` | 1B | PEP I2C0 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0xBD` |
| `0x29` | `00 / 20 / 09` | 1B | PEP I2C1 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0xBE` |
| `0x2A` | `00 / 20 / 0A` | 1B | PEP I2C2 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0xBF` |
| `0x2B` | `00 / 20 / 0B` | 1B | PEP I2C3 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0xC0` |
| `0x2C` | `00 / 20 / 0C` | 1B | PEP I2C4 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0xC1` |
| `0x2D` | `00 / 20 / 0D` | 1B | PEP I2C5 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0xC2` |
| `0x2E` | `00 / 20 / 0E` | 1B | PEP SPI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0xC3` |
| `0x2F` | `00 / 20 / 0F` | 1B | PEP XHCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0xC4` |
| `0x30` | `00 / 30 / 00` | 1B | PEP Audio | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0xC5` |
| `0x31` | `00 / 30 / 01` | 1B | PEP EMMC | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0xC6` |
| `0x32` | `00 / 30 / 02` | 1B | PEP SDXC | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0xC7` |
| `0x4BC` | `04 / B0 / 0C` | 1B | PEP WIGIG F1 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0xC8` |

<a id="form-0x277b"></a>
#### Form `0x277B`: CPU Configuration

> **Đường dẫn:** `Setup > Advanced > CPU Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 57

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x5B3` | `05 / B0 / 03` | 1B | C6DRAM | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0xC9` |
| `0x5B5` | `05 / B0 / 05` | 1B | Select Owner EPOCH input type | One Of | **`0x0` = No Change in Owner EPOCHs** · `0x1` = Change to New Random Owner EPOCHs · `0x2` = Manual User Defined Owner EPOCHs | `0x0` (No Change in Owner EPOCHs) | Ẩn cứng | `0x277C` |
| `0x5BB` | `05 / B0 / 0B` | 8B (LE) | Software Guard Extensions Epoch 0 | Numeric | Khoảng `0x0`..`0xFFFFFFFFFFFFFFFF` (0..18446744073709551615), Step `1` [Hex] | `0x553DFD8D5FA48F27` (6142344250440060711) | Ẩn cứng | `0xCA` |
| `0x5C3` | `05 / C0 / 03` | 8B (LE) | Software Guard Extensions Epoch 1 | Numeric | Khoảng `0x0`..`0xFFFFFFFFFFFFFFFF` (0..18446744073709551615), Step `1` [Hex] | `0xD76767B9BE4BFDC1` (15521488688214965697) | Ẩn cứng | `0x277D` |
| `0x4C5` | `04 / C0 / 05` | 1B | CPU Flex Ratio Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0xCB` |
| `0x4C3` | `04 / C0 / 03` | 1B | CPU Flex Ratio Settings | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `0x0` [Dec] | `0x14` (20) | Ẩn cứng, Mờ có ĐK | `0x277E` |
| `0x4C7` | `04 / C0 / 07` | 1B | Hyper-Threading | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK, Mờ có ĐK | `0xCC` |
| `0x4C8` | `04 / C0 / 08` | 1B | Active Processor Cores | One Of | **`0x0` = All** · `0x1` = 1 · `0x2` = 2 *[ẩn ĐK]* · `0x3` = 3 *[ẩn ĐK]* | `0x0` (All) | Mờ có ĐK | `0xCD` |
| `0x58F` | `05 / 80 / 0F` | 1B | Intel Virtualization Technology | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK, Mờ có ĐK | `0xCE` |
| `0x595` | `05 / 90 / 05` | 1B | Hardware Prefetcher | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Hiển thị | `0xCF` |
| `0x596` | `05 / 90 / 06` | 1B | Adjacent Cache Line Prefetch | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Hiển thị | `0xD0` |
| `0x4C6` | `04 / C0 / 06` | 1B | PECI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0xD1` |
| `0x4C0` | `04 / C0 / 00` | 1B | Execute Disable Bit | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0xD2` |
| `0x4C1` | `04 / C0 / 01` | 1B | Limit CPUID Maximum | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0xD3` |
| `0x4C9` | `04 / C0 / 09` | 1B | BIST | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0xD4` |
| `0x4CA` | `04 / C0 / 0A` | 1B | JTAG C10 Power | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Ẩn cứng | `0xD5` |
| `0x5CB` | `05 / C0 / 0B` | 1B | AP threads Idle Manner | One Of | `0x1` = HALT Loop · **`0x2` = MWAIT Loop** · `0x3` = RUN Loop | `0x2` (MWAIT Loop) | Ẩn cứng | `0xD6` |
| `0x5CC` | `05 / C0 / 0C` | 1B | AP threads Handoff Manner | One Of | `0x1` = HALT Loop · **`0x2` = MWAIT Loop** | `0x2` (MWAIT Loop) | Ẩn cứng | `0xD7` |
| `0x590` | `05 / 90 / 00` | 1B | CPU AES | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK, Mờ có ĐK | `0xD8` |
| `0x4CE` | `04 / C0 / 0E` | 1B | Boot performance mode | One Of | `0x0` = Power Saving · **`0x1` = Max Non-Turbo Performance** · `0x2` = Turbo Performance | `0x1` (Max Non-Turbo Performance) | Hiển thị | `0xD9` |
| `0x4CD` | `04 / C0 / 0D` | 1B | HardWare P-States (HWP) | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0xDA` |
| `0x4CB` | `04 / C0 / 0B` | 1B | Intel(R) SpeedStep(tm) | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK | `0xDB` |
| `0x4D1` | `04 / D0 / 01` | 1B | Turbo Mode | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK | `0xDC` |
| `0x4EB` | `04 / E0 / 0B` | 1B | Package Power Limit MSR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0xDD` |
| `0x4D6` | `04 / D0 / 06` | 1B | Power Limit 1 Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0xDE` |
| `0x4D2` | `04 / D0 / 02` | 4B (LE) | Power Limit 1 | Numeric | Khoảng `0x0`..`0x3E7F83` (0..4095875), Step `0x7D` [Dec] | `0x0` | Ẩn có ĐK | `0xDF` |
| `0x4D7` | `04 / D0 / 07` | 1B | Power Limit 1 Time Window | One Of | **`0x0` = 0** · `0x1` = 1 · `0x2` = 2 · `0x3` = 3 · `0x4` = 4 · `0x5` = 5 · `0x6` = 6 · `0x7` = 7 · `0x8` = 8 · `0xA` = 10 · `0xC` = 12 · `0xE` = 14 · `0x10` = 16 · `0x14` = 20 · `0x18` = 24 · `0x1C` = 28 · `0x20` = 32 · `0x28` = 40 · `0x30` = 48 · `0x38` = 56 · `0x40` = 64 · `0x50` = 80 · `0x60` = 96 · `0x70` = 112 · `0x80` = 128 | `0x0` (0) | Ẩn có ĐK | `0xE0` |
| `0x4D8` | `04 / D0 / 08` | 1B | Power Limit 2 Override | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK | `0xE1` |
| `0x4D9` | `04 / D0 / 09` | 4B (LE) | Power Limit 2 | Numeric | Khoảng `0x0`..`0x3E7F83` (0..4095875), Step `0x7D` [Dec] | `0x0` | Ẩn có ĐK | `0xE2` |
| `0x5A8` | `05 / A0 / 08` | 1B | 1-Core Ratio Limit Override | Numeric | Khoảng `0x0`..`0x53` (0..83), Step `1` [Dec] | `0x0` | Ẩn có ĐK | `0x277F` |
| `0x5A9` | `05 / A0 / 09` | 1B | 2-Core Ratio Limit Override | Numeric | Khoảng `0x0`..`0x53` (0..83), Step `1` [Dec] | `0x0` | Ẩn có ĐK | `0x2780` |
| `0x5AA` | `05 / A0 / 0A` | 1B | 3-Core Ratio Limit Override | Numeric | Khoảng `0x0`..`0x53` (0..83), Step `1` [Dec] | `0x0` | Ẩn có ĐK | `0x2781` |
| `0x5AB` | `05 / A0 / 0B` | 1B | 4-Core Ratio Limit Override | Numeric | Khoảng `0x0`..`0x53` (0..83), Step `1` [Dec] | `0x0` | Ẩn có ĐK | `0x2782` |
| `0x4CF` | `04 / C0 / 0F` | 1B | CPU C-States | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK | `0xE3` |
| `0x4D0` | `04 / D0 / 00` | 1B | Enhanced C-States | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK | `0xE4` |
| `0x4F9` | `04 / F0 / 09` | 1B | C-State Auto Demotion | One Of | `0x0` = Disabled · `0x1` = C1 · `0x2` = C3 · **`0x3` = C1 and C3** | `0x3` (C1 and C3) | Ẩn có ĐK | `0xE5` |
| `0x4FA` | `04 / F0 / 0A` | 1B | C-State Un-Demotion | One Of | `0x0` = Disabled · `0x1` = C1 · `0x2` = C3 · **`0x3` = C1 and C3** | `0x3` (C1 and C3) | Ẩn có ĐK | `0xE6` |
| `0x4FB` | `04 / F0 / 0B` | 1B | Package C-State Demotion | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0xE7` |
| `0x4FC` | `04 / F0 / 0C` | 1B | Package C-State Un-Demotion | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0xE8` |
| `0x4F8` | `04 / F0 / 08` | 1B | CState Pre-Wake | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK | `0xE9` |
| `0x506` | `05 / 00 / 06` | 1B | Package C-State Limit | One Of | `0xFE` = Cpu Default · `0x8` = C10 · `0x7` = C9 · `0x6` = C8 · `0x5` = C7S · `0x4` = C7 · `0x3` = C6 · `0x2` = C3 · `0x1` = C2 · `0x0` = C0/C1 · **`0xFF` = Auto** | `0xFF` (Auto) | Ẩn có ĐK | `0xEA` |
| `0x591` | `05 / 90 / 01` | 1B | MachineCheck | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0xEC` |
| `0x592` | `05 / 90 / 02` | 1B | MonitorMWait | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0xED` |
| `0x597` | `05 / 90 / 07` | 1B | TXT Support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng, Mờ có ĐK, Chung offset (3 mục) | `0xEE` |
| `0x59A` | `05 / 90 / 0A` | 1B | Alias Check Request | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng, Mờ có ĐK | `0xEF` |
| `0x593` | `05 / 90 / 03` | 2B (LE) | DPR Memory Size (MB) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x4` | Ẩn cứng, Mờ có ĐK | `0xF0` |
| `0x599` | `05 / 90 / 09` | 1B | Reset AUX Content | One Of | `0x1` = yes · **`0x0` = no** | `0x0` (no) | Ẩn cứng, Mờ có ĐK | `0xF1` |
| `0x5AE` | `05 / A0 / 0E` | 1B | BIOS Guard | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng, Mờ cứng (GrayOut) | `0xF2` |
| `0x5B2` | `05 / B0 / 02` | 1B | Flash Wear Out Protection | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0xF3` |
| `0x5AF` | `05 / A0 / 0F` | 1B | Debug Interface | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0xF4` |
| `0x5B1` | `05 / B0 / 01` | 1B | Direct Connect Interface | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0xF5` |
| `0x5B0` | `05 / B0 / 00` | 1B | Debug Interface Lock | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0xF6` |
| `0x5CE` | `05 / C0 / 0E` | 1B | Processor trace memory allocation | One Of | **`0xFF` = Disabled** · `0x0` = 4KB · `0x1` = 8KB · `0x2` = 16KB · `0x3` = 32KB · `0x4` = 64KB · `0x5` = 128KB · `0x6` = 256KB · `0x7` = 512KB · `0x8` = 1MB · `0x9` = 2MB · `0xA` = 4MB · `0xB` = 8MB · `0xC` = 16MB · `0xD` = 32MB · `0xE` = 64MB · `0xF` = 128MB | `0xFF` (Disabled) | Ẩn cứng | `0xF7` |
| `0x5CF` | `05 / C0 / 0F` | 1B | Processor trace | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0xF8` |
| `0x5CD` | `05 / C0 / 0D` | 1B | Processor Trace OutPut Scheme | One Of | **`0x0` = Single Range Output** · `0x1` = ToPA Output | `0x0` (Single Range Output) | Ẩn có ĐK | `0xF9` |
| `0x5D1` | `05 / D0 / 01` | 1B | FCLK Frequency for Early Power On | One Of | **`0x0` = Normal (800Mhz)** · `0x1` = 1GHz · `0x2` = 400MHz | `0x0` (Normal (800Mhz)) | Ẩn cứng | `0xFC` |
| `0x688` | `06 / 80 / 08` | 1B | Voltage Optimization | One Of | `0x0` = Disabled · `0x1` = Enabled · **`0x2` = Auto** | `0x2` (Auto) | Ẩn cứng | `0xFD` |

<a id="form-0x2785"></a>
#### Form `0x2785`: CPU - Power Management Control *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 33

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x4CC` | `04 / C0 / 0C` | 1B | Race To Halt (RTH) | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x105` |
| `0x505` | `05 / 00 / 05` | 1B | HDC Control | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x106` |
| `0x4EC` | `04 / E0 / 0C` | 1B | Platform PL1 Enable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x10A` |
| `0x4ED` | `04 / E0 / 0D` | 4B (LE) | Platform PL1 Power | Numeric | Khoảng `0x0`..`0x3E7F83` (0..4095875), Step `0x7D` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x10B` |
| `0x4F1` | `04 / F0 / 01` | 1B | Platform PL1 Time Window | One Of | **`0x0` = 0** · `0x1` = 1 · `0x2` = 2 · `0x3` = 3 · `0x4` = 4 · `0x5` = 5 · `0x6` = 6 · `0x7` = 7 · `0x8` = 8 · `0xA` = 10 · `0xC` = 12 · `0xE` = 14 · `0x10` = 16 · `0x14` = 20 · `0x18` = 24 · `0x1C` = 28 · `0x20` = 32 · `0x28` = 40 · `0x30` = 48 · `0x38` = 56 · `0x40` = 64 · `0x50` = 80 · `0x60` = 96 · `0x70` = 112 · `0x80` = 128 | `0x0` (0) | Menu ẩn (Orphan) | `0x10C` |
| `0x4F2` | `04 / F0 / 02` | 1B | Platform PL2 Enable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x10D` |
| `0x4F3` | `04 / F0 / 03` | 4B (LE) | Platform PL2 Power | Numeric | Khoảng `0x0`..`0x3E7F83` (0..4095875), Step `0x7D` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x10E` |
| `0x4E5` | `04 / E0 / 05` | 1B | Power Limit 4 Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x10F` |
| `0x4E6` | `04 / E0 / 06` | 4B (LE) | Power Limit 4 | Numeric | Khoảng `0x0`..`0x3E7F83` (0..4095875), Step `0x7D` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x110` |
| `0x4EA` | `04 / E0 / 0A` | 1B | Power Limit 4 Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x111` |
| `0x507` | `05 / 00 / 07` | 1B | Time Unit | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn (Orphan) | `0x112` |
| `0x50D` | `05 / 00 / 0D` | 2B (LE) | Latency | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x4E` (78) | Menu ẩn (Orphan) | `0x113` |
| `0x508` | `05 / 00 / 08` | 1B | Time Unit | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn (Orphan) | `0x114` |
| `0x50F` | `05 / 00 / 0F` | 2B (LE) | Latency | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x76` (118) | Menu ẩn (Orphan) | `0x115` |
| `0x509` | `05 / 00 / 09` | 1B | Time Unit | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn (Orphan) | `0x116` |
| `0x511` | `05 / 10 / 01` | 2B (LE) | Latency | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x94` (148) | Menu ẩn (Orphan) | `0x117` |
| `0x50A` | `05 / 00 / 0A` | 1B | Time Unit | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn (Orphan) | `0x118` |
| `0x513` | `05 / 10 / 03` | 2B (LE) | Latency | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0xFA` (250) | Menu ẩn (Orphan) | `0x119` |
| `0x50B` | `05 / 00 / 0B` | 1B | Time Unit | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn (Orphan) | `0x11A` |
| `0x515` | `05 / 10 / 05` | 2B (LE) | Latency | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x14C` (332) | Menu ẩn (Orphan) | `0x11B` |
| `0x50C` | `05 / 00 / 0C` | 1B | Time Unit | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn (Orphan) | `0x11C` |
| `0x517` | `05 / 10 / 07` | 2B (LE) | Latency | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3F2` (1010) | Menu ẩn (Orphan) | `0x11D` |
| `0x4FD` | `04 / F0 / 0D` | 1B | Thermal Monitor | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x11E` |
| `0x504` | `05 / 00 / 04` | 1B | Interrupt Redirection Mode Selection | One Of | `0x0` = Fixed Priority · `0x1` = Round robin · `0x2` = Hash Vector · **`0x4` = PAIR with Fixed Priority** · `0x5` = PAIR with Round Robin · `0x6` = PAIR with Hash Vector · `0x7` = No Change | `0x4` (PAIR with Fixed Priority) | Menu ẩn (Orphan) | `0x11F` |
| `0x502` | `05 / 00 / 02` | 1B | Timed MWAIT | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x120` |
| `0x59D` | `05 / 90 / 0D` | 1B | EC Turbo Control Mode | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x122` |
| `0x59E` | `05 / 90 / 0E` | 1B | AC Brick Capacity | One Of | **`0x1` = 90W AC Brick** · `0x2` = 65W AC Brick · `0x3` = 75W AC Brick | `0x1` (90W AC Brick) | Menu ẩn (Orphan) | `0x123` |
| `0x59F` | `05 / 90 / 0F` | 1B | EC Polling Period | Numeric | Khoảng `0x1`..`0xFF` (1..255), Step `1` [Dec] | `0x1` | Menu ẩn (Orphan) | `0x124` |
| `0x5A0` | `05 / A0 / 00` | 1B | EC Guard Band Value | Numeric | Khoảng `0x0`..`0x14` (0..20), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x125` |
| `0x5A1` | `05 / A0 / 01` | 1B | EC Algorithm Selection | Numeric | Khoảng `0x1`..`0xA` (1..10), Step `1` [Dec] | `0x1` | Menu ẩn (Orphan) | `0x126` |
| `0x7A2` | `07 / A0 / 02` | 1B | Energy Performance Gain | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan), Chung offset (2 mục) | `0x127` |
| `0x7A3` | `07 / A0 / 03` | 2B (LE) | EPG DIMM Idd3N | Numeric | Khoảng `0x0`..`0x7D0` (0..2000), Step `1` [Dec] | `0x1A` (26) | Menu ẩn (Orphan), Mờ có ĐK | `0x128` |
| `0x7A5` | `07 / A0 / 05` | 2B (LE) | EPG DIMM Idd3P | Numeric | Khoảng `0x0`..`0x7D0` (0..2000), Step `1` [Dec] | `0xB` (11) | Menu ẩn (Orphan), Mờ có ĐK | `0x129` |

<a id="form-0x2786"></a>
#### Form `0x2786`: Custom P-state Table *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > Custom P-state Table` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 41

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x53E` | `05 / 30 / 0E` | 1B | Number of P states | Numeric | Khoảng `0x0`..`0x28` (0..40), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x12C` |
| `0x53F` | `05 / 30 / 0F` | 2B (LE) | Max P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x12D` |
| `0x541` | `05 / 40 / 01` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x12E` |
| `0x543` | `05 / 40 / 03` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x12F` |
| `0x545` | `05 / 40 / 05` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x130` |
| `0x547` | `05 / 40 / 07` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x131` |
| `0x549` | `05 / 40 / 09` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x132` |
| `0x54B` | `05 / 40 / 0B` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x133` |
| `0x54D` | `05 / 40 / 0D` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x134` |
| `0x54F` | `05 / 40 / 0F` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x135` |
| `0x551` | `05 / 50 / 01` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x136` |
| `0x553` | `05 / 50 / 03` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x137` |
| `0x555` | `05 / 50 / 05` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x138` |
| `0x557` | `05 / 50 / 07` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x139` |
| `0x559` | `05 / 50 / 09` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x13A` |
| `0x55B` | `05 / 50 / 0B` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x13B` |
| `0x55D` | `05 / 50 / 0D` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x13C` |
| `0x55F` | `05 / 50 / 0F` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x13D` |
| `0x561` | `05 / 60 / 01` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x13E` |
| `0x563` | `05 / 60 / 03` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x13F` |
| `0x565` | `05 / 60 / 05` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x140` |
| `0x567` | `05 / 60 / 07` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x141` |
| `0x569` | `05 / 60 / 09` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x142` |
| `0x56B` | `05 / 60 / 0B` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x143` |
| `0x56D` | `05 / 60 / 0D` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x144` |
| `0x56F` | `05 / 60 / 0F` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x145` |
| `0x571` | `05 / 70 / 01` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x146` |
| `0x573` | `05 / 70 / 03` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x147` |
| `0x575` | `05 / 70 / 05` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x148` |
| `0x577` | `05 / 70 / 07` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x149` |
| `0x579` | `05 / 70 / 09` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x14A` |
| `0x57B` | `05 / 70 / 0B` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x14B` |
| `0x57D` | `05 / 70 / 0D` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x14C` |
| `0x57F` | `05 / 70 / 0F` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x14D` |
| `0x581` | `05 / 80 / 01` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x14E` |
| `0x583` | `05 / 80 / 03` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x14F` |
| `0x585` | `05 / 80 / 05` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x150` |
| `0x587` | `05 / 80 / 07` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x151` |
| `0x589` | `05 / 80 / 09` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x152` |
| `0x58B` | `05 / 80 / 0B` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x153` |
| `0x58D` | `05 / 80 / 0D` | 2B (LE) | P-State Ratio | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x154` |

<a id="form-0x2787"></a>
#### Form `0x2787`: View/Configure Turbo Options *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > View/Configure Turbo Options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 2

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x4F7` | `04 / F0 / 07` | 1B | Energy Efficient P-state | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x155` |
| `0x666` | `06 / 60 / 06` | 1B | Energy Efficient Turbo | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x156` |

<a id="form-0x2788"></a>
#### Form `0x2788`: CPU VR Settings *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > CPU VR Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x5D2` | `05 / D0 / 02` | 1B | PSYS Slope | Numeric | Khoảng `0x0`..`0xC8` (0..200), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x157` |
| `0x5D3` | `05 / D0 / 03` | 1B | PSYS Offset | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x158` |
| `0x5D4` | `05 / D0 / 04` | 2B (LE) | PSYS PMax Power | Numeric | Khoảng `0x0`..`0x1FFF` (0..8191), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x159` |
| `0x696` | `06 / 90 / 06` | 1B | VR Mailbox Command options | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x15F` |

<a id="form-0x2789"></a>
#### Form `0x2789`: Acoustic Noise Settings *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > CPU VR Settings > Acoustic Noise Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 7

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x68E` | `06 / 80 / 0E` | 1B | Acoustic Noise Mitigation | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x160` |
| `0x68F` | `06 / 80 / 0F` | 1B | Disable Fast PKG C State Ramp for IA Domain | One Of | **`0x0` = FALSE** · `0x1` = TRUE | `0x0` (FALSE) | Menu ẩn (Orphan), Mờ có ĐK | `0x161` |
| `0x692` | `06 / 90 / 02` | 1B | Slow Slew Rate for IA Domain | One Of | **`0x0` = Fast/2** · `0x1` = Fast/4 · `0x2` = Fast/8 · `0x3` = Fast/16 | `0x0` (Fast/2) | Menu ẩn (Orphan), Mờ có ĐK | `0x162` |
| `0x690` | `06 / 90 / 00` | 1B | Disable Fast PKG C State Ramp for GT Domain | One Of | **`0x0` = FALSE** · `0x1` = TRUE | `0x0` (FALSE) | Menu ẩn (Orphan), Mờ có ĐK | `0x163` |
| `0x693` | `06 / 90 / 03` | 1B | Slow Slew Rate for GT Domain | One Of | **`0x0` = Fast/2** · `0x1` = Fast/4 · `0x2` = Fast/8 · `0x3` = Fast/16 | `0x0` (Fast/2) | Menu ẩn (Orphan), Mờ có ĐK | `0x164` |
| `0x691` | `06 / 90 / 01` | 1B | Disable Fast PKG C State Ramp for SA Domain | One Of | **`0x0` = FALSE** · `0x1` = TRUE | `0x0` (FALSE) | Menu ẩn (Orphan), Mờ có ĐK | `0x165` |
| `0x694` | `06 / 90 / 04` | 1B | Slow Slew Rate for SA Domain | One Of | **`0x0` = Fast/2** · `0x1` = Fast/4 · `0x2` = Fast/8 · `0x3` = Fast/16 | `0x0` (Fast/2) | Menu ẩn (Orphan), Mờ có ĐK | `0x166` |

<a id="form-0x278a"></a>
#### Form `0x278A`: System Agent VR Settings *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > CPU VR Settings > System Agent VR Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 17

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x5D6` | `05 / D0 / 06` | 1B | VR Config Enable | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x167` |
| `0x5DA` | `05 / D0 / 0A` | 2B (LE) | AC Loadline | Numeric | Khoảng `0x0`..`0x1869` (0..6249), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x168` |
| `0x5E2` | `05 / E0 / 02` | 2B (LE) | DC Loadline | Numeric | Khoảng `0x0`..`0x1869` (0..6249), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x169` |
| `0x5EA` | `05 / E0 / 0A` | 2B (LE) | PS Current Threshold1 | Numeric | Khoảng `0x0`..`0x200` (0..512), Step `1` [Dec] | `0x50` (80) | Menu ẩn (Orphan) | `0x16A` |
| `0x5F2` | `05 / F0 / 02` | 2B (LE) | PS Current Threshold2 | Numeric | Khoảng `0x0`..`0x200` (0..512), Step `1` [Dec] | `0x14` (20) | Menu ẩn (Orphan) | `0x16B` |
| `0x5FA` | `05 / F0 / 0A` | 2B (LE) | PS Current Threshold3 | Numeric | Khoảng `0x0`..`0x200` (0..512), Step `1` [Dec] | `0x4` | Menu ẩn (Orphan) | `0x16C` |
| `0x602` | `06 / 00 / 02` | 1B | PS3 Enable | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x16D` |
| `0x606` | `06 / 00 / 06` | 1B | PS4 Enable | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x16E` |
| `0x60A` | `06 / 00 / 0A` | 1B | IMON Slope | Numeric | Khoảng `0x0`..`0xC8` (0..200), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x16F` |
| `0x60E` | `06 / 00 / 0E` | 2B (LE) | IMON Offset | Numeric | Khoảng `0x0`..`0xF9FF` (0..63999), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x170` |
| `0x616` | `06 / 10 / 06` | 1B | IMON Prefix | One Of | **`0x0` = +** · `0x1` = - | `0x0` (+) | Menu ẩn (Orphan) | `0x171` |
| `0x61A` | `06 / 10 / 0A` | 2B (LE) | VR Current Limit | Numeric | Khoảng `0x0`..`0x1FFF` (0..8191), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x172` |
| `0x622` | `06 / 20 / 02` | 2B (LE) | VR Voltage Limit | Numeric | Khoảng `0x0`..`0x1F3F` (0..7999), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x173` |
| `0x632` | `06 / 30 / 02` | 1B | TDC Enable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x174` |
| `0x62A` | `06 / 20 / 0A` | 2B (LE) | TDC Current Limit | Numeric | Khoảng `0x0`..`0x7FFF` (0..32767), Step `0x7D` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x175` |
| `0x636` | `06 / 30 / 06` | 1B | TDC Time Window | One Of | **`0x1` = 1 ms** · `0x2` = 2 ms · `0x3` = 3 ms · `0x4` = 4 ms · `0x5` = 5 ms · `0x6` = 6 ms · `0x7` = 7 ms · `0x8` = 8 ms · `0xA` = 10 ms | `0x1` (1 ms) | Menu ẩn (Orphan) | `0x176` |
| `0x63A` | `06 / 30 / 0A` | 1B | TDC Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x177` |

<a id="form-0x278b"></a>
#### Form `0x278B`: Core/IA VR Settings *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > CPU VR Settings > Core/IA VR Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 17

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x5D7` | `05 / D0 / 07` | 1B | VR Config Enable | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x178` |
| `0x5DC` | `05 / D0 / 0C` | 2B (LE) | AC Loadline | Numeric | Khoảng `0x0`..`0xF424` (0..62500), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x179` |
| `0x5E4` | `05 / E0 / 04` | 2B (LE) | DC Loadline | Numeric | Khoảng `0x0`..`0xF424` (0..62500), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x17A` |
| `0x5EC` | `05 / E0 / 0C` | 2B (LE) | PS Current Threshold1 | Numeric | Khoảng `0x0`..`0x200` (0..512), Step `1` [Dec] | `0x50` (80) | Menu ẩn (Orphan) | `0x17B` |
| `0x5F4` | `05 / F0 / 04` | 2B (LE) | PS Current Threshold2 | Numeric | Khoảng `0x0`..`0x200` (0..512), Step `1` [Dec] | `0x14` (20) | Menu ẩn (Orphan) | `0x17C` |
| `0x5FC` | `05 / F0 / 0C` | 2B (LE) | PS Current Threshold3 | Numeric | Khoảng `0x0`..`0x200` (0..512), Step `1` [Dec] | `0x4` | Menu ẩn (Orphan) | `0x17D` |
| `0x603` | `06 / 00 / 03` | 1B | PS3 Enable | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x17E` |
| `0x607` | `06 / 00 / 07` | 1B | PS4 Enable | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x17F` |
| `0x60B` | `06 / 00 / 0B` | 1B | IMON Slope | Numeric | Khoảng `0x0`..`0xC8` (0..200), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x180` |
| `0x610` | `06 / 10 / 00` | 2B (LE) | IMON Offset | Numeric | Khoảng `0x0`..`0xF9FF` (0..63999), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x181` |
| `0x617` | `06 / 10 / 07` | 1B | IMON Prefix | One Of | **`0x0` = +** · `0x1` = - | `0x0` (+) | Menu ẩn (Orphan) | `0x182` |
| `0x61C` | `06 / 10 / 0C` | 2B (LE) | VR Current Limit | Numeric | Khoảng `0x0`..`0x1FFF` (0..8191), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x183` |
| `0x624` | `06 / 20 / 04` | 2B (LE) | VR Voltage Limit | Numeric | Khoảng `0x0`..`0x1F3F` (0..7999), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x184` |
| `0x633` | `06 / 30 / 03` | 1B | TDC Enable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x185` |
| `0x62C` | `06 / 20 / 0C` | 2B (LE) | TDC Current Limit | Numeric | Khoảng `0x0`..`0x7FFF` (0..32767), Step `0x7D` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x186` |
| `0x637` | `06 / 30 / 07` | 1B | TDC Time Window | One Of | **`0x1` = 1 ms** · `0x2` = 2 ms · `0x3` = 3 ms · `0x4` = 4 ms · `0x5` = 5 ms · `0x6` = 6 ms · `0x7` = 7 ms · `0x8` = 8 ms · `0xA` = 10 ms | `0x1` (1 ms) | Menu ẩn (Orphan) | `0x187` |
| `0x63B` | `06 / 30 / 0B` | 1B | TDC Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x188` |

<a id="form-0x278c"></a>
#### Form `0x278C`: GT-UnSliced VR Settings *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > CPU VR Settings > GT-UnSliced VR Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 17

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x5D8` | `05 / D0 / 08` | 1B | VR Config Enable | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x189` |
| `0x5DE` | `05 / D0 / 0E` | 2B (LE) | AC Loadline | Numeric | Khoảng `0x0`..`0xF424` (0..62500), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x18A` |
| `0x5E6` | `05 / E0 / 06` | 2B (LE) | DC Loadline | Numeric | Khoảng `0x0`..`0xF424` (0..62500), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x18B` |
| `0x5EE` | `05 / E0 / 0E` | 2B (LE) | PS Current Threshold1 | Numeric | Khoảng `0x0`..`0x200` (0..512), Step `1` [Dec] | `0x50` (80) | Menu ẩn (Orphan) | `0x18C` |
| `0x5F6` | `05 / F0 / 06` | 2B (LE) | PS Current Threshold2 | Numeric | Khoảng `0x0`..`0x200` (0..512), Step `1` [Dec] | `0x14` (20) | Menu ẩn (Orphan) | `0x18D` |
| `0x5FE` | `05 / F0 / 0E` | 2B (LE) | PS Current Threshold3 | Numeric | Khoảng `0x0`..`0x200` (0..512), Step `1` [Dec] | `0x4` | Menu ẩn (Orphan) | `0x18E` |
| `0x604` | `06 / 00 / 04` | 1B | PS3 Enable | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x18F` |
| `0x608` | `06 / 00 / 08` | 1B | PS4 Enable | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x190` |
| `0x60C` | `06 / 00 / 0C` | 1B | IMON Slope | Numeric | Khoảng `0x0`..`0xC8` (0..200), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x191` |
| `0x612` | `06 / 10 / 02` | 2B (LE) | IMON Offset | Numeric | Khoảng `0x0`..`0xF9FF` (0..63999), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x192` |
| `0x618` | `06 / 10 / 08` | 1B | IMON Prefix | One Of | **`0x0` = +** · `0x1` = - | `0x0` (+) | Menu ẩn (Orphan) | `0x193` |
| `0x61E` | `06 / 10 / 0E` | 2B (LE) | VR Current Limit | Numeric | Khoảng `0x0`..`0x1FFF` (0..8191), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x194` |
| `0x626` | `06 / 20 / 06` | 2B (LE) | VR Voltage Limit | Numeric | Khoảng `0x0`..`0x1F3F` (0..7999), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x195` |
| `0x634` | `06 / 30 / 04` | 1B | TDC Enable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x196` |
| `0x62E` | `06 / 20 / 0E` | 2B (LE) | TDC Current Limit | Numeric | Khoảng `0x0`..`0x7FFF` (0..32767), Step `0x7D` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x197` |
| `0x638` | `06 / 30 / 08` | 1B | TDC Time Window | One Of | **`0x1` = 1 ms** · `0x2` = 2 ms · `0x3` = 3 ms · `0x4` = 4 ms · `0x5` = 5 ms · `0x6` = 6 ms · `0x7` = 7 ms · `0x8` = 8 ms · `0xA` = 10 ms | `0x1` (1 ms) | Menu ẩn (Orphan) | `0x198` |
| `0x63C` | `06 / 30 / 0C` | 1B | TDC Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x199` |

<a id="form-0x278d"></a>
#### Form `0x278D`: GT-Sliced VR Settings *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > CPU VR Settings > GT-Sliced VR Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 17

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x5D9` | `05 / D0 / 09` | 1B | VR Config Enable | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x19A` |
| `0x5E0` | `05 / E0 / 00` | 2B (LE) | AC Loadline | Numeric | Khoảng `0x0`..`0xF424` (0..62500), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x19B` |
| `0x5E8` | `05 / E0 / 08` | 2B (LE) | DC Loadline | Numeric | Khoảng `0x0`..`0xF424` (0..62500), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x19C` |
| `0x5F0` | `05 / F0 / 00` | 2B (LE) | PS Current Threshold1 | Numeric | Khoảng `0x0`..`0x200` (0..512), Step `1` [Dec] | `0x50` (80) | Menu ẩn (Orphan) | `0x19D` |
| `0x5F8` | `05 / F0 / 08` | 2B (LE) | PS Current Threshold2 | Numeric | Khoảng `0x0`..`0x200` (0..512), Step `1` [Dec] | `0x14` (20) | Menu ẩn (Orphan) | `0x19E` |
| `0x600` | `06 / 00 / 00` | 2B (LE) | PS Current Threshold3 | Numeric | Khoảng `0x0`..`0x200` (0..512), Step `1` [Dec] | `0x4` | Menu ẩn (Orphan) | `0x19F` |
| `0x605` | `06 / 00 / 05` | 1B | PS3 Enable | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x1A0` |
| `0x609` | `06 / 00 / 09` | 1B | PS4 Enable | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x1A1` |
| `0x60D` | `06 / 00 / 0D` | 1B | IMON Slope | Numeric | Khoảng `0x0`..`0xC8` (0..200), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x1A2` |
| `0x614` | `06 / 10 / 04` | 2B (LE) | IMON Offset | Numeric | Khoảng `0x0`..`0xF9FF` (0..63999), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x1A3` |
| `0x619` | `06 / 10 / 09` | 1B | IMON Prefix | One Of | **`0x0` = +** · `0x1` = - | `0x0` (+) | Menu ẩn (Orphan) | `0x1A4` |
| `0x620` | `06 / 20 / 00` | 2B (LE) | VR Current Limit | Numeric | Khoảng `0x0`..`0x1FFF` (0..8191), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x1A5` |
| `0x628` | `06 / 20 / 08` | 2B (LE) | VR Voltage Limit | Numeric | Khoảng `0x0`..`0x1F3F` (0..7999), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x1A6` |
| `0x635` | `06 / 30 / 05` | 1B | TDC Enable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x1A7` |
| `0x630` | `06 / 30 / 00` | 2B (LE) | TDC Current Limit | Numeric | Khoảng `0x0`..`0x7FFF` (0..32767), Step `0x7D` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x1A8` |
| `0x639` | `06 / 30 / 09` | 1B | TDC Time Window | One Of | **`0x1` = 1 ms** · `0x2` = 2 ms · `0x3` = 3 ms · `0x4` = 4 ms · `0x5` = 5 ms · `0x6` = 6 ms · `0x7` = 7 ms · `0x8` = 8 ms · `0xA` = 10 ms | `0x1` (1 ms) | Menu ẩn (Orphan) | `0x1A9` |
| `0x63D` | `06 / 30 / 0D` | 1B | TDC Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x1AA` |

<a id="form-0x278e"></a>
#### Form `0x278E`: Power Limit 3 Settings *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > Power Limit 3 Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 5

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x4DD` | `04 / D0 / 0D` | 1B | Power Limit 3 Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x1AB` |
| `0x4DE` | `04 / D0 / 0E` | 4B (LE) | Power Limit 3 | Numeric | Khoảng `0x0`..`0x3E7F83` (0..4095875), Step `0x7D` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x1AC` |
| `0x4E2` | `04 / E0 / 02` | 1B | Power Limit 3 Time Window | One Of | **`0x0` = 0** · `0x3` = 3 · `0x4` = 4 · `0x5` = 5 · `0x6` = 6 · `0x7` = 7 · `0x8` = 8 · `0xA` = 10 · `0xC` = 12 · `0xE` = 14 · `0x10` = 16 · `0x14` = 20 · `0x18` = 24 · `0x1C` = 28 · `0x20` = 32 · `0x28` = 40 · `0x30` = 48 · `0x37` = 55 · `0x38` = 56 · `0x40` = 64 | `0x0` (0) | Menu ẩn (Orphan) | `0x1AD` |
| `0x4E3` | `04 / E0 / 03` | 1B | Powet Limit 3 Duty Cycle | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x1AE` |
| `0x4E4` | `04 / E0 / 04` | 1B | Power Limit 3 Lock | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x1AF` |

<a id="form-0x278f"></a>
#### Form `0x278F`: Config TDP Configurations *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > Config TDP Configurations` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 15

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x4FF` | `04 / F0 / 0F` | 1B | Configurable TDP Boot Mode | One Of | **`0x0` = Nominal** · `0x1` = Down · `0x2` = Up · `0xFF` = Deactivate | `0x0` (Nominal) | Menu ẩn (Orphan) | `0x1B0` |
| `0x500` | `05 / 00 / 00` | 1B | Configurable TDP Lock | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x1B1` |
| `0x501` | `05 / 00 / 01` | 1B | CTDP BIOS control | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x1B2` |
| `0x519` | `05 / 10 / 09` | 4B (LE) | Power Limit 1 | Numeric | Khoảng `0x0`..`0x3E7F83` (0..4095875), Step `0x7D` [Dec] | `0x0` | Menu ẩn (Orphan), Mờ có ĐK | `0x1B3` |
| `0x51D` | `05 / 10 / 0D` | 4B (LE) | Power Limit 2 | Numeric | Khoảng `0x0`..`0x3E7F83` (0..4095875), Step `0x7D` [Dec] | `0x0` | Menu ẩn (Orphan), Mờ có ĐK | `0x1B4` |
| `0x521` | `05 / 20 / 01` | 1B | Power Limit 1 Time Window | Numeric | Khoảng `0x0`..`0x80` (0..128), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan), Mờ có ĐK | `0x1B5` |
| `0x522` | `05 / 20 / 02` | 1B | ConfigTDP Turbo Activation Ratio | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan), Mờ có ĐK | `0x1B6` |
| `0x523` | `05 / 20 / 03` | 4B (LE) | Power Limit 1 | Numeric | Khoảng `0x0`..`0x3E7F83` (0..4095875), Step `0x7D` [Dec] | `0x0` | Menu ẩn (Orphan), Mờ có ĐK | `0x1B7` |
| `0x527` | `05 / 20 / 07` | 4B (LE) | Power Limit 2 | Numeric | Khoảng `0x0`..`0x3E7F83` (0..4095875), Step `0x7D` [Dec] | `0x0` | Menu ẩn (Orphan), Mờ có ĐK | `0x1B8` |
| `0x52B` | `05 / 20 / 0B` | 1B | Power Limit 1 Time Window | Numeric | Khoảng `0x0`..`0x80` (0..128), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan), Mờ có ĐK | `0x1B9` |
| `0x52C` | `05 / 20 / 0C` | 1B | ConfigTDP Turbo Activation Ratio | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan), Mờ có ĐK | `0x1BA` |
| `0x52D` | `05 / 20 / 0D` | 4B (LE) | Power Limit 1 | Numeric | Khoảng `0x0`..`0x3E7F83` (0..4095875), Step `0x7D` [Dec] | `0x0` | Menu ẩn (Orphan), Mờ có ĐK | `0x1BB` |
| `0x531` | `05 / 30 / 01` | 4B (LE) | Power Limit 2 | Numeric | Khoảng `0x0`..`0x3E7F83` (0..4095875), Step `0x7D` [Dec] | `0x0` | Menu ẩn (Orphan), Mờ có ĐK | `0x1BC` |
| `0x535` | `05 / 30 / 05` | 1B | Power Limit 1 Time Window | Numeric | Khoảng `0x0`..`0x80` (0..128), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan), Mờ có ĐK | `0x1BD` |
| `0x536` | `05 / 30 / 06` | 1B | ConfigTDP Turbo Activation Ratio | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan), Mờ có ĐK | `0x1BE` |

<a id="form-0x2790"></a>
#### Form `0x2790`: View/Configure CPU Lock Options *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Power & Performance > CPU - Power Management Control > View/Configure CPU Lock Options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 2

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x4FE` | `04 / F0 / 0E` | 1B | CFG Lock | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x1BF` |
| `0x5AD` | `05 / A0 / 0D` | 1B | Overclocking Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x1C0` |

<a id="form-0x27eb"></a>
#### Form `0x27EB`: PCH-FW Configuration

> **Đường dẫn:** `Setup > Advanced > PCH-FW Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 5

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x69C` | `06 / 90 / 0C` | 1B | Me FW Image Re-Flash | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Hiển thị, Chung offset (2 mục) | `0x27EC` |
| `0x6B1` | `06 / B0 / 01` | 1B | AMT BIOS Features | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng, Mờ có ĐK, Chung offset (2 mục) | `0x1C2` |
| `0x69F` | `06 / 90 / 0F` | 1B | Comms Hub Support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x1C5` |
| `0x6B0` | `06 / B0 / 00` | 1B | JHI Support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x1C6` |
| `0x6AD` | `06 / A0 / 0D` | 1B | Core Bios Done Message | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x1C7` |

<a id="form-0x27ef"></a>
#### Form `0x27EF`: PTT Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > PCH-FW Configuration > PTT Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 2

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x699` | `06 / 90 / 09` | 1B | TPM Device Selection | One Of | **`0x0` = dTPM** · `0x1` = PTT | `0x0` (dTPM) | Menu ẩn | `0x1CB` |
| `0x6C4` | `06 / C0 / 04` | 1B | PTP aware OS | One Of | **`0x1` = PTP Aware** · `0x0` = Not PTP Aware | `0x1` (PTP Aware) | Menu ẩn, Mờ có ĐK | `0x1CC` |

<a id="form-0x27f0"></a>
#### Form `0x27F0`: Firmware Update Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > PCH-FW Configuration > Firmware Update Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 1

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x69C` | `06 / 90 / 0C` | 1B | Me FW Image Re-Flash | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Chung offset (2 mục) | `0x1CE` |

<a id="form-0x27f1"></a>
#### Form `0x27F1`: ME Debug Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > PCH-FW Configuration > ME Debug Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 12

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x6A0` | `06 / A0 / 00` | 1B | HECI Timeouts | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Menu ẩn | `0x1D0` |
| `0x6A1` | `06 / A0 / 01` | 1B | Force ME DID Init Status | One Of | **`0x0` = Disabled** · `0x1` = 0 - Success · `0x2` = 1 - No Memory in Channels · `0x3` = 2 - Memory Init Error · `0x4` = 3 - Memory not preserved across reset | `0x0` (Disabled) | Menu ẩn | `0x1D1` |
| `0x6A2` | `06 / A0 / 02` | 1B | CPU Replaced Polling Disable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x1D2` |
| `0x6A3` | `06 / A0 / 03` | 1B | ME DID Message | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn | `0x1D3` |
| `0x6A4` | `06 / A0 / 04` | 1B | HECI Retry Disable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x1D4` |
| `0x6A5` | `06 / A0 / 05` | 1B | HECI Message check Disable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x1D5` |
| `0x6A6` | `06 / A0 / 06` | 1B | MBP HOB Skip | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x1D6` |
| `0x6A7` | `06 / A0 / 07` | 1B | HECI2 Interface Communication | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0x1D7` |
| `0x6A8` | `06 / A0 / 08` | 1B | KT Device | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Menu ẩn | `0x1D8` |
| `0x6A9` | `06 / A0 / 09` | 1B | IDER Device | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Menu ẩn | `0x1D9` |
| `0x6AE` | `06 / A0 / 0E` | 1B | End Of Post Message | One Of | `0x0` = Disabled · **`0x2` = Send in DXE** | `0x2` (Send in DXE) | Menu ẩn | `0x1DA` |
| `0x6AA` | `06 / A0 / 0A` | 1B | D0I3 Setting for HECI Disable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x1DB` |

<a id="form-0x27f3"></a>
#### Form `0x27F3`: Cpu Thermal Configuration

> **Đường dẫn:** `Setup > Advanced > CPU Configuration > Cpu Thermal Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 11

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x66D` | `06 / 60 / 0D` | 1B | CPU DTS | One Of | **`0x0` = Disabled** · `0x1` = Enabled · `0x2` = Critical Temp Reporting (Out Of spec) | `0x0` (Disabled) | Hiển thị | `0x1DF` |
| `0x53D` | `05 / 30 / 0D` | 1B | Tcc Activation Offset | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `0x0` [Dec] | `0x0` | Ẩn cứng | `0x1E0` |
| `0x63E` | `06 / 30 / 0E` | 4B (LE) | Tcc Offset Time Window | One Of | **`0x0` = Disabled** · `0x5` = 5 ms · `0xA` = 10 ms · `0x37` = 55 ms · `0x9C` = 156 ms · `0x177` = 375 ms · `0x1F4` = 500 ms · `0x2EE` = 750 ms · `0x3E8` = 1 sec · `0x7D0` = 2 sec · `0xBB8` = 3 sec · `0xFA0` = 4 sec · `0x1388` = 5 sec · `0x1770` = 6 sec · `0x1B58` = 7 sec · `0x1F40` = 8 sec · `0x2710` = 10 sec · `0x2EE0` = 12 sec · `0x36B0` = 14 sec · `0x3E80` = 16 sec · `0x4E20` = 20 sec · `0x5DC0` = 24 sec · `0x6D60` = 28 sec · `0x7D00` = 32 sec · `0x9C40` = 40 sec · `0xBB80` = 48 sec · `0xDAC0` = 56 sec · `0xFA00` = 64 sec · `0x13880` = 80 sec · `0x17700` = 96 sec · `0x1B580` = 112 sec · `0x1F400` = 128 sec · `0x27100` = 160 sec · `0x2EE00` = 192 sec · `0x36B00` = 224 sec · `0x3E800` = 256 sec · `0x4E200` = 320 sec · `0x5DC00` = 384 sec · `0x6D600` = 448 sec | `0x0` (Disabled) | Ẩn cứng | `0x1E1` |
| `0x642` | `06 / 40 / 02` | 1B | Tcc Offset Clamp Enable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x1E2` |
| `0x643` | `06 / 40 / 03` | 1B | Tcc Offset Lock Enable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x1E3` |
| `0x538` | `05 / 30 / 08` | 1B | Bi-directional PROCHOT# | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x1E4` |
| `0x539` | `05 / 30 / 09` | 1B | Disable PROCHOT# Output | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x1E5` |
| `0x53A` | `05 / 30 / 0A` | 1B | Disable VR Thermal Alert | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x1E6` |
| `0x53C` | `05 / 30 / 0C` | 1B | PROCHOT Response | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x1E7` |
| `0x53B` | `05 / 30 / 0B` | 1B | PROCHOT Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x1E8` |
| `0x537` | `05 / 30 / 07` | 1B | ACPI 3.0 T-States | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Hiển thị | `0x1E9` |

<a id="form-0x27f4"></a>
#### Form `0x27F4`: Platform Thermal Configuration *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Thermal Configuration > Platform Thermal Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 22

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x68B` | `06 / 80 / 0B` | 1B | Automatic Thermal Reporting | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x1EA` |
| `0x2C2` | `02 / C0 / 02` | 1B | Critical Trip Point | One Of | `0x7F` = 127 C · **`0x77` = 119 C (POR)** · `0x6F` = 111 C · `0x67` = 103 C · `0x64` = 100 C · `0x5F` = 95 C · `0x57` = 87 C · `0x4F` = 79 C · `0x47` = 71 C · `0x3F` = 63 C · `0x37` = 55 C · `0x2F` = 47 C · `0x27` = 39 C · `0x1F` = 31 C · `0x17` = 23 C · `0xF` = 15 C | `0x77` (119 C (POR)) | Menu ẩn (Orphan) | `0x1EB` |
| `0x2BE` | `02 / B0 / 0E` | 1B | Active Trip Point 0 | One Of | `0x7F` = Disabled · `0xF` = 15 C · `0x17` = 23 C · `0x1F` = 31 C · `0x27` = 39 C · `0x2F` = 47 C · `0x37` = 55 C · `0x3F` = 63 C · **`0x47` = 71 C** · `0x4F` = 79 C · `0x57` = 87 C · `0x5F` = 95 C · `0x67` = 103 C · `0x6F` = 111 C · `0x77` = 119 C (POR) | `0x47` (71 C) | Menu ẩn (Orphan) | `0x1EC` |
| `0x2C0` | `02 / C0 / 00` | 1B | Active Trip Point 0 Fan Speed | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x1ED` |
| `0x2BD` | `02 / B0 / 0D` | 1B | Active Trip Point 1 | One Of | `0x7F` = Disabled · `0xF` = 15 C · `0x17` = 23 C · `0x1F` = 31 C · `0x27` = 39 C · `0x2F` = 47 C · **`0x37` = 55 C** · `0x3F` = 63 C · `0x47` = 71 C · `0x4F` = 79 C · `0x57` = 87 C · `0x5F` = 95 C · `0x67` = 103 C · `0x6F` = 111 C · `0x77` = 119 C (POR) | `0x37` (55 C) | Menu ẩn (Orphan) | `0x1EE` |
| `0x2BF` | `02 / B0 / 0F` | 1B | Active Trip Point 1 Fan Speed | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `1` [Dec] | `0x4B` (75) | Menu ẩn (Orphan) | `0x1EF` |
| `0x2C1` | `02 / C0 / 01` | 1B | Passive Trip Point | One Of | `0x77` = 119 C (POR) · `0x6F` = 111 C · `0x67` = 103 C · **`0x5F` = 95 C** · `0x57` = 87 C · `0x4F` = 79 C · `0x47` = 71 C · `0x3F` = 63 C · `0x37` = 55 C · `0x2F` = 47 C · `0x27` = 39 C · `0x1F` = 31 C · `0x17` = 23 C · `0xF` = 15 C · `0x7F` = Disabled | `0x5F` (95 C) | Menu ẩn (Orphan) | `0x1F0` |
| `0x2C3` | `02 / C0 / 03` | 1B | Passive TC1 Value | Numeric | Khoảng `0x1`..`0x10` (1..16), Step `1` [Dec] | `0x1` | Menu ẩn (Orphan) | `0x1F1` |
| `0x2C4` | `02 / C0 / 04` | 1B | Passive TC2 Value | Numeric | Khoảng `0x1`..`0x10` (1..16), Step `1` [Dec] | `0x5` | Menu ẩn (Orphan) | `0x1F2` |
| `0x2C5` | `02 / C0 / 05` | 1B | Passive TSP Value | Numeric | Khoảng `0x2`..`0x20` (2..32), Step `0x2` [Dec] | `0xA` (10) | Menu ẩn (Orphan) | `0x1F3` |
| `0x2C6` | `02 / C0 / 06` | 1B | Active Trip Points | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x1F4` |
| `0x2C7` | `02 / C0 / 07` | 1B | Passive Trip Points | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x1F5` |
| `0x2C8` | `02 / C0 / 08` | 1B | Critical Trip Points | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x1F6` |
| `0x2CC` | `02 / C0 / 0C` | 1B | PCH Thermal Device | One Of | `0x0` = Disabled · **`0x1` = Enabled in PCI mode** · `0x2` = Enabled in ACPI mode | `0x1` (Enabled in PCI mode) | Menu ẩn (Orphan) | `0x1F7` |
| `0x2CF` | `02 / C0 / 0F` | 1B | PCH Temp Read | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Menu ẩn (Orphan) | `0x1F8` |
| `0x2CE` | `02 / C0 / 0E` | 1B | CPU Energy Read | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Menu ẩn (Orphan) | `0x1F9` |
| `0x2CD` | `02 / C0 / 0D` | 1B | CPU Temp Read | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Menu ẩn (Orphan) | `0x1FA` |
| `0x2D0` | `02 / D0 / 00` | 1B | Alert Enable Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x1FB` |
| `0x2D1` | `02 / D0 / 01` | 1B | PCH Alert | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x1FC` |
| `0x2D2` | `02 / D0 / 02` | 1B | DIMM Alert | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x1FD` |
| `0x2D3` | `02 / D0 / 03` | 1B | CPU Temp | Numeric | Khoảng `0x1`..`0x6E` (1..110), Step `1` [Dec] | `0x48` (72) | Menu ẩn (Orphan) | `0x1FE` |
| `0x2D4` | `02 / D0 / 04` | 1B | CPU Fan Speed | Numeric | Khoảng `0x1`..`0x64` (1..100), Step `1` [Dec] | `0x41` (65) | Menu ẩn (Orphan) | `0x1FF` |

<a id="form-0x27f5"></a>
#### Form `0x27F5`: DPTF Configuration *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Thermal Configuration > DPTF Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 143

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x2D5` | `02 / D0 / 05` | 1B | DPTF | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x200` |
| `0x2D6` | `02 / D0 / 06` | 1B | DPTF Configuration | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x201` |
| `0x2D7` | `02 / D0 / 07` | 1B | Processor Thermal Device | One Of | `0x0` = Disabled · **`0x1` = SA Thermal Device** | `0x1` (SA Thermal Device) | Menu ẩn (Orphan) | `0x202` |
| `0x2D8` | `02 / D0 / 08` | 1B | Active Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x56` (86) | Menu ẩn (Orphan) | `0x203` |
| `0x2D9` | `02 / D0 / 09` | 1B | Passive Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x59` (89) | Menu ẩn (Orphan) | `0x204` |
| `0x2DA` | `02 / D0 / 0A` | 1B | Critical Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x62` (98) | Menu ẩn (Orphan) | `0x205` |
| `0x2DB` | `02 / D0 / 0B` | 1B | S3/CS Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x5F` (95) | Menu ẩn (Orphan) | `0x206` |
| `0x2DC` | `02 / D0 / 0C` | 1B | Hot Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x61` (97) | Menu ẩn (Orphan) | `0x207` |
| `0x2DD` | `02 / D0 / 0D` | 1B | Thermal Sampling Period | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x208` |
| `0x2DE` | `02 / D0 / 0E` | 4B (LE) | PPCC Step Size | One Of | **`0x1F4` = 0.5 Watts** · `0x3E8` = 1.0 Watts · `0x5DC` = 1.5 Watts · `0x7D0` = 2.0 Watts | `0x1F4` (0.5 Watts) | Menu ẩn (Orphan) | `0x209` |
| `0x2E7` | `02 / E0 / 07` | 2B (LE) | Minimum Power Limit 0 | Numeric | Khoảng `0x0`..`0x7530` (0..30000), Step `0x7D` [Dec] | `0x7D` (125) | Menu ẩn (Orphan) | `0x20A` |
| `0x2E9` | `02 / E0 / 09` | 2B (LE) | Minimum Power Limit 1 | Numeric | Khoảng `0x0`..`0x7530` (0..30000), Step `0x7D` [Dec] | `0x7D` (125) | Menu ẩn (Orphan) | `0x20B` |
| `0x2EB` | `02 / E0 / 0B` | 2B (LE) | Minimum Power Limit 2 | Numeric | Khoảng `0x0`..`0x7530` (0..30000), Step `0x7D` [Dec] | `0x7D` (125) | Menu ẩn (Orphan) | `0x20C` |
| `0x2E2` | `02 / E0 / 02` | 1B | CLPO Enable | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x20D` |
| `0x2E3` | `02 / E0 / 03` | 1B | CLPO Start PState | Numeric | Khoảng `0x0`..`0x10` (0..16), Step `1` [Dec] | `0x10` (16) | Menu ẩn (Orphan) | `0x20E` |
| `0x2E4` | `02 / E0 / 04` | 1B | CLPO Step Size | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `1` [Dec] | `0x32` (50) | Menu ẩn (Orphan) | `0x20F` |
| `0x2E5` | `02 / E0 / 05` | 1B | CLPO Power Control | One Of | `0x0` = Disabled · **`0x1` = SMT Off lining** · `0x2` = Core Off lining | `0x1` (SMT Off lining) | Menu ẩn (Orphan) | `0x210` |
| `0x2E6` | `02 / E0 / 06` | 1B | CLPO Performance Control | One Of | `0x0` = Disabled · `0x1` = SMT Off lining · **`0x2` = Core Off lining** | `0x2` (Core Off lining) | Menu ẩn (Orphan) | `0x211` |
| `0x2ED` | `02 / E0 / 0D` | 1B | ConfigTDP | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x212` |
| `0x2EE` | `02 / E0 / 0E` | 1B | LPM | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x213` |
| `0x2EF` | `02 / E0 / 0F` | 1B | CLPM | One Of | **`0x0` = Disable LPM** · `0x1` = Enable LPM · `0x2` = Application Specific LPM · `0x3` = Use the LPM setting as requested by the OS | `0x0` (Disable LPM) | Menu ẩn (Orphan) | `0x214` |
| `0x2F0` | `02 / F0 / 00` | 1B | CEUC | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x215` |
| `0x2F1` | `02 / F0 / 01` | 2B (LE) | Graphics Freq | Numeric | Khoảng `0x190`..`0x320` (400..800), Step `1` [Dec] | `0x190` (400) | Menu ẩn (Orphan) | `0x216` |
| `0x2FA` | `02 / F0 / 0A` | 1B | FAN1 Device | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x217` |
| `0x2FB` | `02 / F0 / 0B` | 1B | FAN2 Device | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x218` |
| `0x2FC` | `02 / F0 / 0C` | 1B | Display participant | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan), Chung offset (2 mục) | `0x219` |
| `0x2FE` | `02 / F0 / 0E` | 1B | Display Low Limit | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `1` [Dec] | `0x1E` (30) | Menu ẩn (Orphan) | `0x21A` |
| `0x2FD` | `02 / F0 / 0D` | 1B | Display High Limit | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `1` [Dec] | `0x50` (80) | Menu ẩn (Orphan) | `0x21B` |
| `0x2FF` | `02 / F0 / 0F` | 1B | Wireless Participant participant | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x21C` |
| `0x300` | `03 / 00 / 00` | 1B | Active Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x3F` (63) | Menu ẩn (Orphan) | `0x21D` |
| `0x301` | `03 / 00 / 01` | 1B | Passive Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x47` (71) | Menu ẩn (Orphan) | `0x21E` |
| `0x302` | `03 / 00 / 02` | 1B | Critical Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x67` (103) | Menu ẩn (Orphan) | `0x21F` |
| `0x303` | `03 / 00 / 03` | 1B | S3/CS Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x220` |
| `0x304` | `03 / 00 / 04` | 1B | Hot Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x5F` (95) | Menu ẩn (Orphan) | `0x221` |
| `0x305` | `03 / 00 / 05` | 1B | WWAN participant | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x222` |
| `0x306` | `03 / 00 / 06` | 1B | Active Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x3F` (63) | Menu ẩn (Orphan) | `0x223` |
| `0x307` | `03 / 00 / 07` | 1B | Passive Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x47` (71) | Menu ẩn (Orphan) | `0x224` |
| `0x308` | `03 / 00 / 08` | 1B | Critical Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x67` (103) | Menu ẩn (Orphan) | `0x225` |
| `0x309` | `03 / 00 / 09` | 1B | S3/CS Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x226` |
| `0x30A` | `03 / 00 / 0A` | 1B | Hot Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x5F` (95) | Menu ẩn (Orphan) | `0x227` |
| `0x311` | `03 / 10 / 01` | 1B | Charger participant | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x228` |
| `0x312` | `03 / 10 / 02` | 1B | Power participant | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x229` |
| `0x313` | `03 / 10 / 03` | 2B (LE) | DPTF Power Sampling Period | Numeric | Khoảng `0x0`..`0x3E8` (0..1000), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x22A` |
| `0x316` | `03 / 10 / 06` | 1B | PerC participant | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x22B` |
| `0x317` | `03 / 10 / 07` | 1B | Active Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x3F` (63) | Menu ẩn (Orphan) | `0x22C` |
| `0x318` | `03 / 10 / 08` | 1B | Passive Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x47` (71) | Menu ẩn (Orphan) | `0x22D` |
| `0x319` | `03 / 10 / 09` | 1B | Critical Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x67` (103) | Menu ẩn (Orphan) | `0x22E` |
| `0x31A` | `03 / 10 / 0A` | 1B | S3/CS Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x61` (97) | Menu ẩn (Orphan) | `0x22F` |
| `0x31B` | `03 / 10 / 0B` | 1B | Hot Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x230` |
| `0x31C` | `03 / 10 / 0C` | 1B | IVCAM participant | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x231` |
| `0x31D` | `03 / 10 / 0D` | 1B | Active Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x3F` (63) | Menu ẩn (Orphan) | `0x232` |
| `0x31E` | `03 / 10 / 0E` | 1B | Passive Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x47` (71) | Menu ẩn (Orphan) | `0x233` |
| `0x31F` | `03 / 10 / 0F` | 1B | Critical Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x67` (103) | Menu ẩn (Orphan) | `0x234` |
| `0x320` | `03 / 20 / 00` | 1B | S3/CS Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x61` (97) | Menu ẩn (Orphan) | `0x235` |
| `0x321` | `03 / 20 / 01` | 1B | Hot Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x236` |
| `0x322` | `03 / 20 / 02` | 1B | Storage participant | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x237` |
| `0x323` | `03 / 20 / 03` | 1B | Active Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x3F` (63) | Menu ẩn (Orphan) | `0x238` |
| `0x324` | `03 / 20 / 04` | 1B | Passive Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x47` (71) | Menu ẩn (Orphan) | `0x239` |
| `0x325` | `03 / 20 / 05` | 1B | Critical Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x67` (103) | Menu ẩn (Orphan) | `0x23A` |
| `0x326` | `03 / 20 / 06` | 1B | S3/CS Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x23B` |
| `0x327` | `03 / 20 / 07` | 1B | Hot Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x5F` (95) | Menu ẩn (Orphan) | `0x23C` |
| `0x328` | `03 / 20 / 08` | 1B | Virtual Sensor participant 1 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x23D` |
| `0x329` | `03 / 20 / 09` | 1B | Active Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x50` (80) | Menu ẩn (Orphan) | `0x23E` |
| `0x32A` | `03 / 20 / 0A` | 1B | Passive Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x37` (55) | Menu ẩn (Orphan) | `0x23F` |
| `0x32B` | `03 / 20 / 0B` | 1B | Critical Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x240` |
| `0x32D` | `03 / 20 / 0D` | 1B | Hot Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x61` (97) | Menu ẩn (Orphan) | `0x241` |
| `0x32C` | `03 / 20 / 0C` | 1B | S3/CS Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x5F` (95) | Menu ẩn (Orphan) | `0x242` |
| `0x32E` | `03 / 20 / 0E` | 1B | Virtual Sensor participant 2 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x243` |
| `0x32F` | `03 / 20 / 0F` | 1B | Active Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x50` (80) | Menu ẩn (Orphan) | `0x244` |
| `0x330` | `03 / 30 / 00` | 1B | Passive Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x37` (55) | Menu ẩn (Orphan) | `0x245` |
| `0x331` | `03 / 30 / 01` | 1B | Critical Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x246` |
| `0x333` | `03 / 30 / 03` | 1B | Hot Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x61` (97) | Menu ẩn (Orphan) | `0x247` |
| `0x332` | `03 / 30 / 02` | 1B | S3/CS Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x5F` (95) | Menu ẩn (Orphan) | `0x248` |
| `0x334` | `03 / 30 / 04` | 1B | Sensor Device 1 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x249` |
| `0x335` | `03 / 30 / 05` | 1B | Active Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x3F` (63) | Menu ẩn (Orphan) | `0x24A` |
| `0x336` | `03 / 30 / 06` | 1B | Passive Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x47` (71) | Menu ẩn (Orphan) | `0x24B` |
| `0x337` | `03 / 30 / 07` | 1B | Critical Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x67` (103) | Menu ẩn (Orphan) | `0x24C` |
| `0x338` | `03 / 30 / 08` | 1B | S3/CS Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x24D` |
| `0x339` | `03 / 30 / 09` | 1B | Hot Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x24E` |
| `0x33A` | `03 / 30 / 0A` | 1B | Thermal Sampling Period | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x24F` |
| `0x33B` | `03 / 30 / 0B` | 1B | Sensor Device 2 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x250` |
| `0x33C` | `03 / 30 / 0C` | 1B | Active Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x3F` (63) | Menu ẩn (Orphan) | `0x251` |
| `0x33D` | `03 / 30 / 0D` | 1B | Passive Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x47` (71) | Menu ẩn (Orphan) | `0x252` |
| `0x33E` | `03 / 30 / 0E` | 1B | Critical Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x67` (103) | Menu ẩn (Orphan) | `0x253` |
| `0x33F` | `03 / 30 / 0F` | 1B | S3/CS Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x254` |
| `0x340` | `03 / 40 / 00` | 1B | Hot Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x255` |
| `0x341` | `03 / 40 / 01` | 1B | Thermal Sampling Period | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x256` |
| `0x342` | `03 / 40 / 02` | 1B | Sensor Device 3 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x257` |
| `0x343` | `03 / 40 / 03` | 1B | Active Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x3F` (63) | Menu ẩn (Orphan) | `0x258` |
| `0x344` | `03 / 40 / 04` | 1B | Passive Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x47` (71) | Menu ẩn (Orphan) | `0x259` |
| `0x345` | `03 / 40 / 05` | 1B | Critical Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x67` (103) | Menu ẩn (Orphan) | `0x25A` |
| `0x346` | `03 / 40 / 06` | 1B | S3/CS Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x25B` |
| `0x347` | `03 / 40 / 07` | 1B | Hot Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x25C` |
| `0x348` | `03 / 40 / 08` | 1B | Thermal Sampling Period | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x25D` |
| `0x349` | `03 / 40 / 09` | 1B | Sensor Device 4 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x25E` |
| `0x34A` | `03 / 40 / 0A` | 1B | Active Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x3F` (63) | Menu ẩn (Orphan) | `0x25F` |
| `0x34B` | `03 / 40 / 0B` | 1B | Passive Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x47` (71) | Menu ẩn (Orphan) | `0x260` |
| `0x34C` | `03 / 40 / 0C` | 1B | Critical Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x67` (103) | Menu ẩn (Orphan) | `0x261` |
| `0x34D` | `03 / 40 / 0D` | 1B | S3/CS Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x262` |
| `0x34E` | `03 / 40 / 0E` | 1B | Hot Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x5F` (95) | Menu ẩn (Orphan) | `0x263` |
| `0x34F` | `03 / 40 / 0F` | 1B | Thermal Sampling Period | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x264` |
| `0x350` | `03 / 50 / 00` | 1B | Sensor Device 5 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x265` |
| `0x351` | `03 / 50 / 01` | 1B | Active Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x6E` (110) | Menu ẩn (Orphan) | `0x266` |
| `0x352` | `03 / 50 / 02` | 1B | Passive Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x73` (115) | Menu ẩn (Orphan) | `0x267` |
| `0x353` | `03 / 50 / 03` | 1B | Critical Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x7F` (127) | Menu ẩn (Orphan) | `0x268` |
| `0x354` | `03 / 50 / 04` | 1B | S3/CS Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x7C` (124) | Menu ẩn (Orphan) | `0x269` |
| `0x355` | `03 / 50 / 05` | 1B | Hot Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x79` (121) | Menu ẩn (Orphan) | `0x26A` |
| `0x356` | `03 / 50 / 06` | 1B | Thermal Sampling Period | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x26B` |
| `0x36C` | `03 / 60 / 0C` | 1B | Generic Device 1 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x26C` |
| `0x36D` | `03 / 60 / 0D` | 1B | Active Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x3F` (63) | Menu ẩn (Orphan) | `0x26D` |
| `0x36E` | `03 / 60 / 0E` | 1B | Passive Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x47` (71) | Menu ẩn (Orphan) | `0x26E` |
| `0x36F` | `03 / 60 / 0F` | 1B | Critical Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x67` (103) | Menu ẩn (Orphan) | `0x26F` |
| `0x370` | `03 / 70 / 00` | 1B | S3/CS Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x270` |
| `0x371` | `03 / 70 / 01` | 1B | Hot Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x5F` (95) | Menu ẩn (Orphan) | `0x271` |
| `0x372` | `03 / 70 / 02` | 1B | Thermal Sampling Period | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `1` [Dec] | `0x32` (50) | Menu ẩn (Orphan) | `0x272` |
| `0x373` | `03 / 70 / 03` | 1B | Generic Device 2 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x273` |
| `0x374` | `03 / 70 / 04` | 1B | Active Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x3F` (63) | Menu ẩn (Orphan) | `0x274` |
| `0x375` | `03 / 70 / 05` | 1B | Passive Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x47` (71) | Menu ẩn (Orphan) | `0x275` |
| `0x376` | `03 / 70 / 06` | 1B | Critical Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x67` (103) | Menu ẩn (Orphan) | `0x276` |
| `0x377` | `03 / 70 / 07` | 1B | S3/CS Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x277` |
| `0x378` | `03 / 70 / 08` | 1B | Hot Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x5F` (95) | Menu ẩn (Orphan) | `0x278` |
| `0x379` | `03 / 70 / 09` | 1B | Thermal Sampling Period | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `1` [Dec] | `0x32` (50) | Menu ẩn (Orphan) | `0x279` |
| `0x37A` | `03 / 70 / 0A` | 1B | Generic Device 3 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x27A` |
| `0x37B` | `03 / 70 / 0B` | 1B | Active Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x3F` (63) | Menu ẩn (Orphan) | `0x27B` |
| `0x37C` | `03 / 70 / 0C` | 1B | Passive Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x47` (71) | Menu ẩn (Orphan) | `0x27C` |
| `0x37D` | `03 / 70 / 0D` | 1B | Critical Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x67` (103) | Menu ẩn (Orphan) | `0x27D` |
| `0x37E` | `03 / 70 / 0E` | 1B | S3/CS Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x27E` |
| `0x37F` | `03 / 70 / 0F` | 1B | Hot Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x5F` (95) | Menu ẩn (Orphan) | `0x27F` |
| `0x380` | `03 / 80 / 00` | 1B | Thermal Sampling Period | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `1` [Dec] | `0x32` (50) | Menu ẩn (Orphan) | `0x280` |
| `0x381` | `03 / 80 / 01` | 1B | Generic Device 4 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x281` |
| `0x382` | `03 / 80 / 02` | 1B | Active Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x3F` (63) | Menu ẩn (Orphan) | `0x282` |
| `0x383` | `03 / 80 / 03` | 1B | Passive Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x47` (71) | Menu ẩn (Orphan) | `0x283` |
| `0x384` | `03 / 80 / 04` | 1B | Critical Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x67` (103) | Menu ẩn (Orphan) | `0x284` |
| `0x385` | `03 / 80 / 05` | 1B | S3/CS Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x285` |
| `0x386` | `03 / 80 / 06` | 1B | Hot Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x5F` (95) | Menu ẩn (Orphan) | `0x286` |
| `0x387` | `03 / 80 / 07` | 1B | Thermal Sampling Period | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `1` [Dec] | `0x32` (50) | Menu ẩn (Orphan) | `0x287` |
| `0x388` | `03 / 80 / 08` | 1B | Generic Device 5 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x288` |
| `0x389` | `03 / 80 / 09` | 1B | Active Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x2B` (43) | Menu ẩn (Orphan) | `0x289` |
| `0x38A` | `03 / 80 / 0A` | 1B | Passive Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x2A` (42) | Menu ẩn (Orphan) | `0x28A` |
| `0x38B` | `03 / 80 / 0B` | 1B | Critical Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x28B` |
| `0x38C` | `03 / 80 / 0C` | 1B | S3/CS Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x28C` |
| `0x38D` | `03 / 80 / 0D` | 1B | Hot Thermal Trip Point | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x28D` |
| `0x38E` | `03 / 80 / 0E` | 1B | Thermal Sampling Period | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `1` [Dec] | `0x32` (50) | Menu ẩn (Orphan) | `0x28E` |

<a id="form-0x27f6"></a>
#### Form `0x27F6`: Policy Configuration *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Thermal Configuration > DPTF Configuration > Policy Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 29

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x3A4` | `03 / A0 / 04` | 1B | Active Policy | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x290` |
| `0x3A5` | `03 / A0 / 05` | 1B | Passive Policy | One Of | **`0x1` = Passive Policy 1.0** · `0x2` = Passive Policy 2.0 · `0x0` = Disabled | `0x1` (Passive Policy 1.0) | Menu ẩn (Orphan) | `0x291` |
| `0x3A6` | `03 / A0 / 06` | 1B | TRT Revision | One Of | `0x0` = Traditional · **`0x1` = Priority** | `0x1` (Priority) | Menu ẩn (Orphan) | `0x292` |
| `0x3A7` | `03 / A0 / 07` | 1B | Critical Policy | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x293` |
| `0x3A8` | `03 / A0 / 08` | 1B | Cooling Mode Policy | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x294` |
| `0x3A9` | `03 / A0 / 09` | 1B | Platform Noise Mitigation | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x295` |
| `0x315` | `03 / 10 / 05` | 1B | Power Boss | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x296` |
| `0x3AA` | `03 / A0 / 0A` | 1B | Hardware Duty Cycling | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x297` |
| `0x3AB` | `03 / A0 / 0B` | 1B | Adaptive Performance | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x298` |
| `0x3AC` | `03 / A0 / 0C` | 1B | Virtual Sensor | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x299` |
| `0x3BA` | `03 / B0 / 0A` | 1B | Design Variable 0 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x29A` |
| `0x3BB` | `03 / B0 / 0B` | 1B | Design Variable 1 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x29B` |
| `0x3BC` | `03 / B0 / 0C` | 1B | Design Variable 2 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x29C` |
| `0x3BD` | `03 / B0 / 0D` | 1B | Design Variable 3 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x29D` |
| `0x3BE` | `03 / B0 / 0E` | 1B | Design Variable 4 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x29E` |
| `0x3BF` | `03 / B0 / 0F` | 1B | Design Variable 5 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x29F` |
| `0x3AD` | `03 / A0 / 0D` | 1B | PPCC Object | One Of | `0x1` = Disabled · **`0x0` = Enabled** | `0x0` (Enabled) | Menu ẩn (Orphan) | `0x2A0` |
| `0x3AE` | `03 / A0 / 0E` | 1B | PDRT Object | One Of | `0x1` = Disabled · **`0x0` = Enabled** | `0x0` (Enabled) | Menu ẩn (Orphan) | `0x2A1` |
| `0x3AF` | `03 / A0 / 0F` | 1B | ARTG Object | One Of | `0x1` = Disabled · **`0x0` = Enabled** | `0x0` (Enabled) | Menu ẩn (Orphan) | `0x2A2` |
| `0x3B0` | `03 / B0 / 00` | 1B | PMAX Object | One Of | `0x1` = Disabled · **`0x0` = Enabled** | `0x0` (Enabled) | Menu ẩn (Orphan) | `0x2A3` |
| `0x3B1` | `03 / B0 / 01` | 1B | _TMP 1 Object | One Of | **`0x1` = Disabled** · `0x0` = Enabled | `0x1` (Disabled) | Menu ẩn (Orphan) | `0x2A4` |
| `0x3B2` | `03 / B0 / 02` | 1B | _TMP 2 Object | One Of | **`0x1` = Disabled** · `0x0` = Enabled | `0x1` (Disabled) | Menu ẩn (Orphan), Ẩn cứng | `0x2A5` |
| `0x3B3` | `03 / B0 / 03` | 1B | _TMP 3 Object | One Of | `0x1` = Disabled · **`0x0` = Enabled** | `0x0` (Enabled) | Menu ẩn (Orphan), Ẩn cứng | `0x2A6` |
| `0x3B4` | `03 / B0 / 04` | 1B | _TMP 4 Object | One Of | `0x1` = Disabled · **`0x0` = Enabled** | `0x0` (Enabled) | Menu ẩn (Orphan), Ẩn cứng | `0x2A7` |
| `0x3B5` | `03 / B0 / 05` | 1B | _TMP 5 Object | One Of | `0x1` = Disabled · **`0x0` = Enabled** | `0x0` (Enabled) | Menu ẩn (Orphan), Ẩn cứng | `0x2A8` |
| `0x3B6` | `03 / B0 / 06` | 1B | _TMP 6 Object | One Of | `0x1` = Disabled · **`0x0` = Enabled** | `0x0` (Enabled) | Menu ẩn (Orphan), Ẩn cứng | `0x2A9` |
| `0x3B7` | `03 / B0 / 07` | 1B | _TMP 7 Object | One Of | `0x1` = Disabled · **`0x0` = Enabled** | `0x0` (Enabled) | Menu ẩn (Orphan), Ẩn cứng | `0x2AA` |
| `0x3B8` | `03 / B0 / 08` | 1B | _TMP 8 Object | One Of | `0x1` = Disabled · **`0x0` = Enabled** | `0x0` (Enabled) | Menu ẩn (Orphan), Ẩn cứng | `0x2AB` |
| `0x3B9` | `03 / B0 / 09` | 1B | Optional Objects | One Of | **`0x1` = Disabled** · `0x0` = Enabled | `0x1` (Disabled) | Menu ẩn (Orphan), Ẩn cứng | `0x2AC` |

<a id="form-0x27f7"></a>
#### Form `0x27F7`: Platform Settings *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Platform Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 75

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x44` | `00 / 40 / 04` | 1B | Firmware Configuration | One Of | `0x0` = Ignore Policy Update · `0x1` = Production · **`0x2` = Test** | `0x2` (Test) | Menu ẩn (Orphan) | `0x2AD` |
| `0x4B4` | `04 / B0 / 04` | 1B | Type C Support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x2AE` |
| `0x2B9` | `02 / B0 / 09` | 1B | PS2 Keyboard and Mouse | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x2AF` |
| `0x2C9` | `02 / C0 / 09` | 1B | Pmic Vcc IO Level | One Of | **`0x7` = Disable Link** · `0x0` = 1.05V · `0x1` = 1.071V · `0x2` = 1.023V · `0x3` = 0.997V · `0x4` = 0.850V · `0x5` = 0.900V · `0x6` = 0.950V | `0x7` (Disable Link) | Menu ẩn (Orphan) | `0x2B0` |
| `0x2CA` | `02 / C0 / 0A` | 1B | Pmic Vddq Level | One Of | **`0x8` = Disable Link** · `0x0` = 0 · `0x1` = 1 · `0x2` = 2 · `0x3` = 3 · `0x4` = 4 · `0x5` = 5 · `0x6` = 6 · `0x7` = 7 | `0x8` (Disable Link) | Menu ẩn (Orphan) | `0x2B1` |
| `0x4B5` | `04 / B0 / 05` | 4B (LE) | HEBC value | Numeric | Khoảng `0x0`..`0xFFFFFFFF` (0..4294967295), Step `1` [Dec] | `0x233F3` (144371) | Menu ẩn (Orphan) | `0x2B2` |
| `0x4B3` | `04 / B0 / 03` | 1B | SLP_S0# Voltage Margining | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x2B3` |
| `0x45B` | `04 / 50 / 0B` | 1B | Audio Connector | One Of | **`0x0` = Type C** · `0x1` = Stacked Jack | `0x0` (Type C) | Menu ẩn (Orphan) | `0x2B4` |
| `0x45E` | `04 / 50 / 0E` | 1B | Enable EInk DFU device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x2B5` |
| `0x3E7` | `03 / E0 / 07` | 1B | Power Sharing Manager | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x2B6` |
| `0x3E8` | `03 / E0 / 08` | 1B | Domain Type SPLC 1 | Numeric | Khoảng `0x1`..`0x32` (1..50), Step `1` [Dec] | `0x9` | Menu ẩn (Orphan) | `0x2B7` |
| `0x3E9` | `03 / E0 / 09` | 4B (LE) | Default Power Limit 1 SPLC | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `1` [Dec] | `0xFA0` (4000) | Menu ẩn (Orphan) | `0x2B8` |
| `0x3ED` | `03 / E0 / 0D` | 4B (LE) | Default Time Window 1 SPLC | Numeric | Khoảng `0x1`..`0x186A0` (1..100000), Step `1` [Dec] | `0x7530` (30000) | Menu ẩn (Orphan) | `0x2B9` |
| `0x3F1` | `03 / F0 / 01` | 1B | Domain Type SPLC 2 | Numeric | Khoảng `0x1`..`0x32` (1..50), Step `1` [Dec] | `0x14` (20) | Menu ẩn (Orphan) | `0x2BA` |
| `0x3F2` | `03 / F0 / 02` | 4B (LE) | Default Power Limit 2 SPLC | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `1` [Dec] | `0xFA0` (4000) | Menu ẩn (Orphan) | `0x2BB` |
| `0x3F6` | `03 / F0 / 06` | 4B (LE) | Default Time Window 2 SPLC | Numeric | Khoảng `0x1`..`0x186A0` (1..100000), Step `1` [Dec] | `0x7530` (30000) | Menu ẩn (Orphan) | `0x2BC` |
| `0x3FA` | `03 / F0 / 0A` | 1B | Domain Type DPLC 1 | Numeric | Khoảng `0x1`..`0x32` (1..50), Step `1` [Dec] | `0x9` | Menu ẩn (Orphan) | `0x2BD` |
| `0x3FB` | `03 / F0 / 0B` | 1B | Domain Preference DPLC 1 | Numeric | Khoảng `0x1`..`0x32` (1..50), Step `1` [Dec] | `0x9` | Menu ẩn (Orphan) | `0x2BE` |
| `0x3FC` | `03 / F0 / 0C` | 2B (LE) | Power Limit Index 1 DPLC | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2BF` |
| `0x3FE` | `03 / F0 / 0E` | 2B (LE) | Default Power Limit 1 DPLC | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `1` [Dec] | `0x4B0` (1200) | Menu ẩn (Orphan) | `0x2C0` |
| `0x400` | `04 / 00 / 00` | 4B (LE) | Default Time Window 1 DPLC | Numeric | Khoảng `0x1`..`0x186A0` (1..100000), Step `1` [Dec] | `0x7530` (30000) | Menu ẩn (Orphan) | `0x2C1` |
| `0x404` | `04 / 00 / 04` | 2B (LE) | Minimum Power Limit 1 DPLC | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `1` [Dec] | `0x4B0` (1200) | Menu ẩn (Orphan) | `0x2C2` |
| `0x406` | `04 / 00 / 06` | 2B (LE) | Maximum Power Limit 1 DPLC | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `1` [Dec] | `0x4B0` (1200) | Menu ẩn (Orphan) | `0x2C3` |
| `0x408` | `04 / 00 / 08` | 2B (LE) | Maximum Time Window 1 DPLC | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `1` [Dec] | `0x3E8` (1000) | Menu ẩn (Orphan) | `0x2C4` |
| `0x40A` | `04 / 00 / 0A` | 1B | Domain Type DPLC 2 | Numeric | Khoảng `0x1`..`0x32` (1..50), Step `1` [Dec] | `0x14` (20) | Menu ẩn (Orphan) | `0x2C5` |
| `0x40B` | `04 / 00 / 0B` | 1B | Domain Preference DPLC 2 | Numeric | Khoảng `0x1`..`0x32` (1..50), Step `1` [Dec] | `0x14` (20) | Menu ẩn (Orphan) | `0x2C6` |
| `0x40C` | `04 / 00 / 0C` | 2B (LE) | Power Limit Index 2 DPLC | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2C7` |
| `0x40E` | `04 / 00 / 0E` | 2B (LE) | Default Power Limit 2 DPLC | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `1` [Dec] | `0x4B0` (1200) | Menu ẩn (Orphan) | `0x2C8` |
| `0x410` | `04 / 10 / 00` | 4B (LE) | Default Time Window 2 DPLC | Numeric | Khoảng `0x1`..`0x186A0` (1..100000), Step `1` [Dec] | `0x7530` (30000) | Menu ẩn (Orphan) | `0x2C9` |
| `0x414` | `04 / 10 / 04` | 2B (LE) | Minimum Power Limit 2 DPLC | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `1` [Dec] | `0x4B0` (1200) | Menu ẩn (Orphan) | `0x2CA` |
| `0x416` | `04 / 10 / 06` | 2B (LE) | Maximum Power Limit 2 DPLC | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `1` [Dec] | `0x4B0` (1200) | Menu ẩn (Orphan) | `0x2CB` |
| `0x418` | `04 / 10 / 08` | 2B (LE) | Default Time Window 2 SPLC | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `1` [Dec] | `0x3E8` (1000) | Menu ẩn (Orphan) | `0x2CC` |
| `0x41A` | `04 / 10 / 0A` | 1B | Wireless device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x2CD` |
| `0x41B` | `04 / 10 / 0B` | 1B | Domain Type SPLC 1 | Numeric | Khoảng `0x0`..`0x14` (0..20), Step `1` [Dec] | `0x7` | Menu ẩn (Orphan) | `0x2CE` |
| `0x41C` | `04 / 10 / 0C` | 2B (LE) | Default Power Limit | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `1` [Dec] | `0x640` (1600) | Menu ẩn (Orphan) | `0x2CF` |
| `0x41E` | `04 / 10 / 0E` | 4B (LE) | Default Time Window | Numeric | Khoảng `0x1`..`0x186A0` (1..100000), Step `1` [Dec] | `0x7530` (30000) | Menu ẩn (Orphan) | `0x2D0` |
| `0x422` | `04 / 20 / 02` | 1B | Domain Type SPLC 2 | Numeric | Khoảng `0x0`..`0x14` (0..20), Step `1` [Dec] | `0x10` (16) | Menu ẩn (Orphan) | `0x2D1` |
| `0x423` | `04 / 20 / 03` | 2B (LE) | Default Power Limit | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `1` [Dec] | `0x640` (1600) | Menu ẩn (Orphan) | `0x2D2` |
| `0x425` | `04 / 20 / 05` | 4B (LE) | Default Time Window | Numeric | Khoảng `0x1`..`0x186A0` (1..100000), Step `1` [Dec] | `0x7530` (30000) | Menu ẩn (Orphan) | `0x2D3` |
| `0x429` | `04 / 20 / 09` | 1B | Domain Type SPLC 3 | Numeric | Khoảng `0x0`..`0x14` (0..20), Step `1` [Dec] | `0x14` (20) | Menu ẩn (Orphan) | `0x2D4` |
| `0x42A` | `04 / 20 / 0A` | 2B (LE) | Default Power Limit | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `1` [Dec] | `0x41A` (1050) | Menu ẩn (Orphan) | `0x2D5` |
| `0x42C` | `04 / 20 / 0C` | 4B (LE) | Default Time Window | Numeric | Khoảng `0x1`..`0x186A0` (1..100000), Step `1` [Dec] | `0x7530` (30000) | Menu ẩn (Orphan) | `0x2D6` |
| `0x430` | `04 / 30 / 00` | 1B | TRxDelay_A | Numeric | Khoảng `0x1`..`0x64` (1..100), Step `1` [Dec] | `0x32` (50) | Menu ẩn (Orphan) | `0x2D7` |
| `0x431` | `04 / 30 / 01` | 1B | TRxCableLength_A | Numeric | Khoảng `0x1`..`0x64` (1..100), Step `1` [Dec] | `0x32` (50) | Menu ẩn (Orphan) | `0x2D8` |
| `0x432` | `04 / 30 / 02` | 1B | TRxDelay_B | Numeric | Khoảng `0x1`..`0x64` (1..100), Step `1` [Dec] | `0x32` (50) | Menu ẩn (Orphan) | `0x2D9` |
| `0x433` | `04 / 30 / 03` | 1B | TRxCableLength_B | Numeric | Khoảng `0x1`..`0x64` (1..100), Step `1` [Dec] | `0x32` (50) | Menu ẩn (Orphan) | `0x2DA` |
| `0x434` | `04 / 30 / 04` | 1B | Domain Type | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `1` [Dec] | `0x7` | Menu ẩn (Orphan) | `0x2DB` |
| `0x435` | `04 / 30 / 05` | 2B (LE) | Country Identifier | Numeric | Khoảng `0x1`..`0xFFFF` (1..65535), Step `1` [Dec] | `0x4150` (16720) | Menu ẩn (Orphan) | `0x2DC` |
| `0x437` | `04 / 30 / 07` | 1B | Domain Type | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `1` [Dec] | `0x10` (16) | Menu ẩn (Orphan) | `0x2DD` |
| `0x438` | `04 / 30 / 08` | 2B (LE) | Country Identifier | Numeric | Khoảng `0x1`..`0xFFFF` (1..65535), Step `1` [Dec] | `0x4150` (16720) | Menu ẩn (Orphan) | `0x2DE` |
| `0x43A` | `04 / 30 / 0A` | 1B | WiFi SAR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x2DF` |
| `0x43B` | `04 / 30 / 0B` | 1B | SAR 2400 MHz Chain A | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2E0` |
| `0x43C` | `04 / 30 / 0C` | 1B | SAR 5150-5350 MHz Chain A | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2E1` |
| `0x43D` | `04 / 30 / 0D` | 1B | SAR 5350-5470 MHz Chain A | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2E2` |
| `0x43E` | `04 / 30 / 0E` | 1B | SAR 5470-5725 MHz Chain A | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2E3` |
| `0x43F` | `04 / 30 / 0F` | 1B | SAR 5725-5950 MHz Chain A | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2E4` |
| `0x440` | `04 / 40 / 00` | 1B | SAR 2400 MHz Chain B | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2E5` |
| `0x441` | `04 / 40 / 01` | 1B | SAR 5150-5350 MHz Chain B | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2E6` |
| `0x442` | `04 / 40 / 02` | 1B | SAR 5350-5470 MHz Chain B | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2E7` |
| `0x443` | `04 / 40 / 03` | 1B | SAR 5470-5725 MHz Chain B | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2E8` |
| `0x444` | `04 / 40 / 04` | 1B | SAR 5725-5950 MHz Chain B | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2E9` |
| `0x445` | `04 / 40 / 05` | 1B | Wigig RFE | One Of | `0x0` = Disabled · `0x1` = Enabled | — | Menu ẩn (Orphan) | `0x2EA` |
| `0x446` | `04 / 40 / 06` | 1B | RFE WiGig Ch1 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2EB` |
| `0x447` | `04 / 40 / 07` | 1B | RFE WiGig Ch2 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2EC` |
| `0x448` | `04 / 40 / 08` | 1B | RFE WiGig Ch3 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2ED` |
| `0x449` | `04 / 40 / 09` | 1B | RFE WiGig Ch4 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2EE` |
| `0x44A` | `04 / 40 / 0A` | 4B (LE) | AWV Class Index | Numeric | Khoảng `0x0`..`0xFFFFFFFF` (0..4294967295), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2EF` |
| `0x45C` | `04 / 50 / 0C` | 1B | Enable Wireless Charge Support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x2F0` |
| `0x45D` | `04 / 50 / 0D` | 1B | Enable FFU Support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x2F1` |
| `0x4B0` | `04 / B0 / 00` | 1B | HID Event Filter Driver | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x2F2` |
| `0x4B1` | `04 / B0 / 01` | 1B | SSIC_7160_7260_INIT | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x2F3` |
| `0x4BA` | `04 / B0 / 0A` | 1B | Enable WWAN | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x2F4` |
| `0x4B9` | `04 / B0 / 09` | 1B | Delay to wait for WWAN device to be ready before SAR reset. | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x8` | Menu ẩn (Orphan) | `0x2F5` |
| `0x4BB` | `04 / B0 / 0B` | 1B | Type-C BSSB Mode | One Of | `0x0` = Mode 0 · **`0x1` = Mode 1** | `0x1` (Mode 1) | Menu ẩn (Orphan) | `0x2F6` |
| `0x4BD` | `04 / B0 / 0D` | 1B | Alternate Mode Synch Delay | Numeric | Khoảng `0x0`..`0x32` (0..50), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2F7` |

<a id="form-0x27f8"></a>
#### Form `0x27F8`: Realsense 3D Camera Settings *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Realsense 3D Camera Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 10

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x3D4` | `03 / D0 / 04` | 1B | RTD3 Camera Support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x2F8` |
| `0x44E` | `04 / 40 / 0E` | 1B | Select Camera | One Of | **`0x1` = Ivcam** · `0x2` = Double Springs | `0x1` (Ivcam) | Menu ẩn (Orphan), Mờ có ĐK | `0x2F9` |
| `0x451` | `04 / 50 / 01` | 2B (LE) | Delay needed for Ivcam power on | Numeric | Khoảng `0x0`..`0x1388` (0..5000), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2FA` |
| `0x453` | `04 / 50 / 03` | 2B (LE) | Delay needed for Ivcam power off | Numeric | Khoảng `0x0`..`0x1388` (0..5000), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2FB` |
| `0x455` | `04 / 50 / 05` | 1B | Rotation | One Of | **`0x0` = 0** · `0x2` = 90 · `0x4` = 180 · `0x6` = 270 | `0x0` (0) | Menu ẩn (Orphan) | `0x2FC` |
| `0x44F` | `04 / 40 / 0F` | 1B | DFU support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x2FD` |
| `0x450` | `04 / 50 / 00` | 1B | Wake support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x2FE` |
| `0x456` | `04 / 50 / 06` | 2B (LE) | Delay needed for DS camera power on | Numeric | Khoảng `0x0`..`0x1388` (0..5000), Step `0x0` [Dec] | `0xFA` (250) | Menu ẩn (Orphan) | `0x2FF` |
| `0x458` | `04 / 50 / 08` | 2B (LE) | Delay needed for DS camera power off | Numeric | Khoảng `0x0`..`0x1388` (0..5000), Step `0x0` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x300` |
| `0x45A` | `04 / 50 / 0A` | 1B | Rotation | One Of | **`0x0` = 0** · `0x2` = 90 · `0x4` = 180 · `0x6` = 270 | `0x0` (0) | Menu ẩn (Orphan) | `0x301` |

<a id="form-0x27f9"></a>
#### Form `0x27F9`: RTD3 settings *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > RTD3 settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 29

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x3C0` | `03 / C0 / 00` | 1B | RTD3 Support | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x302` |
| `0x3E4` | `03 / E0 / 04` | 1B | Consolidated Power Resource | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x303` |
| `0x3CE` | `03 / C0 / 0E` | 2B (LE) | VR Staggering delay | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `0x10` [Dec] | `0x10` (16) | Menu ẩn (Orphan) | `0x304` |
| `0x3D0` | `03 / D0 / 00` | 2B (LE) | VR Ramp up delay | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `0x10` [Dec] | `0x10` (16) | Menu ẩn (Orphan) | `0x305` |
| `0x3C1` | `03 / C0 / 01` | 1B | PCIE Slot 5 Device Power-on delay in ms | Numeric | Khoảng `0x0`..`0x64` (0..100), Step `0x10` [Dec] | `0x64` (100) | Menu ẩn (Orphan) | `0x306` |
| `0x3C2` | `03 / C0 / 02` | 1B | PCIE Slot 5 Device Power-off delay in ms | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0xA` (10) | Menu ẩn (Orphan) | `0x307` |
| `0x3C6` | `03 / C0 / 06` | 2B (LE) | Audio Delay | Numeric | Khoảng `0x0`..`0x3E8` (0..1000), Step `0x10` [Dec] | `0xC8` (200) | Menu ẩn (Orphan) | `0x308` |
| `0x3E0` | `03 / E0 / 00` | 2B (LE) | I2C0 Controller | Numeric | Khoảng `0x0`..`0x3E8` (0..1000), Step `0x10` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x309` |
| `0x3CC` | `03 / C0 / 0C` | 2B (LE) | SensorHub | Numeric | Khoảng `0x0`..`0x3E8` (0..1000), Step `0x10` [Dec] | `0x44` (68) | Menu ẩn (Orphan) | `0x30A` |
| `0x3E2` | `03 / E0 / 02` | 2B (LE) | I2C1 Controller | Numeric | Khoảng `0x0`..`0x3E8` (0..1000), Step `0x10` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x30B` |
| `0x3C8` | `03 / C0 / 08` | 2B (LE) | TouchPad | Numeric | Khoảng `0x0`..`0x3E8` (0..1000), Step `0x10` [Dec] | `0x44` (68) | Menu ẩn (Orphan) | `0x30C` |
| `0x3CA` | `03 / C0 / 0A` | 2B (LE) | TouchPanel | Numeric | Khoảng `0x0`..`0x3E8` (0..1000), Step `0x10` [Dec] | `0x44` (68) | Menu ẩn (Orphan) | `0x30D` |
| `0x3D2` | `03 / D0 / 02` | 1B | P-state Capping | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x30E` |
| `0x3C3` | `03 / C0 / 03` | 1B | USB Port 1 | One Of | `0x1` = High Speed · `0x2` = Super Speed · **`0x0` = Disabled** | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x30F` |
| `0x3C4` | `03 / C0 / 04` | 1B | USB Port 2 | One Of | **`0x0` = Disabled** · `0x1` = High Speed · `0x2` = Super Speed · `0x4` = Super Speed WWAN *[ẩn ĐK]* | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x310` |
| `0x3C5` | `03 / C0 / 05` | 1B | I2C0 Sensor Hub | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x311` |
| `0x3D3` | `03 / D0 / 03` | 1B | ZPODD | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x312` |
| `0x3D5` | `03 / D0 / 05` | 1B | WWAN | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0x313` |
| `0x3D6` | `03 / D0 / 06` | 1B | Sata Port 0 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan), Mờ có ĐK | `0x314` |
| `0x3D7` | `03 / D0 / 07` | 1B | Sata Port 1 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan), Mờ có ĐK | `0x315` |
| `0x3D8` | `03 / D0 / 08` | 1B | Sata Port 2 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan), Mờ có ĐK | `0x316` |
| `0x3D9` | `03 / D0 / 09` | 1B | MiniCard SATA Port3 | One Of | **`0x0` = Disabled** · `0x1` = 1.5DX MiniCard · `0x2` = 3.3DX MiniCard | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x317` |
| `0x3DA` | `03 / D0 / 0A` | 1B | Sata Port 4 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan), Mờ có ĐK | `0x318` |
| `0x3DC` | `03 / D0 / 0C` | 1B | PCIe Remapped CR1 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan), Mờ có ĐK | `0x319` |
| `0x3DD` | `03 / D0 / 0D` | 1B | PCIe Remapped CR2 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan), Mờ có ĐK | `0x31A` |
| `0x3E5` | `03 / E0 / 05` | 1B | PCIe NVMe(Port5) | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x31B` |
| `0x3DE` | `03 / D0 / 0E` | 1B | PCIe Remapped CR3 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan), Mờ có ĐK | `0x31C` |
| `0x3DF` | `03 / D0 / 0F` | 1B | RST Raid Volumes | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x31D` |
| `0x3E6` | `03 / E0 / 06` | 1B | I2C Touch Panel | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x31E` |

<a id="form-0x27fb"></a>
#### Form `0x27FB`: AMT Configuration

> **Đường dẫn:** `Setup > Advanced > AMT Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 7

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x6BB` | `06 / B0 / 0B` | 1B | ASF support | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x31F` |
| `0x6B9` | `06 / B0 / 09` | 1B | USB Provisioning of AMT | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x320` |
| `0x6B1` | `06 / B0 / 01` | 1B | AMT BIOS Features | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Hiển thị, Chung offset (2 mục) | `0x326` |
| `0x6B2` | `06 / B0 / 02` | 1B | MEBx hotkey Pressed | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Hiển thị, Chung offset (2 mục) | `0x327` |
| `0x6BC` | `06 / B0 / 0C` | 1B | WatchDog | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Hiển thị, Chung offset (2 mục) | `0x328` |
| `0x6BD` | `06 / B0 / 0D` | 2B (LE) | OS Timer | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Mờ có ĐK, Chung offset (2 mục) | `0x329` |
| `0x6BF` | `06 / B0 / 0F` | 2B (LE) | BIOS Timer | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Mờ có ĐK, Chung offset (2 mục) | `0x32A` |

<a id="form-0x27fc"></a>
#### Form `0x27FC`: CIRA Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > AMT Configuration > CIRA Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 2

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x6B7` | `06 / B0 / 07` | 1B | Activate Remote Assistance Process | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0x32B` |
| `0x6B8` | `06 / B0 / 08` | 1B | CIRA Timeout | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn, Mờ có ĐK | `0x32C` |

<a id="form-0x27fd"></a>
#### Form `0x27FD`: ASF Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > AMT Configuration > ASF Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x6BA` | `06 / B0 / 0A` | 1B | PET Progress | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x32D` |
| `0x6BC` | `06 / B0 / 0C` | 1B | WatchDog | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Chung offset (2 mục) | `0x32E` |
| `0x6BD` | `06 / B0 / 0D` | 2B (LE) | OS Timer | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Mờ có ĐK, Chung offset (2 mục) | `0x32F` |
| `0x6BF` | `06 / B0 / 0F` | 2B (LE) | BIOS Timer | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Mờ có ĐK, Chung offset (2 mục) | `0x330` |

<a id="form-0x27fe"></a>
#### Form `0x27FE`: Secure Erase Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > AMT Configuration > Secure Erase Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 2

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x4AE` | `04 / A0 / 0E` | 1B | Secure Erase mode | One Of | **`0x0` = Simulated** · `0x1` = Real | `0x0` (Simulated) | Menu ẩn | `0x331` |
| `0x4AF` | `04 / A0 / 0F` | 1B | Force Secure Erase | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x332` |

<a id="form-0x27ff"></a>
#### Form `0x27FF`: OEM Flags Settings *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > AMT Configuration > OEM Flags Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 5

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x6B2` | `06 / B0 / 02` | 1B | MEBx hotkey Pressed | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn, Chung offset (2 mục) | `0x333` |
| `0x6B3` | `06 / B0 / 03` | 1B | MEBx Selection Screen | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0x334` |
| `0x6B4` | `06 / B0 / 04` | 1B | Hide Unconfigure ME Confirmation Prompt | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0x335` |
| `0x6B5` | `06 / B0 / 05` | 1B | MEBx OEM Debug Menu Enable | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0x336` |
| `0x6B6` | `06 / B0 / 06` | 1B | Unconfigure ME | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0x337` |

<a id="form-0x2800"></a>
#### Form `0x2800`: MEBx Resolution Settings *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > AMT Configuration > MEBx Resolution Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 3

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x6C1` | `06 / C0 / 01` | 1B | Non-UI Mode Resolution | One Of | **`0x0` = Auto** · `0x1` = 80x25 · `0x2` = 100x31 | `0x0` (Auto) | Menu ẩn | `0x338` |
| `0x6C2` | `06 / C0 / 02` | 1B | UI Mode Resolution | One Of | **`0x0` = Auto** · `0x1` = 80x25 · `0x2` = 100x31 | `0x0` (Auto) | Menu ẩn | `0x339` |
| `0x6C3` | `06 / C0 / 03` | 1B | Graphics Mode Resolution | One Of | **`0x0` = Auto** · `0x1` = 640x480 · `0x2` = 800x600 · `0x3` = 1024x768 | `0x0` (Auto) | Menu ẩn | `0x33A` |

<a id="form-0x2802"></a>
#### Form `0x2802`: Intel ICC *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > Intel ICC` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 2

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x4A3` | `04 / A0 / 03` | 1B | ICC/OC Watchdog Timer | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x33B` |
| `0x4A8` | `04 / A0 / 08` | 1B | ICC PLL Shutdown | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan) | `0x33D` |

<a id="form-0x280a"></a>
#### Form `0x280A`: AMI Graphic Output Protocol Policy *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > AMI Graphic Output Protocol Policy` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 10

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xFFC` | `0F / F0 / 0C` | 1B | Output Select | One Of | **`0x0` = Unknown Device** | `0x0` (Unknown Device) | Menu ẩn (Orphan), Chung offset (8 mục) | `0x280B` |
| `0xFFC` | `0F / F0 / 0C` | 1B | Output Select | One Of | **`0x0` = Unknown Device** · `0x1` = Unknown Device | `0x0` (Unknown Device) | Menu ẩn (Orphan), Chung offset (8 mục) | `0x280C` |
| `0xFFC` | `0F / F0 / 0C` | 1B | Output Select | One Of | **`0x0` = Unknown Device** · `0x1` = Unknown Device · `0x2` = Unknown Device | `0x0` (Unknown Device) | Menu ẩn (Orphan), Chung offset (8 mục) | `0x280D` |
| `0xFFC` | `0F / F0 / 0C` | 1B | Output Select | One Of | **`0x0` = Unknown Device** · `0x1` = Unknown Device · `0x2` = Unknown Device · `0x3` = Unknown Device | `0x0` (Unknown Device) | Menu ẩn (Orphan), Chung offset (8 mục) | `0x280E` |
| `0xFFC` | `0F / F0 / 0C` | 1B | Output Select | One Of | **`0x0` = Unknown Device** · `0x1` = Unknown Device · `0x2` = Unknown Device · `0x3` = Unknown Device · `0x4` = Unknown Device | `0x0` (Unknown Device) | Menu ẩn (Orphan), Chung offset (8 mục) | `0x280F` |
| `0xFFC` | `0F / F0 / 0C` | 1B | Output Select | One Of | **`0x0` = Unknown Device** · `0x1` = Unknown Device · `0x2` = Unknown Device · `0x3` = Unknown Device · `0x4` = Unknown Device · `0x5` = Unknown Device | `0x0` (Unknown Device) | Menu ẩn (Orphan), Chung offset (8 mục) | `0x2810` |
| `0xFFC` | `0F / F0 / 0C` | 1B | Output Select | One Of | **`0x0` = Unknown Device** · `0x1` = Unknown Device · `0x2` = Unknown Device · `0x3` = Unknown Device · `0x4` = Unknown Device · `0x5` = Unknown Device · `0x6` = Unknown Device | `0x0` (Unknown Device) | Menu ẩn (Orphan), Chung offset (8 mục) | `0x2811` |
| `0xFFC` | `0F / F0 / 0C` | 1B | Output Select | One Of | **`0x0` = Unknown Device** · `0x1` = Unknown Device · `0x2` = Unknown Device · `0x3` = Unknown Device · `0x4` = Unknown Device · `0x5` = Unknown Device · `0x6` = Unknown Device · `0x7` = Unknown Device | `0x0` (Unknown Device) | Menu ẩn (Orphan), Chung offset (8 mục) | `0x2812` |
| `0xFFD` | `0F / F0 / 0D` | 4B (LE) | Brightnesst Setting | Numeric | Khoảng `0x0`..`0xFFFFFFFF` (0..4294967295), Step `1` [Dec] | `0xFF` (255) / MFG: `0x0` | Menu ẩn (Orphan) | `0x2813` |
| `0x1001` | `10 / 00 / 01` | 1B | BIST Enable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan) | `0x2814` |

<a id="form-0x2816"></a>
#### Form `0x2816`: PCIe/PCI/PnP Configuration

> **Đường dẫn:** `Setup > Advanced > PCIe/PCI/PnP Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 27

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x1036` | `10 / 30 / 06` | 1B | Launch Storage OpROM Policy | One Of | `0x0` = Do not launch · `0x1` = UEFI · `0x2` = Legacy | `0x3` / MFG: `0x1` | Ẩn cứng, Chung offset (2 mục) | `0x347` |
| `0x1005` | `10 / 00 / 05` | 1B | VGA Palette Snoop | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng, Mờ có ĐK | `0x348` |
| `0x1006` | `10 / 00 / 06` | 1B | PERR# Generation | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng, Mờ có ĐK | `0x349` |
| `0x1007` | `10 / 00 / 07` | 1B | SERR# Generation | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng, Mờ có ĐK | `0x34A` |
| `0x1008` | `10 / 00 / 08` | 1B | PCI PERR/SERR Support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Mờ có ĐK | `0x34B` |
| `0x1002` | `10 / 00 / 02` | 1B | Above 4G Decoding | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Mờ có ĐK | `0x34C` |
| `0x1003` | `10 / 00 / 03` | 1B | SR-IOV Support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Mờ có ĐK | `0x34D` |
| `0x1016` | `10 / 10 / 06` | 1B | Don't Reset VC-TC Mapping | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng, Mờ có ĐK | `0x34E` |
| `0x1126` | `11 / 20 / 06` | 1B | SLOT1 PCI 33MHz OPROM | One Of | `0x0` = Disabled · **`0x1` = Legacy** · `0x2` = EFI | `0x1` (Legacy) | Mờ có ĐK | `0x34F` |
| `0x1127` | `11 / 20 / 07` | 1B | SLOT2 PCI 33MHz OPROM | One Of | `0x0` = Disabled · **`0x1` = Legacy** · `0x2` = EFI | `0x1` (Legacy) | Mờ có ĐK | `0x350` |
| `0x1128` | `11 / 20 / 08` | 1B | PCH SLOT3 PCI-E 3.0 X1 OPROM | One Of | `0x0` = Disabled · **`0x1` = Legacy** · `0x2` = EFI | `0x1` (Legacy) | Mờ có ĐK | `0x351` |
| `0x1129` | `11 / 20 / 09` | 1B | CPU SLOT4 PCI-E 3.0 X8 (IN X16) OPROM | One Of | `0x0` = Disabled · **`0x1` = Legacy** · `0x2` = EFI | `0x1` (Legacy) | Mờ có ĐK | `0x352` |
| `0x112A` | `11 / 20 / 0A` | 1B | PCH SLOT5 PCI-E 3.0 X1 OPROM | One Of | `0x0` = Disabled · **`0x1` = Legacy** · `0x2` = EFI | `0x1` (Legacy) | Mờ có ĐK | `0x353` |
| `0x112B` | `11 / 20 / 0B` | 1B | CPU SLOT6 PCI-E 3.0 X16 OPROM | One Of | `0x0` = Disabled · **`0x1` = Legacy** · `0x2` = EFI | `0x1` (Legacy) | Mờ có ĐK | `0x354` |
| `0x112C` | `11 / 20 / 0C` | 1B | PCH SLOT7 PCI-E 3.0 X1 OPROM | One Of | `0x0` = Disabled · **`0x1` = Legacy** · `0x2` = EFI | `0x1` (Legacy) | Mờ có ĐK | `0x355` |
| `0x112D` | `11 / 20 / 0D` | 1B | PCI / PCIX / PCIe Slot 8 OPROM | One Of | `0x0` = Disabled · **`0x1` = Legacy** · `0x2` = EFI | `0x1` (Legacy) | Mờ có ĐK | `0x356` |
| `0x112E` | `11 / 20 / 0E` | 1B | PCI / PCIX / PCIe Slot 9 OPROM | One Of | `0x0` = Disabled · **`0x1` = Legacy** · `0x2` = EFI | `0x1` (Legacy) | Mờ có ĐK | `0x357` |
| `0x112F` | `11 / 20 / 0F` | 1B | PCI / PCIX / PCIe Slot 10 OPROM | One Of | `0x0` = Disabled · **`0x1` = Legacy** · `0x2` = EFI | `0x1` (Legacy) | Mờ có ĐK | `0x358` |
| `0x1130` | `11 / 30 / 00` | 1B | PCI / PCIX / PCIe Slot 11 OPROM | One Of | `0x0` = Disabled · **`0x1` = Legacy** · `0x2` = EFI | `0x1` (Legacy) | Mờ có ĐK | `0x359` |
| `0x1143` | `11 / 40 / 03` | 1B | Onboard SAS Option ROM | One Of | `0x0` = Disabled · **`0x1` = Legacy** · `0x2` = EFI | `0x1` (Legacy) | Mờ có ĐK | `0x35A` |
| `0x1145` | `11 / 40 / 05` | 1B | Onboard LAN Option ROM Type | One Of | **`0x0` = Legacy** · `0x1` = EFI | `0x0` (Legacy) | Hiển thị | `0x35B` |
| `0x113B` | `11 / 30 / 0B` | 1B | Onboard LAN1 Option ROM | One Of | `0x0` = Disabled · **`0x1` = PXE** | `0x1` (PXE) | Ẩn có ĐK | `0x35C` |
| `0x113C` | `11 / 30 / 0C` | 1B | Onboard LAN2 Option ROM | One Of | **`0x0` = Disabled** · `0x1` = PXE | `0x0` (Disabled) | Ẩn có ĐK | `0x35D` |
| `0x113D` | `11 / 30 / 0D` | 1B | Onboard LAN3 Option ROM | One Of | **`0x0` = Disabled** · `0x1` = PXE | `0x0` (Disabled) | Ẩn có ĐK | `0x35E` |
| `0x113E` | `11 / 30 / 0E` | 1B | Onboard LAN4 Option ROM | One Of | **`0x0` = Disabled** · `0x1` = PXE | `0x0` (Disabled) | Ẩn có ĐK | `0x35F` |
| `0x1144` | `11 / 40 / 04` | 1B | Onboard Video Option ROM | One Of | `0x0` = Disabled · **`0x1` = Legacy** · `0x2` = EFI | `0x1` (Legacy) | Hiển thị | `0x360` |
| `0x102E` | `10 / 20 / 0E` | 1B | VGA Priority | One Of | **`0x2` = Onboard** · `0x1` = Offboard | `0x2` (Onboard) | Ẩn cứng | `0x361` |

<a id="form-0x281c"></a>
#### Form `0x281C`: CSM Configuration *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > CSM Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 8

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x1033` | `10 / 30 / 03` | 1B | GateA20 Active | One Of | **`0x0` = Upon Request** · `0x1` = Always | `0x0` (Upon Request) | Menu ẩn (Orphan) | `0x36C` |
| `0x1030` | `10 / 30 / 00` | 1B | AddOn ROM Display Mode | One Of | **`0x1` = Force BIOS** · `0x0` = Keep Current | `0x1` (Force BIOS) | Menu ẩn (Orphan), Chung offset (2 mục) | `0x36D` |
| `0x1031` | `10 / 30 / 01` | 1B | INT19 Trap Response | One Of | **`0x1` = Immediate** · `0x0` = Postponed | `0x1` (Immediate) | Menu ẩn (Orphan), Chung offset (2 mục) | `0x36E` |
| `0x1034` | `10 / 30 / 04` | 1B | Boot option filter | One Of | **`0x0` = UEFI and Legacy** · `0x1` = Legacy only · `0x2` = UEFI only | `0x0` (UEFI and Legacy) | Menu ẩn (Orphan) | `0x36F` |
| `0x1035` | `10 / 30 / 05` | 1B | Network | One Of | `0x0` = Do not launch · `0x1` = UEFI · **`0x2` = Legacy** | `0x2` (Legacy) / MFG: `0x1` | Menu ẩn (Orphan) | `0x370` |
| `0x1036` | `10 / 30 / 06` | 1B | Launch Storage OpROM Policy | One Of | `0x0` = Do not launch · `0x1` = UEFI · `0x2` = Legacy | `0x3` / MFG: `0x1` | Menu ẩn (Orphan), Chung offset (2 mục) | `0x371` |
| `0x1037` | `10 / 30 / 07` | 1B | Video | One Of | `0x0` = Do not launch · `0x1` = UEFI · **`0x2` = Legacy** | `0x2` (Legacy) / MFG: `0x1` | Menu ẩn (Orphan) | `0x372` |
| `0x1038` | `10 / 30 / 08` | 1B | Other PCI devices | One Of | `0x0` = Do not launch · **`0x1` = UEFI** · `0x2` = Legacy | `0x1` (UEFI) | Menu ẩn (Orphan) | `0x373` |

<a id="form-0x283f"></a>
#### Form `0x283F`: WHEA Configuration *(Menu Ẩn)*

> **Đường dẫn:** `[Menu Ẩn / Không liên kết] > WHEA Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 1

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x1039` | `10 / 30 / 09` | 1B | WHEA Support | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan), Chung offset (2 mục) | `0x38F` |

<a id="form-0x2720"></a>
#### Form `0x2720`: SB Porting Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SB Porting Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 2

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF2C` | `0F / 20 / 0C` | 1B | SATA RAID Option ROM/UEFI Driver | One Of | **`0x0` = Legacy ROM** · `0x1` = UEFI Driver · `0x2` = Both | `0x0` (Legacy ROM) | Menu ẩn, Mờ có ĐK, Chung offset (2 mục) | `0x394` |
| `0xF2C` | `0F / 20 / 0C` | 1B | SATA RAID Option ROM/UEFI Driver | One Of | **`0x0` = Legacy ROM** · `0x1` = UEFI Driver · `0x2` = Both | `0x0` (Legacy ROM) | Menu ẩn, Mờ có ĐK, Chung offset (2 mục) | `0x395` |

<a id="form-0x2721"></a>
#### Form `0x2721`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 1 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF2D` | `0F / 20 / 0D` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x396` |
| `0xF45` | `0F / 40 / 05` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x397` |
| `0xF75` | `0F / 70 / 05` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x398` |
| `0xF8D` | `0F / 80 / 0D` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x399` |

<a id="form-0x2722"></a>
#### Form `0x2722`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 2 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF2E` | `0F / 20 / 0E` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x39A` |
| `0xF47` | `0F / 40 / 07` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x39B` |
| `0xF76` | `0F / 70 / 06` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x39C` |
| `0xF8E` | `0F / 80 / 0E` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x39D` |

<a id="form-0x2723"></a>
#### Form `0x2723`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 3 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF2F` | `0F / 20 / 0F` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x39E` |
| `0xF49` | `0F / 40 / 09` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x39F` |
| `0xF77` | `0F / 70 / 07` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3A0` |
| `0xF8F` | `0F / 80 / 0F` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3A1` |

<a id="form-0x2724"></a>
#### Form `0x2724`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 4 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF30` | `0F / 30 / 00` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x3A2` |
| `0xF4B` | `0F / 40 / 0B` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3A3` |
| `0xF78` | `0F / 70 / 08` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3A4` |
| `0xF90` | `0F / 90 / 00` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3A5` |

<a id="form-0x2725"></a>
#### Form `0x2725`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 5 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF31` | `0F / 30 / 01` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x3A6` |
| `0xF4D` | `0F / 40 / 0D` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3A7` |
| `0xF79` | `0F / 70 / 09` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3A8` |
| `0xF91` | `0F / 90 / 01` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3A9` |

<a id="form-0x2726"></a>
#### Form `0x2726`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCH SLOT5 PCI-E 3.0 X1 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF32` | `0F / 30 / 02` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK, Chung offset (2 mục) | `0x3AA` |
| `0xF4F` | `0F / 40 / 0F` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3AB` |
| `0xF7A` | `0F / 70 / 0A` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3AC` |
| `0xF92` | `0F / 90 / 02` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3AD` |

<a id="form-0x2727"></a>
#### Form `0x2727`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCH SLOT3 PCI-E 3.0 X1 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF33` | `0F / 30 / 03` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK, Chung offset (2 mục) | `0x3AE` |
| `0xF51` | `0F / 50 / 01` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3AF` |
| `0xF7B` | `0F / 70 / 0B` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3B0` |
| `0xF93` | `0F / 90 / 03` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3B1` |

<a id="form-0x2728"></a>
#### Form `0x2728`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCH SLOT7 PCI-E 3.0 X1 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF34` | `0F / 30 / 04` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK, Chung offset (2 mục) | `0x3B2` |
| `0xF53` | `0F / 50 / 03` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3B3` |
| `0xF7C` | `0F / 70 / 0C` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3B4` |
| `0xF94` | `0F / 90 / 04` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3B5` |

<a id="form-0x2729"></a>
#### Form `0x2729`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > M.2 PCI-E 3.0 X4 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF35` | `0F / 30 / 05` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK, Chung offset (2 mục) | `0x3B6` |
| `0xF55` | `0F / 50 / 05` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3B7` |
| `0xF7D` | `0F / 70 / 0D` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3B8` |
| `0xF95` | `0F / 90 / 05` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3B9` |

<a id="form-0x272a"></a>
#### Form `0x272A`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 10 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF36` | `0F / 30 / 06` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x3BA` |
| `0xF57` | `0F / 50 / 07` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3BB` |
| `0xF7E` | `0F / 70 / 0E` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3BC` |
| `0xF96` | `0F / 90 / 06` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3BD` |

<a id="form-0x272b"></a>
#### Form `0x272B`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 11 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF37` | `0F / 30 / 07` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x3BE` |
| `0xF59` | `0F / 50 / 09` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3BF` |
| `0xF7F` | `0F / 70 / 0F` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3C0` |
| `0xF97` | `0F / 90 / 07` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3C1` |

<a id="form-0x272c"></a>
#### Form `0x272C`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 12 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF38` | `0F / 30 / 08` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x3C2` |
| `0xF5B` | `0F / 50 / 0B` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3C3` |
| `0xF80` | `0F / 80 / 00` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3C4` |
| `0xF98` | `0F / 90 / 08` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3C5` |

<a id="form-0x272d"></a>
#### Form `0x272D`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 13 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF39` | `0F / 30 / 09` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x3C6` |
| `0xF5D` | `0F / 50 / 0D` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3C7` |
| `0xF81` | `0F / 80 / 01` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3C8` |
| `0xF99` | `0F / 90 / 09` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3C9` |

<a id="form-0x272e"></a>
#### Form `0x272E`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 14 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF3A` | `0F / 30 / 0A` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x3CA` |
| `0xF5F` | `0F / 50 / 0F` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3CB` |
| `0xF82` | `0F / 80 / 02` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3CC` |
| `0xF9A` | `0F / 90 / 0A` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3CD` |

<a id="form-0x272f"></a>
#### Form `0x272F`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 15 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF3B` | `0F / 30 / 0B` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x3CE` |
| `0xF61` | `0F / 60 / 01` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3CF` |
| `0xF83` | `0F / 80 / 03` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3D0` |
| `0xF9B` | `0F / 90 / 0B` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3D1` |

<a id="form-0x2730"></a>
#### Form `0x2730`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 16 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF3C` | `0F / 30 / 0C` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x3D2` |
| `0xF63` | `0F / 60 / 03` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3D3` |
| `0xF84` | `0F / 80 / 04` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3D4` |
| `0xF9C` | `0F / 90 / 0C` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3D5` |

<a id="form-0x2731"></a>
#### Form `0x2731`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 17 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF3D` | `0F / 30 / 0D` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x3D6` |
| `0xF65` | `0F / 60 / 05` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3D7` |
| `0xF85` | `0F / 80 / 05` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3D8` |
| `0xF9D` | `0F / 90 / 0D` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3D9` |

<a id="form-0x2732"></a>
#### Form `0x2732`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 18 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF3E` | `0F / 30 / 0E` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x3DA` |
| `0xF67` | `0F / 60 / 07` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3DB` |
| `0xF86` | `0F / 80 / 06` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3DC` |
| `0xF9E` | `0F / 90 / 0E` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3DD` |

<a id="form-0x2733"></a>
#### Form `0x2733`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 19 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF3F` | `0F / 30 / 0F` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x3DE` |
| `0xF69` | `0F / 60 / 09` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3DF` |
| `0xF87` | `0F / 80 / 07` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3E0` |
| `0xF9F` | `0F / 90 / 0F` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3E1` |

<a id="form-0x2734"></a>
#### Form `0x2734`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 20 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF40` | `0F / 40 / 00` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x3E2` |
| `0xF6B` | `0F / 60 / 0B` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3E3` |
| `0xF88` | `0F / 80 / 08` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3E4` |
| `0xFA0` | `0F / A0 / 00` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3E5` |

<a id="form-0x2735"></a>
#### Form `0x2735`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 21 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF41` | `0F / 40 / 01` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x3E6` |
| `0xF6D` | `0F / 60 / 0D` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3E7` |
| `0xF89` | `0F / 80 / 09` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3E8` |
| `0xFA1` | `0F / A0 / 01` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3E9` |

<a id="form-0x2736"></a>
#### Form `0x2736`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 22 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF42` | `0F / 40 / 02` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x3EA` |
| `0xF6F` | `0F / 60 / 0F` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3EB` |
| `0xF8A` | `0F / 80 / 0A` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3EC` |
| `0xFA2` | `0F / A0 / 02` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3ED` |

<a id="form-0x2737"></a>
#### Form `0x2737`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 23 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF43` | `0F / 40 / 03` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x3EE` |
| `0xF71` | `0F / 70 / 01` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3EF` |
| `0xF8B` | `0F / 80 / 0B` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3F0` |
| `0xFA3` | `0F / A0 / 03` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3F1` |

<a id="form-0x2738"></a>
#### Form `0x2738`: Extra options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 24 > Extra options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xF44` | `0F / 40 / 04` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x3F2` |
| `0xF73` | `0F / 70 / 03` | 2B (LE) | Prefetchable Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x3F3` |
| `0xF8C` | `0F / 80 / 0C` | 1B | Reseved Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3F4` |
| `0xFA4` | `0F / A0 / 04` | 1B | Prefetchable Memory Alignment | Numeric | Khoảng `0x1`..`0x1F` (1..31), Step `1` [Dec] | `0x1` | Menu ẩn, Mờ có ĐK | `0x3F5` |

<a id="form-0x276f"></a>
#### Form `0x276F`: PEG Port Feature Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > PEG Port Configuration > PEG Port Feature Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 1

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xFF8` | `0F / F0 / 08` | 1B | Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x3F6` |

<a id="form-0x2770"></a>
#### Form `0x2770`: External Gfx Card Primary Display Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > Graphics Configuration > External Gfx Card Primary Display Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 2

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xFF6` | `0F / F0 / 06` | 1B | Primary PEG | One Of | **`0x0` = Auto** · `0x1` = PEG11 · `0x2` = PEG12 | `0x0` (Auto) | Menu ẩn, Chung offset (2 mục) | `0x3F7` |
| `0xFF7` | `0F / F0 / 07` | 1B | Primary PCIE | One Of | **`0x0` = Auto** · `0x1` = PCIE1 · `0x2` = PCIE2 · `0x3` = PCIE3 · `0x4` = PCIE4 · `0x5` = PCIE5 · `0x6` = PCIE6 · `0x7` = PCIE7 · `0x8` = PCIE8 · `0x9` = PCIE9 · `0xA` = PCIE10 · `0xB` = PCIE11 · `0xC` = PCIE12 · `0xD` = PCIE13 · `0xE` = PCIE14 · `0xF` = PCIE15 · `0x10` = PCIE16 · `0x11` = PCIE17 · `0x12` = PCIE18 · `0x13` = PCIE19 | `0x0` (Auto) | Menu ẩn, Chung offset (3 mục) | `0x3F8` |

<a id="form-0x2791"></a>
#### Form `0x2791`: Memory Configuration

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 42

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x867` | `08 / 60 / 07` | 1B | MRC ULT Safe Config | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x3FB` |
| `0x7D7` | `07 / D0 / 07` | 2B (LE) | Maximum Memory Frequency | One Of | **`0x0` = Auto** · `0x42B` = 1067 *[ẩn ĐK]* · `0x4B0` = 1200 *[ẩn ĐK]* · `0x535` = 1333 *[ẩn ĐK]* · `0x578` = 1400 *[ẩn ĐK]* · `0x640` = 1600 · `0x708` = 1800 *[ẩn ĐK]* · `0x74B` = 1867 *[ẩn ĐK]* · `0x7D0` = 2000 *[ẩn ĐK]* · `0x855` = 2133 *[ẩn ĐK]* · `0x898` = 2200 *[ẩn ĐK]* · `0x960` = 2400 · `0xA28` = 2600 *[ẩn ĐK]* · `0xA6B` = 2667 *[ẩn ĐK]* · `0xAF0` = 2800 *[ẩn ĐK]* · `0xB75` = 2933 *[ẩn ĐK]* · `0xBB8` = 3000 *[ẩn ĐK]* · `0xC1C` = 3100 *[ẩn ĐK]* · `0xC80` = 3200 *[ẩn ĐK]* · `0xD8B` = 3467 *[ẩn ĐK]* · `0xE95` = 3733 *[ẩn ĐK]* · `0xFA0` = 4000 *[ẩn ĐK]* · `0x1025` = 4133 *[ẩn ĐK]* | `0x0` (Auto) | Hiển thị | `0x3FC` |
| `0x7D4` | `07 / D0 / 04` | 1B | HOB Buffer Size | One Of | **`0x0` = Auto** · `0x1` = 1B · `0x2` = 1KB · `0x3` = Max (assuming 63KB total HOB size) | `0x0` (Auto) | Ẩn cứng | `0x3FD` |
| `0x7D5` | `07 / D0 / 05` | 1B | ECC Support | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x3FE` |
| `0x7D6` | `07 / D0 / 06` | 1B | Max TOLUD | One Of | **`0x0` = Dynamic** · `0x1` = 1 GB · `0x2` = 1.25 GB · `0x3` = 1.5 GB · `0x4` = 1.75 GB · `0x5` = 2 GB · `0x6` = 2.25 GB · `0x7` = 2.5 GB · `0x8` = 2.75 GB · `0x9` = 3 GB · `0xA` = 3.25 GB · `0xB` = 3.5 GB | `0x0` (Dynamic) | Hiển thị | `0x3FF` |
| `0x7F4` | `07 / F0 / 04` | 1B | SA GV | One Of | `0x0` = Disabled · `0x1` = Fixed Low · `0x2` = Fixed High · **`0x3` = Enabled** | `0x3` (Enabled) | Ẩn cứng | `0x400` |
| `0x7F5` | `07 / F0 / 05` | 2B (LE) | SA GV Low Freq | One Of | **`0x0` = MRC default** · `0x42B` = 1067 · `0x4B0` = 1200 · `0x535` = 1333 · `0x578` = 1400 · `0x640` = 1600 · `0x708` = 1800 · `0x74B` = 1867 | `0x0` (MRC default) | Ẩn cứng | `0x401` |
| `0x7EC` | `07 / E0 / 0C` | 1B | Retrain on Fast Fail | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x402` |
| `0x7ED` | `07 / E0 / 0D` | 1B | Command Tristate | One Of | **`0x0` = Enabled** · `0x1` = Disabled | `0x0` (Enabled) | Ẩn cứng | `0x403` |
| `0x868` | `08 / 60 / 08` | 1B | Enable RH Prevention | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x404` |
| `0x869` | `08 / 60 / 09` | 1B | Row Hammer Solution | One Of | **`0x0` = Hardware RHP** · `0x1` = 2x Refresh | `0x0` (Hardware RHP) | Ẩn cứng | `0x405` |
| `0x86A` | `08 / 60 / 0A` | 1B | RH Activation Probability | One Of | `0x1` = 1/2^1 · `0x2` = 1/2^2 · `0x3` = 1/2^3 · `0x4` = 1/2^4 · `0x5` = 1/2^5 · `0x6` = 1/2^6 · `0x7` = 1/2^7 · `0x8` = 1/2^8 · `0x9` = 1/2^9 · `0xA` = 1/2^10 · **`0xB` = 1/2^11** · `0xC` = 1/2^12 · `0xD` = 1/2^13 · `0xE` = 1/2^14 · `0xF` = 1/2^15 | `0xB` (1/2^11) | Ẩn cứng | `0x406` |
| `0x86C` | `08 / 60 / 0C` | 1B | Exit On Failure (MRC) | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x407` |
| `0x7EE` | `07 / E0 / 0E` | 1B | MC Lock | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x408` |
| `0x7F0` | `07 / F0 / 00` | 1B | Probeless Trace | One Of | **`0x0` = Disabled** · `0x1` = GDXC IOT/MOT · `0x2` = HD Port | `0x0` (Disabled) | Ẩn cứng | `0x409` |
| `0x7F1` | `07 / F0 / 01` | 1B | GDXC IOT size | Numeric | Khoảng `0x0`..`0x80` (0..128), Step `1` [Dec] | `0x4` | Ẩn cứng | `0x40A` |
| `0x7F2` | `07 / F0 / 02` | 1B | GDXC MOT size | Numeric | Khoảng `0x0`..`0x80` (0..128), Step `1` [Dec] | `0xC` (12) | Ẩn cứng | `0x40B` |
| `0x7F3` | `07 / F0 / 03` | 1B | Memory Trace | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x40C` |
| `0x7B0` | `07 / B0 / 00` | 1B | Enable/Disable IED (Intel Enhanced Debug) | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Ẩn cứng, Mờ có ĐK | `0x40D` |
| `0x7DC` | `07 / D0 / 0C` | 1B | Ch Hash Support | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x40E` |
| `0x7DD` | `07 / D0 / 0D` | 2B (LE) | Ch Hash Mask | Numeric | Khoảng `0x1`..`0x3FFF` (1..16383), Step `1` [Dec] | `0x30C8` (12488) | Ẩn cứng | `0x40F` |
| `0x7DF` | `07 / D0 / 0F` | 1B | Ch Hash Interleaved Bit | One Of | `0x0` = BIT6 · `0x1` = BIT7 · **`0x2` = BIT8** · `0x3` = BIT9 · `0x4` = BIT10 · `0x5` = BIT11 · `0x6` = BIT12 · `0x7` = BIT13 | `0x2` (BIT8) | Ẩn cứng | `0x410` |
| `0x7E0` | `07 / E0 / 00` | 1B | VC1 Read Metering | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x411` |
| `0x7E1` | `07 / E0 / 01` | 4B (LE) | VC1 RdMeter Time Window | Numeric | Khoảng `0x0`..`0x1FFFF` (0..131071), Step `1` [Dec] | `0x320` (800) | Ẩn cứng | `0x412` |
| `0x7E5` | `07 / E0 / 05` | 2B (LE) | VC1 RdMeter Threshold | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x118` (280) | Ẩn cứng | `0x413` |
| `0x7E7` | `07 / E0 / 07` | 1B | Strong Weak Leaker | Numeric | Khoảng `0x1`..`0x7`, Step `1` [Dec] | `0x7` | Ẩn cứng | `0x414` |
| `0x7A2` | `07 / A0 / 02` | 1B | Energy Performance Gain | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Hiển thị, Chung offset (2 mục) | `0x415` |
| `0x862` | `08 / 60 / 02` | 1B | Memory Scrambler | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Hiển thị | `0x416` |
| `0x863` | `08 / 60 / 03` | 1B | Force ColdReset | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Ẩn cứng | `0x417` |
| `0x864` | `08 / 60 / 04` | 1B | Channel A DIMM Control | One Of | **`0x0` = Enable both DIMMs** · `0x1` = Disable DIMM0 · `0x2` = Disable DIMM1 · `0x3` = Disable both DIMMs | `0x0` (Enable both DIMMs) | Ẩn cứng | `0x418` |
| `0x865` | `08 / 60 / 05` | 1B | Channel B DIMM Control | One Of | **`0x0` = Enable both DIMMs** · `0x1` = Disable DIMM0 · `0x2` = Disable DIMM1 · `0x3` = Disable both DIMMs | `0x0` (Enable both DIMMs) | Ẩn cứng | `0x419` |
| `0x7E8` | `07 / E0 / 08` | 1B | Force Single Rank | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x41A` |
| `0x866` | `08 / 60 / 06` | 1B | Memory Remap | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Ẩn cứng | `0x41B` |
| `0x7DA` | `07 / D0 / 0A` | 1B | Time Measure | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x41C` |
| `0x6C8` | `06 / C0 / 08` | 1B | DLL Weak Lock Support | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x41D` |
| `0x6C7` | `06 / C0 / 07` | 1B | Pwr Down Idle Timer | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Ẩn cứng | `0x41E` |
| `0x7DB` | `07 / D0 / 0B` | 1B | Fast Boot | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK | `0x41F` |
| `0x820` | `08 / 20 / 00` | 1B | REFRESH_2X_MODE | One Of | **`0x0` = Disabled** · `0x1` = 1- Enabled for WARM or HOT · `0x2` = 2- Enabled HOT only | `0x0` (Disabled) | Hiển thị, Chung offset (2 mục) | `0x420` |
| `0x81C` | `08 / 10 / 0C` | 1B | Closed Loop Thermal Management | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Hiển thị | `0x421` |
| `0x7E9` | `07 / E0 / 09` | 1B | Lpddr Mem WL Set | One Of | `0x0` = Set A · **`0x1` = Set B** | `0x1` (Set B) | Ẩn cứng | `0x422` |
| `0x7EA` | `07 / E0 / 0A` | 1B | EV Loader | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x423` |
| `0x7EB` | `07 / E0 / 0B` | 1B | EV Loader Delay | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Ẩn cứng | `0x424` |

<a id="form-0x2792"></a>
#### Form `0x2792`: System Agent (SA) Configuration

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 14

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x7AB` | `07 / A0 / 0B` | 1B | VT-d | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK, Chung offset (2 mục) | `0x425` |
| `0x5B4` | `05 / B0 / 04` | 1B | SW Guard Extensions (SGX) | One Of | **`0x2` = Software Controlled** · `0x1` = Enabled · `0x0` = Disabled | `0x2` (Software Controlled) | Ẩn có ĐK | `0x2793` |
| `0x5B7` | `05 / B0 / 07` | 4B (LE) | PRMRR Size | One Of | **`0x0` = INVALID PRMRR** · `0x2000000` = 32MB · `0x4000000` = 64MB · `0x8000000` = 128MB | `0x0` (INVALID PRMRR) | Ẩn có ĐK, Mờ có ĐK | `0x426` |
| `0x7CA` | `07 / C0 / 0A` | 1B | Stop Grant Configuration | One Of | **`0x1` = Auto** · `0x0` = Manual | `0x1` (Auto) | Ẩn cứng | `0x42C` |
| `0x7CB` | `07 / C0 / 0B` | 1B | Number of Stop Grant Cycles | Numeric | Khoảng `0x1`..`0x3F` (1..63), Step `0x0` [Dec] | `0x1` | Ẩn cứng | `0x42D` |
| `0x7AB` | `07 / A0 / 0B` | 1B | VT-d | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng, Chung offset (2 mục) | `0x42E` |
| `0x7A9` | `07 / A0 / 09` | 1B | CHAP Device (B0:D7:F0) | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Ẩn cứng | `0x42F` |
| `0x7AA` | `07 / A0 / 0A` | 1B | Thermal Device (B0:D4:F0) | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Ẩn cứng | `0x430` |
| `0x7AD` | `07 / A0 / 0D` | 1B | GMM Device (B0:D8:F0) | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Ẩn cứng | `0x431` |
| `0x86E` | `08 / 60 / 0E` | 1B | CRID Support | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Ẩn cứng | `0x2794` |
| `0x7AC` | `07 / A0 / 0C` | 1B | Above 4GB MMIO BIOS assignment | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Ẩn cứng | `0x432` |
| `0x7B1` | `07 / B0 / 01` | 1B | X2APIC Opt Out | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Ẩn cứng, Mờ có ĐK | `0x433` |
| `0x7AE` | `07 / A0 / 0E` | 1B | SKY CAM Device (B0:D5:F0) | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Ẩn cứng, Mờ có ĐK | `0x434` |
| `0x7AF` | `07 / A0 / 0F` | 1B | eDRAM Mode | One Of | `0x0` = SW Mode eDRAM Off · `0x1` = SW Mode eDRAM On · **`0x2` = eDRAM HW Mode** | `0x2` (eDRAM HW Mode) | Ẩn cứng | `0x435` |

<a id="form-0x2795"></a>
#### Form `0x2795`: Graphics Configuration

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > Graphics Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 28

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x7D3` | `07 / D0 / 03` | 1B | Graphics Turbo IMON Current | Numeric | Khoảng `0xE`..`0x1F` (14..31), Step `1` [Dec] | `0x1F` (31) | Ẩn có ĐK | `0x436` |
| `0x86D` | `08 / 60 / 0D` | 1B | Skip Scaning of External Gfx Card | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x437` |
| `0x7CC` | `07 / C0 / 0C` | 1B | Primary Display | One Of | `0x3` = Auto · `0x0` = IGFX · **`0x1` = PEG** · `0x2` = PCIE · `0x4` = SG | `0x1` (PEG) | Ẩn có ĐK, Chung offset (3 mục) | `0x438` |
| `0x7CD` | `07 / C0 / 0D` | 1B | Select PCIE Card | One Of | **`0x2` = Auto** · `0x0` = Elk Creek 4 · `0x1` = PEG Eval | `0x2` (Auto) | Ẩn có ĐK, Chung offset (2 mục) | `0x439` |
| `0x7CC` | `07 / C0 / 0C` | 1B | Primary Display | One Of | **`0x3` = Auto** · `0x0` = IGFX · `0x2` = PCIE · `0x4` = SG | `0x3` (Auto) | Ẩn có ĐK, Chung offset (3 mục) | `0x43A` |
| `0x7CD` | `07 / C0 / 0D` | 1B | Select PCIE Card | One Of | **`0x2` = Auto** · `0x0` = Elk Creek 4 · `0x1` = PEG Eval | `0x2` (Auto) | Ẩn có ĐK, Chung offset (2 mục) | `0x43B` |
| `0x7CE` | `07 / C0 / 0E` | 2B (LE) | SG Delay After Power Enable | Numeric | Khoảng `0x0`..`0x3E8` (0..1000), Step `0x0` [Dec] | `0x12C` (300) | Ẩn có ĐK | `0x43C` |
| `0x7D0` | `07 / D0 / 00` | 2B (LE) | SG Delay After Hold Reset | Numeric | Khoảng `0x0`..`0x3E8` (0..1000), Step `0x0` [Dec] | `0x64` (100) | Ẩn có ĐK | `0x43D` |
| `0x7CC` | `07 / C0 / 0C` | 1B | Primary Display | One Of | `0x3` = Auto · `0x0` = IGFX · `0x1` = PEG · **`0x2` = PCIE** | `0x2` (PCIE) | Ẩn có ĐK, Chung offset (3 mục) | `0x43E` |
| `0xFF6` | `0F / F0 / 06` | 1B | Primary PEG | One Of | **`0x0` = CPU SLOT6 PCI-E 3.0 X16** · `0x2` = CPU SLOT4 PCI-E 3.0 X8 (IN X16) | `0x0` (CPU SLOT6 PCI-E 3.0 X16) | Hiển thị, Chung offset (2 mục) | `0x440` |
| `0xFF7` | `0F / F0 / 07` | 1B | Primary PCIE | One Of | **`0x0` = PCH SLOT5 PCI-E 3.0 X1** · `0x7` = PCH SLOT3 PCI-E 3.0 X1 · `0x8` = PCH SLOT7 PCI-E 3.0 X1 | `0x0` (PCH SLOT5 PCI-E 3.0 X1) | Hiển thị, Chung offset (3 mục) | `0x441` |
| `0xFF7` | `0F / F0 / 07` | 1B | Primary PCIE | One Of | **`0x0` = Onboard** · `0x7` = PCH SLOT3 PCI-E 3.0 X1 · `0x8` = PCH SLOT7 PCI-E 3.0 X1 | `0x0` (Onboard) | Hiển thị, Chung offset (3 mục) | `0x442` |
| `0x7D2` | `07 / D0 / 02` | 1B | Internal Graphics | One Of | **`0x2` = Auto** · `0x0` = Disabled · `0x1` = Enabled | `0x2` (Auto) | Ẩn có ĐK | `0x443` |
| `0x709` | `07 / 00 / 09` | 1B | GTT Size | One Of | `0x1` = 2MB · `0x2` = 4MB · **`0x3` = 8MB** | `0x3` (8MB) | Hiển thị | `0x444` |
| `0x70A` | `07 / 00 / 0A` | 1B | Aperture Size | One Of | `0x0` = 128MB · **`0x1` = 256MB** · `0x3` = 512MB · `0x7` = 1024MB · `0xF` = 2048MB | `0x1` (256MB) | Hiển thị | `0x2796` |
| `0x7A7` | `07 / A0 / 07` | 1B | DVMT Pre-Allocated | One Of | `0x0` = 0M · **`0x1` = 32M** · `0x2` = 64M · `0xF0` = 4M · `0xF1` = 8M · `0xF2` = 12M · `0xF3` = 16M · `0xF4` = 20M · `0xF5` = 24M · `0xF6` = 28M · `0xF7` = 32M/F7 · `0xF8` = 36M · `0xF9` = 40M · `0xFA` = 44M · `0xFB` = 48M · `0xFC` = 52M · `0xFD` = 56M · `0xFE` = 60M | `0x1` (32M) | Ẩn có ĐK | `0x2797` |
| `0x7A8` | `07 / A0 / 08` | 1B | DVMT Total IGFX Memory | One Of | **`0x2` = 256M** · `0x1` = 128M · `0x3` = MAX | `0x2` (256M) | Hiển thị | `0x445` |
| `0x70D` | `07 / 00 / 0D` | 1B | Intel Graphics Pei Display Peim | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Ẩn cứng | `0x446` |
| `0x706` | `07 / 00 / 06` | 1B | Gfx Low Power Mode | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Ẩn cứng | `0x447` |
| `0x703` | `07 / 00 / 03` | 1B | ALS Support | One Of | `0x2` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Ẩn cứng | `0x448` |
| `0x70B` | `07 / 00 / 0B` | 1B | VDD Enable | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x449` |
| `0x704` | `07 / 00 / 04` | 1B | HDCP Support | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Ẩn cứng | `0x44A` |
| `0x705` | `07 / 00 / 05` | 1B | Algorithm | One Of | **`0x1` = One-time** · `0x0` = Periodic | `0x1` (One-time) | Ẩn cứng | `0x44B` |
| `0x70C` | `07 / 00 / 0C` | 1B | PM Support | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Hiển thị | `0x44C` |
| `0x70E` | `07 / 00 / 0E` | 1B | PAVP Enable | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Hiển thị | `0x44D` |
| `0x710` | `07 / 10 / 00` | 1B | Cdynmax Clamping Enable | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Ẩn cứng | `0x44E` |
| `0x40` | `00 / 40 / 00` | 1B | Cd Clock Frequency | One Of | `0x0` = 337.5 Mhz · `0x1` = 450 Mhz · `0x2` = 540 Mhz · **`0x3` = 675 Mhz** | `0x3` (675 Mhz) | Ẩn cứng | `0x44F` |
| `0x873` | `08 / 70 / 03` | 1B | IUER Button Enable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x450` |

<a id="form-0x2798"></a>
#### Form `0x2798`: DMI/OPI Configuration

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > DMI/OPI Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 10

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x7B4` | `07 / B0 / 04` | 1B | DMI Max Link Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Ẩn cứng | `0x453` |
| `0x7B7` | `07 / B0 / 07` | 1B | DMI Gen3 Eq Phase 2 | One Of | `0x0` = Disabled · `0x1` = Enabled · **`0x2` = Auto** | `0x2` (Auto) | Ẩn cứng | `0x454` |
| `0x7B8` | `07 / B0 / 08` | 1B | DMI Gen3 Eq Phase 3 Method | One Of | **`0x0` = Auto** · `0x1` = Adaptive Hardware Equalization · `0x2` = Adaptive Software Equalization · `0x3` = Static Equalization · `0x4` = Disabled | `0x0` (Auto) | Ẩn cứng | `0x455` |
| `0x7B2` | `07 / B0 / 02` | 1B | DMI Vc1 Control | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Hiển thị | `0x456` |
| `0x7B3` | `07 / B0 / 03` | 1B | DMI Vcm Control | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Hiển thị | `0x457` |
| `0x7B9` | `07 / B0 / 09` | 1B | Program Static Phase1 Eq | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x458` |
| `0x7C8` | `07 / C0 / 08` | 1B | DMI Link ASPM Control | One Of | `0x0` = Disabled · **`0x2` = L1** | `0x2` (L1) | Ẩn có ĐK | `0x45D` |
| `0x7C9` | `07 / C0 / 09` | 1B | DMI Extended Sync Control | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Ẩn có ĐK | `0x45E` |
| `0x7B6` | `07 / B0 / 06` | 1B | DMI De-Emphasis Control | One Of | `0x0` = -6 dB · **`0x1` = -3.5 dB** | `0x1` (-3.5 dB) | Ẩn có ĐK | `0x45F` |
| `0x7B5` | `07 / B0 / 05` | 1B | DMI IOT | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Ẩn cứng | `0x460` |

<a id="form-0x2799"></a>
#### Form `0x2799`: Gen3 Root Port Preset value for each Lane *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > DMI/OPI Configuration > Gen3 Root Port Preset value for each Lane` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x7BA` | `07 / B0 / 0A` | 1B | Lane 0 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x4` | Menu ẩn | `0x461` |
| `0x7BB` | `07 / B0 / 0B` | 1B | Lane 1 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x4` | Menu ẩn | `0x462` |
| `0x7BC` | `07 / B0 / 0C` | 1B | Lane 2 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x4` | Menu ẩn | `0x463` |
| `0x7BD` | `07 / B0 / 0D` | 1B | Lane 3 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x4` | Menu ẩn | `0x464` |

<a id="form-0x279a"></a>
#### Form `0x279A`: Gen3 Endpoint Preset value for each Lane *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > DMI/OPI Configuration > Gen3 Endpoint Preset value for each Lane` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x7BE` | `07 / B0 / 0E` | 1B | Lane 0 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x465` |
| `0x7BF` | `07 / B0 / 0F` | 1B | Lane 1 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x466` |
| `0x7C0` | `07 / C0 / 00` | 1B | Lane 2 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x467` |
| `0x7C1` | `07 / C0 / 01` | 1B | Lane 3 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x468` |

<a id="form-0x279b"></a>
#### Form `0x279B`: Gen3 Endpoint Hint value for each Lane *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > DMI/OPI Configuration > Gen3 Endpoint Hint value for each Lane` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x7C2` | `07 / C0 / 02` | 1B | Lane 0 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x469` |
| `0x7C3` | `07 / C0 / 03` | 1B | Lane 1 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x46A` |
| `0x7C4` | `07 / C0 / 04` | 1B | Lane 2 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x46B` |
| `0x7C5` | `07 / C0 / 05` | 1B | Lane 3 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x46C` |

<a id="form-0x279c"></a>
#### Form `0x279C`: Gen3 RxCTLE Control *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > DMI/OPI Configuration > Gen3 RxCTLE Control` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 2

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x7C6` | `07 / C0 / 06` | 1B | Bundle0 | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Dec] | `0x3` | Menu ẩn | `0x46D` |
| `0x7C7` | `07 / C0 / 07` | 1B | Bundle1 | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Dec] | `0x3` | Menu ẩn | `0x46E` |

<a id="form-0x279d"></a>
#### Form `0x279D`: PEG Port Configuration

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > PEG Port Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 72

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x71D` | `07 / 10 / 0D` | 1B | Enable Root Port | One Of | `0x0` = Disabled · `0x1` = Enabled · **`0x2` = Auto** | `0x2` (Auto) | Ẩn cứng | `0x46F` |
| `0x720` | `07 / 20 / 00` | 1B | SLOT6 Max Link Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Ẩn có ĐK | `0x470` |
| `0x723` | `07 / 20 / 03` | 1B | Max Link Width | One Of | **`0x0` = Auto** · `0x1` = Force X1 · `0x2` = Force X2 · `0x3` = Force X4 · `0x4` = Force X8 | `0x0` (Auto) | Ẩn cứng | `0x471` |
| `0x726` | `07 / 20 / 06` | 1B | Power Down Unused Lanes | One Of | `0x0` = Disabled · **`0x1` = Auto** | `0x1` (Auto) | Ẩn cứng | `0x472` |
| `0x730` | `07 / 30 / 00` | 1B | Gen3 Eq Phase 2 | One Of | `0x0` = Disabled · `0x1` = Enabled · **`0x2` = Auto** | `0x2` (Auto) | Ẩn cứng | `0x473` |
| `0x72D` | `07 / 20 / 0D` | 1B | Gen3 Eq Phase 3 Method | One Of | **`0x0` = Auto** · `0x1` = Adaptive Hardware Equalization · `0x2` = Adaptive Software Equalization · `0x3` = Static Equalization · `0x4` = Disabled | `0x0` (Auto) | Ẩn cứng | `0x474` |
| `0x717` | `07 / 10 / 07` | 1B | SLOT6 ASPM Support | One Of | `0x0` = Disabled · **`0x4` = Auto** · `0x1` = ASPM L0s · `0x2` = ASPM L1 · `0x3` = ASPM L0sL1 | `0x4` (Auto) | Ẩn cứng | `0x475` |
| `0x71A` | `07 / 10 / 0A` | 1B | ASPM L0s | One Of | `0x1` = Root Port Only · `0x2` = Endpoint Port Only · **`0x3` = Both Root and Endpoint Ports** | `0x3` (Both Root and Endpoint Ports) | Ẩn cứng | `0x476` |
| `0x733` | `07 / 30 / 03` | 1B | De-emphasis Control | One Of | `0x0` = -6 dB · **`0x1` = -3.5 dB** | `0x1` (-3.5 dB) | Ẩn cứng | `0x477` |
| `0x73C` | `07 / 30 / 0C` | 1B | OBFF | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x478` |
| `0x739` | `07 / 30 / 09` | 1B | LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x479` |
| `0x78D` | `07 / 80 / 0D` | 1B | SLOT6 Power Limit Value | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x4B` (75) | Ẩn có ĐK | `0x47A` |
| `0x78A` | `07 / 80 / 0A` | 1B | SLOT6 Power Limit Scale | One Of | **`0x0` = 1.0x** · `0x1` = 0.1x · `0x2` = 0.01x · `0x3` = 0.001x | `0x0` (1.0x) | Ẩn có ĐK | `0x47B` |
| `0x790` | `07 / 90 / 00` | 2B (LE) | PEG0 Physical Slot Number | Numeric | Khoảng `0x0`..`0x1FFF` (0..8191), Step `1` [Dec] | `0x1` | Ẩn cứng | `0x47C` |
| `0x787` | `07 / 80 / 07` | 1B | PEG0 Hotplug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x47D` |
| `0x796` | `07 / 90 / 06` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Ẩn cứng | `0x47E` |
| `0x799` | `07 / 90 / 09` | 2B (LE) | Reseved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Ẩn cứng | `0x47F` |
| `0x79F` | `07 / 90 / 0F` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Ẩn cứng | `0x480` |
| `0x71E` | `07 / 10 / 0E` | 1B | Enable Root Port | One Of | `0x0` = Disabled · `0x1` = Enabled · **`0x2` = Auto** | `0x2` (Auto) | Ẩn cứng | `0x481` |
| `0x721` | `07 / 20 / 01` | 1B | SLOT4 Max Link Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Ẩn cứng | `0x482` |
| `0x724` | `07 / 20 / 04` | 1B | Max Link Width | One Of | **`0x0` = Auto** · `0x1` = Force X1 · `0x2` = Force X2 · `0x3` = Force X4 | `0x0` (Auto) | Ẩn cứng | `0x483` |
| `0x727` | `07 / 20 / 07` | 1B | Power Down Unused Lanes | One Of | `0x0` = Disabled · **`0x1` = Auto** | `0x1` (Auto) | Ẩn cứng | `0x484` |
| `0x731` | `07 / 30 / 01` | 1B | Gen3 Eq Phase 2 | One Of | `0x0` = Disabled · `0x1` = Enabled · **`0x2` = Auto** | `0x2` (Auto) | Ẩn cứng | `0x485` |
| `0x72E` | `07 / 20 / 0E` | 1B | Gen3 Eq Phase 3 Method | One Of | **`0x0` = Auto** · `0x1` = Adaptive Hardware Equalization · `0x2` = Adaptive Software Equalization · `0x3` = Static Equalization · `0x4` = Disabled | `0x0` (Auto) | Ẩn cứng | `0x486` |
| `0x718` | `07 / 10 / 08` | 1B | SLOT4 ASPM Support | One Of | `0x0` = Disabled · **`0x4` = Auto** · `0x1` = ASPM L0s · `0x2` = ASPM L1 · `0x3` = ASPM L0sL1 | `0x4` (Auto) | Ẩn cứng | `0x487` |
| `0x71B` | `07 / 10 / 0B` | 1B | ASPM L0s | One Of | `0x1` = Root Port Only · `0x2` = Endpoint Port Only · **`0x3` = Both Root and Endpoint Ports** | `0x3` (Both Root and Endpoint Ports) | Ẩn cứng | `0x488` |
| `0x734` | `07 / 30 / 04` | 1B | De-emphasis Control | One Of | `0x0` = -6 dB · **`0x1` = -3.5 dB** | `0x1` (-3.5 dB) | Ẩn cứng | `0x489` |
| `0x73D` | `07 / 30 / 0D` | 1B | OBFF | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x48A` |
| `0x73A` | `07 / 30 / 0A` | 1B | LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x48B` |
| `0x78E` | `07 / 80 / 0E` | 1B | SLOT4 Power Limit Value | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x4B` (75) | Ẩn cứng | `0x48C` |
| `0x78B` | `07 / 80 / 0B` | 1B | SLOT4 Power Limit Scale | One Of | **`0x0` = 1.0x** · `0x1` = 0.1x · `0x2` = 0.01x · `0x3` = 0.001x | `0x0` (1.0x) | Ẩn cứng | `0x48D` |
| `0x792` | `07 / 90 / 02` | 2B (LE) | PEG1 Physical Slot Number | Numeric | Khoảng `0x0`..`0x1FFF` (0..8191), Step `1` [Dec] | `0x2` | Ẩn cứng | `0x48E` |
| `0x788` | `07 / 80 / 08` | 1B | PEG1 Hotplug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x48F` |
| `0x797` | `07 / 90 / 07` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Ẩn cứng | `0x490` |
| `0x79B` | `07 / 90 / 0B` | 2B (LE) | Reseved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Ẩn cứng | `0x491` |
| `0x7A0` | `07 / A0 / 00` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Ẩn cứng | `0x492` |
| `0x71F` | `07 / 10 / 0F` | 1B | Enable Root Port | One Of | `0x0` = Disabled · `0x1` = Enabled · **`0x2` = Auto** | `0x2` (Auto) | Ẩn cứng | `0x493` |
| `0x722` | `07 / 20 / 02` | 1B | Max Link Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Ẩn cứng | `0x494` |
| `0x725` | `07 / 20 / 05` | 1B | Max Link Width | One Of | **`0x0` = Auto** · `0x1` = Force X1 · `0x2` = Force X2 | `0x0` (Auto) | Ẩn cứng | `0x495` |
| `0x728` | `07 / 20 / 08` | 1B | Power Down Unused Lanes | One Of | `0x0` = Disabled · **`0x1` = Auto** | `0x1` (Auto) | Ẩn cứng | `0x496` |
| `0x732` | `07 / 30 / 02` | 1B | Gen3 Eq Phase 2 | One Of | `0x0` = Disabled · `0x1` = Enabled · **`0x2` = Auto** | `0x2` (Auto) | Ẩn cứng | `0x497` |
| `0x72F` | `07 / 20 / 0F` | 1B | Gen3 Eq Phase 3 Method | One Of | **`0x0` = Auto** · `0x1` = Adaptive Hardware Equalization · `0x2` = Adaptive Software Equalization · `0x3` = Static Equalization · `0x4` = Disabled | `0x0` (Auto) | Ẩn cứng | `0x498` |
| `0x719` | `07 / 10 / 09` | 1B | ASPM | One Of | `0x0` = Disabled · **`0x4` = Auto** · `0x1` = ASPM L0s · `0x2` = ASPM L1 · `0x3` = ASPM L0sL1 | `0x4` (Auto) | Ẩn cứng | `0x499` |
| `0x71C` | `07 / 10 / 0C` | 1B | ASPM L0s | One Of | `0x1` = Root Port Only · `0x2` = Endpoint Port Only · **`0x3` = Both Root and Endpoint Ports** | `0x3` (Both Root and Endpoint Ports) | Ẩn cứng | `0x49A` |
| `0x735` | `07 / 30 / 05` | 1B | De-emphasis Control | One Of | `0x0` = -6 dB · **`0x1` = -3.5 dB** | `0x1` (-3.5 dB) | Ẩn cứng | `0x49B` |
| `0x73E` | `07 / 30 / 0E` | 1B | OBFF | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x49C` |
| `0x73B` | `07 / 30 / 0B` | 1B | LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x49D` |
| `0x78F` | `07 / 80 / 0F` | 1B | PEG2 Slot Power Limit Value | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x4B` (75) | Ẩn cứng | `0x49E` |
| `0x78C` | `07 / 80 / 0C` | 1B | PEG2 Slot Power Limit Scale | One Of | **`0x0` = 1.0x** · `0x1` = 0.1x · `0x2` = 0.01x · `0x3` = 0.001x | `0x0` (1.0x) | Ẩn cứng | `0x49F` |
| `0x794` | `07 / 90 / 04` | 2B (LE) | PEG2 Physical Slot Number | Numeric | Khoảng `0x0`..`0x1FFF` (0..8191), Step `1` [Dec] | `0x3` | Ẩn cứng | `0x4A0` |
| `0x789` | `07 / 80 / 09` | 1B | PEG2 Hotplug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x4A1` |
| `0x798` | `07 / 90 / 08` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Ẩn cứng | `0x4A2` |
| `0x79D` | `07 / 90 / 0D` | 2B (LE) | Reseved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Ẩn cứng | `0x4A3` |
| `0x7A1` | `07 / A0 / 01` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Ẩn cứng | `0x4A4` |
| `0x736` | `07 / 30 / 06` | 1B | SLOT6 Max Payload Size | One Of | **`0xFF` = Auto** · `0x0` = 128 · `0x1` = 256 TLP | `0xFF` (Auto) | Ẩn có ĐK | `0x4A5` |
| `0x737` | `07 / 30 / 07` | 1B | SLOT4 Max Payload Size | One Of | **`0xFF` = Auto** · `0x0` = 128 · `0x1` = 256 TLP | `0xFF` (Auto) | Ẩn có ĐK | `0x4A6` |
| `0x738` | `07 / 30 / 08` | 1B | PEG2 Max Payload size | One Of | **`0xFF` = Auto** · `0x0` = 128 · `0x1` = 256 TLP | `0xFF` (Auto) | Ẩn có ĐK | `0x4A7` |
| `0x77C` | `07 / 70 / 0C` | 1B | Program PCIe ASPM after OpROM | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x4A9` |
| `0x73F` | `07 / 30 / 0F` | 1B | Program Static Phase1 Eq | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x4AA` |
| `0x77B` | `07 / 70 / 0B` | 1B | Always Attempt SW EQ | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x4AF` |
| `0x786` | `07 / 80 / 06` | 1B | Number of Presets to test | One Of | `0x0` = 7, 3, 5, 8 · `0x1` = 0 - 9 · **`0x2` = Auto** | `0x2` (Auto) | Ẩn cứng | `0x4B0` |
| `0x77D` | `07 / 70 / 0D` | 1B | Allow PERST# GPIO Usage | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x4B1` |
| `0x781` | `07 / 80 / 01` | 1B | SW EQ Enable VOC | One Of | `0x0` = Jitter Only Test Mode · `0x1` = Jitter & VOC Test Mode · **`0x2` = Auto** | `0x2` (Auto) | Ẩn cứng | `0x4B2` |
| `0x779` | `07 / 70 / 09` | 2B (LE) | Jitter Dwell Time | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0xBB8` (3000) | Ẩn cứng | `0x4B3` |
| `0x77E` | `07 / 70 / 0E` | 2B (LE) | Jitter Error Target | Numeric | Khoảng `0x1`..`0xFFFF` (1..65535), Step `1` [Dec] | `0x2` | Ẩn cứng | `0x4B4` |
| `0x782` | `07 / 80 / 02` | 2B (LE) | VOC Dwell Time | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x2710` (10000) | Ẩn cứng | `0x4B5` |
| `0x784` | `07 / 80 / 04` | 2B (LE) | VOC Error Target | Numeric | Khoảng `0x1`..`0xFFFF` (1..65535), Step `1` [Dec] | `0x2` | Ẩn cứng | `0x4B6` |
| `0x780` | `07 / 80 / 00` | 1B | Generate BDAT PEG Margin Data | One Of | **`0x0` = Disabled** · `0x1` = Generate Port Jitter Data | `0x0` (Disabled) | Ẩn cứng | `0x4B7` |
| `0x729` | `07 / 20 / 09` | 1B | PCIe Rx CEM Test Mode | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x4B8` |
| `0x72A` | `07 / 20 / 0A` | 1B | PEG Lane number for Test | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Dec] | `0x0` | Ẩn cứng | `0x4B9` |
| `0x72B` | `07 / 20 / 0B` | 1B | Non-Protocol Awareness | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x4BA` |
| `0x72C` | `07 / 20 / 0C` | 1B | PCIe Spread Spectrum Clocking | One Of | **`0x0` = Enabled** · `0x1` = Disabled | `0x0` (Enabled) | Ẩn cứng | `0x4BB` |

<a id="form-0x279e"></a>
#### Form `0x279E`: Gen3 Root Port Preset value for each Lane *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > PEG Port Configuration > Gen3 Root Port Preset value for each Lane` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 16

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x740` | `07 / 40 / 00` | 1B | Lane 0 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4BC` |
| `0x741` | `07 / 40 / 01` | 1B | Lane 1 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4BD` |
| `0x742` | `07 / 40 / 02` | 1B | Lane 2 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4BE` |
| `0x743` | `07 / 40 / 03` | 1B | Lane 3 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4BF` |
| `0x744` | `07 / 40 / 04` | 1B | Lane 4 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4C0` |
| `0x745` | `07 / 40 / 05` | 1B | Lane 5 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4C1` |
| `0x746` | `07 / 40 / 06` | 1B | Lane 6 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4C2` |
| `0x747` | `07 / 40 / 07` | 1B | Lane 7 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4C3` |
| `0x748` | `07 / 40 / 08` | 1B | Lane 8 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4C4` |
| `0x749` | `07 / 40 / 09` | 1B | Lane 9 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4C5` |
| `0x74A` | `07 / 40 / 0A` | 1B | Lane 10 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4C6` |
| `0x74B` | `07 / 40 / 0B` | 1B | Lane 11 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4C7` |
| `0x74C` | `07 / 40 / 0C` | 1B | Lane 12 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4C8` |
| `0x74D` | `07 / 40 / 0D` | 1B | Lane 13 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4C9` |
| `0x74E` | `07 / 40 / 0E` | 1B | Lane 14 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4CA` |
| `0x74F` | `07 / 40 / 0F` | 1B | Lane 15 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4CB` |

<a id="form-0x279f"></a>
#### Form `0x279F`: Gen3 Endpoint Preset value for each Lane *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > PEG Port Configuration > Gen3 Endpoint Preset value for each Lane` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 16

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x750` | `07 / 50 / 00` | 1B | Lane 0 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4CC` |
| `0x751` | `07 / 50 / 01` | 1B | Lane 1 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4CD` |
| `0x752` | `07 / 50 / 02` | 1B | Lane 2 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4CE` |
| `0x753` | `07 / 50 / 03` | 1B | Lane 3 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4CF` |
| `0x754` | `07 / 50 / 04` | 1B | Lane 4 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4D0` |
| `0x755` | `07 / 50 / 05` | 1B | Lane 5 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4D1` |
| `0x756` | `07 / 50 / 06` | 1B | Lane 6 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4D2` |
| `0x757` | `07 / 50 / 07` | 1B | Lane 7 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4D3` |
| `0x758` | `07 / 50 / 08` | 1B | Lane 8 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4D4` |
| `0x759` | `07 / 50 / 09` | 1B | Lane 9 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4D5` |
| `0x75A` | `07 / 50 / 0A` | 1B | Lane 10 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4D6` |
| `0x75B` | `07 / 50 / 0B` | 1B | Lane 11 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4D7` |
| `0x75C` | `07 / 50 / 0C` | 1B | Lane 12 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4D8` |
| `0x75D` | `07 / 50 / 0D` | 1B | Lane 13 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4D9` |
| `0x75E` | `07 / 50 / 0E` | 1B | Lane 14 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4DA` |
| `0x75F` | `07 / 50 / 0F` | 1B | Lane 15 | Numeric | Khoảng `0x0`..`0x9`, Step `1` [Dec] | `0x7` | Menu ẩn | `0x4DB` |

<a id="form-0x27a0"></a>
#### Form `0x27A0`: Gen3 Endpoint Hint value for each Lane *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > PEG Port Configuration > Gen3 Endpoint Hint value for each Lane` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 16

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x760` | `07 / 60 / 00` | 1B | Lane 0 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x4DC` |
| `0x761` | `07 / 60 / 01` | 1B | Lane 1 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x4DD` |
| `0x762` | `07 / 60 / 02` | 1B | Lane 2 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x4DE` |
| `0x763` | `07 / 60 / 03` | 1B | Lane 3 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x4DF` |
| `0x764` | `07 / 60 / 04` | 1B | Lane 4 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x4E0` |
| `0x765` | `07 / 60 / 05` | 1B | Lane 5 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x4E1` |
| `0x766` | `07 / 60 / 06` | 1B | Lane 6 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x4E2` |
| `0x767` | `07 / 60 / 07` | 1B | Lane 7 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x4E3` |
| `0x768` | `07 / 60 / 08` | 1B | Lane 8 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x4E4` |
| `0x769` | `07 / 60 / 09` | 1B | Lane 9 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x4E5` |
| `0x76A` | `07 / 60 / 0A` | 1B | Lane 10 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x4E6` |
| `0x76B` | `07 / 60 / 0B` | 1B | Lane 11 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x4E7` |
| `0x76C` | `07 / 60 / 0C` | 1B | Lane 12 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x4E8` |
| `0x76D` | `07 / 60 / 0D` | 1B | Lane 13 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x4E9` |
| `0x76E` | `07 / 60 / 0E` | 1B | Lane 14 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x4EA` |
| `0x76F` | `07 / 60 / 0F` | 1B | Lane 15 | Numeric | Khoảng `0x0`..`0x6`, Step `1` [Dec] | `0x2` | Menu ẩn | `0x4EB` |

<a id="form-0x27a1"></a>
#### Form `0x27A1`: Gen3 RxCTLE Control *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > PEG Port Configuration > Gen3 RxCTLE Control` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 9

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x770` | `07 / 70 / 00` | 1B | Bundle0 | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Dec] | `0x0` | Menu ẩn | `0x4EC` |
| `0x771` | `07 / 70 / 01` | 1B | Bundle1 | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Dec] | `0x0` | Menu ẩn | `0x4ED` |
| `0x772` | `07 / 70 / 02` | 1B | Bundle2 | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Dec] | `0x0` | Menu ẩn | `0x4EE` |
| `0x773` | `07 / 70 / 03` | 1B | Bundle3 | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Dec] | `0x0` | Menu ẩn | `0x4EF` |
| `0x774` | `07 / 70 / 04` | 1B | Bundle4 | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Dec] | `0x0` | Menu ẩn | `0x4F0` |
| `0x775` | `07 / 70 / 05` | 1B | Bundle5 | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Dec] | `0x0` | Menu ẩn | `0x4F1` |
| `0x776` | `07 / 70 / 06` | 1B | Bundle6 | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Dec] | `0x0` | Menu ẩn | `0x4F2` |
| `0x777` | `07 / 70 / 07` | 1B | Bundle7 | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Dec] | `0x0` | Menu ẩn | `0x4F3` |
| `0x778` | `07 / 70 / 08` | 1B | RxCTLE Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x4F4` |

<a id="form-0x27a2"></a>
#### Form `0x27A2`: LCD Control

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > Graphics Configuration > LCD Control` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 8

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x6FB` | `06 / F0 / 0B` | 1B | Primary IGFX Boot Display | One Of | **`0x0` = VBIOS Default** · `0x4` = EFP · `0x8` = LFP · `0x20` = EFP3 · `0x40` = EFP2 · `0x10` = EFP4 | `0x0` (VBIOS Default) | Ẩn có ĐK | `0x4F5` |
| `0x6FC` | `06 / F0 / 0C` | 1B | Secondary IGFX Boot Display | One Of | **`0x0` = Disabled** · `0x4` = EFP · `0x20` = EFP3 · `0x40` = EFP2 · `0x10` = EFP4 | `0x0` (Disabled) | Ẩn có ĐK | `0x4F6` |
| `0x6FD` | `06 / F0 / 0D` | 1B | LCD Panel Type | One Of | **`0x0` = VBIOS Default** · `0x1` = 640x480 LVDS · `0x2` = 800x600 LVDS · `0x3` = 1024x768 LVDS · `0x4` = 1280x1024 LVDS · `0x5` = 1400x1050 LVDS1 · `0x6` = 1400x1050 LVDS2 · `0x7` = 1600x1200 LVDS · `0x8` = 1280x768 LVDS · `0x9` = 1680x1050 LVDS · `0xA` = 1920x1200 LVDS · `0xD` = 1600x900 LVDS · `0xE` = 1280x800 LVDS · `0xF` = 1280x600 LVDS · `0x10` = 2048x1536 LVDS · `0x11` = 1366x768 LVDS | `0x0` (VBIOS Default) | Ẩn có ĐK | `0x4F7` |
| `0x6FE` | `06 / F0 / 0E` | 1B | Panel Scaling | One Of | **`0x0` = Auto** · `0x1` = Off · `0x6` = Force Scaling | `0x0` (Auto) | Ẩn có ĐK | `0x4F8` |
| `0x700` | `07 / 00 / 00` | 1B | Backlight Control | One Of | `0x0` = PWM Inverted · **`0x2` = PWM Normal** | `0x2` (PWM Normal) | Ẩn có ĐK | `0x4F9` |
| `0x707` | `07 / 00 / 07` | 1B | Active LFP | One Of | `0x0` = No eDP · **`0x3` = eDP Port-A** | `0x3` (eDP Port-A) | Ẩn có ĐK | `0x4FA` |
| `0x708` | `07 / 00 / 08` | 1B | Panel Color Depth | One Of | **`0x0` = 18 Bit** · `0x1` = 24 Bit | `0x0` (18 Bit) | Ẩn có ĐK | `0x4FB` |
| `0x70F` | `07 / 00 / 0F` | 1B | Backlight Brightness | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | `0xFF` (255) | Ẩn có ĐK | `0x4FC` |

<a id="form-0x27a3"></a>
#### Form `0x27A3`: Intel(R) Ultrabook Event Support

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > Graphics Configuration > Intel(R) Ultrabook Event Support` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 6

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x874` | `08 / 70 / 04` | 1B | IUER Slate Enable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x4FD` |
| `0x86F` | `08 / 60 / 0F` | 1B | Slate Mode boot value | One Of | `0x0` = Slate Mode · **`0x1` = Laptop Mode** | `0x1` (Laptop Mode) | Ẩn có ĐK | `0x4FE` |
| `0x870` | `08 / 70 / 00` | 1B | Slate Mode on S3 and S4 resume | One Of | **`0x0` = No change** · `0x1` = Toggle | `0x0` (No change) | Ẩn có ĐK | `0x4FF` |
| `0x875` | `08 / 70 / 05` | 1B | IUER Dock Enable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x500` |
| `0x871` | `08 / 70 / 01` | 1B | Dock Mode boot value | One Of | **`0x0` = Undocked** · `0x1` = Docked | `0x0` (Undocked) | Ẩn có ĐK | `0x501` |
| `0x872` | `08 / 70 / 02` | 1B | Dock Mode upon S3 and S4 resume | One Of | **`0x0` = No change** · `0x1` = Toggle | `0x0` (No change) | Ẩn có ĐK | `0x502` |

<a id="form-0x27a4"></a>
#### Form `0x27A4`: GT - Power Management Control

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > GT - Power Management Control` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 2

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x6FF` | `06 / F0 / 0F` | 1B | RC6(Render Standby) | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Mờ có ĐK | `0x503` |
| `0x711` | `07 / 10 / 01` | 1B | Maximum GT frequency | One Of | **`0xFF` = Default Max Frequency** · `0x2` = 100Mhz · `0x3` = 150Mhz · `0x4` = 200Mhz · `0x5` = 250Mhz · `0x6` = 300Mhz · `0x7` = 350Mhz · `0x8` = 400Mhz · `0x9` = 450Mhz · `0xA` = 500Mhz · `0xB` = 550Mhz · `0xC` = 600Mhz · `0xD` = 650Mhz · `0xE` = 700Mhz · `0xF` = 750Mhz · `0x10` = 800Mhz · `0x11` = 850Mhz · `0x12` = 900Mhz · `0x13` = 950Mhz · `0x14` = 1000Mhz · `0x15` = 1050Mhz · `0x16` = 1100Mhz · `0x17` = 1150Mhz · `0x18` = 1200Mhz | `0xFF` (Default Max Frequency) | Hiển thị | `0x504` |

<a id="form-0x27a5"></a>
#### Form `0x27A5`: Memory Training Algorithms *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration > Memory Training Algorithms` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 37

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x7F7` | `07 / F0 / 07` | 1B | Early Command Training | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x505` |
| `0x7F8` | `07 / F0 / 08` | 1B | SenseAmp Offset Training | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x506` |
| `0x7F9` | `07 / F0 / 09` | 1B | Early ReadMPR Timing Centering 2D | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x507` |
| `0x7FA` | `07 / F0 / 0A` | 1B | Read MPR Training | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x508` |
| `0x7FB` | `07 / F0 / 0B` | 1B | Receive Enable Training | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x509` |
| `0x7FC` | `07 / F0 / 0C` | 1B | Jedec Write Leveling | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x50A` |
| `0x7FD` | `07 / F0 / 0D` | 1B | Early Write Time Centering 2D | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x50B` |
| `0x81A` | `08 / 10 / 0A` | 1B | Early Write Drive Strength/Equalization | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x50C` |
| `0x7FE` | `07 / F0 / 0E` | 1B | Early Read Time Centering 2D | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x50D` |
| `0x7FF` | `07 / F0 / 0F` | 1B | Write Timing Centering 1D | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x50E` |
| `0x800` | `08 / 00 / 00` | 1B | Write Voltage Centering 1D | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x50F` |
| `0x801` | `08 / 00 / 01` | 1B | Read Timing Centering 1D | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x510` |
| `0x802` | `08 / 00 / 02` | 1B | Dimm ODT Training* | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x511` |
| `0x86B` | `08 / 60 / 0B` | 1B | Max RTT_WR | One Of | **`0x0` = ODT Off** · `0x1` = 120 Ohms | `0x0` (ODT Off) | Menu ẩn, Mờ có ĐK | `0x512` |
| `0x803` | `08 / 00 / 03` | 1B | DIMM RON Training* | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x513` |
| `0x804` | `08 / 00 / 04` | 1B | Write Drive Strength/Equalization 2D* | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x514` |
| `0x805` | `08 / 00 / 05` | 1B | Write Slew Rate Training* | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x515` |
| `0x806` | `08 / 00 / 06` | 1B | Read ODT Training* | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x516` |
| `0x807` | `08 / 00 / 07` | 1B | Read Equalization Training* | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x517` |
| `0x808` | `08 / 00 / 08` | 1B | Read Amplifier Training* | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x518` |
| `0x809` | `08 / 00 / 09` | 1B | Write Timing Centering 2D | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x519` |
| `0x80A` | `08 / 00 / 0A` | 1B | Read Timing Centering 2D | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x51A` |
| `0x80B` | `08 / 00 / 0B` | 1B | Command Voltage Centering | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x51B` |
| `0x80C` | `08 / 00 / 0C` | 1B | Write Voltage Centering 2D | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x51C` |
| `0x80D` | `08 / 00 / 0D` | 1B | Read Voltage Centering 2D | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x51D` |
| `0x80E` | `08 / 00 / 0E` | 1B | Late Command Training | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x51E` |
| `0x80F` | `08 / 00 / 0F` | 1B | Round Trip Latency | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x51F` |
| `0x810` | `08 / 10 / 00` | 1B | Turn Around Timing Training | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x520` |
| `0x811` | `08 / 10 / 01` | 1B | Rank Margin Tool | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x521` |
| `0x812` | `08 / 10 / 02` | 1B | Memory Test | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x522` |
| `0x813` | `08 / 10 / 03` | 1B | DIMM SPD Alias Test | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x523` |
| `0x814` | `08 / 10 / 04` | 1B | Receive Enable Centering 1D | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x524` |
| `0x815` | `08 / 10 / 05` | 1B | Retrain Margin Check | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x525` |
| `0x816` | `08 / 10 / 06` | 1B | Write Drive Strength Up/Dn independently | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x526` |
| `0x817` | `08 / 10 / 07` | 1B | CMD Slew Rate Training | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x527` |
| `0x818` | `08 / 10 / 08` | 1B | CMD Drive Strength / Tx Equalization | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x528` |
| `0x819` | `08 / 10 / 09` | 1B | CMD Normalization | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x529` |

<a id="form-0x27a6"></a>
#### Form `0x27A6`: Memory Thermal Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration > Memory Thermal Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 5

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x85D` | `08 / 50 / 0D` | 1B | Memory Thermal Management | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x52B` |
| `0x85E` | `08 / 50 / 0E` | 1B | PECI Injected Temperature | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x52C` |
| `0x85F` | `08 / 50 / 0F` | 1B | EXTTS# via TS-on-Board | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x52D` |
| `0x860` | `08 / 60 / 00` | 1B | EXTTS# via TS-on-DIMM | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x52E` |
| `0x861` | `08 / 60 / 01` | 1B | Virtual Temperature Sensor (VTS) | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x52F` |

<a id="form-0x27a7"></a>
#### Form `0x27A7`: Memory Power and Thermal Throttling *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration > Memory Thermal Configuration > Memory Power and Thermal Throttling` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 10

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x81E` | `08 / 10 / 0E` | 1B | DDR PowerDown and idle counter | One Of | `0x0` = PCODE · **`0x1` = BIOS** | `0x1` (BIOS) | Menu ẩn | `0x530` |
| `0x81F` | `08 / 10 / 0F` | 1B | For LPDDR Only: DDR PowerDown and idle counter | One Of | `0x0` = PCODE · **`0x1` = BIOS** | `0x1` (BIOS) | Menu ẩn | `0x531` |
| `0x820` | `08 / 20 / 00` | 1B | REFRESH_2X_MODE | One Of | **`0x0` = Disabled** · `0x1` = 1- Enabled for WARM or HOT · `0x2` = 2- Enabled HOT only | `0x0` (Disabled) | Menu ẩn, Chung offset (2 mục) | `0x532` |
| `0x821` | `08 / 20 / 01` | 1B | LPDDR Thermal Sensor | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x533` |
| `0x856` | `08 / 50 / 06` | 1B | SelfRefresh Enable | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x534` |
| `0x857` | `08 / 50 / 07` | 2B (LE) | SelfRefresh IdleTimer | Numeric | Khoảng `0x200`..`0xFFFF` (512..65535), Step `1` [Dec] | `0x200` (512) | Menu ẩn | `0x535` |
| `0x859` | `08 / 50 / 09` | 1B | Throttler CKEMin Defeature | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Menu ẩn | `0x536` |
| `0x85A` | `08 / 50 / 0A` | 1B | Throttler CKEMin Timer | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x30` (48) | Menu ẩn | `0x537` |
| `0x85B` | `08 / 50 / 0B` | 1B | For LPDDR Only: Throttler CKEMin Defeature | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn | `0x538` |
| `0x85C` | `08 / 50 / 0C` | 1B | For LPDDR Only: Throttler CKEMin Timer | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x40` (64) | Menu ẩn | `0x539` |

<a id="form-0x27a8"></a>
#### Form `0x27A8`: Dram Power Meter *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration > Memory Thermal Configuration > Memory Power and Thermal Throttling > Dram Power Meter` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 22

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x823` | `08 / 20 / 03` | 1B | Use user provided power weights, scale factor, and channel power floor values | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x53D` |
| `0x824` | `08 / 20 / 04` | 1B | Energy Scale Factor | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x4` | Menu ẩn, Mờ có ĐK | `0x53E` |
| `0x843` | `08 / 40 / 03` | 1B | Idle Energy Ch0Dimm0 | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x53F` |
| `0x845` | `08 / 40 / 05` | 1B | PowerDown Energy Ch0Dimm0 | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn, Mờ có ĐK | `0x540` |
| `0x847` | `08 / 40 / 07` | 1B | Activate Energy Ch0Dimm0 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xAC` (172) | Menu ẩn, Mờ có ĐK | `0x541` |
| `0x849` | `08 / 40 / 09` | 1B | Read Energy Ch0Dimm0 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xD4` (212) | Menu ẩn, Mờ có ĐK | `0x542` |
| `0x84B` | `08 / 40 / 0B` | 1B | Write Energy Ch0Dimm0 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xDD` (221) | Menu ẩn, Mờ có ĐK | `0x543` |
| `0x842` | `08 / 40 / 02` | 1B | Idle Energy Ch0Dimm1 | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x544` |
| `0x844` | `08 / 40 / 04` | 1B | PowerDown Energy Ch0Dimm1 | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn, Mờ có ĐK | `0x545` |
| `0x846` | `08 / 40 / 06` | 1B | Activate Energy Ch0Dimm1 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xAC` (172) | Menu ẩn, Mờ có ĐK | `0x546` |
| `0x848` | `08 / 40 / 08` | 1B | Read Energy Ch0Dimm1 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xD4` (212) | Menu ẩn, Mờ có ĐK | `0x547` |
| `0x84A` | `08 / 40 / 0A` | 1B | Write Energy Ch0Dimm1 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xDD` (221) | Menu ẩn, Mờ có ĐK | `0x548` |
| `0x84D` | `08 / 40 / 0D` | 1B | Idle Energy Ch1Dimm0 | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x549` |
| `0x84F` | `08 / 40 / 0F` | 1B | PowerDown Energy Ch1Dimm0 | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn, Mờ có ĐK | `0x54A` |
| `0x851` | `08 / 50 / 01` | 1B | Activate Energy Ch1Dimm0 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xAC` (172) | Menu ẩn, Mờ có ĐK | `0x54B` |
| `0x853` | `08 / 50 / 03` | 1B | Read Energy Ch1Dimm0 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xD4` (212) | Menu ẩn, Mờ có ĐK | `0x54C` |
| `0x855` | `08 / 50 / 05` | 1B | Write Energy Ch1Dimm0 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xDD` (221) | Menu ẩn, Mờ có ĐK | `0x54D` |
| `0x84C` | `08 / 40 / 0C` | 1B | Idle Energy Ch1Dimm1 | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Mờ có ĐK | `0x54E` |
| `0x84E` | `08 / 40 / 0E` | 1B | PowerDown Energy Ch1Dimm1 | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn, Mờ có ĐK | `0x54F` |
| `0x850` | `08 / 50 / 00` | 1B | Activate Energy Ch1Dimm1 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xAC` (172) | Menu ẩn, Mờ có ĐK | `0x550` |
| `0x852` | `08 / 50 / 02` | 1B | Read Energy Ch1Dimm1 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xD4` (212) | Menu ẩn, Mờ có ĐK | `0x551` |
| `0x854` | `08 / 50 / 04` | 1B | Write Energy Ch1Dimm1 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xDD` (221) | Menu ẩn, Mờ có ĐK | `0x552` |

<a id="form-0x27a9"></a>
#### Form `0x27A9`: Memory Thermal Reporting *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration > Memory Thermal Configuration > Memory Power and Thermal Throttling > Memory Thermal Reporting` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 19

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x822` | `08 / 20 / 02` | 1B | Lock Thermal Management Registers | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x553` |
| `0x81B` | `08 / 10 / 0B` | 1B | Extern Therm Status | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x554` |
| `0x81D` | `08 / 10 / 0D` | 1B | Open Loop Therm Manage | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x555` |
| `0x832` | `08 / 30 / 02` | 1B | Warm Threshold Ch0 Dimm0 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xAA` (170) | Menu ẩn | `0x556` |
| `0x833` | `08 / 30 / 03` | 1B | Warm Threshold Ch0 Dimm1 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xAA` (170) | Menu ẩn | `0x557` |
| `0x836` | `08 / 30 / 06` | 1B | Hot Threshold Ch0 Dimm0 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xB4` (180) | Menu ẩn | `0x558` |
| `0x837` | `08 / 30 / 07` | 1B | Hot Threshold Ch0 Dimm1 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xB4` (180) | Menu ẩn | `0x559` |
| `0x834` | `08 / 30 / 04` | 1B | Warm Threshold Ch1 Dimm0 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xAA` (170) | Menu ẩn | `0x55A` |
| `0x835` | `08 / 30 / 05` | 1B | Warm Threshold Ch1 Dimm1 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xAA` (170) | Menu ẩn | `0x55B` |
| `0x838` | `08 / 30 / 08` | 1B | Hot Threshold Ch1 Dimm0 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xB4` (180) | Menu ẩn | `0x55C` |
| `0x839` | `08 / 30 / 09` | 1B | Hot Threshold Ch1 Dimm1 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xB4` (180) | Menu ẩn | `0x55D` |
| `0x83A` | `08 / 30 / 0A` | 1B | Warm Budget Ch0 Dimm0 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xFF` (255) | Menu ẩn | `0x55E` |
| `0x83B` | `08 / 30 / 0B` | 1B | Warm Budget Ch0 Dimm1 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xFF` (255) | Menu ẩn | `0x55F` |
| `0x83E` | `08 / 30 / 0E` | 1B | Hot Budget Ch0 Dimm0 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xFF` (255) | Menu ẩn | `0x560` |
| `0x83F` | `08 / 30 / 0F` | 1B | Hot Budget Ch0 Dimm1 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xFF` (255) | Menu ẩn | `0x561` |
| `0x83C` | `08 / 30 / 0C` | 1B | Warm Budget Ch1 Dimm0 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xFF` (255) | Menu ẩn | `0x562` |
| `0x83D` | `08 / 30 / 0D` | 1B | Warm Budget Ch1 Dimm1 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xFF` (255) | Menu ẩn | `0x563` |
| `0x840` | `08 / 40 / 00` | 1B | Hot Budget Ch1 Dimm0 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xFF` (255) | Menu ẩn | `0x564` |
| `0x841` | `08 / 40 / 01` | 1B | Hot Budget Ch1 Dimm1 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0xFF` (255) | Menu ẩn | `0x565` |

<a id="form-0x27ab"></a>
#### Form `0x27AB`: Memory RAPL *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > System Agent (SA) Configuration > Memory Configuration > Memory Thermal Configuration > Memory Power and Thermal Throttling > Memory RAPL` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 11

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x826` | `08 / 20 / 06` | 1B | Rapl Power Floor Ch0 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn, Mờ có ĐK | `0x566` |
| `0x825` | `08 / 20 / 05` | 1B | Rapl Power Floor Ch1 | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn, Mờ có ĐK | `0x567` |
| `0x827` | `08 / 20 / 07` | 1B | RAPL PL Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x568` |
| `0x82F` | `08 / 20 / 0F` | 1B | RAPL PL 1 enable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x569` |
| `0x830` | `08 / 30 / 00` | 2B (LE) | RAPL PL 1 Power | Numeric | Khoảng `0x0`..`0x3FFF` (0..16383), Step `1` [Dec] | `0x0` | Menu ẩn | `0x56A` |
| `0x82D` | `08 / 20 / 0D` | 1B | RAPL PL 1 WindowX | Numeric | Khoảng `0x0`..`0x3`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x56B` |
| `0x82E` | `08 / 20 / 0E` | 1B | RAPL PL 1 WindowY | Numeric | Khoảng `0x0`..`0x1F` (0..31), Step `1` [Dec] | `0x0` | Menu ẩn | `0x56C` |
| `0x82A` | `08 / 20 / 0A` | 1B | RAPL PL 2 enable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x56D` |
| `0x82B` | `08 / 20 / 0B` | 2B (LE) | RAPL PL 2 Power | Numeric | Khoảng `0x0`..`0x3FFF` (0..16383), Step `1` [Dec] | `0xDE` (222) | Menu ẩn | `0x56E` |
| `0x828` | `08 / 20 / 08` | 1B | RAPL PL 2 WindowX | Numeric | Khoảng `0x0`..`0x3`, Step `1` [Dec] | `0x1` | Menu ẩn | `0x56F` |
| `0x829` | `08 / 20 / 09` | 1B | RAPL PL 2 WindowY | Numeric | Khoảng `0x0`..`0x1F` (0..31), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x570` |

<a id="form-0x27ac"></a>
#### Form `0x27AC`: PCH-IO Configuration

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 37

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x8AC` | `08 / A0 / 0C` | 1B | DCI enable (HDCIEN) | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x57D` |
| `0x8AD` | `08 / A0 / 0D` | 1B | DCI Auto Detect Enable | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x57E` |
| `0x42` | `00 / 40 / 02` | 1B | USB/UART | One Of | **`0x0` = UART** · `0x1` = USB | `0x0` (UART) | Ẩn cứng | `0x57F` |
| `0x8AA` | `08 / A0 / 0A` | 1B | Debug Port Selection | One Of | **`0x0` = Legacy UART** · `0x3` = SERIALIO UART2 *[ẩn ĐK]* | `0x0` (Legacy UART) | Ẩn cứng | `0x580` |
| `0x298` | `02 / 90 / 08` | 1B | GNSS | One Of | **`0x0` = Disabled** · `0x1` = SerialIO UART *[ẩn ĐK]* · `0x2` = ISH *[ẩn ĐK]* | `0x0` (Disabled) | Ẩn cứng | `0x581` |
| `0x297` | `02 / 90 / 07` | 1B | GNSS Device Model | One Of | **`0x0` = CG2000** | `0x0` (CG2000) | Ẩn cứng | `0x582` |
| `0x8AB` | `08 / A0 / 0B` | 1B | PCH LAN Controller | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Ẩn cứng | `0x583` |
| `0x41` | `00 / 40 / 01` | 1B | Sensor Hub Type | One Of | **`0x0` = None** · `0x1` = I2C Sensor Hub · `0x2` = USB Sensor Hub | `0x0` (None) | Ẩn cứng | `0x584` |
| `0x8A6` | `08 / A0 / 06` | 1B | DeepSx Power Policies | One Of | **`0x0` = Disabled** · `0x3` = Enabled in S4-S5/Battery *[ẩn ĐK]* · `0x5` = Enabled in S3-S4-S5/Battery *[ẩn ĐK]* · `0x6` = Enabled in S3-S4-S5 *[ẩn ĐK]* · `0x4` = Enabled in S4-S5 | `0x0` (Disabled) | Ẩn cứng | `0x585` |
| `0x8A7` | `08 / A0 / 07` | 1B | LAN Wake From DeepSx | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Ẩn cứng | `0x586` |
| `0x8AE` | `08 / A0 / 0E` | 1B | Wake on LAN Enable | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Ẩn cứng | `0x587` |
| `0x8AF` | `08 / A0 / 0F` | 1B | SLP_LAN# Low on DC Power | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Ẩn cứng | `0x588` |
| `0x8B0` | `08 / B0 / 00` | 1B | K1 off | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Ẩn cứng | `0x589` |
| `0x8B1` | `08 / B0 / 01` | 1B | Wake on WLAN and BT Enable | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Ẩn cứng | `0x58A` |
| `0x8B2` | `08 / B0 / 02` | 1B | DeepSx Wake on WLAN and BT Enable | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Ẩn cứng | `0x58B` |
| `0x8A8` | `08 / A0 / 08` | 1B | Disable DSX ACPRESENT PullDown | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x58C` |
| `0x8B3` | `08 / B0 / 03` | 1B | CLKRUN# logic | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x58D` |
| `0x8BE` | `08 / B0 / 0E` | 1B | Serial IRQ Mode | One Of | `0x0` = Quiet · **`0x1` = Continuous** | `0x1` (Continuous) | Ẩn cứng | `0x58E` |
| `0x8BF` | `08 / B0 / 0F` | 1B | Port 61h Bit-4 Emulation | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Hiển thị | `0x58F` |
| `0x8BA` | `08 / B0 / 0A` | 1B | High Precision Timer | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng, Chung offset (2 mục) | `0x590` |
| `0x8BB` | `08 / B0 / 0B` | 1B | State After G3 | One Of | **`0x0` = S0 State** · `0x1` = S5 State | `0x0` (S0 State) | Ẩn cứng | `0x591` |
| `0x8BC` | `08 / B0 / 0C` | 1B | Port 80h Redirection | One Of | **`0x0` = LPC Bus** · `0x1` = PCIE Bus | `0x0` (LPC Bus) | Ẩn cứng | `0x592` |
| `0x8BD` | `08 / B0 / 0D` | 1B | Enhance Port 80h LPC Decoding | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng, Mờ có ĐK | `0x593` |
| `0x8B7` | `08 / B0 / 07` | 1B | Compatible Revision ID | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) / MFG: `0x1` | Ẩn cứng | `0x27AD` |
| `0xE8F` | `0E / 80 / 0F` | 1B | PCH Cross Throttling | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x594` |
| `0x8B4` | `08 / B0 / 04` | 1B | Disable Energy Reporting | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x595` |
| `0x8B5` | `08 / B0 / 05` | 1B | Enable TCO Timer | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x596` |
| `0x8C0` | `08 / C0 / 00` | 1B | Pcie Pll SSC | One Of | **`0x0` = Disabled** · `0x5` = Enabled | `0x0` (Disabled) | Hiển thị | `0x597` |
| `0xE8E` | `0E / 80 / 0E` | 1B | IOAPIC 24-119 Entries | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x598` |
| `0xEE5` | `0E / E0 / 05` | 1B | Unlock PCH P2SB | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x599` |
| `0x8A9` | `08 / A0 / 09` | 1B | PMC READ DISABLE | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x59A` |
| `0xEE6` | `0E / E0 / 06` | 1B | Flash Protection Range Registers (FPRR) | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x59B` |
| `0xEE4` | `0E / E0 / 04` | 1B | SPD Write Disable | One Of | **`0x1` = TRUE** · `0x0` = FALSE | `0x1` (TRUE) | Ẩn cứng | `0x59C` |
| `0xEE7` | `0E / E0 / 07` | 1B | ChipsetInit HECI Message | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Ẩn cứng | `0x59D` |
| `0xEE8` | `0E / E0 / 08` | 1B | Bypass ChipsetInit sync reset | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x59E` |
| `0xFFB` | `0F / F0 / 0B` | 1B | USB 3.1 Device | One Of | `0x0` = Disabled · **`0x5` = Enabled** | `0x5` (Enabled) | Hiển thị | `0x59F` |
| `0xFFA` | `0F / F0 / 0A` | 1B | Frontside Audio Mode | One Of | **`0x0` = HD Audio** · `0x1` = AC'97 | `0x0` (HD Audio) | Hiển thị | `0x5A0` |

<a id="form-0x27ae"></a>
#### Form `0x27AE`: PCI Express Configuration

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 8

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x957` | `09 / 50 / 07` | 1B | PCI Express Clock Gating | One Of | `0x1` = Disabled · **`0x0` = Enabled** | `0x0` (Enabled) | Ẩn cứng | `0x5A1` |
| `0xD17` | `0D / 10 / 07` | 1B | DMI Link ASPM Control | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Hiển thị | `0x5A2` |
| `0x958` | `09 / 50 / 08` | 1B | Port8xh Decode | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x5A3` |
| `0x959` | `09 / 50 / 09` | 1B | Port8xh Decode Port# | Numeric | Khoảng `0x0`..`0x14` (0..20), Step `1` [Dec] | `0x0` | Ẩn cứng | `0x5A4` |
| `0x95A` | `09 / 50 / 0A` | 1B | Peer Memory Write Enable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Hiển thị | `0x5A5` |
| `0x95B` | `09 / 50 / 0B` | 1B | Compliance Test Mode | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x5A6` |
| `0x95C` | `09 / 50 / 0C` | 1B | PCIe-USB Glitch W/A | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x5A7` |
| `0xBD3` | `0B / D0 / 03` | 1B | PCIe function swap | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x5A8` |

<a id="form-0x27af"></a>
#### Form `0x27AF`: USB Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > USB Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 30

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x8E0` | `08 / E0 / 00` | 1B | SSIC Port 1 | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn | `0x5C2` |
| `0x8E1` | `08 / E0 / 01` | 1B | SSIC Port 2 | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn | `0x5C3` |
| `0x8DF` | `08 / D0 / 0F` | 1B | XHCI Disable Compliance Mode | One Of | **`0x0` = FALSE** · `0x1` = TRUE | `0x0` (FALSE) | Menu ẩn | `0x5C4` |
| `0x8E2` | `08 / E0 / 02` | 1B | xDCI Support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x5C5` |
| `0x8C4` | `08 / C0 / 04` | 1B | USB Port Disable Override | One Of | **`0x0` = Disable Link** · `0x1` = Select Per-Pin | `0x0` (Disable Link) | Menu ẩn | `0x5C6` |
| `0x8D5` | `08 / D0 / 05` | 1B | USB SS Physical Connector #0 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5C7` |
| `0x8D6` | `08 / D0 / 06` | 1B | USB SS Physical Connector #1 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5C8` |
| `0x8D7` | `08 / D0 / 07` | 1B | USB SS Physical Connector #2 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5C9` |
| `0x8D8` | `08 / D0 / 08` | 1B | USB SS Physical Connector #3 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5CA` |
| `0x8D9` | `08 / D0 / 09` | 1B | USB SS Physical Connector #4 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5CB` |
| `0x8DA` | `08 / D0 / 0A` | 1B | USB SS Physical Connector #5 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5CC` |
| `0x8DB` | `08 / D0 / 0B` | 1B | USB SS Physical Connector #6 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5CD` |
| `0x8DC` | `08 / D0 / 0C` | 1B | USB SS Physical Connector #7 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5CE` |
| `0x8DD` | `08 / D0 / 0D` | 1B | USB SS Physical Connector #8 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5CF` |
| `0x8DE` | `08 / D0 / 0E` | 1B | USB SS Physical Connector #9 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5D0` |
| `0x8C5` | `08 / C0 / 05` | 1B | USB HS Physical Connector #0 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5D1` |
| `0x8C6` | `08 / C0 / 06` | 1B | USB HS Physical Connector #1 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5D2` |
| `0x8C7` | `08 / C0 / 07` | 1B | USB HS Physical Connector #2 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5D3` |
| `0x8C8` | `08 / C0 / 08` | 1B | USB HS Physical Connector #3 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5D4` |
| `0x8C9` | `08 / C0 / 09` | 1B | USB HS Physical Connector #4 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5D5` |
| `0x8CA` | `08 / C0 / 0A` | 1B | USB HS Physical Connector #5 | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn | `0x5D6` |
| `0x8CB` | `08 / C0 / 0B` | 1B | USB HS Physical Connector #6 | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn | `0x5D7` |
| `0x8CC` | `08 / C0 / 0C` | 1B | USB HS Physical Connector #7 | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn | `0x5D8` |
| `0x8CD` | `08 / C0 / 0D` | 1B | USB HS Physical Connector #8 | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn | `0x5D9` |
| `0x8CE` | `08 / C0 / 0E` | 1B | USB HS Physical Connector #9 | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn | `0x5DA` |
| `0x8CF` | `08 / C0 / 0F` | 1B | USB HS Physical Connector #10 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5DB` |
| `0x8D0` | `08 / D0 / 00` | 1B | USB HS Physical Connector #11 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5DC` |
| `0x8D1` | `08 / D0 / 01` | 1B | USB HS Physical Connector #12 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5DD` |
| `0x8D2` | `08 / D0 / 02` | 1B | USB HS Physical Connector #13 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x5DE` |
| `0x43` | `00 / 40 / 03` | 1B | USB Sensor Hub | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Menu ẩn | `0x5DF` |

<a id="form-0x27b0"></a>
#### Form `0x27B0`: SATA And RST Configuration

> **Đường dẫn:** `Setup > Advanced > SATA And RST Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 100

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x8E3` | `08 / E0 / 03` | 1B | SATA Controller(s) | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Hiển thị | `0x5E0` |
| `0x8E4` | `08 / E0 / 04` | 1B | SATA Mode Selection | One Of | **`0x0` = AHCI** · `0x1` = RAID *[ẩn ĐK]* | `0x0` (AHCI) | Ẩn có ĐK | `0x5E1` |
| `0x92C` | `09 / 20 / 0C` | 1B | SATA RAID Option ROM/UEFI Driver | One Of | **`0x0` = Legacy ROM** · `0x1` = UEFI Driver | `0x0` (Legacy ROM) | Ẩn có ĐK | `0x5E2` |
| `0xEE9` | `0E / E0 / 09` | 1B | PCIe Storage Dev On Port 1 | One Of | `0x1` = RST Controlled · **`0x0` = Not RST Controlled** | `0x0` (Not RST Controlled) | Ẩn có ĐK, Mờ có ĐK | `0x5E3` |
| `0xEEB` | `0E / E0 / 0B` | 1B | PCIe Storage Dev On Port 3 | One Of | `0x1` = RST Controlled · **`0x0` = Not RST Controlled** | `0x0` (Not RST Controlled) | Ẩn có ĐK, Mờ có ĐK | `0x5E4` |
| `0xEED` | `0E / E0 / 0D` | 1B | PCIe Storage Dev On Port 5 | One Of | `0x1` = RST Controlled · **`0x0` = Not RST Controlled** | `0x0` (Not RST Controlled) | Ẩn có ĐK, Mờ có ĐK | `0x5E5` |
| `0xEEF` | `0E / E0 / 0F` | 1B | PCIe Storage Dev On Port 7 | One Of | `0x1` = RST Controlled · **`0x0` = Not RST Controlled** | `0x0` (Not RST Controlled) | Ẩn có ĐK, Mờ có ĐK | `0x5E6` |
| `0xEF1` | `0E / F0 / 01` | 1B | PCIe Storage Dev On Port 9 | One Of | `0x1` = RST Controlled · **`0x0` = Not RST Controlled** | `0x0` (Not RST Controlled) | Ẩn có ĐK, Mờ có ĐK | `0x5E7` |
| `0xEF3` | `0E / F0 / 03` | 1B | PCIe Storage Dev On Port 11 | One Of | `0x1` = RST Controlled · **`0x0` = Not RST Controlled** | `0x0` (Not RST Controlled) | Ẩn có ĐK, Mờ có ĐK | `0x5E8` |
| `0xEF5` | `0E / F0 / 05` | 1B | PCIe Storage Dev On Port 13 | One Of | `0x1` = RST Controlled · **`0x0` = Not RST Controlled** | `0x0` (Not RST Controlled) | Ẩn có ĐK, Mờ có ĐK | `0x5E9` |
| `0xEF7` | `0E / F0 / 07` | 1B | PCIe Storage Dev On Port 15 | One Of | `0x1` = RST Controlled · **`0x0` = Not RST Controlled** | `0x0` (Not RST Controlled) | Ẩn có ĐK, Mờ có ĐK | `0x5EA` |
| `0xEF9` | `0E / F0 / 09` | 1B | PCIe Storage Dev On Port 17 | One Of | `0x1` = RST Controlled · **`0x0` = Not RST Controlled** | `0x0` (Not RST Controlled) | Ẩn có ĐK, Mờ có ĐK | `0x5EB` |
| `0xEFB` | `0E / F0 / 0B` | 1B | PCIe Storage Dev On Port 19 | One Of | `0x1` = RST Controlled · **`0x0` = Not RST Controlled** | `0x0` (Not RST Controlled) | Ẩn có ĐK, Mờ có ĐK | `0x5EC` |
| `0xEFD` | `0E / F0 / 0D` | 1B | PCIe Storage Dev On Port 21 | One Of | `0x1` = RST Controlled · **`0x0` = Not RST Controlled** | `0x0` (Not RST Controlled) | Ẩn có ĐK, Mờ có ĐK | `0x5ED` |
| `0xEFF` | `0E / F0 / 0F` | 1B | PCIe Storage Dev On Port 23 | One Of | `0x1` = RST Controlled · **`0x0` = Not RST Controlled** | `0x0` (Not RST Controlled) | Ẩn có ĐK, Mờ có ĐK | `0x5EE` |
| `0x92D` | `09 / 20 / 0D` | 1B | SATA Frozen | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x5EF` |
| `0x92B` | `09 / 20 / 0B` | 1B | SATA Test Mode | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Ẩn cứng | `0x5F0` |
| `0x929` | `09 / 20 / 09` | 1B | Alternate ID | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Ẩn cứng | `0x5F1` |
| `0x92A` | `09 / 20 / 0A` | 1B | Aggressive LPM Support | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x5F3` |
| `0x8A2` | `08 / A0 / 02` | 1B | SATA Controller Speed | One Of | **`0x0` = Default** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Default) | Ẩn cứng | `0x5F4` |
| `0x8E5` | `08 / E0 / 05` | 1B | Port 0 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x5F5` |
| `0x8ED` | `08 / E0 / 0D` | 1B | Port 0 Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x5F6` |
| `0x8F5` | `08 / F0 / 05` | 1B | Mechanical Presence Switch | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x5F7` |
| `0x8FD` | `08 / F0 / 0D` | 1B | Port 0 Spin Up Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x5F8` |
| `0x90D` | `09 / 00 / 0D` | 1B | Port 0 SATA Device Type | One Of | **`0x0` = Hard Disk Drive** · `0x1` = Solid State Drive | `0x0` (Hard Disk Drive) | Ẩn có ĐK | `0x5F9` |
| `0x915` | `09 / 10 / 05` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = ISATA · `0x2` = Direct Connect · `0x3` = Flex · `0x4` = M2 | `0x0` (Unknown) | Ẩn cứng | `0x5FA` |
| `0x92E` | `09 / 20 / 0E` | 1B | SATA Port 0 DevSlp | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x5FB` |
| `0x936` | `09 / 30 / 06` | 1B | DITO Configuration | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x5FC` |
| `0x93E` | `09 / 30 / 0E` | 2B (LE) | DITO Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `0x0` [Dec] | `0x271` (625) | Ẩn cứng, Mờ có ĐK | `0x5FD` |
| `0x94E` | `09 / 40 / 0E` | 1B | DM Value | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0xF` (15) | Ẩn cứng, Mờ có ĐK | `0x5FE` |
| `0x8E6` | `08 / E0 / 06` | 1B | Port 1 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x5FF` |
| `0x8EE` | `08 / E0 / 0E` | 1B | Port 1 Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x600` |
| `0x8F6` | `08 / F0 / 06` | 1B | Mechanical Presence Switch | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x601` |
| `0x8FE` | `08 / F0 / 0E` | 1B | Port 1 Spin Up Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x602` |
| `0x90E` | `09 / 00 / 0E` | 1B | Port 1 SATA Device Type | One Of | **`0x0` = Hard Disk Drive** · `0x1` = Solid State Drive | `0x0` (Hard Disk Drive) | Ẩn có ĐK | `0x603` |
| `0x916` | `09 / 10 / 06` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = ISATA · `0x2` = Direct Connect · `0x3` = Flex · `0x4` = M2 | `0x0` (Unknown) | Ẩn cứng | `0x604` |
| `0x92F` | `09 / 20 / 0F` | 1B | SATA Port 1 DevSlp | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x605` |
| `0x937` | `09 / 30 / 07` | 1B | DITO Configuration | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x606` |
| `0x940` | `09 / 40 / 00` | 2B (LE) | DITO Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `0x0` [Dec] | `0x271` (625) | Ẩn cứng, Mờ có ĐK | `0x607` |
| `0x94F` | `09 / 40 / 0F` | 1B | DM Value | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0xF` (15) | Ẩn cứng, Mờ có ĐK | `0x608` |
| `0x8E7` | `08 / E0 / 07` | 1B | Port 2 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x609` |
| `0x8EF` | `08 / E0 / 0F` | 1B | Port 2 Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x60A` |
| `0x8F7` | `08 / F0 / 07` | 1B | Mechanical Presence Switch | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x60B` |
| `0x8FF` | `08 / F0 / 0F` | 1B | Port 2 Spin Up Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x60C` |
| `0x90F` | `09 / 00 / 0F` | 1B | Port 2 SATA Device Type | One Of | **`0x0` = Hard Disk Drive** · `0x1` = Solid State Drive | `0x0` (Hard Disk Drive) | Ẩn có ĐK | `0x60D` |
| `0x917` | `09 / 10 / 07` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = ISATA · `0x2` = Direct Connect · `0x3` = Flex · `0x4` = M2 | `0x0` (Unknown) | Ẩn cứng | `0x60E` |
| `0x930` | `09 / 30 / 00` | 1B | SATA Port 2 DevSlp | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x60F` |
| `0x938` | `09 / 30 / 08` | 1B | DITO Configuration | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x610` |
| `0x942` | `09 / 40 / 02` | 2B (LE) | DITO Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `0x0` [Dec] | `0x271` (625) | Ẩn cứng, Mờ có ĐK | `0x611` |
| `0x950` | `09 / 50 / 00` | 1B | DM Value | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0xF` (15) | Ẩn cứng, Mờ có ĐK | `0x612` |
| `0x8E8` | `08 / E0 / 08` | 1B | Port 3 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x613` |
| `0x8F0` | `08 / F0 / 00` | 1B | Port 3 Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x614` |
| `0x8F8` | `08 / F0 / 08` | 1B | Mechanical Presence Switch | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x615` |
| `0x900` | `09 / 00 / 00` | 1B | Port 3 Spin Up Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x616` |
| `0x910` | `09 / 10 / 00` | 1B | Port 3 SATA Device Type | One Of | **`0x0` = Hard Disk Drive** · `0x1` = Solid State Drive | `0x0` (Hard Disk Drive) | Ẩn có ĐK | `0x617` |
| `0x918` | `09 / 10 / 08` | 1B | Topology | One Of | `0x0` = Unknown · `0x1` = ISATA · `0x2` = Direct Connect · `0x3` = Flex · `0x4` = M2 | — | Ẩn cứng | `0x618` |
| `0x931` | `09 / 30 / 01` | 1B | SATA Port 3 DevSlp | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x619` |
| `0x939` | `09 / 30 / 09` | 1B | DITO Configuration | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x61A` |
| `0x944` | `09 / 40 / 04` | 2B (LE) | DITO Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `0x0` [Dec] | `0x271` (625) | Ẩn cứng, Mờ có ĐK | `0x61B` |
| `0x951` | `09 / 50 / 01` | 1B | DM Value | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0xF` (15) | Ẩn cứng, Mờ có ĐK | `0x61C` |
| `0x8E9` | `08 / E0 / 09` | 1B | Port 4 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x61D` |
| `0x8F1` | `08 / F0 / 01` | 1B | Port 4 Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x61E` |
| `0x8F9` | `08 / F0 / 09` | 1B | Mechanical Presence Switch | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x61F` |
| `0x901` | `09 / 00 / 01` | 1B | Port 4 Spin Up Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x620` |
| `0x911` | `09 / 10 / 01` | 1B | Port 4 SATA Device Type | One Of | **`0x0` = Hard Disk Drive** · `0x1` = Solid State Drive | `0x0` (Hard Disk Drive) | Ẩn có ĐK | `0x621` |
| `0x919` | `09 / 10 / 09` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = ISATA · `0x2` = Direct Connect · `0x3` = Flex · `0x4` = M2 | `0x0` (Unknown) | Ẩn cứng | `0x622` |
| `0x932` | `09 / 30 / 02` | 1B | SATA Port 4 DevSlp | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x623` |
| `0x93A` | `09 / 30 / 0A` | 1B | DITO Configuration | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x624` |
| `0x946` | `09 / 40 / 06` | 2B (LE) | DITO Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `0x0` [Dec] | `0x271` (625) | Ẩn cứng, Mờ có ĐK | `0x625` |
| `0x952` | `09 / 50 / 02` | 1B | DM Value | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0xF` (15) | Ẩn cứng, Mờ có ĐK | `0x626` |
| `0x8EA` | `08 / E0 / 0A` | 1B | Port 5 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x627` |
| `0x8F2` | `08 / F0 / 02` | 1B | Port 5 Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x628` |
| `0x8FA` | `08 / F0 / 0A` | 1B | Mechanical Presence Switch | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x629` |
| `0x902` | `09 / 00 / 02` | 1B | Port 5 Spin Up Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x62A` |
| `0x912` | `09 / 10 / 02` | 1B | Port 5 SATA Device Type | One Of | **`0x0` = Hard Disk Drive** · `0x1` = Solid State Drive | `0x0` (Hard Disk Drive) | Ẩn có ĐK | `0x62B` |
| `0x91A` | `09 / 10 / 0A` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = ISATA · `0x2` = Direct Connect · `0x3` = Flex · `0x4` = M2 | `0x0` (Unknown) | Ẩn cứng | `0x62C` |
| `0x933` | `09 / 30 / 03` | 1B | SATA Port 5 DevSlp | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x62D` |
| `0x93B` | `09 / 30 / 0B` | 1B | DITO Configuration | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x62E` |
| `0x948` | `09 / 40 / 08` | 2B (LE) | DITO Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `0x0` [Dec] | `0x271` (625) | Ẩn cứng, Mờ có ĐK | `0x62F` |
| `0x953` | `09 / 50 / 03` | 1B | DM Value | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0xF` (15) | Ẩn cứng, Mờ có ĐK | `0x630` |
| `0x8EB` | `08 / E0 / 0B` | 1B | Port 6 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x631` |
| `0x8F3` | `08 / F0 / 03` | 1B | Port 6 Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x632` |
| `0x8FB` | `08 / F0 / 0B` | 1B | Mechanical Presence Switch | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x633` |
| `0x903` | `09 / 00 / 03` | 1B | Port 6 Spin Up Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x634` |
| `0x913` | `09 / 10 / 03` | 1B | Port 6 SATA Device Type | One Of | **`0x0` = Hard Disk Drive** · `0x1` = Solid State Drive | `0x0` (Hard Disk Drive) | Ẩn có ĐK | `0x635` |
| `0x91B` | `09 / 10 / 0B` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = ISATA · `0x2` = Direct Connect · `0x3` = Flex · `0x4` = M2 | `0x0` (Unknown) | Ẩn cứng | `0x636` |
| `0x934` | `09 / 30 / 04` | 1B | SATA Port 6 DevSlp | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x637` |
| `0x93C` | `09 / 30 / 0C` | 1B | DITO Configuration | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x638` |
| `0x94A` | `09 / 40 / 0A` | 2B (LE) | DITO Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `0x0` [Dec] | `0x271` (625) | Ẩn cứng, Mờ có ĐK | `0x639` |
| `0x954` | `09 / 50 / 04` | 1B | DM Value | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0xF` (15) | Ẩn cứng, Mờ có ĐK | `0x63A` |
| `0x8EC` | `08 / E0 / 0C` | 1B | Port 7 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x63B` |
| `0x8F4` | `08 / F0 / 04` | 1B | Port 7 Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x63C` |
| `0x8FC` | `08 / F0 / 0C` | 1B | Mechanical Presence Switch | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x63D` |
| `0x904` | `09 / 00 / 04` | 1B | Port 7 Spin Up Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x63E` |
| `0x914` | `09 / 10 / 04` | 1B | Port 7 SATA Device Type | One Of | **`0x0` = Hard Disk Drive** · `0x1` = Solid State Drive | `0x0` (Hard Disk Drive) | Ẩn có ĐK | `0x63F` |
| `0x91C` | `09 / 10 / 0C` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = ISATA · `0x2` = Direct Connect · `0x3` = Flex · `0x4` = M2 | `0x0` (Unknown) | Ẩn cứng | `0x640` |
| `0x935` | `09 / 30 / 05` | 1B | SATA Port 7 DevSlp | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x641` |
| `0x93D` | `09 / 30 / 0D` | 1B | DITO Configuration | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x642` |
| `0x94C` | `09 / 40 / 0C` | 2B (LE) | DITO Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `0x0` [Dec] | `0x271` (625) | Ẩn cứng, Mờ có ĐK | `0x643` |
| `0x955` | `09 / 50 / 05` | 1B | DM Value | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0xF` (15) | Ẩn cứng, Mờ có ĐK | `0x644` |

<a id="form-0x27b1"></a>
#### Form `0x27B1`: Software Feature Mask Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > SATA And RST Configuration > Software Feature Mask Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 13

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x923` | `09 / 20 / 03` | 1B | HDD Unlock | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x645` |
| `0x924` | `09 / 20 / 04` | 1B | LED Locate | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x646` |
| `0x956` | `09 / 50 / 06` | 1B | Use RST Legacy OROM | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x647` |
| `0x91D` | `09 / 10 / 0D` | 1B | RAID0 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x648` |
| `0x91E` | `09 / 10 / 0E` | 1B | RAID1 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x649` |
| `0x91F` | `09 / 10 / 0F` | 1B | RAID10 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x64A` |
| `0x920` | `09 / 20 / 00` | 1B | RAID5 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x64B` |
| `0x921` | `09 / 20 / 01` | 1B | Intel Rapid Recovery Technology | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x64C` |
| `0x922` | `09 / 20 / 02` | 1B | OROM UI and BANNER | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x64D` |
| `0x925` | `09 / 20 / 05` | 1B | IRRT Only on eSATA | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x64E` |
| `0x926` | `09 / 20 / 06` | 1B | Smart Response Technology | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x64F` |
| `0x927` | `09 / 20 / 07` | 1B | OROM UI Normal Delay | One Of | **`0x0` = 2 secs** · `0x1` = 4 secs · `0x2` = 6 secs · `0x3` = 8 secs | `0x0` (2 secs) | Menu ẩn | `0x650` |
| `0x928` | `09 / 20 / 08` | 1B | RST Force Form | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x651` |

<a id="form-0x27b2"></a>
#### Form `0x27B2`: PCI Express Gen3 Eq Lanes *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Gen3 Eq Lanes` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 51

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xB5B` | `0B / 50 / 0B` | 1B | PCIE1 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x652` |
| `0xB73` | `0B / 70 / 03` | 1B | PCIE1 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x653` |
| `0xB5C` | `0B / 50 / 0C` | 1B | PCIE2 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x654` |
| `0xB74` | `0B / 70 / 04` | 1B | PCIE2 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x655` |
| `0xB5D` | `0B / 50 / 0D` | 1B | PCIE3 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x656` |
| `0xB75` | `0B / 70 / 05` | 1B | PCIE3 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x657` |
| `0xB5E` | `0B / 50 / 0E` | 1B | PCIE4 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x658` |
| `0xB76` | `0B / 70 / 06` | 1B | PCIE4 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x659` |
| `0xB5F` | `0B / 50 / 0F` | 1B | PCIE5 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x65A` |
| `0xB77` | `0B / 70 / 07` | 1B | PCIE5 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x65B` |
| `0xB60` | `0B / 60 / 00` | 1B | PCIE6 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x65C` |
| `0xB78` | `0B / 70 / 08` | 1B | PCIE6 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x65D` |
| `0xB61` | `0B / 60 / 01` | 1B | PCIE7 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x65E` |
| `0xB79` | `0B / 70 / 09` | 1B | PCIE7 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x65F` |
| `0xB62` | `0B / 60 / 02` | 1B | PCIE8 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x660` |
| `0xB7A` | `0B / 70 / 0A` | 1B | PCIE8 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x661` |
| `0xB63` | `0B / 60 / 03` | 1B | PCIE9 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x662` |
| `0xB7B` | `0B / 70 / 0B` | 1B | PCIE9 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x663` |
| `0xB64` | `0B / 60 / 04` | 1B | PCIE10 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x664` |
| `0xB7C` | `0B / 70 / 0C` | 1B | PCIE10 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x665` |
| `0xB65` | `0B / 60 / 05` | 1B | PCIE11 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x666` |
| `0xB7D` | `0B / 70 / 0D` | 1B | PCIE11 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x667` |
| `0xB66` | `0B / 60 / 06` | 1B | PCIE12 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x668` |
| `0xB7E` | `0B / 70 / 0E` | 1B | PCIE12 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x669` |
| `0xB67` | `0B / 60 / 07` | 1B | PCIE13 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x66A` |
| `0xB7F` | `0B / 70 / 0F` | 1B | PCIE13 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x66B` |
| `0xB68` | `0B / 60 / 08` | 1B | PCIE14 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x66C` |
| `0xB80` | `0B / 80 / 00` | 1B | PCIE14 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x66D` |
| `0xB69` | `0B / 60 / 09` | 1B | PCIE15 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x66E` |
| `0xB81` | `0B / 80 / 01` | 1B | PCIE15 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x66F` |
| `0xB6A` | `0B / 60 / 0A` | 1B | PCIE16 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x670` |
| `0xB82` | `0B / 80 / 02` | 1B | PCIE16 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x671` |
| `0xB6B` | `0B / 60 / 0B` | 1B | PCIE17 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x672` |
| `0xB83` | `0B / 80 / 03` | 1B | PCIE17 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x673` |
| `0xB6C` | `0B / 60 / 0C` | 1B | PCIE18 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x674` |
| `0xB84` | `0B / 80 / 04` | 1B | PCIE18 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x675` |
| `0xB6D` | `0B / 60 / 0D` | 1B | PCIE19 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x676` |
| `0xB85` | `0B / 80 / 05` | 1B | PCIE19 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x677` |
| `0xB6E` | `0B / 60 / 0E` | 1B | PCIE20 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x678` |
| `0xB86` | `0B / 80 / 06` | 1B | PCIE20 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x679` |
| `0xBD4` | `0B / D0 / 04` | 1B | Override SW EQ settings | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x67A` |
| `0xBD5` | `0B / D0 / 05` | 1B | Coeff0 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x6` | Menu ẩn | `0x67B` |
| `0xBDA` | `0B / D0 / 0A` | 1B | Coeff0 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x67C` |
| `0xBD6` | `0B / D0 / 06` | 1B | Coeff1 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x4` | Menu ẩn | `0x67D` |
| `0xBDB` | `0B / D0 / 0B` | 1B | Coeff1 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x67E` |
| `0xBD7` | `0B / D0 / 07` | 1B | Coeff2 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x8` | Menu ẩn | `0x67F` |
| `0xBDC` | `0B / D0 / 0C` | 1B | Coeff2 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x680` |
| `0xBD8` | `0B / D0 / 08` | 1B | Coeff3 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x681` |
| `0xBDD` | `0B / D0 / 0D` | 1B | Coeff3 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x682` |
| `0xBD9` | `0B / D0 / 09` | 1B | Coeff4 Cm | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x683` |
| `0xBDE` | `0B / D0 / 0E` | 1B | Coeff4 Cp | Numeric | Khoảng `0x0`..`0x3F` (0..63), Step `1` [Dec] | `0x2` | Menu ẩn | `0x684` |

<a id="form-0x27b3"></a>
#### Form `0x27B3`: PCI Express Root Port 1 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 1` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x963` | `09 / 60 / 03` | 1B | PCI Express Root Port 1 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn, Ẩn cứng | `0x685` |
| `0xB8B` | `0B / 80 / 0B` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn, Ẩn cứng | `0x686` |
| `0x97B` | `09 / 70 / 0B` | 1B | ASPM | One Of | **`0x4` = Auto** · `0x3` = L0sL1 · `0x2` = L1 · `0x1` = L0s · `0x0` = Disabled | `0x4` (Auto) | Menu ẩn | `0x687` |
| `0xAE3` | `0A / E0 / 03` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x688` |
| `0xB13` | `0B / 10 / 03` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn, Ẩn cứng | `0x689` |
| `0xB2B` | `0B / 20 / 0B` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn, Ẩn cứng | `0x68A` |
| `0xB43` | `0B / 40 / 03` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn, Ẩn cứng | `0x68B` |
| `0xAFB` | `0A / F0 / 0B` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn, Ẩn cứng | `0x68C` |
| `0x993` | `09 / 90 / 03` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x68D` |
| `0x9AB` | `09 / A0 / 0B` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x68E` |
| `0x9C3` | `09 / C0 / 03` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x68F` |
| `0x9DB` | `09 / D0 / 0B` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x690` |
| `0x9F3` | `09 / F0 / 03` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x691` |
| `0xA23` | `0A / 20 / 03` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x692` |
| `0xA3B` | `0A / 30 / 0B` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x693` |
| `0xA53` | `0A / 50 / 03` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x694` |
| `0xA6B` | `0A / 60 / 0B` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn, Ẩn cứng | `0x695` |
| `0xA83` | `0A / 80 / 03` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x696` |
| `0xA9B` | `0A / 90 / 0B` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn, Ẩn cứng | `0x697` |
| `0xAB3` | `0A / B0 / 03` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x698` |
| `0xACB` | `0A / C0 / 0B` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x699` |
| `0xBA3` | `0B / A0 / 03` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x69A` |
| `0xD18` | `0D / 10 / 08` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x69B` |
| `0xD30` | `0D / 30 / 00` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Ẩn cứng | `0x69C` |
| `0xD60` | `0D / 60 / 00` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Menu ẩn, Ẩn cứng | `0x69D` |
| `0xBDF` | `0B / D0 / 0F` | 1B | PCH PCIE1 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn, Ẩn cứng | `0x69E` |
| `0xC0F` | `0C / 00 / 0F` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn, Ẩn cứng | `0x69F` |
| `0xC6F` | `0C / 60 / 0F` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn, Ẩn cứng | `0x6A0` |
| `0xC27` | `0C / 20 / 07` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn, Ẩn cứng | `0x6A1` |
| `0xC3F` | `0C / 30 / 0F` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn, Ẩn cứng | `0x6A2` |
| `0xC9F` | `0C / 90 / 0F` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn, Ẩn cứng | `0x6A3` |
| `0xC57` | `0C / 50 / 07` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn, Ẩn cứng | `0x6A4` |
| `0xCCF` | `0C / C0 / 0F` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x6A5` |
| `0xBF7` | `0B / F0 / 07` | 1B | PCIE1 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x6A6` |
| `0xCE7` | `0C / E0 / 07` | 1B | PCIE1 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn, Ẩn cứng | `0x6A7` |
| `0xCFF` | `0C / F0 / 0F` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x6A8` |

<a id="form-0x27b4"></a>
#### Form `0x27B4`: PCI Express Root Port 2 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 2` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x964` | `09 / 60 / 04` | 1B | PCI Express Root Port 2 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x6AA` |
| `0xB8C` | `0B / 80 / 0C` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn | `0x6AB` |
| `0x97C` | `09 / 70 / 0C` | 1B | ASPM | One Of | **`0x4` = Auto** · `0x3` = L0sL1 · `0x2` = L1 · `0x1` = L0s · `0x0` = Disabled | `0x4` (Auto) | Menu ẩn | `0x6AC` |
| `0xAE4` | `0A / E0 / 04` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x6AD` |
| `0xB14` | `0B / 10 / 04` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn | `0x6AE` |
| `0xB2C` | `0B / 20 / 0C` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn | `0x6AF` |
| `0xB44` | `0B / 40 / 04` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn | `0x6B0` |
| `0xAFC` | `0A / F0 / 0C` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x6B1` |
| `0x994` | `09 / 90 / 04` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6B2` |
| `0x9AC` | `09 / A0 / 0C` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6B3` |
| `0x9C4` | `09 / C0 / 04` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6B4` |
| `0x9DC` | `09 / D0 / 0C` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6B5` |
| `0x9F4` | `09 / F0 / 04` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6B6` |
| `0xA24` | `0A / 20 / 04` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6B7` |
| `0xA3C` | `0A / 30 / 0C` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6B8` |
| `0xA54` | `0A / 50 / 04` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6B9` |
| `0xA6C` | `0A / 60 / 0C` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x6BA` |
| `0xA84` | `0A / 80 / 04` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6BB` |
| `0xA9C` | `0A / 90 / 0C` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x6BC` |
| `0xAB4` | `0A / B0 / 04` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x6BD` |
| `0xACC` | `0A / C0 / 0C` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6BE` |
| `0xBA5` | `0B / A0 / 05` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x6BF` |
| `0xD19` | `0D / 10 / 09` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x6C0` |
| `0xD32` | `0D / 30 / 02` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x6C1` |
| `0xD61` | `0D / 60 / 01` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Menu ẩn | `0x6C2` |
| `0xBE0` | `0B / E0 / 00` | 1B | PCH PCIE2 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x6C3` |
| `0xC10` | `0C / 10 / 00` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x6C4` |
| `0xC71` | `0C / 70 / 01` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x6C5` |
| `0xC28` | `0C / 20 / 08` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x6C6` |
| `0xC40` | `0C / 40 / 00` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x6C7` |
| `0xCA1` | `0C / A0 / 01` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x6C8` |
| `0xC58` | `0C / 50 / 08` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x6C9` |
| `0xCD0` | `0C / D0 / 00` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6CA` |
| `0xBF8` | `0B / F0 / 08` | 1B | PCIE2 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6CB` |
| `0xCE8` | `0C / E0 / 08` | 1B | PCIE2 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn | `0x6CC` |
| `0xD00` | `0D / 00 / 00` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn | `0x6CD` |

<a id="form-0x27b5"></a>
#### Form `0x27B5`: PCI Express Root Port 3 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 3` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x965` | `09 / 60 / 05` | 1B | PCI Express Root Port 3 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x6CF` |
| `0xB8D` | `0B / 80 / 0D` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn | `0x6D0` |
| `0x97D` | `09 / 70 / 0D` | 1B | ASPM | One Of | **`0x4` = Auto** · `0x3` = L0sL1 · `0x2` = L1 · `0x1` = L0s · `0x0` = Disabled | `0x4` (Auto) | Menu ẩn | `0x6D1` |
| `0xAE5` | `0A / E0 / 05` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x6D2` |
| `0xB15` | `0B / 10 / 05` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn | `0x6D3` |
| `0xB2D` | `0B / 20 / 0D` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn | `0x6D4` |
| `0xB45` | `0B / 40 / 05` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn | `0x6D5` |
| `0xAFD` | `0A / F0 / 0D` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x6D6` |
| `0x995` | `09 / 90 / 05` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6D7` |
| `0x9AD` | `09 / A0 / 0D` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6D8` |
| `0x9C5` | `09 / C0 / 05` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6D9` |
| `0x9DD` | `09 / D0 / 0D` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6DA` |
| `0x9F5` | `09 / F0 / 05` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6DB` |
| `0xA25` | `0A / 20 / 05` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6DC` |
| `0xA3D` | `0A / 30 / 0D` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6DD` |
| `0xA55` | `0A / 50 / 05` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6DE` |
| `0xA6D` | `0A / 60 / 0D` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x6DF` |
| `0xA85` | `0A / 80 / 05` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6E0` |
| `0xA9D` | `0A / 90 / 0D` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x6E1` |
| `0xAB5` | `0A / B0 / 05` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x6E2` |
| `0xACD` | `0A / C0 / 0D` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6E3` |
| `0xBA7` | `0B / A0 / 07` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x6E4` |
| `0xD1A` | `0D / 10 / 0A` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x6E5` |
| `0xD34` | `0D / 30 / 04` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x6E6` |
| `0xD62` | `0D / 60 / 02` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Menu ẩn | `0x6E7` |
| `0xBE1` | `0B / E0 / 01` | 1B | PCH PCIE3 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x6E8` |
| `0xC11` | `0C / 10 / 01` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x6E9` |
| `0xC73` | `0C / 70 / 03` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x6EA` |
| `0xC29` | `0C / 20 / 09` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x6EB` |
| `0xC41` | `0C / 40 / 01` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x6EC` |
| `0xCA3` | `0C / A0 / 03` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x6ED` |
| `0xC59` | `0C / 50 / 09` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x6EE` |
| `0xCD1` | `0C / D0 / 01` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6EF` |
| `0xBF9` | `0B / F0 / 09` | 1B | PCIE3 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6F0` |
| `0xCE9` | `0C / E0 / 09` | 1B | PCIE3 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn | `0x6F1` |
| `0xD01` | `0D / 00 / 01` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn | `0x6F2` |

<a id="form-0x27b6"></a>
#### Form `0x27B6`: PCI Express Root Port 4 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 4` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x966` | `09 / 60 / 06` | 1B | PCI Express Root Port 4 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x6F4` |
| `0xB8E` | `0B / 80 / 0E` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn | `0x6F5` |
| `0x97E` | `09 / 70 / 0E` | 1B | ASPM | One Of | **`0x4` = Auto** · `0x3` = L0sL1 · `0x2` = L1 · `0x1` = L0s · `0x0` = Disabled | `0x4` (Auto) | Menu ẩn | `0x6F6` |
| `0xAE6` | `0A / E0 / 06` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x6F7` |
| `0xB16` | `0B / 10 / 06` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn | `0x6F8` |
| `0xB2E` | `0B / 20 / 0E` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn | `0x6F9` |
| `0xB46` | `0B / 40 / 06` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn | `0x6FA` |
| `0xAFE` | `0A / F0 / 0E` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x6FB` |
| `0x996` | `09 / 90 / 06` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6FC` |
| `0x9AE` | `09 / A0 / 0E` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6FD` |
| `0x9C6` | `09 / C0 / 06` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6FE` |
| `0x9DE` | `09 / D0 / 0E` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x6FF` |
| `0x9F6` | `09 / F0 / 06` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x700` |
| `0xA26` | `0A / 20 / 06` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x701` |
| `0xA3E` | `0A / 30 / 0E` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x702` |
| `0xA56` | `0A / 50 / 06` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x703` |
| `0xA6E` | `0A / 60 / 0E` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x704` |
| `0xA86` | `0A / 80 / 06` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x705` |
| `0xA9E` | `0A / 90 / 0E` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x706` |
| `0xAB6` | `0A / B0 / 06` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x707` |
| `0xACE` | `0A / C0 / 0E` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x708` |
| `0xBA9` | `0B / A0 / 09` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x709` |
| `0xD1B` | `0D / 10 / 0B` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x70A` |
| `0xD36` | `0D / 30 / 06` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x70B` |
| `0xD63` | `0D / 60 / 03` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Menu ẩn | `0x70C` |
| `0xBE2` | `0B / E0 / 02` | 1B | PCH PCIE4 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x70D` |
| `0xC12` | `0C / 10 / 02` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x70E` |
| `0xC75` | `0C / 70 / 05` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x70F` |
| `0xC2A` | `0C / 20 / 0A` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x710` |
| `0xC42` | `0C / 40 / 02` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x711` |
| `0xCA5` | `0C / A0 / 05` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x712` |
| `0xC5A` | `0C / 50 / 0A` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x713` |
| `0xCD2` | `0C / D0 / 02` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x714` |
| `0xBFA` | `0B / F0 / 0A` | 1B | PCIE4 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x715` |
| `0xCEA` | `0C / E0 / 0A` | 1B | PCIE4 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn | `0x716` |
| `0xD02` | `0D / 00 / 02` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn | `0x717` |

<a id="form-0x27b7"></a>
#### Form `0x27B7`: PCI Express Root Port 5 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 5` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x967` | `09 / 60 / 07` | 1B | PCI Express Root Port 5 | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn | `0x719` |
| `0xB8F` | `0B / 80 / 0F` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn | `0x71A` |
| `0x97F` | `09 / 70 / 0F` | 1B | ASPM | One Of | **`0x4` = Auto** · `0x3` = L0sL1 · `0x2` = L1 · `0x1` = L0s · `0x0` = Disabled | `0x4` (Auto) | Menu ẩn | `0x71B` |
| `0xAE7` | `0A / E0 / 07` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x71C` |
| `0xB17` | `0B / 10 / 07` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn | `0x71D` |
| `0xB2F` | `0B / 20 / 0F` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn | `0x71E` |
| `0xB47` | `0B / 40 / 07` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn | `0x71F` |
| `0xAFF` | `0A / F0 / 0F` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x720` |
| `0x997` | `09 / 90 / 07` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x721` |
| `0x9AF` | `09 / A0 / 0F` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x722` |
| `0x9C7` | `09 / C0 / 07` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x723` |
| `0x9DF` | `09 / D0 / 0F` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x724` |
| `0x9F7` | `09 / F0 / 07` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x725` |
| `0xA27` | `0A / 20 / 07` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x726` |
| `0xA3F` | `0A / 30 / 0F` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x727` |
| `0xA57` | `0A / 50 / 07` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x728` |
| `0xA6F` | `0A / 60 / 0F` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x729` |
| `0xA87` | `0A / 80 / 07` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x72A` |
| `0xA9F` | `0A / 90 / 0F` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x72B` |
| `0xAB7` | `0A / B0 / 07` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x72C` |
| `0xACF` | `0A / C0 / 0F` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x72D` |
| `0xBAB` | `0B / A0 / 0B` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x72E` |
| `0xD1C` | `0D / 10 / 0C` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x72F` |
| `0xD38` | `0D / 30 / 08` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x730` |
| `0xD64` | `0D / 60 / 04` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Menu ẩn | `0x731` |
| `0xBE3` | `0B / E0 / 03` | 1B | PCH PCIE5 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x732` |
| `0xC13` | `0C / 10 / 03` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x733` |
| `0xC77` | `0C / 70 / 07` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x734` |
| `0xC2B` | `0C / 20 / 0B` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x735` |
| `0xC43` | `0C / 40 / 03` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x736` |
| `0xCA7` | `0C / A0 / 07` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x737` |
| `0xC5B` | `0C / 50 / 0B` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x738` |
| `0xCD3` | `0C / D0 / 03` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x739` |
| `0xBFB` | `0B / F0 / 0B` | 1B | PCIE5 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x73A` |
| `0xCEB` | `0C / E0 / 0B` | 1B | PCIE5 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn | `0x73B` |
| `0xD03` | `0D / 00 / 03` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn | `0x73C` |

<a id="form-0x27b8"></a>
#### Form `0x27B8`: PCH SLOT5 PCI-E 3.0 X1

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCH SLOT5 PCI-E 3.0 X1` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 37

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x968` | `09 / 60 / 08` | 1B | PCH SLOT5 PCI-E 3.0 X1 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x73E` |
| `0xB90` | `0B / 90 / 00` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Ẩn cứng | `0x73F` |
| `0x980` | `09 / 80 / 00` | 1B | SLOT5 ASPM Support | One Of | `0x0` = Disabled · `0x1` = L0s · `0x2` = L1 · `0x3` = L0sL1 · **`0x4` = Auto** | `0x4` (Auto) | Ẩn có ĐK | `0x740` |
| `0xAE8` | `0A / E0 / 08` | 1B | SLOT5 L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Ẩn có ĐK | `0x741` |
| `0xB18` | `0B / 10 / 08` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Ẩn cứng | `0x742` |
| `0xB30` | `0B / 30 / 00` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Ẩn cứng | `0x743` |
| `0xB48` | `0B / 40 / 08` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Ẩn cứng | `0x744` |
| `0xB00` | `0B / 00 / 00` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x745` |
| `0x998` | `09 / 90 / 08` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x746` |
| `0x9B0` | `09 / B0 / 00` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x747` |
| `0x9C8` | `09 / C0 / 08` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x748` |
| `0x9E0` | `09 / E0 / 00` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x749` |
| `0x9F8` | `09 / F0 / 08` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x74A` |
| `0xA28` | `0A / 20 / 08` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x74B` |
| `0xA40` | `0A / 40 / 00` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x74C` |
| `0xA58` | `0A / 50 / 08` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x74D` |
| `0xA70` | `0A / 70 / 00` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x74E` |
| `0xA88` | `0A / 80 / 08` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x74F` |
| `0xAA0` | `0A / A0 / 00` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x750` |
| `0xAB8` | `0A / B0 / 08` | 1B | SLOT5 PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Ẩn có ĐK | `0x751` |
| `0xF32` | `0F / 30 / 02` | 1B | SLOT5 Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK, Chung offset (2 mục) | `0x752` |
| `0xAD0` | `0A / D0 / 00` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x753` |
| `0xBAD` | `0B / A0 / 0D` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Ẩn cứng | `0x754` |
| `0xD1D` | `0D / 10 / 0D` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Ẩn cứng | `0x755` |
| `0xD3A` | `0D / 30 / 0A` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Ẩn cứng | `0x756` |
| `0xD65` | `0D / 60 / 05` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Ẩn cứng | `0x757` |
| `0xBE4` | `0B / E0 / 04` | 1B | PCH PCIE6 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x758` |
| `0xC14` | `0C / 10 / 04` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Ẩn cứng | `0x759` |
| `0xC79` | `0C / 70 / 09` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Ẩn cứng | `0x75A` |
| `0xC2C` | `0C / 20 / 0C` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Ẩn cứng | `0x75B` |
| `0xC44` | `0C / 40 / 04` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Ẩn cứng | `0x75C` |
| `0xCA9` | `0C / A0 / 09` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Ẩn cứng | `0x75D` |
| `0xC5C` | `0C / 50 / 0C` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Ẩn cứng | `0x75E` |
| `0xCD4` | `0C / D0 / 04` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x75F` |
| `0xBFC` | `0B / F0 / 0C` | 1B | PCIE6 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x760` |
| `0xCEC` | `0C / E0 / 0C` | 1B | PCIE6 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Ẩn cứng | `0x761` |
| `0xD04` | `0D / 00 / 04` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Ẩn cứng | `0x762` |

<a id="form-0x27b9"></a>
#### Form `0x27B9`: PCH SLOT3 PCI-E 3.0 X1

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCH SLOT3 PCI-E 3.0 X1` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 37

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x969` | `09 / 60 / 09` | 1B | PCH SLOT3 PCI-E 3.0 X1 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x764` |
| `0xB91` | `0B / 90 / 01` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Ẩn cứng | `0x765` |
| `0x981` | `09 / 80 / 01` | 1B | SLOT3 ASPM Support | One Of | `0x0` = Disabled · `0x1` = L0s · `0x2` = L1 · `0x3` = L0sL1 · **`0x4` = Auto** | `0x4` (Auto) | Ẩn có ĐK | `0x766` |
| `0xAE9` | `0A / E0 / 09` | 1B | SLOT3 L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Ẩn có ĐK | `0x767` |
| `0xB19` | `0B / 10 / 09` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Ẩn cứng | `0x768` |
| `0xB31` | `0B / 30 / 01` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Ẩn cứng | `0x769` |
| `0xB49` | `0B / 40 / 09` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Ẩn cứng | `0x76A` |
| `0xB01` | `0B / 00 / 01` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x76B` |
| `0x999` | `09 / 90 / 09` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x76C` |
| `0x9B1` | `09 / B0 / 01` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x76D` |
| `0x9C9` | `09 / C0 / 09` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x76E` |
| `0x9E1` | `09 / E0 / 01` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x76F` |
| `0x9F9` | `09 / F0 / 09` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x770` |
| `0xA29` | `0A / 20 / 09` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x771` |
| `0xA41` | `0A / 40 / 01` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x772` |
| `0xA59` | `0A / 50 / 09` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x773` |
| `0xA71` | `0A / 70 / 01` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x774` |
| `0xA89` | `0A / 80 / 09` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x775` |
| `0xAA1` | `0A / A0 / 01` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x776` |
| `0xAB9` | `0A / B0 / 09` | 1B | SLOT3 PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Ẩn có ĐK | `0x777` |
| `0xF33` | `0F / 30 / 03` | 1B | SLOT3 Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK, Chung offset (2 mục) | `0x778` |
| `0xAD1` | `0A / D0 / 01` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x779` |
| `0xBAF` | `0B / A0 / 0F` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Ẩn cứng | `0x77A` |
| `0xD1E` | `0D / 10 / 0E` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x7` | Ẩn cứng | `0x77B` |
| `0xD3C` | `0D / 30 / 0C` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0x11` (17) | Ẩn cứng | `0x77C` |
| `0xD66` | `0D / 60 / 06` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x10` (16) | Ẩn cứng | `0x77D` |
| `0xBE5` | `0B / E0 / 05` | 1B | PCH PCIE7 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x77E` |
| `0xC15` | `0C / 10 / 05` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Ẩn cứng | `0x77F` |
| `0xC7B` | `0C / 70 / 0B` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Ẩn cứng | `0x780` |
| `0xC2D` | `0C / 20 / 0D` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Ẩn cứng | `0x781` |
| `0xC45` | `0C / 40 / 05` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Ẩn cứng | `0x782` |
| `0xCAB` | `0C / A0 / 0B` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Ẩn cứng | `0x783` |
| `0xC5D` | `0C / 50 / 0D` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Ẩn cứng | `0x784` |
| `0xCD5` | `0C / D0 / 05` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x785` |
| `0xBFD` | `0B / F0 / 0D` | 1B | PCIE7 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x786` |
| `0xCED` | `0C / E0 / 0D` | 1B | PCIE7 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Ẩn cứng | `0x787` |
| `0xD05` | `0D / 00 / 05` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Ẩn cứng | `0x788` |

<a id="form-0x27ba"></a>
#### Form `0x27BA`: PCH SLOT7 PCI-E 3.0 X1

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCH SLOT7 PCI-E 3.0 X1` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 37

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x96A` | `09 / 60 / 0A` | 1B | PCH SLOT7 PCI-E 3.0 X1 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x78A` |
| `0xB92` | `0B / 90 / 02` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Ẩn cứng | `0x78B` |
| `0x982` | `09 / 80 / 02` | 1B | SLOT7 ASPM Support | One Of | `0x0` = Disabled · `0x1` = L0s · `0x2` = L1 · `0x3` = L0sL1 · **`0x4` = Auto** | `0x4` (Auto) | Ẩn có ĐK | `0x78C` |
| `0xAEA` | `0A / E0 / 0A` | 1B | SLOT7 L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Ẩn có ĐK | `0x78D` |
| `0xB1A` | `0B / 10 / 0A` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Ẩn cứng | `0x78E` |
| `0xB32` | `0B / 30 / 02` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Ẩn cứng | `0x78F` |
| `0xB4A` | `0B / 40 / 0A` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Ẩn cứng | `0x790` |
| `0xB02` | `0B / 00 / 02` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x791` |
| `0x99A` | `09 / 90 / 0A` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x792` |
| `0x9B2` | `09 / B0 / 02` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x793` |
| `0x9CA` | `09 / C0 / 0A` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x794` |
| `0x9E2` | `09 / E0 / 02` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x795` |
| `0x9FA` | `09 / F0 / 0A` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x796` |
| `0xA2A` | `0A / 20 / 0A` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x797` |
| `0xA42` | `0A / 40 / 02` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x798` |
| `0xA5A` | `0A / 50 / 0A` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x799` |
| `0xA72` | `0A / 70 / 02` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x79A` |
| `0xA8A` | `0A / 80 / 0A` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0x79B` |
| `0xAA2` | `0A / A0 / 02` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x79C` |
| `0xABA` | `0A / B0 / 0A` | 1B | SLOT7 PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Ẩn có ĐK | `0x79D` |
| `0xF34` | `0F / 30 / 04` | 1B | SLOT7 Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK, Chung offset (2 mục) | `0x79E` |
| `0xAD2` | `0A / D0 / 02` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x79F` |
| `0xBB1` | `0B / B0 / 01` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Ẩn cứng | `0x7A0` |
| `0xD1F` | `0D / 10 / 0F` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x7` | Ẩn cứng | `0x7A1` |
| `0xD3E` | `0D / 30 / 0E` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0x11` (17) | Ẩn cứng | `0x7A2` |
| `0xD67` | `0D / 60 / 07` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x8` | Ẩn cứng | `0x7A3` |
| `0xBE6` | `0B / E0 / 06` | 1B | PCH PCIE8 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x7A4` |
| `0xC16` | `0C / 10 / 06` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Ẩn cứng | `0x7A5` |
| `0xC7D` | `0C / 70 / 0D` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Ẩn cứng | `0x7A6` |
| `0xC2E` | `0C / 20 / 0E` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Ẩn cứng | `0x7A7` |
| `0xC46` | `0C / 40 / 06` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Ẩn cứng | `0x7A8` |
| `0xCAD` | `0C / A0 / 0D` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Ẩn cứng | `0x7A9` |
| `0xC5E` | `0C / 50 / 0E` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Ẩn cứng | `0x7AA` |
| `0xCD6` | `0C / D0 / 06` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x7AB` |
| `0xBFE` | `0B / F0 / 0E` | 1B | PCIE8 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x7AC` |
| `0xCEE` | `0C / E0 / 0E` | 1B | PCIE8 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Ẩn cứng | `0x7AD` |
| `0xD06` | `0D / 00 / 06` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Ẩn cứng | `0x7AE` |

<a id="form-0x27bb"></a>
#### Form `0x27BB`: M.2 PCI-E 3.0 X4

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > M.2 PCI-E 3.0 X4` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 37

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x96B` | `09 / 60 / 0B` | 1B | M.2 PCI-E 3.0 X4 | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Ẩn cứng | `0x7B0` |
| `0xB93` | `0B / 90 / 03` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Ẩn cứng | `0x7B1` |
| `0x983` | `09 / 80 / 03` | 1B | M.2 ASPM Support | One Of | **`0x4` = Auto** · `0x3` = L0sL1 · `0x2` = L1 · `0x1` = L0s · `0x0` = Disabled | `0x4` (Auto) | Ẩn cứng | `0x7B2` |
| `0xAEB` | `0A / E0 / 0B` | 1B | M.2 L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Ẩn cứng | `0x7B3` |
| `0xB1B` | `0B / 10 / 0B` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Ẩn cứng | `0x7B4` |
| `0xB33` | `0B / 30 / 03` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Ẩn cứng | `0x7B5` |
| `0xB4B` | `0B / 40 / 0B` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Ẩn cứng | `0x7B6` |
| `0xB03` | `0B / 00 / 03` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x7B7` |
| `0x99B` | `09 / 90 / 0B` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x7B8` |
| `0x9B3` | `09 / B0 / 03` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x7B9` |
| `0x9CB` | `09 / C0 / 0B` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x7BA` |
| `0x9E3` | `09 / E0 / 03` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x7BB` |
| `0x9FB` | `09 / F0 / 0B` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x7BC` |
| `0xA2B` | `0A / 20 / 0B` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x7BD` |
| `0xA43` | `0A / 40 / 03` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x7BE` |
| `0xA5B` | `0A / 50 / 0B` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x7BF` |
| `0xA73` | `0A / 70 / 03` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x7C0` |
| `0xA8B` | `0A / 80 / 0B` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x7C1` |
| `0xAA3` | `0A / A0 / 03` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x7C2` |
| `0xABB` | `0A / B0 / 0B` | 1B | M.2 PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Ẩn cứng | `0x7C3` |
| `0xF35` | `0F / 30 / 05` | 1B | M.2 Detect Non-Compliance Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng, Chung offset (2 mục) | `0x7C4` |
| `0xAD3` | `0A / D0 / 03` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x7C5` |
| `0xBB3` | `0B / B0 / 03` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Ẩn cứng | `0x7C6` |
| `0xD20` | `0D / 20 / 00` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Ẩn cứng | `0x7C7` |
| `0xD40` | `0D / 40 / 00` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Ẩn cứng | `0x7C8` |
| `0xD68` | `0D / 60 / 08` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Ẩn cứng | `0x7C9` |
| `0xBE7` | `0B / E0 / 07` | 1B | PCH PCIE9 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x7CA` |
| `0xC17` | `0C / 10 / 07` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Ẩn cứng | `0x7CB` |
| `0xC7F` | `0C / 70 / 0F` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Ẩn cứng | `0x7CC` |
| `0xC2F` | `0C / 20 / 0F` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Ẩn cứng | `0x7CD` |
| `0xC47` | `0C / 40 / 07` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Ẩn cứng | `0x7CE` |
| `0xCAF` | `0C / A0 / 0F` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Ẩn cứng | `0x7CF` |
| `0xC5F` | `0C / 50 / 0F` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Ẩn cứng | `0x7D0` |
| `0xCD7` | `0C / D0 / 07` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x7D1` |
| `0xBFF` | `0B / F0 / 0F` | 1B | PCIE9 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn cứng | `0x7D2` |
| `0xCEF` | `0C / E0 / 0F` | 1B | PCIE9 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Ẩn cứng | `0x7D3` |
| `0xD07` | `0D / 00 / 07` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Ẩn cứng | `0x7D4` |

<a id="form-0x27bc"></a>
#### Form `0x27BC`: PCI Express Root Port 10 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 10` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x96C` | `09 / 60 / 0C` | 1B | PCI Express Root Port 10 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x7D6` |
| `0xB94` | `0B / 90 / 04` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn | `0x7D7` |
| `0x984` | `09 / 80 / 04` | 1B | ASPM | One Of | `0x0` = Disabled · `0x1` = L0s · `0x2` = L1 · `0x3` = L0sL1 · **`0x4` = Auto** | `0x4` (Auto) | Menu ẩn | `0x7D8` |
| `0xAEC` | `0A / E0 / 0C` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x7D9` |
| `0xB1C` | `0B / 10 / 0C` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn | `0x7DA` |
| `0xB34` | `0B / 30 / 04` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn | `0x7DB` |
| `0xB4C` | `0B / 40 / 0C` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn | `0x7DC` |
| `0xB04` | `0B / 00 / 04` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x7DD` |
| `0x99C` | `09 / 90 / 0C` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x7DE` |
| `0x9B4` | `09 / B0 / 04` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x7DF` |
| `0x9CC` | `09 / C0 / 0C` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x7E0` |
| `0x9E4` | `09 / E0 / 04` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x7E1` |
| `0x9FC` | `09 / F0 / 0C` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x7E2` |
| `0xA2C` | `0A / 20 / 0C` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x7E3` |
| `0xA44` | `0A / 40 / 04` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x7E4` |
| `0xA5C` | `0A / 50 / 0C` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x7E5` |
| `0xA74` | `0A / 70 / 04` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x7E6` |
| `0xA8C` | `0A / 80 / 0C` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x7E7` |
| `0xAA4` | `0A / A0 / 04` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x7E8` |
| `0xABC` | `0A / B0 / 0C` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x7E9` |
| `0xAD4` | `0A / D0 / 04` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x7EA` |
| `0xBB5` | `0B / B0 / 05` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x7EB` |
| `0xD21` | `0D / 20 / 01` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x7EC` |
| `0xD42` | `0D / 40 / 02` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x7ED` |
| `0xD69` | `0D / 60 / 09` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Menu ẩn | `0x7EE` |
| `0xBE8` | `0B / E0 / 08` | 1B | PCH PCIE10 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x7EF` |
| `0xC18` | `0C / 10 / 08` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x7F0` |
| `0xC81` | `0C / 80 / 01` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x7F1` |
| `0xC30` | `0C / 30 / 00` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x7F2` |
| `0xC48` | `0C / 40 / 08` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x7F3` |
| `0xCB1` | `0C / B0 / 01` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x7F4` |
| `0xC60` | `0C / 60 / 00` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x7F5` |
| `0xCD8` | `0C / D0 / 08` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x7F6` |
| `0xC00` | `0C / 00 / 00` | 1B | PCIE10 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x7F7` |
| `0xCF0` | `0C / F0 / 00` | 1B | PCIE10 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn | `0x7F8` |
| `0xD08` | `0D / 00 / 08` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn | `0x7F9` |

<a id="form-0x27bd"></a>
#### Form `0x27BD`: PCI Express Root Port 11 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 11` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x96D` | `09 / 60 / 0D` | 1B | PCI Express Root Port 11 | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn | `0x7FB` |
| `0xB95` | `0B / 90 / 05` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn | `0x7FC` |
| `0x985` | `09 / 80 / 05` | 1B | ASPM | One Of | `0x0` = Disabled · `0x1` = L0s · `0x2` = L1 · `0x3` = L0sL1 · **`0x4` = Auto** | `0x4` (Auto) | Menu ẩn | `0x7FD` |
| `0xAED` | `0A / E0 / 0D` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x7FE` |
| `0xB1D` | `0B / 10 / 0D` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn | `0x7FF` |
| `0xB35` | `0B / 30 / 05` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn | `0x800` |
| `0xB4D` | `0B / 40 / 0D` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn | `0x801` |
| `0xB05` | `0B / 00 / 05` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x802` |
| `0x99D` | `09 / 90 / 0D` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x803` |
| `0x9B5` | `09 / B0 / 05` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x804` |
| `0x9CD` | `09 / C0 / 0D` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x805` |
| `0x9E5` | `09 / E0 / 05` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x806` |
| `0x9FD` | `09 / F0 / 0D` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x807` |
| `0xA2D` | `0A / 20 / 0D` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x808` |
| `0xA45` | `0A / 40 / 05` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x809` |
| `0xA5D` | `0A / 50 / 0D` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x80A` |
| `0xA75` | `0A / 70 / 05` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x80B` |
| `0xA8D` | `0A / 80 / 0D` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x80C` |
| `0xAA5` | `0A / A0 / 05` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x80D` |
| `0xABD` | `0A / B0 / 0D` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x80E` |
| `0xAD5` | `0A / D0 / 05` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x80F` |
| `0xBB7` | `0B / B0 / 07` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x810` |
| `0xD22` | `0D / 20 / 02` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x811` |
| `0xD44` | `0D / 40 / 04` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x812` |
| `0xD6A` | `0D / 60 / 0A` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Menu ẩn | `0x813` |
| `0xBE9` | `0B / E0 / 09` | 1B | PCH PCIE11 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x814` |
| `0xC19` | `0C / 10 / 09` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x815` |
| `0xC83` | `0C / 80 / 03` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x816` |
| `0xC31` | `0C / 30 / 01` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x817` |
| `0xC49` | `0C / 40 / 09` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x818` |
| `0xCB3` | `0C / B0 / 03` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x819` |
| `0xC61` | `0C / 60 / 01` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x81A` |
| `0xCD9` | `0C / D0 / 09` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x81B` |
| `0xC01` | `0C / 00 / 01` | 1B | PCIE11 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x81C` |
| `0xCF1` | `0C / F0 / 01` | 1B | PCIE11 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn | `0x81D` |
| `0xD09` | `0D / 00 / 09` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn | `0x81E` |

<a id="form-0x27be"></a>
#### Form `0x27BE`: PCI Express Root Port 12 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 12` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x96E` | `09 / 60 / 0E` | 1B | PCI Express Root Port 12 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x820` |
| `0xB96` | `0B / 90 / 06` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn | `0x821` |
| `0x986` | `09 / 80 / 06` | 1B | ASPM | One Of | `0x0` = Disabled · `0x1` = L0s · `0x2` = L1 · `0x3` = L0sL1 · **`0x4` = Auto** | `0x4` (Auto) | Menu ẩn | `0x822` |
| `0xAEE` | `0A / E0 / 0E` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x823` |
| `0xB1E` | `0B / 10 / 0E` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn | `0x824` |
| `0xB36` | `0B / 30 / 06` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn | `0x825` |
| `0xB4E` | `0B / 40 / 0E` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn | `0x826` |
| `0xB06` | `0B / 00 / 06` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x827` |
| `0x99E` | `09 / 90 / 0E` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x828` |
| `0x9B6` | `09 / B0 / 06` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x829` |
| `0x9CE` | `09 / C0 / 0E` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x82A` |
| `0x9E6` | `09 / E0 / 06` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x82B` |
| `0x9FE` | `09 / F0 / 0E` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x82C` |
| `0xA2E` | `0A / 20 / 0E` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x82D` |
| `0xA46` | `0A / 40 / 06` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x82E` |
| `0xA5E` | `0A / 50 / 0E` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x82F` |
| `0xA76` | `0A / 70 / 06` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x830` |
| `0xA8E` | `0A / 80 / 0E` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x831` |
| `0xAA6` | `0A / A0 / 06` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x832` |
| `0xABE` | `0A / B0 / 0E` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x833` |
| `0xAD6` | `0A / D0 / 06` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x834` |
| `0xBB9` | `0B / B0 / 09` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x835` |
| `0xD23` | `0D / 20 / 03` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x836` |
| `0xD46` | `0D / 40 / 06` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x837` |
| `0xD6B` | `0D / 60 / 0B` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Menu ẩn | `0x838` |
| `0xBEA` | `0B / E0 / 0A` | 1B | PCH PCIE12 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x839` |
| `0xC1A` | `0C / 10 / 0A` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x83A` |
| `0xC85` | `0C / 80 / 05` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x83B` |
| `0xC32` | `0C / 30 / 02` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x83C` |
| `0xC4A` | `0C / 40 / 0A` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x83D` |
| `0xCB5` | `0C / B0 / 05` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x83E` |
| `0xC62` | `0C / 60 / 02` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x83F` |
| `0xCDA` | `0C / D0 / 0A` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x840` |
| `0xC02` | `0C / 00 / 02` | 1B | PCIE12 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x841` |
| `0xCF2` | `0C / F0 / 02` | 1B | PCIE12 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn | `0x842` |
| `0xD0A` | `0D / 00 / 0A` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn | `0x843` |

<a id="form-0x27bf"></a>
#### Form `0x27BF`: PCI Express Root Port 13 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 13` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x96F` | `09 / 60 / 0F` | 1B | PCI Express Root Port 13 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x845` |
| `0xB97` | `0B / 90 / 07` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn | `0x846` |
| `0x987` | `09 / 80 / 07` | 1B | ASPM | One Of | **`0x0` = Disabled** · `0x1` = L0s · `0x2` = L1 · `0x3` = L0sL1 · `0x4` = Auto | `0x0` (Disabled) | Menu ẩn | `0x847` |
| `0xAEF` | `0A / E0 / 0F` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x848` |
| `0xB1F` | `0B / 10 / 0F` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn | `0x849` |
| `0xB37` | `0B / 30 / 07` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn | `0x84A` |
| `0xB4F` | `0B / 40 / 0F` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn | `0x84B` |
| `0xB07` | `0B / 00 / 07` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x84C` |
| `0x99F` | `09 / 90 / 0F` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x84D` |
| `0x9B7` | `09 / B0 / 07` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x84E` |
| `0x9CF` | `09 / C0 / 0F` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x84F` |
| `0x9E7` | `09 / E0 / 07` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x850` |
| `0x9FF` | `09 / F0 / 0F` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x851` |
| `0xA2F` | `0A / 20 / 0F` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x852` |
| `0xA47` | `0A / 40 / 07` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x853` |
| `0xA5F` | `0A / 50 / 0F` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x854` |
| `0xA77` | `0A / 70 / 07` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x855` |
| `0xA8F` | `0A / 80 / 0F` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x856` |
| `0xAA7` | `0A / A0 / 07` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x857` |
| `0xABF` | `0A / B0 / 0F` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x858` |
| `0xAD7` | `0A / D0 / 07` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x859` |
| `0xBBB` | `0B / B0 / 0B` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x85A` |
| `0xD24` | `0D / 20 / 04` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x85B` |
| `0xD48` | `0D / 40 / 08` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x85C` |
| `0xD6C` | `0D / 60 / 0C` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Menu ẩn | `0x85D` |
| `0xBEB` | `0B / E0 / 0B` | 1B | PCH PCIE13 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x85E` |
| `0xC1B` | `0C / 10 / 0B` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x85F` |
| `0xC87` | `0C / 80 / 07` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x860` |
| `0xC33` | `0C / 30 / 03` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x861` |
| `0xC4B` | `0C / 40 / 0B` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x862` |
| `0xCB7` | `0C / B0 / 07` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x863` |
| `0xC63` | `0C / 60 / 03` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x864` |
| `0xCDB` | `0C / D0 / 0B` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x865` |
| `0xC03` | `0C / 00 / 03` | 1B | PCIE13 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x866` |
| `0xCF3` | `0C / F0 / 03` | 1B | PCIE13 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn | `0x867` |
| `0xD0B` | `0D / 00 / 0B` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn | `0x868` |

<a id="form-0x27c0"></a>
#### Form `0x27C0`: PCI Express Root Port 14 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 14` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x970` | `09 / 70 / 00` | 1B | PCI Express Root Port 14 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x86A` |
| `0xB98` | `0B / 90 / 08` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn | `0x86B` |
| `0x988` | `09 / 80 / 08` | 1B | ASPM | One Of | `0x0` = Disabled · `0x1` = L0s · `0x2` = L1 · `0x3` = L0sL1 · **`0x4` = Auto** | `0x4` (Auto) | Menu ẩn | `0x86C` |
| `0xAF0` | `0A / F0 / 00` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x86D` |
| `0xB20` | `0B / 20 / 00` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn | `0x86E` |
| `0xB38` | `0B / 30 / 08` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn | `0x86F` |
| `0xB50` | `0B / 50 / 00` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn | `0x870` |
| `0xB08` | `0B / 00 / 08` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x871` |
| `0x9A0` | `09 / A0 / 00` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x872` |
| `0x9B8` | `09 / B0 / 08` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x873` |
| `0x9D0` | `09 / D0 / 00` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x874` |
| `0x9E8` | `09 / E0 / 08` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x875` |
| `0xA00` | `0A / 00 / 00` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x876` |
| `0xA30` | `0A / 30 / 00` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x877` |
| `0xA48` | `0A / 40 / 08` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x878` |
| `0xA60` | `0A / 60 / 00` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x879` |
| `0xA78` | `0A / 70 / 08` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x87A` |
| `0xA90` | `0A / 90 / 00` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x87B` |
| `0xAA8` | `0A / A0 / 08` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x87C` |
| `0xAC0` | `0A / C0 / 00` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x87D` |
| `0xAD8` | `0A / D0 / 08` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x87E` |
| `0xBBD` | `0B / B0 / 0D` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x87F` |
| `0xD25` | `0D / 20 / 05` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x880` |
| `0xD4A` | `0D / 40 / 0A` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x881` |
| `0xD6D` | `0D / 60 / 0D` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Menu ẩn | `0x882` |
| `0xBEC` | `0B / E0 / 0C` | 1B | PCH PCIE14 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x883` |
| `0xC1C` | `0C / 10 / 0C` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x884` |
| `0xC89` | `0C / 80 / 09` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x885` |
| `0xC34` | `0C / 30 / 04` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x886` |
| `0xC4C` | `0C / 40 / 0C` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x887` |
| `0xCB9` | `0C / B0 / 09` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x888` |
| `0xC64` | `0C / 60 / 04` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x889` |
| `0xCDC` | `0C / D0 / 0C` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x88A` |
| `0xC04` | `0C / 00 / 04` | 1B | PCIE14 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x88B` |
| `0xCF4` | `0C / F0 / 04` | 1B | PCIE14 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn | `0x88C` |
| `0xD0C` | `0D / 00 / 0C` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn | `0x88D` |

<a id="form-0x27c1"></a>
#### Form `0x27C1`: PCI Express Root Port 15 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 15` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x971` | `09 / 70 / 01` | 1B | PCI Express Root Port 15 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x88F` |
| `0xB99` | `0B / 90 / 09` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn | `0x890` |
| `0x989` | `09 / 80 / 09` | 1B | ASPM | One Of | `0x0` = Disabled · `0x1` = L0s · `0x2` = L1 · `0x3` = L0sL1 · **`0x4` = Auto** | `0x4` (Auto) | Menu ẩn | `0x891` |
| `0xAF1` | `0A / F0 / 01` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x892` |
| `0xB21` | `0B / 20 / 01` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn | `0x893` |
| `0xB39` | `0B / 30 / 09` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn | `0x894` |
| `0xB51` | `0B / 50 / 01` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn | `0x895` |
| `0xB09` | `0B / 00 / 09` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x896` |
| `0x9A1` | `09 / A0 / 01` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x897` |
| `0x9B9` | `09 / B0 / 09` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x898` |
| `0x9D1` | `09 / D0 / 01` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x899` |
| `0x9E9` | `09 / E0 / 09` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x89A` |
| `0xA01` | `0A / 00 / 01` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x89B` |
| `0xA31` | `0A / 30 / 01` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x89C` |
| `0xA49` | `0A / 40 / 09` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x89D` |
| `0xA61` | `0A / 60 / 01` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x89E` |
| `0xA79` | `0A / 70 / 09` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x89F` |
| `0xA91` | `0A / 90 / 01` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x8A0` |
| `0xAA9` | `0A / A0 / 09` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x8A1` |
| `0xAC1` | `0A / C0 / 01` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x8A2` |
| `0xAD9` | `0A / D0 / 09` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x8A3` |
| `0xBBF` | `0B / B0 / 0F` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x8A4` |
| `0xD26` | `0D / 20 / 06` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x8A5` |
| `0xD4C` | `0D / 40 / 0C` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x8A6` |
| `0xD6E` | `0D / 60 / 0E` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Menu ẩn | `0x8A7` |
| `0xBED` | `0B / E0 / 0D` | 1B | PCH PCIE15 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x8A8` |
| `0xC1D` | `0C / 10 / 0D` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x8A9` |
| `0xC8B` | `0C / 80 / 0B` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x8AA` |
| `0xC35` | `0C / 30 / 05` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x8AB` |
| `0xC4D` | `0C / 40 / 0D` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x8AC` |
| `0xCBB` | `0C / B0 / 0B` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x8AD` |
| `0xC65` | `0C / 60 / 05` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x8AE` |
| `0xCDD` | `0C / D0 / 0D` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x8AF` |
| `0xC05` | `0C / 00 / 05` | 1B | PCIE15 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x8B0` |
| `0xCF5` | `0C / F0 / 05` | 1B | PCIE15 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn | `0x8B1` |
| `0xD0D` | `0D / 00 / 0D` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn | `0x8B2` |

<a id="form-0x27c2"></a>
#### Form `0x27C2`: PCI Express Root Port 16 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 16` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x972` | `09 / 70 / 02` | 1B | PCI Express Root Port 16 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x8B4` |
| `0xB9A` | `0B / 90 / 0A` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn | `0x8B5` |
| `0x98A` | `09 / 80 / 0A` | 1B | ASPM | One Of | `0x0` = Disabled · `0x1` = L0s · `0x2` = L1 · `0x3` = L0sL1 · **`0x4` = Auto** | `0x4` (Auto) | Menu ẩn | `0x8B6` |
| `0xAF2` | `0A / F0 / 02` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x8B7` |
| `0xB22` | `0B / 20 / 02` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn | `0x8B8` |
| `0xB3A` | `0B / 30 / 0A` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn | `0x8B9` |
| `0xB52` | `0B / 50 / 02` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn | `0x8BA` |
| `0xB0A` | `0B / 00 / 0A` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x8BB` |
| `0x9A2` | `09 / A0 / 02` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x8BC` |
| `0x9BA` | `09 / B0 / 0A` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x8BD` |
| `0x9D2` | `09 / D0 / 02` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x8BE` |
| `0x9EA` | `09 / E0 / 0A` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x8BF` |
| `0xA02` | `0A / 00 / 02` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x8C0` |
| `0xA32` | `0A / 30 / 02` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x8C1` |
| `0xA4A` | `0A / 40 / 0A` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x8C2` |
| `0xA62` | `0A / 60 / 02` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x8C3` |
| `0xA7A` | `0A / 70 / 0A` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x8C4` |
| `0xA92` | `0A / 90 / 02` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x8C5` |
| `0xAAA` | `0A / A0 / 0A` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x8C6` |
| `0xAC2` | `0A / C0 / 02` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x8C7` |
| `0xADA` | `0A / D0 / 0A` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x8C8` |
| `0xBC1` | `0B / C0 / 01` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x8C9` |
| `0xD27` | `0D / 20 / 07` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x8CA` |
| `0xD4E` | `0D / 40 / 0E` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x8CB` |
| `0xD6F` | `0D / 60 / 0F` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Menu ẩn | `0x8CC` |
| `0xBEE` | `0B / E0 / 0E` | 1B | PCH PCIE16 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x8CD` |
| `0xC1E` | `0C / 10 / 0E` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x8CE` |
| `0xC8D` | `0C / 80 / 0D` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x8CF` |
| `0xC36` | `0C / 30 / 06` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x8D0` |
| `0xC4E` | `0C / 40 / 0E` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x8D1` |
| `0xCBD` | `0C / B0 / 0D` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x8D2` |
| `0xC66` | `0C / 60 / 06` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x8D3` |
| `0xCDE` | `0C / D0 / 0E` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x8D4` |
| `0xC06` | `0C / 00 / 06` | 1B | PCIE16 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x8D5` |
| `0xCF6` | `0C / F0 / 06` | 1B | PCIE16 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn | `0x8D6` |
| `0xD0E` | `0D / 00 / 0E` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn | `0x8D7` |

<a id="form-0x27c3"></a>
#### Form `0x27C3`: PCI Express Root Port 17 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 17` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x973` | `09 / 70 / 03` | 1B | PCI Express Root Port 17 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn, Ẩn cứng | `0x8D9` |
| `0xB9B` | `0B / 90 / 0B` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn, Ẩn cứng | `0x8DA` |
| `0x98B` | `09 / 80 / 0B` | 1B | ASPM | One Of | `0x0` = Disabled · `0x1` = L0s · `0x2` = L1 · `0x3` = L0sL1 · **`0x4` = Auto** | `0x4` (Auto) | Menu ẩn | `0x8DB` |
| `0xAF3` | `0A / F0 / 03` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x8DC` |
| `0xB23` | `0B / 20 / 03` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn, Ẩn cứng | `0x8DD` |
| `0xB3B` | `0B / 30 / 0B` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn, Ẩn cứng | `0x8DE` |
| `0xB53` | `0B / 50 / 03` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn, Ẩn cứng | `0x8DF` |
| `0xB0B` | `0B / 00 / 0B` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn, Ẩn cứng | `0x8E0` |
| `0x9A3` | `09 / A0 / 03` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x8E1` |
| `0x9BB` | `09 / B0 / 0B` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x8E2` |
| `0x9D3` | `09 / D0 / 03` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x8E3` |
| `0x9EB` | `09 / E0 / 0B` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x8E4` |
| `0xA03` | `0A / 00 / 03` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x8E5` |
| `0xA33` | `0A / 30 / 03` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x8E6` |
| `0xA4B` | `0A / 40 / 0B` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x8E7` |
| `0xA63` | `0A / 60 / 03` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x8E8` |
| `0xA7B` | `0A / 70 / 0B` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn, Ẩn cứng | `0x8E9` |
| `0xA93` | `0A / 90 / 03` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x8EA` |
| `0xAAB` | `0A / A0 / 0B` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn, Ẩn cứng | `0x8EB` |
| `0xAC3` | `0A / C0 / 03` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x8EC` |
| `0xADB` | `0A / D0 / 0B` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x8ED` |
| `0xBC3` | `0B / C0 / 03` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x8EE` |
| `0xD28` | `0D / 20 / 08` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x8EF` |
| `0xD50` | `0D / 50 / 00` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn, Ẩn cứng | `0x8F0` |
| `0xD70` | `0D / 70 / 00` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Menu ẩn, Ẩn cứng | `0x8F1` |
| `0xBEF` | `0B / E0 / 0F` | 1B | PCH PCIE17 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn, Ẩn cứng | `0x8F2` |
| `0xC1F` | `0C / 10 / 0F` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn, Ẩn cứng | `0x8F3` |
| `0xC8F` | `0C / 80 / 0F` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn, Ẩn cứng | `0x8F4` |
| `0xC37` | `0C / 30 / 07` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn, Ẩn cứng | `0x8F5` |
| `0xC4F` | `0C / 40 / 0F` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn, Ẩn cứng | `0x8F6` |
| `0xCBF` | `0C / B0 / 0F` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn, Ẩn cứng | `0x8F7` |
| `0xC67` | `0C / 60 / 07` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn, Ẩn cứng | `0x8F8` |
| `0xCDF` | `0C / D0 / 0F` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x8F9` |
| `0xC07` | `0C / 00 / 07` | 1B | PCIE17 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Ẩn cứng | `0x8FA` |
| `0xCF7` | `0C / F0 / 07` | 1B | PCIE17 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn, Ẩn cứng | `0x8FB` |
| `0xD0F` | `0D / 00 / 0F` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x8FC` |

<a id="form-0x27c4"></a>
#### Form `0x27C4`: PCI Express Root Port 18 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 18` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x974` | `09 / 70 / 04` | 1B | PCI Express Root Port 18 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x8FE` |
| `0xB9C` | `0B / 90 / 0C` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn | `0x8FF` |
| `0x98C` | `09 / 80 / 0C` | 1B | ASPM | One Of | `0x0` = Disabled · `0x1` = L0s · `0x2` = L1 · `0x3` = L0sL1 · **`0x4` = Auto** | `0x4` (Auto) | Menu ẩn | `0x900` |
| `0xAF4` | `0A / F0 / 04` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x901` |
| `0xB24` | `0B / 20 / 04` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn | `0x902` |
| `0xB3C` | `0B / 30 / 0C` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn | `0x903` |
| `0xB54` | `0B / 50 / 04` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn | `0x904` |
| `0xB0C` | `0B / 00 / 0C` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x905` |
| `0x9A4` | `09 / A0 / 04` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x906` |
| `0x9BC` | `09 / B0 / 0C` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x907` |
| `0x9D4` | `09 / D0 / 04` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x908` |
| `0x9EC` | `09 / E0 / 0C` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x909` |
| `0xA04` | `0A / 00 / 04` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x90A` |
| `0xA34` | `0A / 30 / 04` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x90B` |
| `0xA4C` | `0A / 40 / 0C` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x90C` |
| `0xA64` | `0A / 60 / 04` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x90D` |
| `0xA7C` | `0A / 70 / 0C` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x90E` |
| `0xA94` | `0A / 90 / 04` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x90F` |
| `0xAAC` | `0A / A0 / 0C` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x910` |
| `0xAC4` | `0A / C0 / 04` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x911` |
| `0xADC` | `0A / D0 / 0C` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x912` |
| `0xBC5` | `0B / C0 / 05` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x913` |
| `0xD29` | `0D / 20 / 09` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x914` |
| `0xD52` | `0D / 50 / 02` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x915` |
| `0xD71` | `0D / 70 / 01` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Menu ẩn | `0x916` |
| `0xBF0` | `0B / F0 / 00` | 1B | PCH PCIE18 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x917` |
| `0xC20` | `0C / 20 / 00` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x918` |
| `0xC91` | `0C / 90 / 01` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x919` |
| `0xC38` | `0C / 30 / 08` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x91A` |
| `0xC50` | `0C / 50 / 00` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x91B` |
| `0xCC1` | `0C / C0 / 01` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x91C` |
| `0xC68` | `0C / 60 / 08` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x91D` |
| `0xCE0` | `0C / E0 / 00` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x91E` |
| `0xC08` | `0C / 00 / 08` | 1B | PCIE18 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x91F` |
| `0xCF8` | `0C / F0 / 08` | 1B | PCIE18 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn | `0x920` |
| `0xD10` | `0D / 10 / 00` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn | `0x921` |

<a id="form-0x27c5"></a>
#### Form `0x27C5`: PCI Express Root Port 19 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 19` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x975` | `09 / 70 / 05` | 1B | PCI Express Root Port 19 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x923` |
| `0xB9D` | `0B / 90 / 0D` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn | `0x924` |
| `0x98D` | `09 / 80 / 0D` | 1B | ASPM | One Of | `0x0` = Disabled · `0x1` = L0s · `0x2` = L1 · `0x3` = L0sL1 · **`0x4` = Auto** | `0x4` (Auto) | Menu ẩn | `0x925` |
| `0xAF5` | `0A / F0 / 05` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x926` |
| `0xB25` | `0B / 20 / 05` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn | `0x927` |
| `0xB3D` | `0B / 30 / 0D` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn | `0x928` |
| `0xB55` | `0B / 50 / 05` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn | `0x929` |
| `0xB0D` | `0B / 00 / 0D` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x92A` |
| `0x9A5` | `09 / A0 / 05` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x92B` |
| `0x9BD` | `09 / B0 / 0D` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x92C` |
| `0x9D5` | `09 / D0 / 05` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x92D` |
| `0x9ED` | `09 / E0 / 0D` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x92E` |
| `0xA05` | `0A / 00 / 05` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x92F` |
| `0xA35` | `0A / 30 / 05` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x930` |
| `0xA4D` | `0A / 40 / 0D` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x931` |
| `0xA65` | `0A / 60 / 05` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x932` |
| `0xA7D` | `0A / 70 / 0D` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x933` |
| `0xA95` | `0A / 90 / 05` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x934` |
| `0xAAD` | `0A / A0 / 0D` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x935` |
| `0xAC5` | `0A / C0 / 05` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x936` |
| `0xADD` | `0A / D0 / 0D` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x937` |
| `0xBC7` | `0B / C0 / 07` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x938` |
| `0xD2A` | `0D / 20 / 0A` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x939` |
| `0xD54` | `0D / 50 / 04` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x93A` |
| `0xD72` | `0D / 70 / 02` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Menu ẩn | `0x93B` |
| `0xBF1` | `0B / F0 / 01` | 1B | PCH PCIE19 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x93C` |
| `0xC21` | `0C / 20 / 01` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x93D` |
| `0xC93` | `0C / 90 / 03` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x93E` |
| `0xC39` | `0C / 30 / 09` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x93F` |
| `0xC51` | `0C / 50 / 01` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x940` |
| `0xCC3` | `0C / C0 / 03` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x941` |
| `0xC69` | `0C / 60 / 09` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x942` |
| `0xCE1` | `0C / E0 / 01` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x943` |
| `0xC09` | `0C / 00 / 09` | 1B | PCIE19 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x944` |
| `0xCF9` | `0C / F0 / 09` | 1B | PCIE19 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn | `0x945` |
| `0xD11` | `0D / 10 / 01` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn | `0x946` |

<a id="form-0x27c6"></a>
#### Form `0x27C6`: PCI Express Root Port 20 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 20` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x976` | `09 / 70 / 06` | 1B | PCI Express Root Port 20 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x948` |
| `0xB9E` | `0B / 90 / 0E` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn | `0x949` |
| `0x98E` | `09 / 80 / 0E` | 1B | ASPM | One Of | `0x0` = Disabled · `0x1` = L0s · `0x2` = L1 · `0x3` = L0sL1 · **`0x4` = Auto** | `0x4` (Auto) | Menu ẩn | `0x94A` |
| `0xAF6` | `0A / F0 / 06` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x94B` |
| `0xB26` | `0B / 20 / 06` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn | `0x94C` |
| `0xB3E` | `0B / 30 / 0E` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn | `0x94D` |
| `0xB56` | `0B / 50 / 06` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn | `0x94E` |
| `0xB0E` | `0B / 00 / 0E` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x94F` |
| `0x9A6` | `09 / A0 / 06` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x950` |
| `0x9BE` | `09 / B0 / 0E` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x951` |
| `0x9D6` | `09 / D0 / 06` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x952` |
| `0x9EE` | `09 / E0 / 0E` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x953` |
| `0xA06` | `0A / 00 / 06` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x954` |
| `0xA36` | `0A / 30 / 06` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x955` |
| `0xA4E` | `0A / 40 / 0E` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x956` |
| `0xA66` | `0A / 60 / 06` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x957` |
| `0xA7E` | `0A / 70 / 0E` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x958` |
| `0xA96` | `0A / 90 / 06` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x959` |
| `0xAAE` | `0A / A0 / 0E` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x95A` |
| `0xAC6` | `0A / C0 / 06` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x95B` |
| `0xADE` | `0A / D0 / 0E` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x95C` |
| `0xBC9` | `0B / C0 / 09` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x95D` |
| `0xD2B` | `0D / 20 / 0B` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x95E` |
| `0xD56` | `0D / 50 / 06` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x14` (1..20), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x95F` |
| `0xD73` | `0D / 70 / 03` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x14` (4..20), Step `0x4` [Dec] | `0x4` | Menu ẩn | `0x960` |
| `0xBF2` | `0B / F0 / 02` | 1B | PCH PCIE20 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x961` |
| `0xC22` | `0C / 20 / 02` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x962` |
| `0xC95` | `0C / 90 / 05` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x963` |
| `0xC3A` | `0C / 30 / 0A` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x964` |
| `0xC52` | `0C / 50 / 02` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x965` |
| `0xCC5` | `0C / C0 / 05` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x966` |
| `0xC6A` | `0C / 60 / 0A` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x967` |
| `0xCE2` | `0C / E0 / 02` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x968` |
| `0xC0A` | `0C / 00 / 0A` | 1B | PCIE20 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x969` |
| `0xCFA` | `0C / F0 / 0A` | 1B | PCIE20 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn | `0x96A` |
| `0xD12` | `0D / 10 / 02` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn | `0x96B` |

<a id="form-0x27c7"></a>
#### Form `0x27C7`: PCI Express Root Port 21 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 21` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x977` | `09 / 70 / 07` | 1B | PCI Express Root Port 21 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x96D` |
| `0xB9F` | `0B / 90 / 0F` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn | `0x96E` |
| `0x98F` | `09 / 80 / 0F` | 1B | ASPM | One Of | `0x0` = Disabled · `0x1` = L0s · `0x2` = L1 · `0x3` = L0sL1 · **`0x4` = Auto** | `0x4` (Auto) | Menu ẩn | `0x96F` |
| `0xAF7` | `0A / F0 / 07` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x970` |
| `0xB27` | `0B / 20 / 07` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn | `0x971` |
| `0xB3F` | `0B / 30 / 0F` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn | `0x972` |
| `0xB57` | `0B / 50 / 07` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn | `0x973` |
| `0xB0F` | `0B / 00 / 0F` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x974` |
| `0x9A7` | `09 / A0 / 07` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x975` |
| `0x9BF` | `09 / B0 / 0F` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x976` |
| `0x9D7` | `09 / D0 / 07` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x977` |
| `0x9EF` | `09 / E0 / 0F` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x978` |
| `0xA07` | `0A / 00 / 07` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x979` |
| `0xA37` | `0A / 30 / 07` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x97A` |
| `0xA4F` | `0A / 40 / 0F` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x97B` |
| `0xA67` | `0A / 60 / 07` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x97C` |
| `0xA7F` | `0A / 70 / 0F` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x97D` |
| `0xA97` | `0A / 90 / 07` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x97E` |
| `0xAAF` | `0A / A0 / 0F` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x97F` |
| `0xAC7` | `0A / C0 / 07` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x980` |
| `0xADF` | `0A / D0 / 0F` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x981` |
| `0xBCB` | `0B / C0 / 0B` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x982` |
| `0xD2C` | `0D / 20 / 0C` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x983` |
| `0xD58` | `0D / 50 / 08` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x15` (1..21), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x984` |
| `0xD74` | `0D / 70 / 04` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x15` (4..21), Step `0x4` [Dec] | `0x4` | Menu ẩn | `0x985` |
| `0xBF3` | `0B / F0 / 03` | 1B | PCH PCIE21 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x986` |
| `0xC23` | `0C / 20 / 03` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x987` |
| `0xC97` | `0C / 90 / 07` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x988` |
| `0xC3B` | `0C / 30 / 0B` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x989` |
| `0xC53` | `0C / 50 / 03` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x98A` |
| `0xCC7` | `0C / C0 / 07` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x98B` |
| `0xC6B` | `0C / 60 / 0B` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x98C` |
| `0xCE3` | `0C / E0 / 03` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x98D` |
| `0xC0B` | `0C / 00 / 0B` | 1B | PCIE21 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x98E` |
| `0xCFB` | `0C / F0 / 0B` | 1B | PCIE20 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn | `0x98F` |
| `0xD13` | `0D / 10 / 03` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn | `0x990` |

<a id="form-0x27c8"></a>
#### Form `0x27C8`: PCI Express Root Port 22 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 22` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x978` | `09 / 70 / 08` | 1B | PCI Express Root Port 22 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x992` |
| `0xBA0` | `0B / A0 / 00` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn | `0x993` |
| `0x990` | `09 / 90 / 00` | 1B | ASPM | One Of | `0x0` = Disabled · `0x1` = L0s · `0x2` = L1 · `0x3` = L0sL1 · **`0x4` = Auto** | `0x4` (Auto) | Menu ẩn | `0x994` |
| `0xAF8` | `0A / F0 / 08` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x995` |
| `0xB28` | `0B / 20 / 08` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn | `0x996` |
| `0xB40` | `0B / 40 / 00` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn | `0x997` |
| `0xB58` | `0B / 50 / 08` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn | `0x998` |
| `0xB10` | `0B / 10 / 00` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x999` |
| `0x9A8` | `09 / A0 / 08` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x99A` |
| `0x9C0` | `09 / C0 / 00` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x99B` |
| `0x9D8` | `09 / D0 / 08` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x99C` |
| `0x9F0` | `09 / F0 / 00` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x99D` |
| `0xA08` | `0A / 00 / 08` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x99E` |
| `0xA38` | `0A / 30 / 08` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x99F` |
| `0xA50` | `0A / 50 / 00` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9A0` |
| `0xA68` | `0A / 60 / 08` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9A1` |
| `0xA80` | `0A / 80 / 00` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x9A2` |
| `0xA98` | `0A / 90 / 08` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9A3` |
| `0xAB0` | `0A / B0 / 00` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x9A4` |
| `0xAC8` | `0A / C0 / 08` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x9A5` |
| `0xAE0` | `0A / E0 / 00` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9A6` |
| `0xBCD` | `0B / C0 / 0D` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x9A7` |
| `0xD2D` | `0D / 20 / 0D` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x9A8` |
| `0xD5A` | `0D / 50 / 0A` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x16` (1..22), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x9A9` |
| `0xD75` | `0D / 70 / 05` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x16` (4..22), Step `0x4` [Dec] | `0x4` | Menu ẩn | `0x9AA` |
| `0xBF4` | `0B / F0 / 04` | 1B | PCH PCIE22 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x9AB` |
| `0xC24` | `0C / 20 / 04` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x9AC` |
| `0xC99` | `0C / 90 / 09` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x9AD` |
| `0xC3C` | `0C / 30 / 0C` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x9AE` |
| `0xC54` | `0C / 50 / 04` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x9AF` |
| `0xCC9` | `0C / C0 / 09` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x9B0` |
| `0xC6C` | `0C / 60 / 0C` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x9B1` |
| `0xCE4` | `0C / E0 / 04` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9B2` |
| `0xC0C` | `0C / 00 / 0C` | 1B | PCIE22 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9B3` |
| `0xCFC` | `0C / F0 / 0C` | 1B | PCIE20 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn | `0x9B4` |
| `0xD14` | `0D / 10 / 04` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn | `0x9B5` |

<a id="form-0x27c9"></a>
#### Form `0x27C9`: PCI Express Root Port 23 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 23` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x979` | `09 / 70 / 09` | 1B | PCI Express Root Port 23 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x9B7` |
| `0xBA1` | `0B / A0 / 01` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn | `0x9B8` |
| `0x991` | `09 / 90 / 01` | 1B | ASPM | One Of | `0x0` = Disabled · `0x1` = L0s · `0x2` = L1 · `0x3` = L0sL1 · **`0x4` = Auto** | `0x4` (Auto) | Menu ẩn | `0x9B9` |
| `0xAF9` | `0A / F0 / 09` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x9BA` |
| `0xB29` | `0B / 20 / 09` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn | `0x9BB` |
| `0xB41` | `0B / 40 / 01` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn | `0x9BC` |
| `0xB59` | `0B / 50 / 09` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn | `0x9BD` |
| `0xB11` | `0B / 10 / 01` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x9BE` |
| `0x9A9` | `09 / A0 / 09` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9BF` |
| `0x9C1` | `09 / C0 / 01` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9C0` |
| `0x9D9` | `09 / D0 / 09` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9C1` |
| `0x9F1` | `09 / F0 / 01` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9C2` |
| `0xA09` | `0A / 00 / 09` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9C3` |
| `0xA39` | `0A / 30 / 09` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9C4` |
| `0xA51` | `0A / 50 / 01` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9C5` |
| `0xA69` | `0A / 60 / 09` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9C6` |
| `0xA81` | `0A / 80 / 01` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x9C7` |
| `0xA99` | `0A / 90 / 09` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9C8` |
| `0xAB1` | `0A / B0 / 01` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x9C9` |
| `0xAC9` | `0A / C0 / 09` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x9CA` |
| `0xAE1` | `0A / E0 / 01` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9CB` |
| `0xBCF` | `0B / C0 / 0F` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x9CC` |
| `0xD2E` | `0D / 20 / 0E` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x9CD` |
| `0xD5C` | `0D / 50 / 0C` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x17` (1..23), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x9CE` |
| `0xD76` | `0D / 70 / 06` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x17` (4..23), Step `0x4` [Dec] | `0x4` | Menu ẩn | `0x9CF` |
| `0xBF5` | `0B / F0 / 05` | 1B | PCH PCIE23 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x9D0` |
| `0xC25` | `0C / 20 / 05` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x9D1` |
| `0xC9B` | `0C / 90 / 0B` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x9D2` |
| `0xC3D` | `0C / 30 / 0D` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x9D3` |
| `0xC55` | `0C / 50 / 05` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x9D4` |
| `0xCCB` | `0C / C0 / 0B` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x9D5` |
| `0xC6D` | `0C / 60 / 0D` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x9D6` |
| `0xCE5` | `0C / E0 / 05` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9D7` |
| `0xC0D` | `0C / 00 / 0D` | 1B | PCIE23 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9D8` |
| `0xCFD` | `0C / F0 / 0D` | 1B | PCIE20 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn | `0x9D9` |
| `0xD15` | `0D / 10 / 05` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn | `0x9DA` |

<a id="form-0x27ca"></a>
#### Form `0x27CA`: PCI Express Root Port 24 *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > PCI Express Configuration > PCI Express Root Port 24` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 36

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x97A` | `09 / 70 / 0A` | 1B | PCI Express Root Port 24 | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x9DC` |
| `0xBA2` | `0B / A0 / 02` | 1B | Topology | One Of | **`0x0` = Unknown** · `0x1` = x1 · `0x2` = x4 · `0x3` = Sata Express · `0x4` = M2 | `0x0` (Unknown) | Menu ẩn | `0x9DD` |
| `0x992` | `09 / 90 / 02` | 1B | ASPM | One Of | `0x0` = Disabled · `0x1` = L0s · `0x2` = L1 · `0x3` = L0sL1 · **`0x4` = Auto** | `0x4` (Auto) | Menu ẩn | `0x9DE` |
| `0xAFA` | `0A / F0 / 0A` | 1B | L1 Substates | One Of | `0x0` = Disabled · `0x1` = L1.1 · `0x2` = L1.2 · **`0x3` = L1.1 & L1.2** | `0x3` (L1.1 & L1.2) | Menu ẩn | `0x9DF` |
| `0xB2A` | `0B / 20 / 0A` | 1B | Gen3 Eq Phase3 Method | One Of | `0x1` = Hardware · `0x4` = Static Coeff. · **`0x2` = Software Search** | `0x2` (Software Search) | Menu ẩn | `0x9E0` |
| `0xB42` | `0B / 40 / 02` | 1B | UPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x5` | Menu ẩn | `0x9E1` |
| `0xB5A` | `0B / 50 / 0A` | 1B | DPTP | Numeric | Khoảng `0x0`..`0xA` (0..10), Step `1` [Dec] | `0x7` | Menu ẩn | `0x9E2` |
| `0xB12` | `0B / 10 / 02` | 1B | ACS | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x9E3` |
| `0x9AA` | `09 / A0 / 0A` | 1B | URR | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9E4` |
| `0x9C2` | `09 / C0 / 02` | 1B | FER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9E5` |
| `0x9DA` | `09 / D0 / 0A` | 1B | NFER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9E6` |
| `0x9F2` | `09 / F0 / 02` | 1B | CER | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9E7` |
| `0xA0A` | `0A / 00 / 0A` | 1B | CTO | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9E8` |
| `0xA3A` | `0A / 30 / 0A` | 1B | SEFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9E9` |
| `0xA52` | `0A / 50 / 02` | 1B | SENFE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9EA` |
| `0xA6A` | `0A / 60 / 0A` | 1B | SECE | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9EB` |
| `0xA82` | `0A / 80 / 02` | 1B | PME SCI | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x9EC` |
| `0xA9A` | `0A / 90 / 0A` | 1B | Hot Plug | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9ED` |
| `0xAB2` | `0A / B0 / 02` | 1B | Advanced Error Reporting | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x9EE` |
| `0xACA` | `0A / C0 / 0A` | 1B | PCIe Speed | One Of | **`0x0` = Auto** · `0x1` = Gen1 · `0x2` = Gen2 · `0x3` = Gen3 | `0x0` (Auto) | Menu ẩn | `0x9EF` |
| `0xAE2` | `0A / E0 / 02` | 1B | Transmitter Half Swing | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9F0` |
| `0xBD1` | `0B / D0 / 01` | 2B (LE) | Detect Timeout | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn, Ẩn cứng | `0x9F1` |
| `0xD2F` | `0D / 20 / 0F` | 1B | Extra Bus Reserved | Numeric | Khoảng `0x0`..`0x7`, Step `1` [Dec] | `0x0` | Menu ẩn | `0x9F2` |
| `0xD5E` | `0D / 50 / 0E` | 2B (LE) | Reserved Memory | Numeric | Khoảng `0x1`..`0x18` (1..24), Step `1` [Dec] | `0xA` (10) | Menu ẩn | `0x9F3` |
| `0xD77` | `0D / 70 / 07` | 1B | Reserved I/O | Numeric | Khoảng `0x4`..`0x18` (4..24), Step `0x4` [Dec] | `0x4` | Menu ẩn | `0x9F4` |
| `0xBF6` | `0B / F0 / 06` | 1B | PCH PCIE24 LTR | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0x9F5` |
| `0xC26` | `0C / 20 / 06` | 1B | Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x9F6` |
| `0xC9D` | `0C / 90 / 0D` | 2B (LE) | Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x9F7` |
| `0xC3E` | `0C / 30 / 0E` | 1B | Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x9F8` |
| `0xC56` | `0C / 50 / 06` | 1B | Non Snoop Latency Override | One Of | `0x0` = Disabled · `0x1` = Manual · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0x9F9` |
| `0xCCD` | `0C / C0 / 0D` | 2B (LE) | Non Snoop Latency Value | Numeric | Khoảng `0x0`..`0x3FF` (0..1023), Step `1` [Dec] | `0x3C` (60) | Menu ẩn | `0x9FA` |
| `0xC6E` | `0C / 60 / 0E` | 1B | Non Snoop Latency Multiplier | One Of | `0x0` = 1 ns · `0x1` = 32 ns · **`0x2` = 1024 ns** · `0x3` = 32768 ns · `0x4` = 1048576 ns · `0x5` = 33554432 ns | `0x2` (1024 ns) | Menu ẩn | `0x9FB` |
| `0xCE6` | `0C / E0 / 06` | 1B | Force LTR Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9FC` |
| `0xC0E` | `0C / 00 / 0E` | 1B | PCIE24 LTR Lock | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x9FD` |
| `0xCFE` | `0C / F0 / 0E` | 1B | PCIE20 CLKREQ Mapping Override | One Of | **`0x0` = Default** · `0x1` = No CLKREQ · `0x2` = Custom number | `0x0` (Default) | Menu ẩn | `0x9FE` |
| `0xD16` | `0D / 10 / 06` | 1B | CLKREQ Number | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `0x0` [Dec] | `0x0` | Menu ẩn | `0x9FF` |

<a id="form-0x27cb"></a>
#### Form `0x27CB`: HD Audio Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > HD Audio Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 6

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xD78` | `0D / 70 / 08` | 1B | HD Audio | One Of | `0x0` = Disabled · `0x1` = Enabled · **`0x2` = Auto** | `0x2` (Auto) | Menu ẩn | `0xA01` |
| `0xD79` | `0D / 70 / 09` | 1B | Audio DSP | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xA02` |
| `0xD7A` | `0D / 70 / 0A` | 1B | Audio DSP Compliance Mode | One Of | **`0x0` = Non-UAA (IntelSST)** · `0x1` = UAA (HDA Inbox/IntelSST) | `0x0` (Non-UAA (IntelSST)) | Menu ẩn | `0xA03` |
| `0xD82` | `0D / 80 / 02` | 1B | HDA-Link Codec Select | One Of | **`0x0` = Platform Onboard** · `0x1` = External Kit | `0x0` (Platform Onboard) | Menu ẩn | `0xA04` |
| `0xD7B` | `0D / 70 / 0B` | 1B | iDisplay Audio Disconnect | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xA05` |
| `0xD7C` | `0D / 70 / 0C` | 1B | PME Enable | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xA06` |

<a id="form-0x27cc"></a>
#### Form `0x27CC`: HD Audio Advanced Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > HD Audio Configuration > HD Audio Advanced Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 6

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xD7D` | `0D / 70 / 0D` | 1B | I/O Buffer Ownership | One Of | **`0x0` = HD-Audio Link** · `0x1` = HD-Audio Link / I2S Port · `0x3` = I2S Port | `0x0` (HD-Audio Link) | Menu ẩn | `0xA09` |
| `0xD83` | `0D / 80 / 03` | 1B | I2S Configuration Select | One Of | **`0x0` = Disabled** · `0x1` = Realtek ALC298 · `0x2` = Realtek ALC286S · `0x3` = Analog Devices SSM4567 · `0x4` = 24bit 48kHz Master · `0x5` = 24bit 48kHz Slave · `0x6` = PCM 16bit 8kHz Master · `0x7` = PCM 16bit 8kHz Slave | `0x0` (Disabled) | Menu ẩn | `0xA0A` |
| `0xD7E` | `0D / 70 / 0E` | 1B | I/O Buffer Voltage Select | One Of | **`0x0` = 3.3V** · `0x1` = 1.8V | `0x0` (3.3V) | Menu ẩn | `0xA0B` |
| `0xD7F` | `0D / 70 / 0F` | 1B | HD Audio Link Frequency | One Of | `0x0` = 6 MHz · `0x1` = 12 MHz · **`0x2` = 24 MHz** | `0x2` (24 MHz) | Menu ẩn | `0xA0C` |
| `0xD80` | `0D / 80 / 00` | 1B | iDisplay Link Frequency | One Of | `0x3` = 48 MHz · **`0x4` = 96 MHz** | `0x4` (96 MHz) | Menu ẩn | `0xA0D` |
| `0xD81` | `0D / 80 / 01` | 1B | iDisplay Link T-Mode | One Of | **`0x0` = 2T Mode** · `0x1` = 1T Mode | `0x0` (2T Mode) | Menu ẩn | `0xA0E` |

<a id="form-0x27cd"></a>
#### Form `0x27CD`: HD Audio DSP Features Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > HD Audio Configuration > HD Audio DSP Features Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 33

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xD84` | `0D / 80 / 04` | 1B | DMIC | One Of | **`0x2` = 4 Mic Array** · `0x1` = 2 Mic Array · `0x3` = 1 Mic Array · `0x0` = Disabled | `0x2` (4 Mic Array) | Menu ẩn, Mờ có ĐK | `0xA0F` |
| `0xD85` | `0D / 80 / 05` | 1B | Bluetooth | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0xA10` |
| `0xD86` | `0D / 80 / 06` | 1B | I2S | One Of | **`0x0` = Disabled** · `0x1` = Enabled *[ẩn ĐK]* | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0xA11` |
| `0xD87` | `0D / 80 / 07` | 1B | WoV (Wake on Voice) | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA12` |
| `0xD88` | `0D / 80 / 08` | 1B | Bluetooth Sideband | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA13` |
| `0xD8C` | `0D / 80 / 0C` | 1B | BT Intel HFP | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn, Mờ có ĐK | `0xA14` |
| `0xD8D` | `0D / 80 / 0D` | 1B | BT Intel A2DP | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn, Mờ có ĐK | `0xA15` |
| `0xD89` | `0D / 80 / 09` | 1B | Codec based VAD | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA16` |
| `0xD8E` | `0D / 80 / 0E` | 1B | DSP based Speech Pre-Processing Disabled | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn, Mờ có ĐK | `0xA17` |
| `0xD8F` | `0D / 80 / 0F` | 1B | Voice Activity Detection | One Of | **`0x0` = Intel Wake on Voice** · `0x1` = Windows 10 Voice Activation | `0x0` (Intel Wake on Voice) | Menu ẩn | `0xA18` |
| `0xD90` | `0D / 90 / 00` | 1B | Waves Post-process | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA19` |
| `0xD91` | `0D / 90 / 01` | 1B | DTS | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA1A` |
| `0xD92` | `0D / 90 / 02` | 1B | IntelSST Speech | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA1B` |
| `0xD93` | `0D / 90 / 03` | 1B | Dolby | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA1C` |
| `0xD94` | `0D / 90 / 04` | 1B | Waves Pre-process | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA1D` |
| `0xD95` | `0D / 90 / 05` | 1B | Audyssey | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA1E` |
| `0xD96` | `0D / 90 / 06` | 1B | Maxim Smart AMP | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA1F` |
| `0xD97` | `0D / 90 / 07` | 1B | ForteMedia SAMSoft | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA20` |
| `0xD98` | `0D / 90 / 08` | 1B | Intel WoV | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn, Mờ có ĐK | `0xA21` |
| `0xD99` | `0D / 90 / 09` | 1B | Sound Research IP | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA22` |
| `0xD9A` | `0D / 90 / 0A` | 1B | Conexant Pre-Process | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA23` |
| `0xD9B` | `0D / 90 / 0B` | 1B | Conexant Smart Amp | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA24` |
| `0xD9C` | `0D / 90 / 0C` | 1B | Realtek Post-Process | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA25` |
| `0xD9D` | `0D / 90 / 0D` | 1B | Realtek Smart Amp | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA26` |
| `0xD9E` | `0D / 90 / 0E` | 1B | Icepower IP MFX sub module | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA27` |
| `0xD9F` | `0D / 90 / 0F` | 1B | Icepower IP EFX sub module | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA28` |
| `0xDA0` | `0D / A0 / 00` | 1B | Icepower IP SFX sub module | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA29` |
| `0xDAD` | `0D / A0 / 0D` | 1B | Custom Module 'Alpha' | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA2A` |
| `0xDB0` | `0D / B0 / 00` | String (36..36 ký tự, UTF-16LE) | 'Alpha' GUID: | String | Chuỗi UTF-16LE, dài 36..36 ký tự | — | Menu ẩn | `0xA2B` |
| `0xDAE` | `0D / A0 / 0E` | 1B | Custom Module 'Beta' | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA2C` |
| `0xDFA` | `0D / F0 / 0A` | String (36..36 ký tự, UTF-16LE) | 'Beta' GUID: | String | Chuỗi UTF-16LE, dài 36..36 ký tự | — | Menu ẩn | `0xA2D` |
| `0xDAF` | `0D / A0 / 0F` | 1B | Custom Module 'Gamma' | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA2E` |
| `0xE44` | `0E / 40 / 04` | String (36..36 ký tự, UTF-16LE) | 'Gamma' GUID: | String | Chuỗi UTF-16LE, dài 36..36 ký tự | — | Menu ẩn | `0xA2F` |

<a id="form-0x27ce"></a>
#### Form `0x27CE`: Security Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > Security Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 2

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x8B8` | `08 / B0 / 08` | 1B | RTC Lock | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0xA30` |
| `0x8B9` | `08 / B0 / 09` | 1B | BIOS Lock | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) / MFG: `0x0` | Menu ẩn | `0xA31` |

<a id="form-0x27cf"></a>
#### Form `0x27CF`: SerialIo Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 19

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x2BA` | `02 / B0 / 0A` | 1B | Touch Panel | One Of | **`0x0` = SPI Touch** · `0x1` = I2C Touch | `0x0` (SPI Touch) | Menu ẩn | `0xA32` |
| `0x2BB` | `02 / B0 / 0B` | 1B | BT/UART Mux Select | One Of | **`0x0` = UART Signal** · `0x1` = BT Signal | `0x0` (UART Signal) | Menu ẩn | `0xA33` |
| `0xEA8` | `0E / A0 / 08` | 1B | I2C0 Controller | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn, Mờ có ĐK | `0xA34` |
| `0xEA9` | `0E / A0 / 09` | 1B | I2C1 Controller | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn, Mờ có ĐK, Chung offset (2 mục) | `0xA35` |
| `0xEAA` | `0E / A0 / 0A` | 1B | I2C2 Controller | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK, Chung offset (2 mục) | `0xA36` |
| `0xEAB` | `0E / A0 / 0B` | 1B | I2C3 Controller | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK, Chung offset (2 mục) | `0xA37` |
| `0xEAC` | `0E / A0 / 0C` | 1B | I2C4 Controller | One Of | **`0x0` = Disabled** · `0x1` = Enabled in PCI Mode *[ẩn ĐK]* · `0x2` = Enabled in ACPI Mode | `0x0` (Disabled) | Menu ẩn, Chung offset (2 mục) | `0xA38` |
| `0xEAD` | `0E / A0 / 0D` | 1B | I2C5 Controller | One Of | **`0x0` = Disabled** · `0x1` = Enabled in PCI Mode *[ẩn ĐK]* · `0x2` = Enabled in ACPI Mode | `0x0` (Disabled) | Menu ẩn, Chung offset (2 mục) | `0xA39` |
| `0xEAE` | `0E / A0 / 0E` | 1B | SPI0 Controller | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK, Chung offset (2 mục) | `0xA3A` |
| `0xEAF` | `0E / A0 / 0F` | 1B | SPI1 Controller | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK, Chung offset (2 mục) | `0xA3B` |
| `0xEB0` | `0E / B0 / 00` | 1B | UART0 Controller | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK, Chung offset (2 mục) | `0xA3C` |
| `0xEB1` | `0E / B0 / 01` | 1B | UART1 Controller | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK, Chung offset (2 mục) | `0xA3D` |
| `0xEB2` | `0E / B0 / 02` | 1B | UART2 Controller | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK, Chung offset (2 mục) | `0xA3E` |
| `0xEB3` | `0E / B0 / 03` | 1B | GPIO Controller | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xA3F` |
| `0x294` | `02 / 90 / 04` | 1B | WITT/MITT Test Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled - I2C0 · `0x2` = Enabled - I2C1 · `0x3` = Enabled - I2C2 · `0x4` = Enabled - I2C3 · `0x5` = Enabled - I2C4 · `0x6` = Enabled - I2C5 · `0x7` = Enabled - SPI0 · `0x8` = Enabled - SPI1 | `0x0` (Disabled) | Menu ẩn | `0xA4C` |
| `0x295` | `02 / 90 / 05` | 1B | WITT/MITT Device selection | One Of | `0x0` = WITT · **`0x1` = MITT** | `0x1` (MITT) | Menu ẩn | `0xA4D` |
| `0x296` | `02 / 90 / 06` | 1B | UART Test Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled - UART0 · `0x2` = Enabled - UART1 · `0x3` = Enabled - UART2 | `0x0` (Disabled) | Menu ẩn | `0xA4E` |
| `0xEB5` | `0E / B0 / 05` | 1B | Additional Serial IO devices | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA4F` |
| `0xF02` | `0F / 00 / 02` | 1B | UCSI/UCMC device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xA51` |

<a id="form-0x27d0"></a>
#### Form `0x27D0`: SerialIO timing parameters *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > SerialIO timing parameters` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 16

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x29A` | `02 / 90 / 0A` | 1B | SerialIO timing parameters | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xA52` |
| `0x29B` | `02 / 90 / 0B` | 2B (LE) | StandardSpeed SCL High for I2C1 | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | `0x210` (528) | Menu ẩn | `0xA53` |
| `0x29D` | `02 / 90 / 0D` | 2B (LE) | StandardSpeed SCL Low for I2C1 | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | `0x280` (640) | Menu ẩn | `0xA54` |
| `0x29F` | `02 / 90 / 0F` | 2B (LE) | StandardSpeed SDA Hold for I2C1 | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | `0x1E` (30) | Menu ẩn | `0xA55` |
| `0x2A1` | `02 / A0 / 01` | 2B (LE) | FastSpeed SCL High for I2C1 | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | `0x80` (128) | Menu ẩn | `0xA56` |
| `0x2A3` | `02 / A0 / 03` | 2B (LE) | FastSpeed SCL Low for I2C1 | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | `0xA0` (160) | Menu ẩn | `0xA57` |
| `0x2A5` | `02 / A0 / 05` | 2B (LE) | FastSpeed SDA Hold for I2C1 | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | `0x1E` (30) | Menu ẩn | `0xA58` |
| `0x2A7` | `02 / A0 / 07` | 2B (LE) | FastSpeedPlus SCL High for I2C1 | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | `0x30` (48) | Menu ẩn | `0xA59` |
| `0x2A9` | `02 / A0 / 09` | 2B (LE) | FastSpeedPlus SCL Low for I2C1 | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | `0x40` (64) | Menu ẩn | `0xA5A` |
| `0x2AB` | `02 / A0 / 0B` | 2B (LE) | FastSpeedPlus SDA Hold for I2C1 | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | `0x1E` (30) | Menu ẩn | `0xA5B` |
| `0x2AD` | `02 / A0 / 0D` | 2B (LE) | D0->D3 idle timeout for I2C1 (screen off) | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `0x0` [Dec] | `0xC8` (200) | Menu ẩn | `0xA5C` |
| `0x2AF` | `02 / A0 / 0F` | 2B (LE) | D0->D3 idle timeout for I2C1 (screen on) | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `0x0` [Dec] | `0x7D0` (2000) | Menu ẩn | `0xA5D` |
| `0x2B1` | `02 / B0 / 01` | 2B (LE) | D0->D3 idle timeout for SPI1 (screen off) | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `0x0` [Dec] | `0xC8` (200) | Menu ẩn | `0xA5E` |
| `0x2B3` | `02 / B0 / 03` | 2B (LE) | D0->D3 idle timeout for SPI1 (screen on) | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `0x0` [Dec] | `0x7D0` (2000) | Menu ẩn | `0xA5F` |
| `0x2B5` | `02 / B0 / 05` | 2B (LE) | D0->D3 idle timeout for UART1 (screen off) | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `0x0` [Dec] | `0xC8` (200) | Menu ẩn | `0xA60` |
| `0x2B7` | `02 / B0 / 07` | 2B (LE) | D0->D3 idle timeout for UART1 (screen on) | Numeric | Khoảng `0x1`..`0x2710` (1..10000), Step `0x0` [Dec] | `0xC8` (200) | Menu ẩn | `0xA61` |

<a id="form-0x27d1"></a>
#### Form `0x27D1`: Serial IO I2C0 Settings *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO I2C0 Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 6

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xEB9` | `0E / B0 / 09` | 1B | I2C IO Voltage Select | One Of | **`0x0` = 3.3V** · `0x1` = 1.8V | `0x0` (3.3V) | Menu ẩn | `0xA62` |
| `0x27D` | `02 / 70 / 0D` | 1B | Connected device | One Of | **`0x0` = Disabled** · `0x1` = Synaptics Precision Touchpad · `0x2` = Synaptics Forcepad · `0x3` = SAR SX9306 Sensor *[ẩn ĐK]* · `0x4` = SAR SX9310 Sensor *[ẩn ĐK]* · `0x5` = Custom device | `0x0` (Disabled) | Menu ẩn | `0xA63` |
| `0x282` | `02 / 80 / 02` | 1B | Interrupt mode | One Of | `0x0` = GPIO Interrupt · **`0x1` = APIC Interrupt** | `0x1` (APIC Interrupt) | Menu ẩn | `0xA64` |
| `0x27E` | `02 / 70 / 0E` | 1B | Device's bus address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x0` | Menu ẩn | `0xA65` |
| `0x27F` | `02 / 70 / 0F` | 2B (LE) | Device's HID address | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Hex] | `0x0` | Menu ẩn | `0xA66` |
| `0x281` | `02 / 80 / 01` | 1B | Device's bus speed | One Of | **`0x0` = 100kHz** · `0x1` = 400kHz · `0x2` = 1MHz | `0x0` (100kHz) | Menu ẩn | `0xA67` |

<a id="form-0x27d2"></a>
#### Form `0x27D2`: Serial IO I2C1 Settings *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO I2C1 Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 7

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xEBA` | `0E / B0 / 0A` | 1B | I2C IO Voltage Select | One Of | **`0x0` = 3.3V** · `0x1` = 1.8V | `0x0` (3.3V) | Menu ẩn | `0xA68` |
| `0x283` | `02 / 80 / 03` | 1B | Connected device | One Of | **`0x0` = Disabled** · `0x1` = Atmel3432 TouchPanel · `0x2` = Atmel2952 TouchPanel · `0x3` = Elan2097 TouchPanel · `0x4` = N-Trig/Samsung 13.3" · `0x5` = N-Trig/Sharp 12.5" · `0x6` = WACOM9015 TouchPanel" · `0x7` = Custom device | `0x0` (Disabled) | Menu ẩn | `0xA69` |
| `0x284` | `02 / 80 / 04` | 1B | Interrupt mode | One Of | `0x0` = GPIO Interrupt · **`0x1` = APIC Interrupt** | `0x1` (APIC Interrupt) | Menu ẩn | `0xA6A` |
| `0x289` | `02 / 80 / 09` | 1B | Device's bus speed | One Of | `0x0` = 400kHz · **`0x1` = 1MHz** | `0x1` (1MHz) | Menu ẩn | `0xA6B` |
| `0x285` | `02 / 80 / 05` | 1B | Device's bus address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x0` | Menu ẩn | `0xA6C` |
| `0x286` | `02 / 80 / 06` | 2B (LE) | Device's HID address | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Hex] | `0x0` | Menu ẩn | `0xA6D` |
| `0x288` | `02 / 80 / 08` | 1B | Device's bus speed | One Of | **`0x0` = 100kHz** · `0x1` = 400kHz · `0x2` = 1MHz | `0x0` (100kHz) | Menu ẩn | `0xA6E` |

<a id="form-0x27d3"></a>
#### Form `0x27D3`: Serial IO I2C2 Settings *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO I2C2 Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 1

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xEBB` | `0E / B0 / 0B` | 1B | I2C IO Voltage Select | One Of | `0x0` = 3.3V · **`0x1` = 1.8V** | `0x1` (1.8V) | Menu ẩn | `0xA6F` |

<a id="form-0x27d4"></a>
#### Form `0x27D4`: Serial IO I2C3 Settings *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO I2C3 Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 1

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xEBC` | `0E / B0 / 0C` | 1B | I2C IO Voltage Select | One Of | `0x0` = 3.3V · **`0x1` = 1.8V** | `0x1` (1.8V) | Menu ẩn | `0xA70` |

<a id="form-0x27d5"></a>
#### Form `0x27D5`: Serial IO I2C4 Settings *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO I2C4 Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 1

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xEBD` | `0E / B0 / 0D` | 1B | I2C IO Voltage Select | One Of | **`0x0` = 3.3V** · `0x1` = 1.8V | `0x0` (3.3V) | Menu ẩn | `0xA71` |

<a id="form-0x27d6"></a>
#### Form `0x27D6`: Serial IO I2C5 Settings *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO I2C5 Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 1

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xEBE` | `0E / B0 / 0E` | 1B | I2C IO Voltage Select | One Of | **`0x0` = 3.3V** · `0x1` = 1.8V | `0x0` (3.3V) | Menu ẩn | `0xA72` |

<a id="form-0x27d7"></a>
#### Form `0x27D7`: Serial IO SPI0 Settings *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO SPI0 Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 1

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xEBF` | `0E / B0 / 0F` | 1B | ChipSelect polarity | One Of | `0x0` = Active Low · **`0x1` = Active High** | `0x1` (Active High) | Menu ẩn | `0xA73` |

<a id="form-0x27d8"></a>
#### Form `0x27D8`: Serial IO SPI1 Settings *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO SPI1 Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 3

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x299` | `02 / 90 / 09` | 1B | Finger Print Sensor | One Of | **`0x2` = Auto** · `0x1` = Enabled · `0x0` = Disabled | `0x2` (Auto) | Menu ẩn | `0xA74` |
| `0x28D` | `02 / 80 / 0D` | 1B | Finger Print Sensor | One Of | **`0x0` = Disabled** · `0x1` = FPC1011 · `0x2` = FPC1020 · `0x3` = VFSI6101 · `0x4` = Synaptics VFSI7500 · `0x5` = EGIS0300 · `0x6` = FPC1021 | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0xA75` |
| `0x28E` | `02 / 80 / 0E` | 1B | Interrupt mode | One Of | `0x0` = GPIO Interrupt · **`0x1` = APIC Interrupt** | `0x1` (APIC Interrupt) | Menu ẩn | `0xA76` |

<a id="form-0x27d9"></a>
#### Form `0x27D9`: Serial IO UART0 Settings *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO UART0 Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 4

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x28F` | `02 / 80 / 0F` | 1B | Bluetooth Device | One Of | **`0x0` = Disabled** · `0x1` = Intel Snowfield Peak · `0x2` = Broadcom BRCM 43241 | `0x0` (Disabled) | Menu ẩn | `0xA77` |
| `0x290` | `02 / 90 / 00` | 1B | BT Interrupt Mode | One Of | **`0x0` = GPIO Interrupt** · `0x1` = APIC Interrupt | `0x0` (GPIO Interrupt) | Menu ẩn | `0xA78` |
| `0x2BC` | `02 / B0 / 0C` | 1B | Wireless Charging Mode | One Of | **`0x0` = WC Disabled** · `0x1` = WC Enabled | `0x0` (WC Disabled) | Menu ẩn | `0xA79` |
| `0xEC1` | `0E / C0 / 01` | 1B | Hardware Flow Control | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0xA7A` |

<a id="form-0x27da"></a>
#### Form `0x27DA`: Serial IO UART1 Settings *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO UART1 Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 1

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xEC2` | `0E / C0 / 02` | 1B | Hardware Flow Control | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0xA7B` |

<a id="form-0x27db"></a>
#### Form `0x27DB`: Serial IO UART2 Settings *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > Serial IO UART2 Settings` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 1

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xEC3` | `0E / C0 / 03` | 1B | Hardware Flow Control | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0xA7C` |

<a id="form-0x27dc"></a>
#### Form `0x27DC`: GPIO Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SerialIo Configuration > GPIO Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 1

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xEB4` | `0E / B0 / 04` | 1B | GPIO IRQ Route | One Of | **`0xE` = IRQ14** · `0xF` = IRQ15 | `0xE` (IRQ14) | Menu ẩn | `0xA7D` |

<a id="form-0x27dd"></a>
#### Form `0x27DD`: SkyCam Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 33

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xE90` | `0E / 90 / 00` | 1B | SkyCam CIO2 Device | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xA7E` |
| `0x60` | `00 / 60 / 00` | 1B | Control Logic 0 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xA7F` |
| `0x61` | `00 / 60 / 01` | 1B | Control Logic 1 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xA81` |
| `0x62` | `00 / 60 / 02` | 1B | Control Logic 2 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xA83` |
| `0x63` | `00 / 60 / 03` | 1B | Control Logic 3 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xA85` |
| `0x64` | `00 / 60 / 04` | 1B | Link0 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xA87` |
| `0x65` | `00 / 60 / 05` | 1B | Link1 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xA89` |
| `0x66` | `00 / 60 / 06` | 1B | Link2 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xA8B` |
| `0x67` | `00 / 60 / 07` | 1B | Link3 | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xA8D` |
| `0x45` | `00 / 40 / 05` | 1B | PORT-A HS-RXEN / TEM-EN Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xA8F` |
| `0x46` | `00 / 40 / 06` | 1B | PORT-B HS-RXEN / TEM-EN Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xA90` |
| `0x47` | `00 / 40 / 07` | 1B | PORT-C HS-RXEN / TEM-EN Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xA91` |
| `0x48` | `00 / 40 / 08` | 1B | PORT-D HS-RXEN / TEM-EN Override | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xA92` |
| `0x4D` | `00 / 40 / 0D` | 1B | PORT-A CTLE | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0xA93` |
| `0x4E` | `00 / 40 / 0E` | 1B | PORT-B CTLE | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0xA94` |
| `0x4F` | `00 / 40 / 0F` | 1B | PORT-C/D CTLE | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0xA95` |
| `0x56` | `00 / 50 / 06` | 1B | PORT-A CTLE CAP Value | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Hex] | `0xE` (14) | Menu ẩn | `0xA96` |
| `0x59` | `00 / 50 / 09` | 1B | PORT-A CTLE RES Value | Numeric | Khoảng `0x0`..`0x1F` (0..31), Step `1` [Hex] | `0xD` (13) | Menu ẩn | `0xA97` |
| `0x57` | `00 / 50 / 07` | 1B | PORT-B CTLE CAP Value | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Hex] | `0xE` (14) | Menu ẩn | `0xA98` |
| `0x5A` | `00 / 50 / 0A` | 1B | PORT-B CTLE RES Value | Numeric | Khoảng `0x0`..`0x1F` (0..31), Step `1` [Hex] | `0xD` (13) | Menu ẩn | `0xA99` |
| `0x58` | `00 / 50 / 08` | 1B | PORT-C/D CTLE CAP Value | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Hex] | `0xE` (14) | Menu ẩn | `0xA9A` |
| `0x5B` | `00 / 50 / 0B` | 1B | PORT-C/D CTLE RES Value | Numeric | Khoảng `0x0`..`0x1F` (0..31), Step `1` [Hex] | `0xD` (13) | Menu ẩn | `0xA9B` |
| `0x49` | `00 / 40 / 09` | 1B | PORT-A TRIM | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0xA9C` |
| `0x4A` | `00 / 40 / 0A` | 1B | PORT-B TRIM | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0xA9D` |
| `0x4B` | `00 / 40 / 0B` | 1B | PORT-C TRIM | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0xA9E` |
| `0x4C` | `00 / 40 / 0C` | 1B | PORT-D TRIM | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0xA9F` |
| `0x50` | `00 / 50 / 00` | 2B (LE) | PORT-A Data Trim Value | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Hex] | `0xBBBB` (48059) | Menu ẩn | `0xAA0` |
| `0x52` | `00 / 50 / 02` | 2B (LE) | PORT-B Data Trim Value | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Hex] | `0xBBBB` (48059) | Menu ẩn | `0xAA1` |
| `0x54` | `00 / 50 / 04` | 2B (LE) | PORT-C/D Data Trim Value | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Hex] | `0xCCCC` (52428) | Menu ẩn | `0xAA2` |
| `0x5C` | `00 / 50 / 0C` | 1B | PORT-A Clk Trim Value | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Hex] | `0xA` (10) | Menu ẩn | `0xAA3` |
| `0x5D` | `00 / 50 / 0D` | 1B | PORT-B Clk Trim Value | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Hex] | `0xA` (10) | Menu ẩn | `0xAA4` |
| `0x5E` | `00 / 50 / 0E` | 1B | PORT-C Clk Trim Value | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Hex] | `0x9` | Menu ẩn | `0xAA5` |
| `0x5F` | `00 / 50 / 0F` | 1B | PORT-D Clk Trim Value | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Hex] | `0xA` (10) | Menu ẩn | `0xAA6` |

<a id="form-0x27de"></a>
#### Form `0x27DE`: SCS Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SCS Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 5

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xE91` | `0E / 90 / 01` | 1B | eMMC 5.0 Controller | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn, Mờ có ĐK | `0xAA7` |
| `0xE92` | `0E / 90 / 02` | 1B | eMMC 5.0 HS400 Mode | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn | `0xAA8` |
| `0xE93` | `0E / 90 / 03` | 1B | Driver Strength | One Of | `0x0` = 33 Ohm · **`0x1` = 40 Ohm** · `0x2` = 50 Ohm | `0x1` (40 Ohm) | Menu ẩn, Mờ có ĐK | `0xAA9` |
| `0xE94` | `0E / 90 / 04` | 1B | SDCard 3.0 Controller | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0xAAA` |
| `0xE95` | `0E / 90 / 05` | 1B | SDCard Sideband Events | One Of | **`0x0` = Disabled** · `0x1` = Use GPP_B17 · `0x2` = Use GPP_D10 | `0x0` (Disabled) | Menu ẩn | `0xAAB` |

<a id="form-0x27df"></a>
#### Form `0x27DF`: ISH Configuration *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > ISH Configuration` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 16

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xE96` | `0E / 90 / 06` | 1B | ISH Controller | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn, Mờ có ĐK | `0xAAC` |
| `0xEA5` | `0E / A0 / 05` | 1B | PDT Unlock Message | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xAAD` |
| `0xE97` | `0E / 90 / 07` | 1B | SPI | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xAAE` |
| `0xE98` | `0E / 90 / 08` | 1B | UART0 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn, Mờ có ĐK | `0xAAF` |
| `0xE99` | `0E / 90 / 09` | 1B | UART1 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn, Mờ có ĐK | `0xAB0` |
| `0xE9A` | `0E / 90 / 0A` | 1B | I2C0 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xAB1` |
| `0xE9B` | `0E / 90 / 0B` | 1B | I2C1 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xAB2` |
| `0xE9C` | `0E / 90 / 0C` | 1B | I2C2 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn, Mờ có ĐK | `0xAB3` |
| `0xE9D` | `0E / 90 / 0D` | 1B | GP_0 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xAB4` |
| `0xE9E` | `0E / 90 / 0E` | 1B | GP_1 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xAB5` |
| `0xE9F` | `0E / 90 / 0F` | 1B | GP_2 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xAB6` |
| `0xEA0` | `0E / A0 / 00` | 1B | GP_3 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xAB7` |
| `0xEA1` | `0E / A0 / 01` | 1B | GP_4 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xAB8` |
| `0xEA2` | `0E / A0 / 02` | 1B | GP_5 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xAB9` |
| `0xEA3` | `0E / A0 / 03` | 1B | GP_6 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xABA` |
| `0xEA4` | `0E / A0 / 04` | 1B | GP_7 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xABB` |

<a id="form-0x27e0"></a>
#### Form `0x27E0`: TraceHub Configuration Menu *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > TraceHub Configuration Menu` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 3

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xEC4` | `0E / C0 / 04` | 1B | TraceHub Enable Mode | One Of | **`0x0` = Disable** · `0x2` = Host Debugger | `0x0` (Disable) | Menu ẩn | `0xABC` |
| `0xEC5` | `0E / C0 / 05` | 1B | MemRegion 0 Buffer Size | One Of | `0x0` = None · **`0x1` = 1MB** · `0x2` = 8MB · `0x3` = 64MB · `0x4` = 128MB · `0x5` = 256MB · `0x6` = 512MB · `0x7` = 1GB | `0x1` (1MB) | Menu ẩn | `0xABD` |
| `0xEC6` | `0E / C0 / 06` | 1B | MemRegion 1 Buffer Size | One Of | `0x0` = None · **`0x1` = 1MB** · `0x2` = 8MB · `0x3` = 64MB · `0x4` = 128MB · `0x5` = 256MB · `0x6` = 512MB · `0x7` = 1GB | `0x1` (1MB) | Menu ẩn | `0xABE` |

<a id="form-0x27e1"></a>
#### Form `0x27E1`: Pch Thermal Throttling Control *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > Pch Thermal Throttling Control` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 30

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xEC7` | `0E / C0 / 07` | 1B | Thermal Throttling Level | One Of | **`0x1` = Suggested Setting** · `0x0` = Manual | `0x1` (Suggested Setting) | Menu ẩn | `0xABF` |
| `0xECE` | `0E / C0 / 0E` | 1B | Thermal Throttling | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xAC0` |
| `0xECF` | `0E / C0 / 0F` | 1B | TT State 13 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xAC1` |
| `0xED0` | `0E / D0 / 00` | 1B | Thermal Throttling Lock | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xAC2` |
| `0xEC8` | `0E / C0 / 08` | 2B (LE) | T0 Level | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn | `0xAC3` |
| `0xECA` | `0E / C0 / 0A` | 2B (LE) | T1 Level | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn | `0xAC4` |
| `0xECC` | `0E / C0 / 0C` | 2B (LE) | T2 Level | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn | `0xAC5` |
| `0xED1` | `0E / D0 / 01` | 1B | DMI Thermal Setting | One Of | **`0x1` = Suggested Setting** · `0x0` = Manual | `0x1` (Suggested Setting) | Menu ẩn | `0xAC6` |
| `0xED6` | `0E / D0 / 06` | 1B | DMI Thermal Sensor Autonomous Width | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xAC7` |
| `0xED2` | `0E / D0 / 02` | 1B | Thermal Sensor 0 Width | One Of | **`0x0` = x 4** · `0x1` = x 2 · `0x2` = x 1 | `0x0` (x 4) | Menu ẩn | `0xAC8` |
| `0xED3` | `0E / D0 / 03` | 1B | Thermal Sensor 1 Width | One Of | **`0x0` = x 4** · `0x1` = x 2 · `0x2` = x 1 | `0x0` (x 4) | Menu ẩn | `0xAC9` |
| `0xED4` | `0E / D0 / 04` | 1B | Thermal Sensor 2 Width | One Of | **`0x0` = x 4** · `0x1` = x 2 · `0x2` = x 1 | `0x0` (x 4) | Menu ẩn | `0xACA` |
| `0xED5` | `0E / D0 / 05` | 1B | Thermal Sensor 3 Width | One Of | **`0x0` = x 4** · `0x1` = x 2 · `0x2` = x 1 | `0x0` (x 4) | Menu ẩn | `0xACB` |
| `0xED7` | `0E / D0 / 07` | 1B | SATA Thermal Setting | One Of | **`0x1` = Suggested Setting** · `0x0` = Manual | `0x1` (Suggested Setting) | Menu ẩn | `0xACC` |
| `0xED8` | `0E / D0 / 08` | 1B | T1 Multipler | One Of | `0x0` = Disabled · **`0x1` = x 1** · `0x2` = x 2 · `0x3` = x 4 | `0x1` (x 1) | Menu ẩn | `0xACD` |
| `0xED9` | `0E / D0 / 09` | 1B | T2 Multipler | One Of | `0x0` = Disabled · `0x1` = x 1 · **`0x2` = x 2** · `0x3` = x 4 | `0x2` (x 2) | Menu ẩn | `0xACE` |
| `0xEDA` | `0E / D0 / 0A` | 1B | T3 Multipler | One Of | `0x0` = Disabled · `0x1` = x 1 · `0x2` = x 2 · **`0x3` = x 4** | `0x3` (x 4) | Menu ẩn | `0xACF` |
| `0xEDD` | `0E / D0 / 0D` | 1B | Alternate Fast Init Tdispatch | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xAD0` |
| `0xEDB` | `0E / D0 / 0B` | 1B | Tdispatch | One Of | **`0x0` = ~32us** · `0x1` = ~128us · `0x3` = ~8us | `0x0` (~32us) | Menu ẩn, Chung offset (2 mục) | `0xAD1` |
| `0xEDC` | `0E / D0 / 0C` | 1B | Tinactive | One Of | **`0x0` = ~32us** · `0x1` = ~128us · `0x3` = ~8us | `0x0` (~32us) | Menu ẩn, Chung offset (2 mục) | `0xAD2` |
| `0xEDB` | `0E / D0 / 0B` | 1B | Tdispatch | One Of | **`0x0` = ~32ms** · `0x1` = ~128ms · `0x3` = ~8ms | `0x0` (~32ms) | Menu ẩn, Chung offset (2 mục) | `0xAD3` |
| `0xEDC` | `0E / D0 / 0C` | 1B | Tinactive | One Of | **`0x0` = ~32ms** · `0x1` = ~128ms · `0x3` = ~8ms | `0x0` (~32ms) | Menu ẩn, Chung offset (2 mục) | `0xAD4` |
| `0xEDE` | `0E / D0 / 0E` | 1B | T1 Multipler | One Of | `0x0` = Disabled · **`0x1` = x 1** · `0x2` = x 2 · `0x3` = x 4 | `0x1` (x 1) | Menu ẩn | `0xAD5` |
| `0xEDF` | `0E / D0 / 0F` | 1B | T2 Multipler | One Of | `0x0` = Disabled · `0x1` = x 1 · **`0x2` = x 2** · `0x3` = x 4 | `0x2` (x 2) | Menu ẩn | `0xAD6` |
| `0xEE0` | `0E / E0 / 00` | 1B | T3 Multipler | One Of | `0x0` = Disabled · `0x1` = x 1 · `0x2` = x 2 · **`0x3` = x 4** | `0x3` (x 4) | Menu ẩn | `0xAD7` |
| `0xEE3` | `0E / E0 / 03` | 1B | Alternate Fast Init Tdispatch | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Menu ẩn | `0xAD8` |
| `0xEE1` | `0E / E0 / 01` | 1B | Tdispatch | One Of | **`0x0` = ~32us** · `0x1` = ~128us · `0x3` = ~8us | `0x0` (~32us) | Menu ẩn, Chung offset (2 mục) | `0xAD9` |
| `0xEE2` | `0E / E0 / 02` | 1B | Tinactive | One Of | **`0x0` = ~32us** · `0x1` = ~128us · `0x3` = ~8us | `0x0` (~32us) | Menu ẩn, Chung offset (2 mục) | `0xADA` |
| `0xEE1` | `0E / E0 / 01` | 1B | Tdispatch | One Of | **`0x0` = ~32ms** · `0x1` = ~128ms · `0x3` = ~8ms | `0x0` (~32ms) | Menu ẩn, Chung offset (2 mục) | `0xADB` |
| `0xEE2` | `0E / E0 / 02` | 1B | Tinactive | One Of | **`0x0` = ~32ms** · `0x1` = ~128ms · `0x3` = ~8ms | `0x0` (~32ms) | Menu ẩn, Chung offset (2 mục) | `0xADC` |

<a id="form-0x27e2"></a>
#### Form `0x27E2`: Link options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Link options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 39

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xD5` | `00 / D0 / 05` | 1B | Sensor Model | One Of | **`0x0` = IMX135** · `0x1` = OV5693 · `0x2` = IMX179 · `0x3` = OV8858 · `0x4` = OV2740-IVCAM · `0x5` = OV9728 · `0x6` = IMX188 · `0x7` = IMX208 · `0x8` = OV5670 · `0x9` = OV8865 · `0xA` = HM2051 · `0xFF` = User Custom | `0x0` (IMX135) | Menu ẩn | `0xADD` |
| `0xD6` | `00 / D0 / 06` | String (6..8 ký tự, UTF-16LE) | Custom HID | String | Chuỗi UTF-16LE, dài 6..8 ký tự | — | Menu ẩn | `0xADE` |
| `0x68` | `00 / 60 / 08` | 1B | Lanes Clock division | One Of | **`0x0` = 4 4 2 2** · `0x2` = 4 4 3 1 · `0x3` = 4 4 4 0 · `0x4` = 8 0 2 2 · `0x6` = 8 0 3 1 · `0x7` = 8 0 4 0 | `0x0` (4 4 2 2) | Menu ẩn, Chung offset (4 mục) | `0xADF` |
| `0x130` | `01 / 30 / 00` | 1B | CRD Version | One Of | `0x10` = PTC · `0x20` = CRD-D · **`0x30` = CRD-G** · `0x40` = Kilshon-PPV · `0x50` = CRD-G2 | `0x30` (CRD-G) | Menu ẩn | `0xAE0` |
| `0x13C` | `01 / 30 / 0C` | 1B | GPIO control | One Of | **`0xFF` = No Control Logic** · `0x0` = Control Logic 0 *[ẩn ĐK]* · `0x1` = Control Logic 1 *[ẩn ĐK]* · `0x2` = Control Logic 2 *[ẩn ĐK]* · `0x3` = Control Logic 3 *[ẩn ĐK]* | `0xFF` (No Control Logic) | Menu ẩn | `0xAE1` |
| `0xE8` | `00 / E0 / 08` | 1B | Camera position | One Of | `0x61` = Front · **`0x69` = Back** | `0x69` (Back) | Menu ẩn | `0xAE2` |
| `0x13D` | `01 / 30 / 0D` | 1B | Flash Support | One Of | **`0x0` = Driver default** · `0x2` = Disabled · `0x3` = Enabled | `0x0` (Driver default) | Menu ẩn | `0xAE3` |
| `0x13E` | `01 / 30 / 0E` | 1B | Rotation | One Of | **`0x0` = 0** · `0x2` = 90 · `0x4` = 180 · `0x6` = 270 | `0x0` (0) | Menu ẩn | `0xAE4` |
| `0xE9` | `00 / E0 / 09` | String (1..15 ký tự, UTF-16LE) | Camera module name | String | Chuỗi UTF-16LE, dài 1..15 ký tự | — | Menu ẩn, Mờ có ĐK | `0xAE5` |
| `0x131` | `01 / 30 / 01` | 1B | LaneUsed | One Of | `0x1` = x1 · `0x2` = x2 · `0x3` = x3 · **`0x4` = x4** · `0x8` = x8 | `0x4` (x4) | Menu ẩn | `0xAE6` |
| `0x138` | `01 / 30 / 08` | 4B (LE) | MCLK | One Of | `0x124F800` = 19.2 MHz · **`0x16E3600` = 24 MHz** · `0x1312D00` = 20 MHz | `0x16E3600` (24 MHz) | Menu ẩn | `0xAE7` |
| `0x132` | `01 / 30 / 02` | 1B | EEPROM Type | One Of | `0x0` = ROM_NONE · `0x1` = ROM_OTP · `0x2` = ROM_EEPROM_16K_64 · `0x3` = ROM_EEPROM_16K_16 · `0x4` = ROM_OTP_ACPI_ACPI · `0x5` = ROM_ACPI · `0x6` = ROM_EEPROM_BRCA016GWZ · `0x7` = ROM_EEPROM_24AA32 · **`0x8` = ROM_EEPROM_CAT24C08** · `0x9` = ROM_RESERVED1 · `0xA` = ROM_RESERVED2 | `0x8` (ROM_EEPROM_CAT24C08) | Menu ẩn | `0xAE8` |
| `0x133` | `01 / 30 / 03` | 1B | VCM Type | One Of | `0x0` = VCM_NONE · `0x1` = VCM_AD5823 · `0x2` = VCM_DW9714 · **`0x3` = VCM_AD5816** · `0x4` = VCM_DW9719 · `0x5` = VCM_DW9718 · `0x6` = VCM_RESERVED1 · `0x7` = VCM_RESERVED2 | `0x3` (VCM_AD5816) | Menu ẩn | `0xAE9` |
| `0x109` | `01 / 00 / 09` | 1B | Number of I2C Components | Numeric | Khoảng `0x0`..`0xC` (0..12), Step `1` [Dec] | `0x6` | Menu ẩn | `0xAEA` |
| `0x10A` | `01 / 00 / 0A` | 1B | I2C Channel | One Of | `0x0` = I2C0 · `0x1` = I2C1 · **`0x2` = I2C2** · `0x3` = I2C3 · `0x4` = I2C4 · `0x5` = I2C5 | `0x2` (I2C2) | Menu ẩn | `0xAEB` |
| `0x10B` | `01 / 00 / 0B` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x10` (16) | Menu ẩn | `0xAEC` |
| `0x123` | `01 / 20 / 03` | 1B | Device Type | One Of | **`0x0` = Sensor** · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x0` (Sensor) | Menu ẩn | `0xAED` |
| `0x10D` | `01 / 00 / 0D` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0xE` (14) | Menu ẩn | `0xAEE` |
| `0x124` | `01 / 20 / 04` | 1B | Device Type | One Of | `0x0` = Sensor · **`0x1` = VCM** · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x1` (VCM) | Menu ẩn | `0xAEF` |
| `0x10F` | `01 / 00 / 0F` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x50` (80) | Menu ẩn | `0xAF0` |
| `0x125` | `01 / 20 / 05` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · **`0x2` = EEPROM** · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x2` (EEPROM) | Menu ẩn | `0xAF1` |
| `0x111` | `01 / 10 / 01` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x51` (81) | Menu ẩn | `0xAF2` |
| `0x126` | `01 / 20 / 06` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · **`0x3` = EEPROM_EXT1** · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x3` (EEPROM_EXT1) | Menu ẩn | `0xAF3` |
| `0x113` | `01 / 10 / 03` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x52` (82) | Menu ẩn | `0xAF4` |
| `0x127` | `01 / 20 / 07` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · **`0x4` = EEPROM_EXT2** · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x4` (EEPROM_EXT2) | Menu ẩn | `0xAF5` |
| `0x115` | `01 / 10 / 05` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x53` (83) | Menu ẩn | `0xAF6` |
| `0x128` | `01 / 20 / 08` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · **`0x5` = EEPROM_EXT3** · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x5` (EEPROM_EXT3) | Menu ẩn | `0xAF7` |
| `0x117` | `01 / 10 / 07` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x54` (84) | Menu ẩn | `0xAF8` |
| `0x129` | `01 / 20 / 09` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · **`0x6` = EEPROM_EXT4** · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x6` (EEPROM_EXT4) | Menu ẩn | `0xAF9` |
| `0x119` | `01 / 10 / 09` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x55` (85) | Menu ẩn | `0xAFA` |
| `0x12A` | `01 / 20 / 0A` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · **`0x7` = EEPROM_EXT5** · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x7` (EEPROM_EXT5) | Menu ẩn | `0xAFB` |
| `0x11B` | `01 / 10 / 0B` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x56` (86) | Menu ẩn | `0xAFC` |
| `0x12B` | `01 / 20 / 0B` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · **`0x8` = EEPROM_EXT6** · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x8` (EEPROM_EXT6) | Menu ẩn | `0xAFD` |
| `0x11D` | `01 / 10 / 0D` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x57` (87) | Menu ẩn | `0xAFE` |
| `0x12C` | `01 / 20 / 0C` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · **`0x9` = EEPROM_EXT7** · `0xA` = IO Expander · `0xC` = Flash | `0x9` (EEPROM_EXT7) | Menu ẩn | `0xAFF` |
| `0x11F` | `01 / 10 / 0F` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x58` (88) | Menu ẩn | `0xB00` |
| `0x12D` | `01 / 20 / 0D` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · **`0xA` = IO Expander** · `0xC` = Flash | `0xA` (IO Expander) | Menu ẩn | `0xB01` |
| `0x121` | `01 / 20 / 01` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x59` (89) | Menu ẩn | `0xB02` |
| `0x12E` | `01 / 20 / 0E` | 1B | Device Type | One Of | **`0x0` = Sensor** · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x0` (Sensor) | Menu ẩn | `0xB03` |

<a id="form-0x27e3"></a>
#### Form `0x27E3`: Link options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Link options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 39

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x13F` | `01 / 30 / 0F` | 1B | Sensor Model | One Of | `0x0` = IMX135 · **`0x1` = OV5693** · `0x2` = IMX179 · `0x3` = OV8858 · `0x4` = OV2740-IVCAM · `0x5` = OV9728 · `0x6` = IMX188 · `0x7` = IMX208 · `0x8` = OV5670 · `0x9` = OV8865 · `0xA` = HM2051 · `0xFF` = User Custom | `0x1` (OV5693) | Menu ẩn | `0xB04` |
| `0x140` | `01 / 40 / 00` | String (6..8 ký tự, UTF-16LE) | Custom HID | String | Chuỗi UTF-16LE, dài 6..8 ký tự | — | Menu ẩn | `0xB05` |
| `0x68` | `00 / 60 / 08` | 1B | Lanes Clock division | One Of | **`0x0` = 4 4 2 2** · `0x2` = 4 4 3 1 · `0x3` = 4 4 4 0 · `0x4` = 8 0 2 2 · `0x6` = 8 0 3 1 · `0x7` = 8 0 4 0 | `0x0` (4 4 2 2) | Menu ẩn, Chung offset (4 mục) | `0xB06` |
| `0x19A` | `01 / 90 / 0A` | 1B | CRD Version | One Of | `0x10` = PTC · `0x20` = CRD-D · **`0x30` = CRD-G** · `0x40` = Kilshon-PPV · `0x50` = CRD-G2 | `0x30` (CRD-G) | Menu ẩn | `0xB07` |
| `0x1A6` | `01 / A0 / 06` | 1B | GPIO control | One Of | **`0xFF` = No Control Logic** · `0x0` = Control Logic 0 *[ẩn ĐK]* · `0x1` = Control Logic 1 *[ẩn ĐK]* · `0x2` = Control Logic 2 *[ẩn ĐK]* · `0x3` = Control Logic 3 *[ẩn ĐK]* | `0xFF` (No Control Logic) | Menu ẩn | `0xB08` |
| `0x152` | `01 / 50 / 02` | 1B | Camera position | One Of | **`0x61` = Front** · `0x69` = Back | `0x61` (Front) | Menu ẩn | `0xB09` |
| `0x1A7` | `01 / A0 / 07` | 1B | Flash Support | One Of | **`0x0` = Driver default** · `0x2` = Disabled · `0x3` = Enabled | `0x0` (Driver default) | Menu ẩn | `0xB0A` |
| `0x1A8` | `01 / A0 / 08` | 1B | Rotation | One Of | **`0x0` = 0** · `0x2` = 90 · `0x4` = 180 · `0x6` = 270 | `0x0` (0) | Menu ẩn | `0xB0B` |
| `0x153` | `01 / 50 / 03` | String (1..15 ký tự, UTF-16LE) | Camera module name | String | Chuỗi UTF-16LE, dài 1..15 ký tự | — | Menu ẩn | `0xB0C` |
| `0x19B` | `01 / 90 / 0B` | 1B | LaneUsed | One Of | `0x1` = x1 · **`0x2` = x2** · `0x3` = x3 · `0x4` = x4 | `0x2` (x2) | Menu ẩn | `0xB0D` |
| `0x1A2` | `01 / A0 / 02` | 4B (LE) | MCLK | One Of | **`0x124F800` = 19.2 MHz** · `0x16E3600` = 24 MHz · `0x1312D00` = 20 MHz | `0x124F800` (19.2 MHz) | Menu ẩn | `0xB0E` |
| `0x19C` | `01 / 90 / 0C` | 1B | EEPROM Type | One Of | `0x0` = ROM_NONE · `0x1` = ROM_OTP · `0x2` = ROM_EEPROM_16K_64 · `0x3` = ROM_EEPROM_16K_16 · `0x4` = ROM_OTP_ACPI_ACPI · `0x5` = ROM_ACPI · `0x6` = ROM_EEPROM_BRCA016GWZ · `0x7` = ROM_EEPROM_24AA32 · **`0x8` = ROM_EEPROM_CAT24C08** · `0x9` = ROM_RESERVED1 · `0xA` = ROM_RESERVED2 | `0x8` (ROM_EEPROM_CAT24C08) | Menu ẩn | `0xB0F` |
| `0x19D` | `01 / 90 / 0D` | 1B | VCM Type | One Of | `0x0` = VCM_NONE · **`0x1` = VCM_AD5823** · `0x2` = VCM_DW9714 · `0x3` = VCM_AD5816 · `0x4` = VCM_DW9719 · `0x5` = VCM_DW9718 · `0x6` = VCM_RESERVED1 · `0x7` = VCM_RESERVED2 | `0x1` (VCM_AD5823) | Menu ẩn | `0xB10` |
| `0x173` | `01 / 70 / 03` | 1B | Number of I2C Components | Numeric | Khoảng `0x0`..`0xC` (0..12), Step `1` [Dec] | `0x6` | Menu ẩn | `0xB11` |
| `0x174` | `01 / 70 / 04` | 1B | I2C Channel | One Of | `0x0` = I2C0 · `0x1` = I2C1 · `0x2` = I2C2 · **`0x3` = I2C3** · `0x4` = I2C4 · `0x5` = I2C5 | `0x3` (I2C3) | Menu ẩn | `0xB12` |
| `0x175` | `01 / 70 / 05` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x10` (16) | Menu ẩn | `0xB13` |
| `0x18D` | `01 / 80 / 0D` | 1B | Device Type | One Of | **`0x0` = Sensor** · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x0` (Sensor) | Menu ẩn | `0xB14` |
| `0x177` | `01 / 70 / 07` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0xC` (12) | Menu ẩn | `0xB15` |
| `0x18E` | `01 / 80 / 0E` | 1B | Device Type | One Of | `0x0` = Sensor · **`0x1` = VCM** · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x1` (VCM) | Menu ẩn | `0xB16` |
| `0x179` | `01 / 70 / 09` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x50` (80) | Menu ẩn | `0xB17` |
| `0x18F` | `01 / 80 / 0F` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · **`0x2` = EEPROM** · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x2` (EEPROM) | Menu ẩn | `0xB18` |
| `0x17B` | `01 / 70 / 0B` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x51` (81) | Menu ẩn | `0xB19` |
| `0x190` | `01 / 90 / 00` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · **`0x3` = EEPROM_EXT1** · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x3` (EEPROM_EXT1) | Menu ẩn | `0xB1A` |
| `0x17D` | `01 / 70 / 0D` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x52` (82) | Menu ẩn | `0xB1B` |
| `0x191` | `01 / 90 / 01` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · **`0x4` = EEPROM_EXT2** · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x4` (EEPROM_EXT2) | Menu ẩn | `0xB1C` |
| `0x17F` | `01 / 70 / 0F` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x53` (83) | Menu ẩn | `0xB1D` |
| `0x192` | `01 / 90 / 02` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · **`0x5` = EEPROM_EXT3** · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x5` (EEPROM_EXT3) | Menu ẩn | `0xB1E` |
| `0x181` | `01 / 80 / 01` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x54` (84) | Menu ẩn | `0xB1F` |
| `0x193` | `01 / 90 / 03` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · **`0x6` = EEPROM_EXT4** · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x6` (EEPROM_EXT4) | Menu ẩn | `0xB20` |
| `0x183` | `01 / 80 / 03` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x55` (85) | Menu ẩn | `0xB21` |
| `0x194` | `01 / 90 / 04` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · **`0x7` = EEPROM_EXT5** · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x7` (EEPROM_EXT5) | Menu ẩn | `0xB22` |
| `0x185` | `01 / 80 / 05` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x56` (86) | Menu ẩn | `0xB23` |
| `0x195` | `01 / 90 / 05` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · **`0x8` = EEPROM_EXT6** · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x8` (EEPROM_EXT6) | Menu ẩn | `0xB24` |
| `0x187` | `01 / 80 / 07` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x57` (87) | Menu ẩn | `0xB25` |
| `0x196` | `01 / 90 / 06` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · **`0x9` = EEPROM_EXT7** · `0xA` = IO Expander · `0xC` = Flash | `0x9` (EEPROM_EXT7) | Menu ẩn | `0xB26` |
| `0x189` | `01 / 80 / 09` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x58` (88) | Menu ẩn | `0xB27` |
| `0x197` | `01 / 90 / 07` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · **`0xA` = IO Expander** · `0xC` = Flash | `0xA` (IO Expander) | Menu ẩn | `0xB28` |
| `0x18B` | `01 / 80 / 0B` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x59` (89) | Menu ẩn | `0xB29` |
| `0x198` | `01 / 90 / 08` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · **`0xC` = Flash** | `0xC` (Flash) | Menu ẩn | `0xB2A` |

<a id="form-0x27e4"></a>
#### Form `0x27E4`: Link options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Link options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 39

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x1A9` | `01 / A0 / 09` | 1B | Sensor Model | One Of | **`0x0` = IMX135** · `0x1` = OV5693 · `0x2` = IMX179 · `0x3` = OV8858 · `0x4` = OV2740-IVCAM · `0x5` = OV9728 · `0x6` = IMX188 · `0x7` = IMX208 · `0x8` = OV5670 · `0x9` = OV8865 · `0xA` = HM2051 · `0xFF` = User Custom | `0x0` (IMX135) | Menu ẩn | `0xB2B` |
| `0x1AA` | `01 / A0 / 0A` | String (6..8 ký tự, UTF-16LE) | Custom HID | String | Chuỗi UTF-16LE, dài 6..8 ký tự | — | Menu ẩn | `0xB2C` |
| `0x68` | `00 / 60 / 08` | 1B | Lanes Clock division | One Of | **`0x0` = 4 4 2 2** · `0x2` = 4 4 3 1 · `0x3` = 4 4 4 0 · `0x4` = 8 0 2 2 · `0x6` = 8 0 3 1 · `0x7` = 8 0 4 0 | `0x0` (4 4 2 2) | Menu ẩn, Chung offset (4 mục) | `0xB2D` |
| `0x204` | `02 / 00 / 04` | 1B | CRD Version | One Of | `0x10` = PTC · `0x20` = CRD-D · **`0x30` = CRD-G** · `0x40` = Kilshon-PPV · `0x50` = CRD-G2 | `0x30` (CRD-G) | Menu ẩn | `0xB2E` |
| `0x210` | `02 / 10 / 00` | 1B | GPIO control | One Of | **`0xFF` = No Control Logic** · `0x0` = Control Logic 0 *[ẩn ĐK]* · `0x1` = Control Logic 1 *[ẩn ĐK]* · `0x2` = Control Logic 2 *[ẩn ĐK]* · `0x3` = Control Logic 3 *[ẩn ĐK]* | `0xFF` (No Control Logic) | Menu ẩn | `0xB2F` |
| `0x1BC` | `01 / B0 / 0C` | 1B | Camera position | One Of | `0x61` = Front · **`0x69` = Back** | `0x69` (Back) | Menu ẩn | `0xB30` |
| `0x211` | `02 / 10 / 01` | 1B | Flash Support | One Of | **`0x0` = Driver default** · `0x2` = Disabled · `0x3` = Enabled | `0x0` (Driver default) | Menu ẩn | `0xB31` |
| `0x212` | `02 / 10 / 02` | 1B | Rotation | One Of | **`0x0` = 0** · `0x2` = 90 · `0x4` = 180 · `0x6` = 270 | `0x0` (0) | Menu ẩn | `0xB32` |
| `0x1BD` | `01 / B0 / 0D` | String (1..15 ký tự, UTF-16LE) | Camera module name | String | Chuỗi UTF-16LE, dài 1..15 ký tự | — | Menu ẩn | `0xB33` |
| `0x205` | `02 / 00 / 05` | 1B | LaneUsed | One Of | `0x1` = x1 · `0x2` = x2 · `0x3` = x3 · **`0x4` = x4** | `0x4` (x4) | Menu ẩn | `0xB34` |
| `0x20C` | `02 / 00 / 0C` | 4B (LE) | MCLK | One Of | `0x124F800` = 19.2 MHz · **`0x16E3600` = 24 MHz** · `0x1312D00` = 20 MHz | `0x16E3600` (24 MHz) | Menu ẩn | `0xB35` |
| `0x206` | `02 / 00 / 06` | 1B | EEPROM Type | One Of | `0x0` = ROM_NONE · `0x1` = ROM_OTP · `0x2` = ROM_EEPROM_16K_64 · `0x3` = ROM_EEPROM_16K_16 · `0x4` = ROM_OTP_ACPI_ACPI · `0x5` = ROM_ACPI · `0x6` = ROM_EEPROM_BRCA016GWZ · `0x7` = ROM_EEPROM_24AA32 · **`0x8` = ROM_EEPROM_CAT24C08** · `0x9` = ROM_RESERVED1 · `0xA` = ROM_RESERVED2 | `0x8` (ROM_EEPROM_CAT24C08) | Menu ẩn | `0xB36` |
| `0x207` | `02 / 00 / 07` | 1B | VCM Type | One Of | `0x0` = VCM_NONE · `0x1` = VCM_AD5823 · `0x2` = VCM_DW9714 · **`0x3` = VCM_AD5816** · `0x4` = VCM_DW9719 · `0x5` = VCM_DW9718 · `0x6` = VCM_RESERVED1 · `0x7` = VCM_RESERVED2 | `0x3` (VCM_AD5816) | Menu ẩn | `0xB37` |
| `0x1DD` | `01 / D0 / 0D` | 1B | Number of I2C Components | Numeric | Khoảng `0x0`..`0xC` (0..12), Step `1` [Dec] | `0x6` | Menu ẩn | `0xB38` |
| `0x1DE` | `01 / D0 / 0E` | 1B | I2C Channel | One Of | `0x0` = I2C0 · `0x1` = I2C1 · **`0x2` = I2C2** · `0x3` = I2C3 · `0x4` = I2C4 · `0x5` = I2C5 | `0x2` (I2C2) | Menu ẩn | `0xB39` |
| `0x1DF` | `01 / D0 / 0F` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x10` (16) | Menu ẩn | `0xB3A` |
| `0x1F7` | `01 / F0 / 07` | 1B | Device Type | One Of | **`0x0` = Sensor** · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x0` (Sensor) | Menu ẩn | `0xB3B` |
| `0x1E1` | `01 / E0 / 01` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0xE` (14) | Menu ẩn | `0xB3C` |
| `0x1F8` | `01 / F0 / 08` | 1B | Device Type | One Of | `0x0` = Sensor · **`0x1` = VCM** · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x1` (VCM) | Menu ẩn | `0xB3D` |
| `0x1E3` | `01 / E0 / 03` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x50` (80) | Menu ẩn | `0xB3E` |
| `0x1F9` | `01 / F0 / 09` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · **`0x2` = EEPROM** · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x2` (EEPROM) | Menu ẩn | `0xB3F` |
| `0x1E5` | `01 / E0 / 05` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x51` (81) | Menu ẩn | `0xB40` |
| `0x1FA` | `01 / F0 / 0A` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · **`0x3` = EEPROM_EXT1** · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x3` (EEPROM_EXT1) | Menu ẩn | `0xB41` |
| `0x1E7` | `01 / E0 / 07` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x52` (82) | Menu ẩn | `0xB42` |
| `0x1FB` | `01 / F0 / 0B` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · **`0x4` = EEPROM_EXT2** · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x4` (EEPROM_EXT2) | Menu ẩn | `0xB43` |
| `0x1E9` | `01 / E0 / 09` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x53` (83) | Menu ẩn | `0xB44` |
| `0x1FC` | `01 / F0 / 0C` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · **`0x5` = EEPROM_EXT3** · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x5` (EEPROM_EXT3) | Menu ẩn | `0xB45` |
| `0x1EB` | `01 / E0 / 0B` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x54` (84) | Menu ẩn | `0xB46` |
| `0x1FD` | `01 / F0 / 0D` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · **`0x6` = EEPROM_EXT4** · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x6` (EEPROM_EXT4) | Menu ẩn | `0xB47` |
| `0x1ED` | `01 / E0 / 0D` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x55` (85) | Menu ẩn | `0xB48` |
| `0x1FE` | `01 / F0 / 0E` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · **`0x7` = EEPROM_EXT5** · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x7` (EEPROM_EXT5) | Menu ẩn | `0xB49` |
| `0x1EF` | `01 / E0 / 0F` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x56` (86) | Menu ẩn | `0xB4A` |
| `0x1FF` | `01 / F0 / 0F` | 1B | Device Type | One Of | **`0x0` = Sensor** · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x0` (Sensor) | Menu ẩn | `0xB4B` |
| `0x1F1` | `01 / F0 / 01` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x57` (87) | Menu ẩn | `0xB4C` |
| `0x200` | `02 / 00 / 00` | 1B | Device Type | One Of | **`0x0` = Sensor** · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x0` (Sensor) | Menu ẩn | `0xB4D` |
| `0x1F3` | `01 / F0 / 03` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x58` (88) | Menu ẩn | `0xB4E` |
| `0x201` | `02 / 00 / 01` | 1B | Device Type | One Of | **`0x0` = Sensor** · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x0` (Sensor) | Menu ẩn | `0xB4F` |
| `0x1F5` | `01 / F0 / 05` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x59` (89) | Menu ẩn | `0xB50` |
| `0x202` | `02 / 00 / 02` | 1B | Device Type | One Of | **`0x0` = Sensor** · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x0` (Sensor) | Menu ẩn | `0xB51` |

<a id="form-0x27e5"></a>
#### Form `0x27E5`: Link options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Link options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 39

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x213` | `02 / 10 / 03` | 1B | Sensor Model | One Of | `0x0` = IMX135 · **`0x1` = OV5693** · `0x2` = IMX179 · `0x3` = OV8858 · `0x4` = OV2740-IVCAM · `0x5` = OV9728 · `0x6` = IMX188 · `0x7` = IMX208 · `0x8` = OV5670 · `0x9` = OV8865 · `0xA` = HM2051 · `0xFF` = User Custom | `0x1` (OV5693) | Menu ẩn | `0xB52` |
| `0x214` | `02 / 10 / 04` | String (6..8 ký tự, UTF-16LE) | Custom HID | String | Chuỗi UTF-16LE, dài 6..8 ký tự | — | Menu ẩn | `0xB53` |
| `0x68` | `00 / 60 / 08` | 1B | Lanes Clock division | One Of | **`0x0` = 4 4 2 2** · `0x2` = 4 4 3 1 · `0x3` = 4 4 4 0 · `0x4` = 8 0 2 2 · `0x6` = 8 0 3 1 · `0x7` = 8 0 4 0 | `0x0` (4 4 2 2) | Menu ẩn, Chung offset (4 mục) | `0xB54` |
| `0x26E` | `02 / 60 / 0E` | 1B | CRD Version | One Of | `0x10` = PTC · `0x20` = CRD-D · **`0x30` = CRD-G** · `0x40` = Kilshon-PPV · `0x50` = CRD-G2 | `0x30` (CRD-G) | Menu ẩn | `0xB55` |
| `0x27A` | `02 / 70 / 0A` | 1B | GPIO control | One Of | **`0xFF` = No Control Logic** · `0x0` = Control Logic 0 *[ẩn ĐK]* · `0x1` = Control Logic 1 *[ẩn ĐK]* · `0x2` = Control Logic 2 *[ẩn ĐK]* · `0x3` = Control Logic 3 *[ẩn ĐK]* | `0xFF` (No Control Logic) | Menu ẩn | `0xB56` |
| `0x226` | `02 / 20 / 06` | 1B | Camera position | One Of | `0x61` = Front · **`0x69` = Back** | `0x69` (Back) | Menu ẩn | `0xB57` |
| `0x27B` | `02 / 70 / 0B` | 1B | Flash Support | One Of | **`0x0` = Driver default** · `0x2` = Disabled · `0x3` = Enabled | `0x0` (Driver default) | Menu ẩn | `0xB58` |
| `0x27C` | `02 / 70 / 0C` | 1B | Rotation | One Of | **`0x0` = 0** · `0x2` = 90 · `0x4` = 180 · `0x6` = 270 | `0x0` (0) | Menu ẩn | `0xB59` |
| `0x227` | `02 / 20 / 07` | String (1..15 ký tự, UTF-16LE) | Camera module name | String | Chuỗi UTF-16LE, dài 1..15 ký tự | — | Menu ẩn | `0xB5A` |
| `0x26F` | `02 / 60 / 0F` | 1B | LaneUsed | One Of | `0x1` = x1 · `0x2` = x2 · `0x3` = x3 · **`0x4` = x4** | `0x4` (x4) | Menu ẩn | `0xB5B` |
| `0x276` | `02 / 70 / 06` | 4B (LE) | MCLK | One Of | `0x124F800` = 19.2 MHz · **`0x16E3600` = 24 MHz** · `0x1312D00` = 20 MHz | `0x16E3600` (24 MHz) | Menu ẩn | `0xB5C` |
| `0x270` | `02 / 70 / 00` | 1B | EEPROM Type | One Of | `0x0` = ROM_NONE · `0x1` = ROM_OTP · `0x2` = ROM_EEPROM_16K_64 · `0x3` = ROM_EEPROM_16K_16 · `0x4` = ROM_OTP_ACPI_ACPI · `0x5` = ROM_ACPI · `0x6` = ROM_EEPROM_BRCA016GWZ · `0x7` = ROM_EEPROM_24AA32 · **`0x8` = ROM_EEPROM_CAT24C08** · `0x9` = ROM_RESERVED1 · `0xA` = ROM_RESERVED2 | `0x8` (ROM_EEPROM_CAT24C08) | Menu ẩn | `0xB5D` |
| `0x271` | `02 / 70 / 01` | 1B | VCM Type | One Of | `0x0` = VCM_NONE · `0x1` = VCM_AD5823 · `0x2` = VCM_DW9714 · **`0x3` = VCM_AD5816** · `0x4` = VCM_DW9719 · `0x5` = VCM_DW9718 · `0x6` = VCM_RESERVED1 · `0x7` = VCM_RESERVED2 | `0x3` (VCM_AD5816) | Menu ẩn | `0xB5E` |
| `0x247` | `02 / 40 / 07` | 1B | Number of I2C Components | Numeric | Khoảng `0x0`..`0xC` (0..12), Step `1` [Dec] | `0x6` | Menu ẩn | `0xB5F` |
| `0x248` | `02 / 40 / 08` | 1B | I2C Channel | One Of | `0x0` = I2C0 · `0x1` = I2C1 · `0x2` = I2C2 · **`0x3` = I2C3** · `0x4` = I2C4 · `0x5` = I2C5 | `0x3` (I2C3) | Menu ẩn | `0xB60` |
| `0x249` | `02 / 40 / 09` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x10` (16) | Menu ẩn | `0xB61` |
| `0x261` | `02 / 60 / 01` | 1B | Device Type | One Of | **`0x0` = Sensor** · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x0` (Sensor) | Menu ẩn | `0xB62` |
| `0x24B` | `02 / 40 / 0B` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0xC` (12) | Menu ẩn | `0xB63` |
| `0x262` | `02 / 60 / 02` | 1B | Device Type | One Of | `0x0` = Sensor · **`0x1` = VCM** · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x1` (VCM) | Menu ẩn | `0xB64` |
| `0x24D` | `02 / 40 / 0D` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x50` (80) | Menu ẩn | `0xB65` |
| `0x263` | `02 / 60 / 03` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · **`0x2` = EEPROM** · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x2` (EEPROM) | Menu ẩn | `0xB66` |
| `0x24F` | `02 / 40 / 0F` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x51` (81) | Menu ẩn | `0xB67` |
| `0x264` | `02 / 60 / 04` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · **`0x3` = EEPROM_EXT1** · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x3` (EEPROM_EXT1) | Menu ẩn | `0xB68` |
| `0x251` | `02 / 50 / 01` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x52` (82) | Menu ẩn | `0xB69` |
| `0x265` | `02 / 60 / 05` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · **`0x4` = EEPROM_EXT2** · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x4` (EEPROM_EXT2) | Menu ẩn | `0xB6A` |
| `0x253` | `02 / 50 / 03` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x53` (83) | Menu ẩn | `0xB6B` |
| `0x266` | `02 / 60 / 06` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · **`0x5` = EEPROM_EXT3** · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x5` (EEPROM_EXT3) | Menu ẩn | `0xB6C` |
| `0x255` | `02 / 50 / 05` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x54` (84) | Menu ẩn | `0xB6D` |
| `0x267` | `02 / 60 / 07` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · **`0x6` = EEPROM_EXT4** · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x6` (EEPROM_EXT4) | Menu ẩn | `0xB6E` |
| `0x257` | `02 / 50 / 07` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x55` (85) | Menu ẩn | `0xB6F` |
| `0x268` | `02 / 60 / 08` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · **`0x7` = EEPROM_EXT5** · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x7` (EEPROM_EXT5) | Menu ẩn | `0xB70` |
| `0x259` | `02 / 50 / 09` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x56` (86) | Menu ẩn | `0xB71` |
| `0x269` | `02 / 60 / 09` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · **`0x8` = EEPROM_EXT6** · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · `0xC` = Flash | `0x8` (EEPROM_EXT6) | Menu ẩn | `0xB72` |
| `0x25B` | `02 / 50 / 0B` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x57` (87) | Menu ẩn | `0xB73` |
| `0x26A` | `02 / 60 / 0A` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · **`0x9` = EEPROM_EXT7** · `0xA` = IO Expander · `0xC` = Flash | `0x9` (EEPROM_EXT7) | Menu ẩn | `0xB74` |
| `0x25D` | `02 / 50 / 0D` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x58` (88) | Menu ẩn | `0xB75` |
| `0x26B` | `02 / 60 / 0B` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · **`0xA` = IO Expander** · `0xC` = Flash | `0xA` (IO Expander) | Menu ẩn | `0xB76` |
| `0x25F` | `02 / 50 / 0F` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x59` (89) | Menu ẩn | `0xB77` |
| `0x26C` | `02 / 60 / 0C` | 1B | Device Type | One Of | `0x0` = Sensor · `0x1` = VCM · `0x2` = EEPROM · `0x3` = EEPROM_EXT1 · `0x4` = EEPROM_EXT2 · `0x5` = EEPROM_EXT3 · `0x6` = EEPROM_EXT4 · `0x7` = EEPROM_EXT5 · `0x8` = EEPROM_EXT6 · `0x9` = EEPROM_EXT7 · `0xA` = IO Expander · **`0xC` = Flash** | `0xC` (Flash) | Menu ẩn | `0xB78` |

<a id="form-0x27e6"></a>
#### Form `0x27E6`: Control Logic options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Control Logic options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 26

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x69` | `00 / 60 / 09` | 1B | Control Logic Type | One Of | `0x1` = Discrete · **`0x2` = PMIC_TPS68470** · `0x3` = PMIC_UP6641 · `0xFD` = PMIC_USER0 · `0xFE` = PMIC_USER1 | `0x2` (PMIC_TPS68470) | Menu ẩn | `0xB79` |
| `0x6A` | `00 / 60 / 0A` | 1B | CRD Version | One Of | `0x10` = PTC · `0x20` = CRD-D · **`0x30` = CRD-G** · `0x40` = Kilshon-PPV · `0x50` = CRD-G2 | `0x30` (CRD-G) | Menu ẩn | `0xB7A` |
| `0x6F` | `00 / 60 / 0F` | 1B | PMIC Flash Panel | One Of | **`0x21` = Front** · `0x29` = Back | `0x21` (Front) | Menu ẩn | `0xB7B` |
| `0x6C` | `00 / 60 / 0C` | 1B | I2C Channel | One Of | `0x0` = I2C0 · `0x1` = I2C1 · **`0x2` = I2C2** · `0x3` = I2C3 · `0x4` = I2C4 · `0x5` = I2C5 | `0x2` (I2C2) | Menu ẩn | `0xB7C` |
| `0x6D` | `00 / 60 / 0D` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x4D` (77) | Menu ẩn | `0xB7D` |
| `0x6B` | `00 / 60 / 0B` | 1B | Number of GPIO Pins | Numeric | Khoảng `0x0`..`0x4`, Step `1` [Dec] | `0x2` | Menu ẩn | `0xB7E` |
| `0x70` | `00 / 70 / 00` | 1B | Group Pad Number | Numeric | Khoảng `0x0`..`0x17` (0..23), Step `1` [Dec] | `0x16` (22) | Menu ẩn | `0xB7F` |
| `0x74` | `00 / 70 / 04` | 1B | Group Number | One Of | `0x0` = A · `0x1` = B · `0x2` = C · **`0x3` = D** · `0x4` = E · `0x5` = F · `0x6` = G | `0x3` (D) | Menu ẩn | `0xB80` |
| `0x78` | `00 / 70 / 08` | 1B | Function | One Of | **`0x0` = Reset** · `0xB` = Power_En · `0xC` = Clock_En · `0xD` = pLED_En | `0x0` (Reset) | Menu ẩn | `0xB81` |
| `0x7C` | `00 / 70 / 0C` | 1B | Active Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x1` | Menu ẩn | `0xB82` |
| `0x80` | `00 / 80 / 00` | 1B | Initial Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x0` | Menu ẩn | `0xB83` |
| `0x71` | `00 / 70 / 01` | 1B | Group Pad Number | Numeric | Khoảng `0x0`..`0x17` (0..23), Step `1` [Dec] | `0xB` (11) | Menu ẩn | `0xB84` |
| `0x75` | `00 / 70 / 05` | 1B | Group Number | One Of | `0x0` = A · `0x1` = B · `0x2` = C · **`0x3` = D** · `0x4` = E · `0x5` = F · `0x6` = G | `0x3` (D) | Menu ẩn | `0xB85` |
| `0x79` | `00 / 70 / 09` | 1B | Function | One Of | **`0x0` = Reset** · `0xB` = Power_En · `0xC` = Clock_En · `0xD` = pLED_En | `0x0` (Reset) | Menu ẩn | `0xB86` |
| `0x7D` | `00 / 70 / 0D` | 1B | Active Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x1` | Menu ẩn | `0xB87` |
| `0x81` | `00 / 80 / 01` | 1B | Initial Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x0` | Menu ẩn | `0xB88` |
| `0x72` | `00 / 70 / 02` | 1B | Group Pad Number | Numeric | Khoảng `0x0`..`0x17` (0..23), Step `1` [Dec] | `0xB` (11) | Menu ẩn | `0xB89` |
| `0x76` | `00 / 70 / 06` | 1B | Group Number | One Of | `0x0` = A · `0x1` = B · `0x2` = C · **`0x3` = D** · `0x4` = E · `0x5` = F · `0x6` = G | `0x3` (D) | Menu ẩn | `0xB8A` |
| `0x7A` | `00 / 70 / 0A` | 1B | Function | One Of | `0x0` = Reset · `0xB` = Power_En · **`0xC` = Clock_En** · `0xD` = pLED_En | `0xC` (Clock_En) | Menu ẩn | `0xB8B` |
| `0x7E` | `00 / 70 / 0E` | 1B | Active Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x1` | Menu ẩn | `0xB8C` |
| `0x82` | `00 / 80 / 02` | 1B | Initial Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x0` | Menu ẩn | `0xB8D` |
| `0x73` | `00 / 70 / 03` | 1B | Group Pad Number | Numeric | Khoảng `0x0`..`0x17` (0..23), Step `1` [Dec] | `0xB` (11) | Menu ẩn | `0xB8E` |
| `0x77` | `00 / 70 / 07` | 1B | Group Number | One Of | `0x0` = A · `0x1` = B · `0x2` = C · **`0x3` = D** · `0x4` = E · `0x5` = F · `0x6` = G | `0x3` (D) | Menu ẩn | `0xB8F` |
| `0x7B` | `00 / 70 / 0B` | 1B | Function | One Of | **`0x0` = Reset** · `0xB` = Power_En · `0xC` = Clock_En · `0xD` = pLED_En | `0x0` (Reset) | Menu ẩn | `0xB90` |
| `0x7F` | `00 / 70 / 0F` | 1B | Active Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x1` | Menu ẩn | `0xB91` |
| `0x83` | `00 / 80 / 03` | 1B | Initial Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x0` | Menu ẩn | `0xB92` |

<a id="form-0x27e7"></a>
#### Form `0x27E7`: Control Logic options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Control Logic options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 26

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x84` | `00 / 80 / 04` | 1B | Control Logic Type | One Of | `0x1` = Discrete · **`0x2` = PMIC_TPS68470** · `0x3` = PMIC_UP6641 · `0xFD` = PMIC_USER0 · `0xFE` = PMIC_USER1 | `0x2` (PMIC_TPS68470) | Menu ẩn | `0xB93` |
| `0x85` | `00 / 80 / 05` | 1B | CRD Version | One Of | `0x10` = PTC · `0x20` = CRD-D · **`0x30` = CRD-G** · `0x40` = Kilshon-PPV · `0x50` = CRD-G2 | `0x30` (CRD-G) | Menu ẩn | `0xB94` |
| `0x8A` | `00 / 80 / 0A` | 1B | PMIC Flash Panel | One Of | `0x21` = Front · **`0x29` = Back** | `0x29` (Back) | Menu ẩn | `0xB95` |
| `0x87` | `00 / 80 / 07` | 1B | I2C Channel | One Of | `0x0` = I2C0 · `0x1` = I2C1 · `0x2` = I2C2 · **`0x3` = I2C3** · `0x4` = I2C4 · `0x5` = I2C5 | `0x3` (I2C3) | Menu ẩn | `0xB96` |
| `0x88` | `00 / 80 / 08` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x49` (73) | Menu ẩn | `0xB97` |
| `0x86` | `00 / 80 / 06` | 1B | Number of GPIO Pins | Numeric | Khoảng `0x0`..`0x4`, Step `1` [Dec] | `0x2` | Menu ẩn | `0xB98` |
| `0x8B` | `00 / 80 / 0B` | 1B | Group Pad Number | Numeric | Khoảng `0x0`..`0x17` (0..23), Step `1` [Dec] | `0x16` (22) | Menu ẩn | `0xB99` |
| `0x8F` | `00 / 80 / 0F` | 1B | Group Number | One Of | `0x0` = A · `0x1` = B · `0x2` = C · **`0x3` = D** · `0x4` = E · `0x5` = F · `0x6` = G | `0x3` (D) | Menu ẩn | `0xB9A` |
| `0x93` | `00 / 90 / 03` | 1B | Function | One Of | **`0x0` = Reset** · `0xB` = Power_En · `0xC` = Clock_En · `0xD` = pLED_En | `0x0` (Reset) | Menu ẩn | `0xB9B` |
| `0x97` | `00 / 90 / 07` | 1B | Active Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x1` | Menu ẩn | `0xB9C` |
| `0x9B` | `00 / 90 / 0B` | 1B | Initial Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x0` | Menu ẩn | `0xB9D` |
| `0x8C` | `00 / 80 / 0C` | 1B | Group Pad Number | Numeric | Khoảng `0x0`..`0x17` (0..23), Step `1` [Dec] | `0xB` (11) | Menu ẩn | `0xB9E` |
| `0x90` | `00 / 90 / 00` | 1B | Group Number | One Of | `0x0` = A · `0x1` = B · `0x2` = C · **`0x3` = D** · `0x4` = E · `0x5` = F · `0x6` = G | `0x3` (D) | Menu ẩn | `0xB9F` |
| `0x94` | `00 / 90 / 04` | 1B | Function | One Of | **`0x0` = Reset** · `0xB` = Power_En · `0xC` = Clock_En · `0xD` = pLED_En | `0x0` (Reset) | Menu ẩn | `0xBA0` |
| `0x98` | `00 / 90 / 08` | 1B | Active Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x1` | Menu ẩn | `0xBA1` |
| `0x9C` | `00 / 90 / 0C` | 1B | Initial Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x0` | Menu ẩn | `0xBA2` |
| `0x8D` | `00 / 80 / 0D` | 1B | Group Pad Number | Numeric | Khoảng `0x0`..`0x17` (0..23), Step `1` [Dec] | `0xB` (11) | Menu ẩn | `0xBA3` |
| `0x91` | `00 / 90 / 01` | 1B | Group Number | One Of | `0x0` = A · `0x1` = B · `0x2` = C · **`0x3` = D** · `0x4` = E · `0x5` = F · `0x6` = G | `0x3` (D) | Menu ẩn | `0xBA4` |
| `0x95` | `00 / 90 / 05` | 1B | Function | One Of | **`0x0` = Reset** · `0xB` = Power_En · `0xC` = Clock_En · `0xD` = pLED_En | `0x0` (Reset) | Menu ẩn | `0xBA5` |
| `0x99` | `00 / 90 / 09` | 1B | Active Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x1` | Menu ẩn | `0xBA6` |
| `0x9D` | `00 / 90 / 0D` | 1B | Initial Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x0` | Menu ẩn | `0xBA7` |
| `0x8E` | `00 / 80 / 0E` | 1B | Group Pad Number | Numeric | Khoảng `0x0`..`0x17` (0..23), Step `1` [Dec] | `0xB` (11) | Menu ẩn | `0xBA8` |
| `0x92` | `00 / 90 / 02` | 1B | Group Number | One Of | `0x0` = A · `0x1` = B · `0x2` = C · **`0x3` = D** · `0x4` = E · `0x5` = F · `0x6` = G | `0x3` (D) | Menu ẩn | `0xBA9` |
| `0x96` | `00 / 90 / 06` | 1B | Function | One Of | **`0x0` = Reset** · `0xB` = Power_En · `0xC` = Clock_En · `0xD` = pLED_En | `0x0` (Reset) | Menu ẩn | `0xBAA` |
| `0x9A` | `00 / 90 / 0A` | 1B | Active Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x1` | Menu ẩn | `0xBAB` |
| `0x9E` | `00 / 90 / 0E` | 1B | Initial Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x0` | Menu ẩn | `0xBAC` |

<a id="form-0x27e8"></a>
#### Form `0x27E8`: Control Logic options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Control Logic options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 26

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x9F` | `00 / 90 / 0F` | 1B | Control Logic Type | One Of | `0x1` = Discrete · **`0x2` = PMIC_TPS68470** · `0x3` = PMIC_UP6641 · `0xFD` = PMIC_USER0 · `0xFE` = PMIC_USER1 | `0x2` (PMIC_TPS68470) | Menu ẩn | `0xBAD` |
| `0xA0` | `00 / A0 / 00` | 1B | CRD Version | One Of | `0x10` = PTC · `0x20` = CRD-D · **`0x30` = CRD-G** · `0x40` = Kilshon-PPV · `0x50` = CRD-G2 | `0x30` (CRD-G) | Menu ẩn | `0xBAE` |
| `0xA5` | `00 / A0 / 05` | 1B | PMIC Flash Panel | One Of | `0x21` = Front · **`0x29` = Back** | `0x29` (Back) | Menu ẩn | `0xBAF` |
| `0xA2` | `00 / A0 / 02` | 1B | I2C Channel | One Of | `0x0` = I2C0 · `0x1` = I2C1 · `0x2` = I2C2 · **`0x3` = I2C3** · `0x4` = I2C4 · `0x5` = I2C5 | `0x3` (I2C3) | Menu ẩn | `0xBB0` |
| `0xA3` | `00 / A0 / 03` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x49` (73) | Menu ẩn | `0xBB1` |
| `0xA1` | `00 / A0 / 01` | 1B | Number of GPIO Pins | Numeric | Khoảng `0x0`..`0x4`, Step `1` [Dec] | `0x2` | Menu ẩn | `0xBB2` |
| `0xA6` | `00 / A0 / 06` | 1B | Group Pad Number | Numeric | Khoảng `0x0`..`0x17` (0..23), Step `1` [Dec] | `0x16` (22) | Menu ẩn | `0xBB3` |
| `0xAA` | `00 / A0 / 0A` | 1B | Group Number | One Of | `0x0` = A · `0x1` = B · `0x2` = C · **`0x3` = D** · `0x4` = E · `0x5` = F · `0x6` = G | `0x3` (D) | Menu ẩn | `0xBB4` |
| `0xAE` | `00 / A0 / 0E` | 1B | Function | One Of | **`0x0` = Reset** · `0xB` = Power_En · `0xC` = Clock_En · `0xD` = pLED_En | `0x0` (Reset) | Menu ẩn | `0xBB5` |
| `0xB2` | `00 / B0 / 02` | 1B | Active Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x1` | Menu ẩn | `0xBB6` |
| `0xB6` | `00 / B0 / 06` | 1B | Initial Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x0` | Menu ẩn | `0xBB7` |
| `0xA7` | `00 / A0 / 07` | 1B | Group Pad Number | Numeric | Khoảng `0x0`..`0x17` (0..23), Step `1` [Dec] | `0xB` (11) | Menu ẩn | `0xBB8` |
| `0xAB` | `00 / A0 / 0B` | 1B | Group Number | One Of | `0x0` = A · `0x1` = B · `0x2` = C · **`0x3` = D** · `0x4` = E · `0x5` = F · `0x6` = G | `0x3` (D) | Menu ẩn | `0xBB9` |
| `0xAF` | `00 / A0 / 0F` | 1B | Function | One Of | **`0x0` = Reset** · `0xB` = Power_En · `0xC` = Clock_En · `0xD` = pLED_En | `0x0` (Reset) | Menu ẩn | `0xBBA` |
| `0xB3` | `00 / B0 / 03` | 1B | Active Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x1` | Menu ẩn | `0xBBB` |
| `0xB7` | `00 / B0 / 07` | 1B | Initial Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x0` | Menu ẩn | `0xBBC` |
| `0xA8` | `00 / A0 / 08` | 1B | Group Pad Number | Numeric | Khoảng `0x0`..`0x17` (0..23), Step `1` [Dec] | `0xB` (11) | Menu ẩn | `0xBBD` |
| `0xAC` | `00 / A0 / 0C` | 1B | Group Number | One Of | `0x0` = A · `0x1` = B · `0x2` = C · **`0x3` = D** · `0x4` = E · `0x5` = F · `0x6` = G | `0x3` (D) | Menu ẩn | `0xBBE` |
| `0xB0` | `00 / B0 / 00` | 1B | Function | One Of | **`0x0` = Reset** · `0xB` = Power_En · `0xC` = Clock_En · `0xD` = pLED_En | `0x0` (Reset) | Menu ẩn | `0xBBF` |
| `0xB4` | `00 / B0 / 04` | 1B | Active Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x1` | Menu ẩn | `0xBC0` |
| `0xB8` | `00 / B0 / 08` | 1B | Initial Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x0` | Menu ẩn | `0xBC1` |
| `0xA9` | `00 / A0 / 09` | 1B | Group Pad Number | Numeric | Khoảng `0x0`..`0x17` (0..23), Step `1` [Dec] | `0xB` (11) | Menu ẩn | `0xBC2` |
| `0xAD` | `00 / A0 / 0D` | 1B | Group Number | One Of | `0x0` = A · `0x1` = B · `0x2` = C · **`0x3` = D** · `0x4` = E · `0x5` = F · `0x6` = G | `0x3` (D) | Menu ẩn | `0xBC3` |
| `0xB1` | `00 / B0 / 01` | 1B | Function | One Of | **`0x0` = Reset** · `0xB` = Power_En · `0xC` = Clock_En · `0xD` = pLED_En | `0x0` (Reset) | Menu ẩn | `0xBC4` |
| `0xB5` | `00 / B0 / 05` | 1B | Active Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x1` | Menu ẩn | `0xBC5` |
| `0xB9` | `00 / B0 / 09` | 1B | Initial Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x0` | Menu ẩn | `0xBC6` |

<a id="form-0x27e9"></a>
#### Form `0x27E9`: Control Logic options *(Menu Ẩn)*

> **Đường dẫn:** `Setup > Advanced > Chipset > PCH-IO Configuration > SkyCam Configuration > Control Logic options` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 26

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0xBA` | `00 / B0 / 0A` | 1B | Control Logic Type | One Of | `0x1` = Discrete · **`0x2` = PMIC_TPS68470** · `0x3` = PMIC_UP6641 · `0xFD` = PMIC_USER0 · `0xFE` = PMIC_USER1 | `0x2` (PMIC_TPS68470) | Menu ẩn | `0xBC7` |
| `0xBB` | `00 / B0 / 0B` | 1B | CRD Version | One Of | `0x10` = PTC · `0x20` = CRD-D · **`0x30` = CRD-G** · `0x40` = Kilshon-PPV · `0x50` = CRD-G2 | `0x30` (CRD-G) | Menu ẩn | `0xBC8` |
| `0xC0` | `00 / C0 / 00` | 1B | PMIC Flash Panel | One Of | `0x21` = Front · **`0x29` = Back** | `0x29` (Back) | Menu ẩn | `0xBC9` |
| `0xBD` | `00 / B0 / 0D` | 1B | I2C Channel | One Of | `0x0` = I2C0 · `0x1` = I2C1 · `0x2` = I2C2 · **`0x3` = I2C3** · `0x4` = I2C4 · `0x5` = I2C5 | `0x3` (I2C3) | Menu ẩn | `0xBCA` |
| `0xBE` | `00 / B0 / 0E` | 2B (LE) | I2C Address | Numeric | Khoảng `0x0`..`0x7F` (0..127), Step `1` [Hex] | `0x49` (73) | Menu ẩn | `0xBCB` |
| `0xBC` | `00 / B0 / 0C` | 1B | Number of GPIO Pins | Numeric | Khoảng `0x0`..`0x4`, Step `1` [Dec] | `0x2` | Menu ẩn | `0xBCC` |
| `0xC1` | `00 / C0 / 01` | 1B | Group Pad Number | Numeric | Khoảng `0x0`..`0x17` (0..23), Step `1` [Dec] | `0x16` (22) | Menu ẩn | `0xBCD` |
| `0xC5` | `00 / C0 / 05` | 1B | Group Number | One Of | `0x0` = A · `0x1` = B · `0x2` = C · **`0x3` = D** · `0x4` = E · `0x5` = F · `0x6` = G | `0x3` (D) | Menu ẩn | `0xBCE` |
| `0xC9` | `00 / C0 / 09` | 1B | Function | One Of | **`0x0` = Reset** · `0xB` = Power_En · `0xC` = Clock_En · `0xD` = pLED_En | `0x0` (Reset) | Menu ẩn | `0xBCF` |
| `0xCD` | `00 / C0 / 0D` | 1B | Active Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x1` | Menu ẩn | `0xBD0` |
| `0xD1` | `00 / D0 / 01` | 1B | Initial Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x0` | Menu ẩn | `0xBD1` |
| `0xC2` | `00 / C0 / 02` | 1B | Group Pad Number | Numeric | Khoảng `0x0`..`0x17` (0..23), Step `1` [Dec] | `0xB` (11) | Menu ẩn | `0xBD2` |
| `0xC6` | `00 / C0 / 06` | 1B | Group Number | One Of | `0x0` = A · `0x1` = B · `0x2` = C · **`0x3` = D** · `0x4` = E · `0x5` = F · `0x6` = G | `0x3` (D) | Menu ẩn | `0xBD3` |
| `0xCA` | `00 / C0 / 0A` | 1B | Function | One Of | **`0x0` = Reset** · `0xB` = Power_En · `0xC` = Clock_En · `0xD` = pLED_En | `0x0` (Reset) | Menu ẩn | `0xBD4` |
| `0xCE` | `00 / C0 / 0E` | 1B | Active Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x1` | Menu ẩn | `0xBD5` |
| `0xD2` | `00 / D0 / 02` | 1B | Initial Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x0` | Menu ẩn | `0xBD6` |
| `0xC3` | `00 / C0 / 03` | 1B | Group Pad Number | Numeric | Khoảng `0x0`..`0x17` (0..23), Step `1` [Dec] | `0xB` (11) | Menu ẩn | `0xBD7` |
| `0xC7` | `00 / C0 / 07` | 1B | Group Number | One Of | `0x0` = A · `0x1` = B · `0x2` = C · **`0x3` = D** · `0x4` = E · `0x5` = F · `0x6` = G | `0x3` (D) | Menu ẩn | `0xBD8` |
| `0xCB` | `00 / C0 / 0B` | 1B | Function | One Of | **`0x0` = Reset** · `0xB` = Power_En · `0xC` = Clock_En · `0xD` = pLED_En | `0x0` (Reset) | Menu ẩn | `0xBD9` |
| `0xCF` | `00 / C0 / 0F` | 1B | Active Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x1` | Menu ẩn | `0xBDA` |
| `0xD3` | `00 / D0 / 03` | 1B | Initial Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x0` | Menu ẩn | `0xBDB` |
| `0xC4` | `00 / C0 / 04` | 1B | Group Pad Number | Numeric | Khoảng `0x0`..`0x17` (0..23), Step `1` [Dec] | `0xB` (11) | Menu ẩn | `0xBDC` |
| `0xC8` | `00 / C0 / 08` | 1B | Group Number | One Of | `0x0` = A · `0x1` = B · `0x2` = C · **`0x3` = D** · `0x4` = E · `0x5` = F · `0x6` = G | `0x3` (D) | Menu ẩn | `0xBDD` |
| `0xCC` | `00 / C0 / 0C` | 1B | Function | One Of | **`0x0` = Reset** · `0xB` = Power_En · `0xC` = Clock_En · `0xD` = pLED_En | `0x0` (Reset) | Menu ẩn | `0xBDE` |
| `0xD0` | `00 / D0 / 00` | 1B | Active Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x1` | Menu ẩn | `0xBDF` |
| `0xD4` | `00 / D0 / 04` | 1B | Initial Value | Numeric | Khoảng `0x0`..`0x1`, Step `1` [Dec] | `0x0` | Menu ẩn | `0xBE0` |

<a id="form-0x2826"></a>
#### Form `0x2826`: Secure Boot

> **Đường dẫn:** `Setup > Security > Secure Boot` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 1

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x102F` | `10 / 20 / 0F` | 1B | CSM Support | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Mờ có ĐK | `0x281D` |

<a id="form-0x2715"></a>
#### Form `0x2715`: Boot

> **Đường dẫn:** `Setup > Boot` · **VarStore:** `Setup` (`0x01`) · **Số tùy chọn:** 43

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | Bootup NumLock State | One Of | **`0x1` = On** · `0x0` = Off | `0x1` (On) | Ẩn cứng, Chung offset (2 mục) | `0xBE5` |
| `0x8` | `00 / 00 / 08` | 1B | The Foreground Color of Hotkey Message | One Of | **`0x0` = Black** · `0x1` = Blue · `0x2` = Green · `0x3` = Cyan · `0x4` = Red · `0x5` = Magenta · `0x6` = Brown · `0x7` = Light Gray · `0x8` = Dark Gray · `0x9` = Light Blue · `0xA` = Light Green · `0xB` = Light Cyan · `0xC` = Light Red · `0xD` = Light Magenta · `0xE` = Yellow · `0xF` = White | `0x0` (Black) | Ẩn cứng | `0xBE6` |
| `0x9` | `00 / 00 / 09` | 1B | The Background Color of Hotkey Message | One Of | `0x0` = Black · `0x1` = Blue · `0x2` = Green · `0x3` = Cyan · `0x4` = Red · `0x5` = Magenta · `0x6` = Brown · `0x7` = Light Gray · `0x8` = Dark Gray · `0x9` = Light Blue · `0xA` = Light Green · `0xB` = Light Cyan · `0xC` = Light Red · `0xD` = Light Magenta · `0xE` = Yellow · **`0xF` = White** | `0xF` (White) | Ẩn cứng | `0xBE7` |
| `0xA` | `00 / 00 / 0A` | 1B | Hotkey Message in Logo | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0xBE8` |
| `0xB` | `00 / 00 / 0B` | 1B | Boot Procedure Message | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0xBE9` |
| `0x10BB` | `10 / B0 / 0B` | 1B | Boot Mode Select | One Of | `0x0` = LEGACY · `0x1` = UEFI · **`0x2` = DUAL** | `0x2` (DUAL) | Hiển thị | `0xBEF` |
| `0x10BC` | `10 / B0 / 0C` | 1B | HDD special boot instance | One Of | **`0x0` = Boot Option #1** · `0x1` = Boot Option #2 · `0x2` = Boot Option #3 · `0x3` = Boot Option #4 · `0x4` = Boot Option #5 · `0x5` = Boot Option #6 · `0x6` = Boot Option #7 · `0x7` = Boot Option #8 · `0x8` = Boot Option #9 · `0x9` = Boot Option #10 · `0xA` = Boot Option #11 · `0xB` = Boot Option #12 · `0xC` = Boot Option #13 · `0xD` = Boot Option #14 · `0xE` = Boot Option #15 · `0xF` = Boot Option #16 | `0x0` (Boot Option #1) | Hiển thị | `0xBF0` |
| `0x10BD` | `10 / B0 / 0D` | 1B | CD/DVD special boot instance | One Of | **`0x0` = Boot Option #1** · `0x1` = Boot Option #2 · `0x2` = Boot Option #3 · `0x3` = Boot Option #4 · `0x4` = Boot Option #5 · `0x5` = Boot Option #6 · `0x6` = Boot Option #7 · `0x7` = Boot Option #8 · `0x8` = Boot Option #9 · `0x9` = Boot Option #10 · `0xA` = Boot Option #11 · `0xB` = Boot Option #12 · `0xC` = Boot Option #13 · `0xD` = Boot Option #14 · `0xE` = Boot Option #15 · `0xF` = Boot Option #16 | `0x0` (Boot Option #1) | Hiển thị | `0xBF1` |
| `0x10BE` | `10 / B0 / 0E` | 1B | USB Hard Disk special boot instance | One Of | **`0x0` = Boot Option #1** · `0x1` = Boot Option #2 · `0x2` = Boot Option #3 · `0x3` = Boot Option #4 · `0x4` = Boot Option #5 · `0x5` = Boot Option #6 · `0x6` = Boot Option #7 · `0x7` = Boot Option #8 · `0x8` = Boot Option #9 · `0x9` = Boot Option #10 · `0xA` = Boot Option #11 · `0xB` = Boot Option #12 · `0xC` = Boot Option #13 · `0xD` = Boot Option #14 · `0xE` = Boot Option #15 · `0xF` = Boot Option #16 | `0x0` (Boot Option #1) | Hiển thị | `0xBF2` |
| `0x10BF` | `10 / B0 / 0F` | 1B | USB CD/DVD special boot instance | One Of | **`0x0` = Boot Option #1** · `0x1` = Boot Option #2 · `0x2` = Boot Option #3 · `0x3` = Boot Option #4 · `0x4` = Boot Option #5 · `0x5` = Boot Option #6 · `0x6` = Boot Option #7 · `0x7` = Boot Option #8 · `0x8` = Boot Option #9 · `0x9` = Boot Option #10 · `0xA` = Boot Option #11 · `0xB` = Boot Option #12 · `0xC` = Boot Option #13 · `0xD` = Boot Option #14 · `0xE` = Boot Option #15 · `0xF` = Boot Option #16 | `0x0` (Boot Option #1) | Hiển thị | `0xBF3` |
| `0x10C0` | `10 / C0 / 00` | 1B | USB Key special boot instance | One Of | **`0x0` = Boot Option #1** · `0x1` = Boot Option #2 · `0x2` = Boot Option #3 · `0x3` = Boot Option #4 · `0x4` = Boot Option #5 · `0x5` = Boot Option #6 · `0x6` = Boot Option #7 · `0x7` = Boot Option #8 · `0x8` = Boot Option #9 · `0x9` = Boot Option #10 · `0xA` = Boot Option #11 · `0xB` = Boot Option #12 · `0xC` = Boot Option #13 · `0xD` = Boot Option #14 · `0xE` = Boot Option #15 · `0xF` = Boot Option #16 | `0x0` (Boot Option #1) | Hiển thị | `0xBF4` |
| `0x10C1` | `10 / C0 / 01` | 1B | USB Floppy special boot instance | One Of | **`0x0` = Boot Option #1** · `0x1` = Boot Option #2 · `0x2` = Boot Option #3 · `0x3` = Boot Option #4 · `0x4` = Boot Option #5 · `0x5` = Boot Option #6 · `0x6` = Boot Option #7 · `0x7` = Boot Option #8 · `0x8` = Boot Option #9 · `0x9` = Boot Option #10 · `0xA` = Boot Option #11 · `0xB` = Boot Option #12 · `0xC` = Boot Option #13 · `0xD` = Boot Option #14 · `0xE` = Boot Option #15 · `0xF` = Boot Option #16 | `0x0` (Boot Option #1) | Hiển thị | `0xBF5` |
| `0x10C2` | `10 / C0 / 02` | 1B | Network special boot instance | One Of | **`0x0` = Boot Option #1** · `0x1` = Boot Option #2 · `0x2` = Boot Option #3 · `0x3` = Boot Option #4 · `0x4` = Boot Option #5 · `0x5` = Boot Option #6 · `0x6` = Boot Option #7 · `0x7` = Boot Option #8 · `0x8` = Boot Option #9 · `0x9` = Boot Option #10 · `0xA` = Boot Option #11 · `0xB` = Boot Option #12 · `0xC` = Boot Option #13 · `0xD` = Boot Option #14 · `0xE` = Boot Option #15 · `0xF` = Boot Option #16 | `0x0` (Boot Option #1) | Hiển thị | `0xBF6` |
| `0x10D3` | `10 / D0 / 03` | 2B (LE) | UEFI Boot Option #1 | One Of | **`0x0` = Hard Disk** · `0x1` = CD/DVD · `0x2` = USB Hard Disk · `0x3` = USB CD/DVD · `0x4` = USB Key · `0x5` = USB Floppy · `0x6` = Network · `0x7` = UEFI AP · `0x8` = Disabled | `0x0` (Hard Disk) | Ẩn có ĐK | `0xBF7` |
| `0x10D5` | `10 / D0 / 05` | 2B (LE) | UEFI Boot Option #2 | One Of | `0x0` = Hard Disk · **`0x1` = CD/DVD** · `0x2` = USB Hard Disk · `0x3` = USB CD/DVD · `0x4` = USB Key · `0x5` = USB Floppy · `0x6` = Network · `0x7` = UEFI AP · `0x8` = Disabled | `0x1` (CD/DVD) | Ẩn có ĐK | `0xBF8` |
| `0x10D7` | `10 / D0 / 07` | 2B (LE) | UEFI Boot Option #3 | One Of | `0x0` = Hard Disk · `0x1` = CD/DVD · **`0x2` = USB Hard Disk** · `0x3` = USB CD/DVD · `0x4` = USB Key · `0x5` = USB Floppy · `0x6` = Network · `0x7` = UEFI AP · `0x8` = Disabled | `0x2` (USB Hard Disk) | Ẩn có ĐK | `0xBF9` |
| `0x10D9` | `10 / D0 / 09` | 2B (LE) | UEFI Boot Option #4 | One Of | `0x0` = Hard Disk · `0x1` = CD/DVD · `0x2` = USB Hard Disk · **`0x3` = USB CD/DVD** · `0x4` = USB Key · `0x5` = USB Floppy · `0x6` = Network · `0x7` = UEFI AP · `0x8` = Disabled | `0x3` (USB CD/DVD) | Ẩn có ĐK | `0xBFA` |
| `0x10DB` | `10 / D0 / 0B` | 2B (LE) | UEFI Boot Option #5 | One Of | `0x0` = Hard Disk · `0x1` = CD/DVD · `0x2` = USB Hard Disk · `0x3` = USB CD/DVD · **`0x4` = USB Key** · `0x5` = USB Floppy · `0x6` = Network · `0x7` = UEFI AP · `0x8` = Disabled | `0x4` (USB Key) | Ẩn có ĐK | `0xBFB` |
| `0x10DD` | `10 / D0 / 0D` | 2B (LE) | UEFI Boot Option #6 | One Of | `0x0` = Hard Disk · `0x1` = CD/DVD · `0x2` = USB Hard Disk · `0x3` = USB CD/DVD · `0x4` = USB Key · **`0x5` = USB Floppy** · `0x6` = Network · `0x7` = UEFI AP · `0x8` = Disabled | `0x5` (USB Floppy) | Ẩn có ĐK | `0xBFC` |
| `0x10DF` | `10 / D0 / 0F` | 2B (LE) | UEFI Boot Option #7 | One Of | `0x0` = Hard Disk · `0x1` = CD/DVD · `0x2` = USB Hard Disk · `0x3` = USB CD/DVD · `0x4` = USB Key · `0x5` = USB Floppy · **`0x6` = Network** · `0x7` = UEFI AP · `0x8` = Disabled | `0x6` (Network) | Ẩn có ĐK | `0xBFD` |
| `0x10E1` | `10 / E0 / 01` | 2B (LE) | UEFI Boot Option #8 | One Of | `0x0` = Hard Disk · `0x1` = CD/DVD · `0x2` = USB Hard Disk · `0x3` = USB CD/DVD · `0x4` = USB Key · `0x5` = USB Floppy · `0x6` = Network · **`0x7` = UEFI AP** · `0x8` = Disabled | `0x7` (UEFI AP) | Ẩn có ĐK | `0xBFE` |
| `0x10C3` | `10 / C0 / 03` | 2B (LE) | Legacy Boot Option #1 | One Of | **`0x0` = Hard Disk** · `0x1` = CD/DVD · `0x2` = USB Hard Disk · `0x3` = USB CD/DVD · `0x4` = USB Key · `0x5` = USB Floppy · `0x6` = Network · `0x7` = Disabled | `0x0` (Hard Disk) | Ẩn có ĐK | `0xBFF` |
| `0x10C5` | `10 / C0 / 05` | 2B (LE) | Legacy Boot Option #2 | One Of | `0x0` = Hard Disk · **`0x1` = CD/DVD** · `0x2` = USB Hard Disk · `0x3` = USB CD/DVD · `0x4` = USB Key · `0x5` = USB Floppy · `0x6` = Network · `0x7` = Disabled | `0x1` (CD/DVD) | Ẩn có ĐK | `0xC00` |
| `0x10C7` | `10 / C0 / 07` | 2B (LE) | Legacy Boot Option #3 | One Of | `0x0` = Hard Disk · `0x1` = CD/DVD · **`0x2` = USB Hard Disk** · `0x3` = USB CD/DVD · `0x4` = USB Key · `0x5` = USB Floppy · `0x6` = Network · `0x7` = Disabled | `0x2` (USB Hard Disk) | Ẩn có ĐK | `0xC01` |
| `0x10C9` | `10 / C0 / 09` | 2B (LE) | Legacy Boot Option #4 | One Of | `0x0` = Hard Disk · `0x1` = CD/DVD · `0x2` = USB Hard Disk · **`0x3` = USB CD/DVD** · `0x4` = USB Key · `0x5` = USB Floppy · `0x6` = Network · `0x7` = Disabled | `0x3` (USB CD/DVD) | Ẩn có ĐK | `0xC02` |
| `0x10CB` | `10 / C0 / 0B` | 2B (LE) | Legacy Boot Option #5 | One Of | `0x0` = Hard Disk · `0x1` = CD/DVD · `0x2` = USB Hard Disk · `0x3` = USB CD/DVD · **`0x4` = USB Key** · `0x5` = USB Floppy · `0x6` = Network · `0x7` = Disabled | `0x4` (USB Key) | Ẩn có ĐK | `0xC03` |
| `0x10CD` | `10 / C0 / 0D` | 2B (LE) | Legacy Boot Option #6 | One Of | `0x0` = Hard Disk · `0x1` = CD/DVD · `0x2` = USB Hard Disk · `0x3` = USB CD/DVD · `0x4` = USB Key · **`0x5` = USB Floppy** · `0x6` = Network · `0x7` = Disabled | `0x5` (USB Floppy) | Ẩn có ĐK | `0xC04` |
| `0x10CF` | `10 / C0 / 0F` | 2B (LE) | Legacy Boot Option #7 | One Of | `0x0` = Hard Disk · `0x1` = CD/DVD · `0x2` = USB Hard Disk · `0x3` = USB CD/DVD · `0x4` = USB Key · `0x5` = USB Floppy · **`0x6` = Network** · `0x7` = Disabled | `0x6` (Network) | Ẩn có ĐK | `0xC05` |
| `0x10E5` | `10 / E0 / 05` | 2B (LE) | Dual Boot Option #1 | One Of | `0x0` = UEFI Hard Disk · `0x1` = UEFI CD/DVD · `0x2` = UEFI USB Hard Disk · `0x3` = UEFI USB CD/DVD · `0x4` = UEFI USB Key · `0x5` = UEFI USB Floppy · `0x6` = UEFI Network · `0x7` = UEFI AP · **`0x8` = Hard Disk** · `0x9` = CD/DVD · `0xA` = USB Hard Disk · `0xB` = USB CD/DVD · `0xC` = USB Key · `0xD` = USB Floppy · `0xE` = Network · `0xF` = Disabled | `0x8` (Hard Disk) | Ẩn có ĐK | `0xC06` |
| `0x10E7` | `10 / E0 / 07` | 2B (LE) | Dual Boot Option #2 | One Of | `0x0` = UEFI Hard Disk · `0x1` = UEFI CD/DVD · `0x2` = UEFI USB Hard Disk · `0x3` = UEFI USB CD/DVD · `0x4` = UEFI USB Key · `0x5` = UEFI USB Floppy · `0x6` = UEFI Network · `0x7` = UEFI AP · `0x8` = Hard Disk · **`0x9` = CD/DVD** · `0xA` = USB Hard Disk · `0xB` = USB CD/DVD · `0xC` = USB Key · `0xD` = USB Floppy · `0xE` = Network · `0xF` = Disabled | `0x9` (CD/DVD) | Ẩn có ĐK | `0xC07` |
| `0x10E9` | `10 / E0 / 09` | 2B (LE) | Dual Boot Option #3 | One Of | `0x0` = UEFI Hard Disk · `0x1` = UEFI CD/DVD · `0x2` = UEFI USB Hard Disk · `0x3` = UEFI USB CD/DVD · `0x4` = UEFI USB Key · `0x5` = UEFI USB Floppy · `0x6` = UEFI Network · `0x7` = UEFI AP · `0x8` = Hard Disk · `0x9` = CD/DVD · **`0xA` = USB Hard Disk** · `0xB` = USB CD/DVD · `0xC` = USB Key · `0xD` = USB Floppy · `0xE` = Network · `0xF` = Disabled | `0xA` (USB Hard Disk) | Ẩn có ĐK | `0xC08` |
| `0x10EB` | `10 / E0 / 0B` | 2B (LE) | Dual Boot Option #4 | One Of | `0x0` = UEFI Hard Disk · `0x1` = UEFI CD/DVD · `0x2` = UEFI USB Hard Disk · `0x3` = UEFI USB CD/DVD · `0x4` = UEFI USB Key · `0x5` = UEFI USB Floppy · `0x6` = UEFI Network · `0x7` = UEFI AP · `0x8` = Hard Disk · `0x9` = CD/DVD · `0xA` = USB Hard Disk · **`0xB` = USB CD/DVD** · `0xC` = USB Key · `0xD` = USB Floppy · `0xE` = Network · `0xF` = Disabled | `0xB` (USB CD/DVD) | Ẩn có ĐK | `0xC09` |
| `0x10ED` | `10 / E0 / 0D` | 2B (LE) | Dual Boot Option #5 | One Of | `0x0` = UEFI Hard Disk · `0x1` = UEFI CD/DVD · `0x2` = UEFI USB Hard Disk · `0x3` = UEFI USB CD/DVD · `0x4` = UEFI USB Key · `0x5` = UEFI USB Floppy · `0x6` = UEFI Network · `0x7` = UEFI AP · `0x8` = Hard Disk · `0x9` = CD/DVD · `0xA` = USB Hard Disk · `0xB` = USB CD/DVD · **`0xC` = USB Key** · `0xD` = USB Floppy · `0xE` = Network · `0xF` = Disabled | `0xC` (USB Key) | Ẩn có ĐK | `0xC0A` |
| `0x10EF` | `10 / E0 / 0F` | 2B (LE) | Dual Boot Option #6 | One Of | `0x0` = UEFI Hard Disk · `0x1` = UEFI CD/DVD · `0x2` = UEFI USB Hard Disk · `0x3` = UEFI USB CD/DVD · `0x4` = UEFI USB Key · `0x5` = UEFI USB Floppy · `0x6` = UEFI Network · `0x7` = UEFI AP · `0x8` = Hard Disk · `0x9` = CD/DVD · `0xA` = USB Hard Disk · `0xB` = USB CD/DVD · `0xC` = USB Key · **`0xD` = USB Floppy** · `0xE` = Network · `0xF` = Disabled | `0xD` (USB Floppy) | Ẩn có ĐK | `0xC0B` |
| `0x10F1` | `10 / F0 / 01` | 2B (LE) | Dual Boot Option #7 | One Of | `0x0` = UEFI Hard Disk · `0x1` = UEFI CD/DVD · `0x2` = UEFI USB Hard Disk · `0x3` = UEFI USB CD/DVD · `0x4` = UEFI USB Key · `0x5` = UEFI USB Floppy · `0x6` = UEFI Network · `0x7` = UEFI AP · `0x8` = Hard Disk · `0x9` = CD/DVD · `0xA` = USB Hard Disk · `0xB` = USB CD/DVD · `0xC` = USB Key · `0xD` = USB Floppy · **`0xE` = Network** · `0xF` = Disabled | `0xE` (Network) | Ẩn có ĐK | `0xC0C` |
| `0x10F3` | `10 / F0 / 03` | 2B (LE) | Dual Boot Option #8 | One Of | **`0x0` = UEFI Hard Disk** · `0x1` = UEFI CD/DVD · `0x2` = UEFI USB Hard Disk · `0x3` = UEFI USB CD/DVD · `0x4` = UEFI USB Key · `0x5` = UEFI USB Floppy · `0x6` = UEFI Network · `0x7` = UEFI AP · `0x8` = Hard Disk · `0x9` = CD/DVD · `0xA` = USB Hard Disk · `0xB` = USB CD/DVD · `0xC` = USB Key · `0xD` = USB Floppy · `0xE` = Network · `0xF` = Disabled | `0x0` (UEFI Hard Disk) | Ẩn có ĐK | `0xC0D` |
| `0x10F5` | `10 / F0 / 05` | 2B (LE) | Dual Boot Option #9 | One Of | `0x0` = UEFI Hard Disk · **`0x1` = UEFI CD/DVD** · `0x2` = UEFI USB Hard Disk · `0x3` = UEFI USB CD/DVD · `0x4` = UEFI USB Key · `0x5` = UEFI USB Floppy · `0x6` = UEFI Network · `0x7` = UEFI AP · `0x8` = Hard Disk · `0x9` = CD/DVD · `0xA` = USB Hard Disk · `0xB` = USB CD/DVD · `0xC` = USB Key · `0xD` = USB Floppy · `0xE` = Network · `0xF` = Disabled | `0x1` (UEFI CD/DVD) | Ẩn có ĐK | `0xC0E` |
| `0x10F7` | `10 / F0 / 07` | 2B (LE) | Dual Boot Option #10 | One Of | `0x0` = UEFI Hard Disk · `0x1` = UEFI CD/DVD · **`0x2` = UEFI USB Hard Disk** · `0x3` = UEFI USB CD/DVD · `0x4` = UEFI USB Key · `0x5` = UEFI USB Floppy · `0x6` = UEFI Network · `0x7` = UEFI AP · `0x8` = Hard Disk · `0x9` = CD/DVD · `0xA` = USB Hard Disk · `0xB` = USB CD/DVD · `0xC` = USB Key · `0xD` = USB Floppy · `0xE` = Network · `0xF` = Disabled | `0x2` (UEFI USB Hard Disk) | Ẩn có ĐK | `0xC0F` |
| `0x10F9` | `10 / F0 / 09` | 2B (LE) | Dual Boot Option #11 | One Of | `0x0` = UEFI Hard Disk · `0x1` = UEFI CD/DVD · `0x2` = UEFI USB Hard Disk · **`0x3` = UEFI USB CD/DVD** · `0x4` = UEFI USB Key · `0x5` = UEFI USB Floppy · `0x6` = UEFI Network · `0x7` = UEFI AP · `0x8` = Hard Disk · `0x9` = CD/DVD · `0xA` = USB Hard Disk · `0xB` = USB CD/DVD · `0xC` = USB Key · `0xD` = USB Floppy · `0xE` = Network · `0xF` = Disabled | `0x3` (UEFI USB CD/DVD) | Ẩn có ĐK | `0xC10` |
| `0x10FB` | `10 / F0 / 0B` | 2B (LE) | Dual Boot Option #12 | One Of | `0x0` = UEFI Hard Disk · `0x1` = UEFI CD/DVD · `0x2` = UEFI USB Hard Disk · `0x3` = UEFI USB CD/DVD · **`0x4` = UEFI USB Key** · `0x5` = UEFI USB Floppy · `0x6` = UEFI Network · `0x7` = UEFI AP · `0x8` = Hard Disk · `0x9` = CD/DVD · `0xA` = USB Hard Disk · `0xB` = USB CD/DVD · `0xC` = USB Key · `0xD` = USB Floppy · `0xE` = Network · `0xF` = Disabled | `0x4` (UEFI USB Key) | Ẩn có ĐK | `0xC11` |
| `0x10FD` | `10 / F0 / 0D` | 2B (LE) | Dual Boot Option #13 | One Of | `0x0` = UEFI Hard Disk · `0x1` = UEFI CD/DVD · `0x2` = UEFI USB Hard Disk · `0x3` = UEFI USB CD/DVD · `0x4` = UEFI USB Key · **`0x5` = UEFI USB Floppy** · `0x6` = UEFI Network · `0x7` = UEFI AP · `0x8` = Hard Disk · `0x9` = CD/DVD · `0xA` = USB Hard Disk · `0xB` = USB CD/DVD · `0xC` = USB Key · `0xD` = USB Floppy · `0xE` = Network · `0xF` = Disabled | `0x5` (UEFI USB Floppy) | Ẩn có ĐK | `0xC12` |
| `0x10FF` | `10 / F0 / 0F` | 2B (LE) | Dual Boot Option #14 | One Of | `0x0` = UEFI Hard Disk · `0x1` = UEFI CD/DVD · `0x2` = UEFI USB Hard Disk · `0x3` = UEFI USB CD/DVD · `0x4` = UEFI USB Key · `0x5` = UEFI USB Floppy · **`0x6` = UEFI Network** · `0x7` = UEFI AP · `0x8` = Hard Disk · `0x9` = CD/DVD · `0xA` = USB Hard Disk · `0xB` = USB CD/DVD · `0xC` = USB Key · `0xD` = USB Floppy · `0xE` = Network · `0xF` = Disabled | `0x6` (UEFI Network) | Ẩn có ĐK | `0xC13` |
| `0x1101` | `11 / 00 / 01` | 2B (LE) | Dual Boot Option #15 | One Of | `0x0` = UEFI Hard Disk · `0x1` = UEFI CD/DVD · `0x2` = UEFI USB Hard Disk · `0x3` = UEFI USB CD/DVD · `0x4` = UEFI USB Key · `0x5` = UEFI USB Floppy · `0x6` = UEFI Network · **`0x7` = UEFI AP** · `0x8` = Hard Disk · `0x9` = CD/DVD · `0xA` = USB Hard Disk · `0xB` = USB CD/DVD · `0xC` = USB Key · `0xD` = USB Floppy · `0xE` = Network · `0xF` = Disabled | `0x7` (UEFI AP) | Ẩn có ĐK | `0xC14` |

#### Biến Nội Bộ Không Tên Trong VarStore `Setup` (41 mục)

> Các mục `Numeric`/`Checkbox` không có tên dưới đây nằm trong block ẩn của `Save & Exit` / `Boot`, dùng cho biểu thức điều kiện (`Suppress If` / `Gray Out If`).

| Offset | RU.efi (`Pg/Row/Col`) | Size | Form nguồn | Loại | Khoảng giá trị | Mặc định | Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x2CB` | `02 / C0 / 0B` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xCFF` |
| `0x2FC` | `02 / F0 / 0C` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Chung offset (2 mục) | `0xCBB` |
| `0x462` | `04 / 60 / 02` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xC59` |
| `0x48F` | `04 / 80 / 0F` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xC58` |
| `0x598` | `05 / 90 / 08` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xCD5` |
| `0x5B6` | `05 / B0 / 06` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xCDE` |
| `0x69A` | `06 / 90 / 0A` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xCC5` |
| `0x69B` | `06 / 90 / 0B` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xCBF` |
| `0x69E` | `06 / 90 / 0E` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xCC2` |
| `0x6AC` | `06 / A0 / 0C` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xCC3` |
| `0x6D5` | `06 / D0 / 05` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xC9E` |
| `0x905` | `09 / 00 / 05` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xC69` |
| `0x906` | `09 / 00 / 06` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xC67` |
| `0x907` | `09 / 00 / 07` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xC65` |
| `0x908` | `09 / 00 / 08` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xC63` |
| `0x909` | `09 / 00 / 09` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xC61` |
| `0x90A` | `09 / 00 / 0A` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xC5F` |
| `0x90B` | `09 / 00 / 0B` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xC5D` |
| `0x90C` | `09 / 00 / 0C` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xC5B` |
| `0xEA9` | `0E / A0 / 09` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Chung offset (2 mục) | `0xCE6` |
| `0xEAA` | `0E / A0 / 0A` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Chung offset (2 mục) | `0xCE5` |
| `0xEAB` | `0E / A0 / 0B` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Chung offset (2 mục) | `0xCE4` |
| `0xEAC` | `0E / A0 / 0C` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Chung offset (2 mục) | `0xCE3` |
| `0xEAD` | `0E / A0 / 0D` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Chung offset (2 mục) | `0xCE2` |
| `0xEAE` | `0E / A0 / 0E` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Chung offset (2 mục) | `0xCE1` |
| `0xEAF` | `0E / A0 / 0F` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Chung offset (2 mục) | `0xCE0` |
| `0xEB0` | `0E / B0 / 00` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Chung offset (2 mục) | `0xCE9` |
| `0xEB1` | `0E / B0 / 01` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Chung offset (2 mục) | `0xCE8` |
| `0xEB2` | `0E / B0 / 02` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Chung offset (2 mục) | `0xCE7` |
| `0xF07` | `0F / 00 / 07` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xCF7` |
| `0xF0A` | `0F / 00 / 0A` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xCF6` |
| `0xF0B` | `0F / 00 / 0B` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xCF5` |
| `0xF0C` | `0F / 00 / 0C` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xCFB` |
| `0xF10` | `0F / 10 / 00` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xCFC` |
| `0xF18` | `0F / 10 / 08` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xCF4` |
| `0xF19` | `0F / 10 / 09` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xCF3` |
| `0xF1A` | `0F / 10 / 0A` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xCF2` |
| `0xF1B` | `0F / 10 / 0B` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xCF1` |
| `0xF1C` | `0F / 10 / 0C` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xCF0` |
| `0xF24` | `0F / 20 / 04` | 1B | Save & Exit (`0x2716`) | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | Biến nội bộ | `0xCEF` |
| `0x10BA` | `10 / B0 / 0A` | 1B | Boot (`0x2715`) | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x0` (Tắt) | Biến nội bộ | `0xBEC` |

---

## 4. Chi Tiết Các VarStore Khác Có Tùy Chọn (`0x04` – `0x44`)

<a id="vs-0x04"></a>
### VarStore `0x04`: `SystemAccess`

- **GUID:** `E770BB69-BCB4-4D04-9E97-23FF9456FEAC` · **Size:** `0x1` (1 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Quyền truy cập Setup (Admin/User hiện tại)
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC50` |

<a id="vs-0x05"></a>
### VarStore `0x05`: `AMICallback`

- **GUID:** `9CF0F18E-7C7D-49DE-B5AA-BBBAD6B21007` · **Size:** `0x2` (2 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Biến callback nội bộ của AMI Setup
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 2B (LE) | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | — | DisableIf | `0xC38` |

<a id="vs-0x06"></a>
### VarStore `0x06`: `AMITSESetup`

- **GUID:** `C811FA38-42C8-4579-A9BB-60E94EDDFB34` · **Size:** `0x52` (82 bytes) · **Phân loại:** NVRAM
- **Mô tả:** Cấu hình AMI TSE (Quiet Boot, mật khẩu Admin/User)
- **Số mục:** **4** (4 có tên, 0 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | Password (3..20 ký tự, UTF-16LE) | User Password | Setup > Security | Password | Mật khẩu UTF-16LE, dài 3..20 ký tự | — | Hiển thị | `0xBE3` |
| `0x28` | `00 / 20 / 08` | Password (3..20 ký tự, UTF-16LE) | Administrator Password | Setup > Security | Password | Mật khẩu UTF-16LE, dài 3..20 ký tự | — | Mờ có ĐK | `0xBE2` |
| `0x50` | `00 / 50 / 00` | 1B | Password Check | Setup > Security | One Of | **`0x0` = Setup** · `0x1` = Always | `0x0` (Setup) | Mờ có ĐK | `0xBE1` |
| `0x51` | `00 / 50 / 01` | 1B | Quiet Boot | Setup > Advanced > Boot Feature | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Hiển thị | `0x1E` |

<a id="vs-0x07"></a>
### VarStore `0x07`: `BootManager`

- **GUID:** `B4909CF3-7B93-4751-9BD8-5BA8220B9BB2` · **Size:** `0x2` (2 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Dữ liệu nội bộ Boot Manager
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 2B (LE) | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | — | DisableIf | `0xC39` |

<a id="vs-0x08"></a>
### VarStore `0x08`: `Timeout`

- **GUID:** `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` · **Size:** `0x2` (2 bytes) · **Phân loại:** NVRAM (UEFI Global)
- **Mô tả:** Thời gian chờ Boot Menu (giây)
- **Số mục:** **1** (1 có tên, 0 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 2B (LE) | Setup Prompt Timeout | Setup > Boot | Numeric | Khoảng `0x1`..`0xFFFF` (1..65535), Step `1` [Dec] | `0x1` | Ẩn cứng | `0xBE4` |

<a id="vs-0x0a"></a>
### VarStore `0x0A`: `AddBootOption`

- **GUID:** `19D96D3F-6A6A-47D2-B195-7B2432DA3BE2` · **Size:** `0x11C` (284 bytes) · **Phân loại:** NVRAM / Tạm
- **Mô tả:** Cấu trúc thêm mục Boot mới trong Setup
- **Số mục:** **3** (2 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | String (3..20 ký tự, UTF-16LE) | Add boot option | Setup > Boot > Add New Boot Option | String | Chuỗi UTF-16LE, dài 3..20 ký tự | — | Ẩn có ĐK | `0xC26` |
| `0x28` | `00 / 20 / 08` | 2B (LE) | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | — | DisableIf | `0xC3A` |
| `0x2C` | `00 / 20 / 0C` | String (0..120 ký tự, UTF-16LE) | Boot option File Path | Setup > Boot > Add New Boot Option | String | Chuỗi UTF-16LE, dài 0..120 ký tự | — | Ẩn có ĐK, Mờ có ĐK | `0xC28` |

<a id="vs-0x0b"></a>
### VarStore `0x0B`: `DelBootOption`

- **GUID:** `F6C73719-F34C-479C-B32F-277FCBBCFE4F` · **Size:** `0x2` (2 bytes) · **Phân loại:** NVRAM / Tạm
- **Mô tả:** Chọn mục Boot để xóa trong Setup
- **Số mục:** **1** (1 có tên, 0 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 2B (LE) | Delete Boot Option | Setup > Boot > Delete Boot Option | One Of | **`0xFFFF` = Select one to Delete** · `0x0` = *(trống)* | `0xFFFF` (Select one to Delete) | Ẩn có ĐK | `0xC2A` |

<a id="vs-0x0f"></a>
### VarStore `0x0F`: `BootNowCount`

- **GUID:** `052E6EB0-F240-42C5-8309-45874545C6B4` · **Size:** `0x2` (2 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Số lượng mục Boot hiện có
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 2B (LE) | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | — | DisableIf | `0xC37` |

<a id="vs-0x10"></a>
### VarStore `0x10`: `Shell`

- **GUID:** `C57AD6B7-0515-40A8-9D21-551652854E37` · **Size:** `0x2` (2 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Trạng thái UEFI Shell
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 2B (LE) | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | — | DisableIf | `0xC36` |

<a id="vs-0x11"></a>
### VarStore `0x11`: `DynamicPageCount`

- **GUID:** `B63BF800-F267-4F55-9217-E97FB3B69846` · **Size:** `0x2` (2 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Số trang động trong Setup
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 2B (LE) | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | — | DisableIf | `0xCFA` |

<a id="vs-0x12"></a>
### VarStore `0x12`: `DriverHlthEnable`

- **GUID:** `0885F288-418C-4BE1-A6AF-8BAD61DA08FE` · **Size:** `0x2` (2 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Trạng thái bật Driver Health
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 2B (LE) | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | — | DisableIf | `0xCFD` |

<a id="vs-0x13"></a>
### VarStore `0x13`: `DriverHealthCount`

- **GUID:** `7459A7D4-6533-4480-BBA7-79E25A4443C9` · **Size:** `0x2` (2 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Số lượng Driver Health
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 2B (LE) | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | — | DisableIf | `0xCF9` |

<a id="vs-0x14"></a>
### VarStore `0x14`: `DrvHealthCtrlCnt`

- **GUID:** `58279C2D-FB19-466E-B42E-CD437016DC25` · **Size:** `0x2` (2 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Số lượng Controller của Driver Health
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 2B (LE) | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | — | DisableIf | `0xCF8` |

<a id="vs-0x15"></a>
### VarStore `0x15`: `SetupPlatformData`

- **GUID:** `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` · **Size:** `0xA` (10 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Dữ liệu nền tảng phần cứng (Board/Platform)
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x7` | `00 / 00 / 07` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC9F` |

<a id="vs-0x1c"></a>
### VarStore `0x1C`: `PNP0501_0_VV`

- **GUID:** `560BF58A-1E0D-4D7E-953F-2980A261E031` · **Size:** `0x9` (9 bytes) · **Phân loại:** Volatile (Super IO)
- **Mô tả:** Trạng thái tạm/phát hiện cho thiết bị Super IO (PNP0501_0_VV) — ghi đè khi reboot
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCA1` |

<a id="vs-0x1d"></a>
### VarStore `0x1D`: `PNP0501_0_NV`

- **GUID:** `560BF58A-1E0D-4D7E-953F-2980A261E031` · **Size:** `0x3` (3 bytes) · **Phân loại:** NVRAM (Super IO)
- **Mô tả:** Cấu hình lưu NVRAM cho thiết bị Super IO (PNP0501_0_NV)
- **Số mục:** **2** (2 có tên, 0 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | Serial Port 1 | Setup > Advanced > Super IO Configuration > Serial Port 1 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Ẩn có ĐK | `0x55` |
| `0x1` | `00 / 00 / 01` | 1B | Serial Port 1 Change Settings | Setup > Advanced > Super IO Configuration > Serial Port 1 | One Of | **`0x0` = Auto** · `0x1` = IO=3F8h; IRQ=4; · `0x2` = IO=3F8h; IRQ=3,4,5,6,7,9,10,11,12; · `0x3` = IO=2F8h; IRQ=3,4,5,6,7,9,10,11,12; · `0x4` = IO=3E8h; IRQ=3,4,5,6,7,9,10,11,12; · `0x5` = IO=2E8h; IRQ=3,4,5,6,7,9,10,11,12; | `0x0` (Auto) | Ẩn có ĐK | `0x56` |

<a id="vs-0x1e"></a>
### VarStore `0x1E`: `PNP0501_1_VV`

- **GUID:** `560BF58A-1E0D-4D7E-953F-2980A261E031` · **Size:** `0x9` (9 bytes) · **Phân loại:** Volatile (Super IO)
- **Mô tả:** Trạng thái tạm/phát hiện cho thiết bị Super IO (PNP0501_1_VV) — ghi đè khi reboot
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCA0` |

<a id="vs-0x1f"></a>
### VarStore `0x1F`: `PNP0501_1_NV`

- **GUID:** `560BF58A-1E0D-4D7E-953F-2980A261E031` · **Size:** `0x3` (3 bytes) · **Phân loại:** NVRAM (Super IO)
- **Mô tả:** Cấu hình lưu NVRAM cho thiết bị Super IO (PNP0501_1_NV)
- **Số mục:** **3** (3 có tên, 0 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | Serial Port 2 | Setup > Advanced > Super IO Configuration > Serial Port 2 | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Ẩn có ĐK | `0x57` |
| `0x1` | `00 / 00 / 01` | 1B | Serial Port 2 Change Settings | Setup > Advanced > Super IO Configuration > Serial Port 2 | One Of | **`0x0` = Auto** · `0x1` = IO=2F8h; IRQ=3; · `0x2` = IO=3F8h; IRQ=3,4,5,6,7,9,10,11,12; · `0x3` = IO=2F8h; IRQ=3,4,5,6,7,9,10,11,12; · `0x4` = IO=3E8h; IRQ=3,4,5,6,7,9,10,11,12; · `0x5` = IO=2E8h; IRQ=3,4,5,6,7,9,10,11,12; | `0x0` (Auto) | Ẩn có ĐK | `0x58` |
| `0x2` | `00 / 00 / 02` | 1B | Change Settings | Setup > Advanced > Super IO Configuration > Serial Port 2 | One Of | **`0x0` = Standard Serial Port Mode** · `0x1` = IrDA Active pulse 1.6 uS · `0x2` = IrDA Active pulse 3/16 bit time · `0x3` = ASKIR Mode | `0x0` (Standard Serial Port Mode) | Ẩn cứng | `0x59` |

<a id="vs-0x22"></a>
### VarStore `0x22`: `PNP0501_D_VV`

- **GUID:** `560BF58A-1E0D-4D7E-953F-2980A261E031` · **Size:** `0x9` (9 bytes) · **Phân loại:** Volatile (Super IO)
- **Mô tả:** Trạng thái tạm/phát hiện cho thiết bị Super IO (PNP0501_D_VV) — ghi đè khi reboot
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCEE` |

<a id="vs-0x23"></a>
### VarStore `0x23`: `PNP0501_D_NV`

- **GUID:** `560BF58A-1E0D-4D7E-953F-2980A261E031` · **Size:** `0x3` (3 bytes) · **Phân loại:** NVRAM (Super IO)
- **Mô tả:** Cấu hình lưu NVRAM cho thiết bị Super IO (PNP0501_D_NV)
- **Số mục:** **2** (2 có tên, 0 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | Serial Port | [Menu Ẩn / Không liên kết] > AST2400SEC Super IO Configuration > Serial Port 2 Configuration | Checkbox | `0x0` = Unchecked (Tắt) · `0x1` = Checked (Bật) | `0x1` (Bật) | Menu ẩn (Orphan) | `0x5C` |
| `0x1` | `00 / 00 / 01` | 1B | Change Settings | [Menu Ẩn / Không liên kết] > AST2400SEC Super IO Configuration > Serial Port 2 Configuration | One Of | **`0x0` = Auto** · `0x1` = IO=248h; IRQ=7; · `0x2` = IO=240h; IRQ=3,4,5,6,7,10,11,12; · `0x3` = IO=248h; IRQ=3,4,5,6,7,10,11,12; · `0x4` = IO=250h; IRQ=3,4,5,6,7,10,11,12; · `0x5` = IO=258h; IRQ=3,4,5,6,7,10,11,12; | `0x0` (Auto) | Menu ẩn (Orphan) | `0x5D` |

<a id="vs-0x28"></a>
### VarStore `0x28`: `SerialPortsEnabledVar`

- **GUID:** `560BF58A-1E0D-4D7E-953F-2980A261E031` · **Size:** `0x4` (4 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Cờ cổng Serial đang bật (COM1..4)
- **Số mục:** **4** (0 có tên, 4 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCED` |
| `0x1` | `00 / 00 / 01` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCEC` |
| `0x2` | `00 / 00 / 02` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCEB` |
| `0x3` | `00 / 00 / 03` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCEA` |

<a id="vs-0x2b"></a>
### VarStore `0x2B`: `SetupVolatileData`

- **GUID:** `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` · **Size:** `0x75` (117 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Biến tạm phát hiện phần cứng lúc boot (BoardId, SKU, CPU...) — ghi đè khi reboot
- **Số mục:** **58** (0 có tên, 58 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x2` | `00 / 00 / 02` | 2B (LE) | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | — | DisableIf | `0xC56` |
| `0x4` | `00 / 00 / 04` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC92` |
| `0x5` | `00 / 00 / 05` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC57` |
| `0x7` | `00 / 00 / 07` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC99` |
| `0xA` | `00 / 00 / 0A` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC93` |
| `0xB` | `00 / 00 / 0B` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC8E` |
| `0x10` | `00 / 10 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC91` |
| `0x11` | `00 / 10 / 01` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC90` |
| `0x12` | `00 / 10 / 02` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC8F` |
| `0x13` | `00 / 10 / 03` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC8D` |
| `0x14` | `00 / 10 / 04` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC8C` |
| `0x15` | `00 / 10 / 05` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC8B` |
| `0x1C` | `00 / 10 / 0C` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC96` |
| `0x1D` | `00 / 10 / 0D` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC95` |
| `0x1E` | `00 / 10 / 0E` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC94` |
| `0x1F` | `00 / 10 / 0F` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC88` |
| `0x20` | `00 / 20 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC68` |
| `0x21` | `00 / 20 / 01` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC66` |
| `0x22` | `00 / 20 / 02` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC64` |
| `0x23` | `00 / 20 / 03` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC62` |
| `0x24` | `00 / 20 / 04` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC60` |
| `0x25` | `00 / 20 / 05` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC5E` |
| `0x26` | `00 / 20 / 06` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC5C` |
| `0x27` | `00 / 20 / 07` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC5A` |
| `0x29` | `00 / 20 / 09` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC8A` |
| `0x2A` | `00 / 20 / 0A` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC89` |
| `0x2B` | `00 / 20 / 0B` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCFE` |
| `0x2C` | `00 / 20 / 0C` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC86` |
| `0x2E` | `00 / 20 / 0E` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC84` |
| `0x30` | `00 / 30 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC81` |
| `0x32` | `00 / 30 / 02` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC7F` |
| `0x34` | `00 / 30 / 04` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC7C` |
| `0x36` | `00 / 30 / 06` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC7A` |
| `0x38` | `00 / 30 / 08` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC77` |
| `0x3A` | `00 / 30 / 0A` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC75` |
| `0x3C` | `00 / 30 / 0C` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC72` |
| `0x3E` | `00 / 30 / 0E` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC70` |
| `0x40` | `00 / 40 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC6D` |
| `0x42` | `00 / 40 / 02` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC6B` |
| `0x44` | `00 / 40 / 04` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC85` |
| `0x46` | `00 / 40 / 06` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC83` |
| `0x48` | `00 / 40 / 08` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC80` |
| `0x4A` | `00 / 40 / 0A` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC7E` |
| `0x4C` | `00 / 40 / 0C` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC7B` |
| `0x4E` | `00 / 40 / 0E` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC79` |
| `0x50` | `00 / 50 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC76` |
| `0x52` | `00 / 50 / 02` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC74` |
| `0x54` | `00 / 50 / 04` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC71` |
| `0x56` | `00 / 50 / 06` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC6F` |
| `0x58` | `00 / 50 / 08` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC6C` |
| `0x5A` | `00 / 50 / 0A` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC6A` |
| `0x5C` | `00 / 50 / 0C` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC87` |
| `0x5D` | `00 / 50 / 0D` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC82` |
| `0x5E` | `00 / 50 / 0E` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC7D` |
| `0x5F` | `00 / 50 / 0F` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC78` |
| `0x60` | `00 / 60 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC73` |
| `0x61` | `00 / 60 / 01` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC6E` |
| `0x74` | `00 / 70 / 04` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCBA` |

<a id="vs-0x2c"></a>
### VarStore `0x2C`: `SetupCpuFeatures`

- **GUID:** `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` · **Size:** `0x27` (39 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Cờ tính năng CPU phát hiện lúc boot (VT-x, TXT, Turbo, SGX...) — chỉ đọc
- **Số mục:** **24** (0 có tên, 24 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x1` | `00 / 00 / 01` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCD9` |
| `0x3` | `00 / 00 / 03` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCD8` |
| `0x4` | `00 / 00 / 04` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCD4` |
| `0x6` | `00 / 00 / 06` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCDD` |
| `0x7` | `00 / 00 / 07` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCDC` |
| `0x8` | `00 / 00 / 08` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCD6` |
| `0x9` | `00 / 00 / 09` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCCC` |
| `0xB` | `00 / 00 / 0B` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCD7` |
| `0x12` | `00 / 10 / 02` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCDA` |
| `0x13` | `00 / 10 / 03` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCDB` |
| `0x14` | `00 / 10 / 04` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCCA` |
| `0x17` | `00 / 10 / 07` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC98` |
| `0x19` | `00 / 10 / 09` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC9A` |
| `0x1A` | `00 / 10 / 0A` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCDF` |
| `0x1C` | `00 / 10 / 0C` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCBD` |
| `0x1D` | `00 / 10 / 0D` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCBC` |
| `0x1E` | `00 / 10 / 0E` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCCB` |
| `0x1F` | `00 / 10 / 0F` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCD3` |
| `0x20` | `00 / 20 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCD2` |
| `0x21` | `00 / 20 / 01` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCD1` |
| `0x22` | `00 / 20 / 02` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCCD` |
| `0x23` | `00 / 20 / 03` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCD0` |
| `0x24` | `00 / 20 / 04` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCCF` |
| `0x25` | `00 / 20 / 05` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCCE` |

<a id="vs-0x2d"></a>
### VarStore `0x2D`: `CpuSetupVolatileData`

- **GUID:** `B08F97FF-E6E8-4193-A997-5E9E9B0ADB32` · **Size:** `0xA` (10 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Dữ liệu tạm CPU lúc boot (số nhân, xung...) — ghi đè khi reboot
- **Số mục:** **8** (0 có tên, 8 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 2B (LE) | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | — | DisableIf | `0xC9D` |
| `0x2` | `00 / 00 / 02` | 2B (LE) | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | — | DisableIf | `0xC9C` |
| `0x4` | `00 / 00 / 04` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC9B` |
| `0x5` | `00 / 00 / 05` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC97` |
| `0x6` | `00 / 00 / 06` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCC8` |
| `0x7` | `00 / 00 / 07` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCC9` |
| `0x8` | `00 / 00 / 08` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCC6` |
| `0x9` | `00 / 00 / 09` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCC7` |

<a id="vs-0x2e"></a>
### VarStore `0x2E`: `CpuSmm`

- **GUID:** `90D93E09-4E91-4B3D-8C77-C82FF10E3C81` · **Size:** `0x6` (6 bytes) · **Phân loại:** NVRAM
- **Mô tả:** Cấu hình CPU SMM Enhancement
- **Số mục:** **6** (6 có tên, 0 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | SMM MSR Save State Enable | Setup > Advanced > CPU Configuration > CPU SMM Enhancement | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xFE` |
| `0x1` | `00 / 00 / 01` | 1B | SMM Code Access Check | Setup > Advanced > CPU Configuration > CPU SMM Enhancement | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0xFF` |
| `0x2` | `00 / 00 / 02` | 1B | SMM Use Delay Indication | Setup > Advanced > CPU Configuration > CPU SMM Enhancement | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x100` |
| `0x3` | `00 / 00 / 03` | 1B | SMM Use Block Indication | Setup > Advanced > CPU Configuration > CPU SMM Enhancement | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x101` |
| `0x4` | `00 / 00 / 04` | 1B | SMM Use SMM en-US Indication | Setup > Advanced > CPU Configuration > CPU SMM Enhancement | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn | `0x102` |
| `0x5` | `00 / 00 / 05` | 1B | SMM Processor Trace | Setup > Advanced > CPU Configuration | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK | `0xFA` |

<a id="vs-0x2f"></a>
### VarStore `0x2F`: `MeSetupStorage`

- **GUID:** `5432122D-D034-49D2-A6DE-65A829EB4C74` · **Size:** `0xB` (11 bytes) · **Phân loại:** NVRAM
- **Mô tả:** Lưu trữ trạng thái cấu hình Intel ME (MeState, MngState, PTT...)
- **Số mục:** **10** (6 có tên, 4 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | Manageability Features State | Setup > Advanced > PCH-FW Configuration | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng, Mờ có ĐK | `0x27ED` |
| `0x1` | `00 / 00 / 01` | 1B | Local FW Update | Setup > Advanced > PCH-FW Configuration > Firmware Update Configuration | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn, Mờ có ĐK | `0x1CF` |
| `0x2` | `00 / 00 / 02` | 1B | ME State | Setup > Advanced > PCH-FW Configuration | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng, Mờ có ĐK | `0x1C1` |
| `0x3` | `00 / 00 / 03` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCBE` |
| `0x4` | `00 / 00 / 04` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCC4` |
| `0x6` | `00 / 00 / 06` | 1B | TPM 1.2 Deactivate | Setup > Advanced > PCH-FW Configuration > PTT Configuration | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn, Mờ có ĐK | `0x1CD` |
| `0x7` | `00 / 00 / 07` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCC1` |
| `0x8` | `00 / 00 / 08` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCC0` |
| `0x9` | `00 / 00 / 09` | 1B | ME Unconfig on RTC Clear | Setup > Advanced > PCH-FW Configuration | One Of | **`0x0` = Enabled** · `0x1` = Disabled | `0x0` (Enabled) | Ẩn cứng, Mờ có ĐK | `0x1C4` |
| `0xA` | `00 / 00 / 0A` | 1B | NFC Feature State | Setup > Advanced > PCH-FW Configuration | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn cứng | `0x27EE` |

<a id="vs-0x31"></a>
### VarStore `0x31`: `IccAdvancedSetupDataVar`

- **GUID:** `64192DCA-D034-49D2-A6DE-65A829EB4C74` · **Size:** `0x11` (17 bytes) · **Phân loại:** NVRAM
- **Mô tả:** Cấu hình Intel ICC (Integrated Clock Controller / BCLK)
- **Số mục:** **15** (7 có tên, 8 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 2B (LE) | Clock Frequency | [Menu Ẩn / Không liên kết] > Intel ICC | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2806` |
| `0x2` | `00 / 00 / 02` | 2B (LE) | Clock Frequency | [Menu Ẩn / Không liên kết] > Intel ICC | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2804` |
| `0x4` | `00 / 00 / 04` | 1B | Spread % | [Menu Ẩn / Không liên kết] > Intel ICC | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2807` |
| `0x5` | `00 / 00 / 05` | 1B | Spread % | [Menu Ẩn / Không liên kết] > Intel ICC | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan) | `0x2805` |
| `0x6` | `00 / 00 / 06` | 1B | *(biến nội bộ không tên)* | [Menu Ẩn / Không liên kết] > Intel ICC | Numeric | Khoảng `0x0`..`0x1`, Step `0x0` [Dec] | — | Menu ẩn (Orphan), Ẩn cứng | `0x340` |
| `0x7` | `00 / 00 / 07` | 1B | *(biến nội bộ không tên)* | [Menu Ẩn / Không liên kết] > Intel ICC | Numeric | Khoảng `0x0`..`0x1`, Step `0x0` [Dec] | — | Menu ẩn (Orphan), Ẩn cứng | `0x33F` |
| `0x8` | `00 / 00 / 08` | 1B | *(biến nội bộ không tên)* | [Menu Ẩn / Không liên kết] > Intel ICC | Numeric | Khoảng `0x0`..`0x1`, Step `0x0` [Dec] | — | Menu ẩn (Orphan), Ẩn cứng | `0x342` |
| `0x9` | `00 / 00 / 09` | 1B | *(biến nội bộ không tên)* | [Menu Ẩn / Không liên kết] > Intel ICC | Numeric | Khoảng `0x0`..`0x1`, Step `0x0` [Dec] | — | Menu ẩn (Orphan), Ẩn cứng | `0x341` |
| `0xA` | `00 / 00 / 0A` | 1B | *(biến nội bộ không tên)* | [Menu Ẩn / Không liên kết] > Intel ICC | Numeric | Khoảng `0x0`..`0x1`, Step `0x0` [Dec] | — | Menu ẩn (Orphan), Ẩn cứng | `0x344` |
| `0xB` | `00 / 00 / 0B` | 1B | *(biến nội bộ không tên)* | [Menu Ẩn / Không liên kết] > Intel ICC | Numeric | Khoảng `0x0`..`0x1`, Step `0x0` [Dec] | — | Menu ẩn (Orphan), Ẩn cứng | `0x343` |
| `0xC` | `00 / 00 / 0C` | 1B | *(biến nội bộ không tên)* | [Menu Ẩn / Không liên kết] > Intel ICC | Numeric | Khoảng `0x0`..`0x1`, Step `0x0` [Dec] | — | Menu ẩn (Orphan), Ẩn cứng | `0x345` |
| `0xD` | `00 / 00 / 0D` | 1B | ICC Profile | [Menu Ẩn / Không liên kết] > Intel ICC | Numeric | Khoảng `0x0`..`0xF` (0..15), Step `1` [Dec] | `0x0` | Menu ẩn (Orphan), Mờ có ĐK | `0x2803` |
| `0xE` | `00 / 00 / 0E` | 1B | ICC Locks after EOP | [Menu Ẩn / Không liên kết] > Intel ICC | One Of | **`0x0` = Default** · `0x1` = All Locked · `0x2` = All Unlocked | `0x0` (Default) | Menu ẩn (Orphan), Mờ có ĐK | `0x33C` |
| `0xF` | `00 / 00 / 0F` | 1B | *(biến nội bộ không tên)* | [Menu Ẩn / Không liên kết] > Intel ICC | Numeric | Khoảng `0x0`..`0x1`, Step `0x0` [Dec] | — | Menu ẩn (Orphan), Ẩn cứng | `0x346` |
| `0x10` | `00 / 10 / 00` | 1B | Bclk Change Type | [Menu Ẩn / Không liên kết] > Intel ICC | One Of | **`0x0` = Permanent, with warm reset** · `0x1` = Permanent, no warm reset · `0x2` = Real Time change | `0x0` (Permanent, with warm reset) | Menu ẩn (Orphan) | `0x33E` |

<a id="vs-0x32"></a>
### VarStore `0x32`: `DriverManager`

- **GUID:** `C0B4FB05-15E5-4588-9FE9-B3D39C067715` · **Size:** `0x2` (2 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Dữ liệu nội bộ Driver Manager
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 2B (LE) | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFFFF` (0..65535), Step `0x0` [Dec] | — | DisableIf | `0xC49` |

<a id="vs-0x33"></a>
### VarStore `0x33`: `DriverOrder`

- **GUID:** `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` · **Size:** `0x2` (2 bytes) · **Phân loại:** NVRAM (UEFI Global)
- **Mô tả:** Thứ tự nạp UEFI Driver
- **Số mục:** **1** (1 có tên, 0 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 2B (LE) | Driver Option #%d | Setup > Boot | One Of | **`0x0`** = *(trống)* · `0x1` = *(trống)* | `0x0` | Ẩn có ĐK | `0xBEA` |

<a id="vs-0x34"></a>
### VarStore `0x34`: `AmiGopPolicySetupData`

- **GUID:** `C143929C-BF5D-423B-999B-0F2DD2B61FF7` · **Size:** `0x2` (2 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Dữ liệu chính sách AMI GOP
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x1` | `00 / 00 / 01` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCB9` |

<a id="vs-0x35"></a>
### VarStore `0x35`: `NBGopPlatformData`

- **GUID:** `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` · **Size:** `0x2` (2 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Dữ liệu nền tảng NB GOP
- **Số mục:** **2** (0 có tên, 2 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCB8` |
| `0x1` | `00 / 00 / 01` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCB7` |

<a id="vs-0x36"></a>
### VarStore `0x36`: `NewOptionPolicy`

- **GUID:** `69ECC1BE-A981-446D-8EB6-AF0E53D06CE8` · **Size:** `0x1` (1 bytes) · **Phân loại:** NVRAM
- **Mô tả:** Chính sách vị trí thêm Boot Option mới
- **Số mục:** **1** (1 có tên, 0 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | New Boot Option Policy | Setup > Boot | One Of | **`0x0` = Default** · `0x1` = Place First · `0x2` = Place Last | `0x0` (Default) | Ẩn cứng | `0xBEB` |

<a id="vs-0x37"></a>
### VarStore `0x37`: `NetworkStackVar`

- **GUID:** `D1405D16-7AFC-4695-BB12-41459D3695A2` · **Size:** `0x6` (6 bytes) · **Phân loại:** NVRAM
- **Mô tả:** Cấu hình Network Stack / PXE (IPv4, IPv6, Wait time)
- **Số mục:** **10** (10 có tên, 0 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | Network Stack | Setup > Advanced > PCIe/PCI/PnP Configuration | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Hiển thị, Chung offset (2 mục) | `0x362` |
| `0x0` | `00 / 00 / 00` | 1B | Network Stack | [Menu Ẩn / Không liên kết] > Network Stack Configuration | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan), Chung offset (2 mục) | `0x367` |
| `0x1` | `00 / 00 / 01` | 1B | IPv4 PXE Support | Setup > Advanced > PCIe/PCI/PnP Configuration | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Ẩn có ĐK, Chung offset (2 mục) | `0x363` |
| `0x1` | `00 / 00 / 01` | 1B | IPv4 PXE Support | [Menu Ẩn / Không liên kết] > Network Stack Configuration | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan), Chung offset (2 mục) | `0x368` |
| `0x2` | `00 / 00 / 02` | 1B | IPv6 PXE Support | Setup > Advanced > PCIe/PCI/PnP Configuration | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Ẩn có ĐK, Chung offset (2 mục) | `0x364` |
| `0x2` | `00 / 00 / 02` | 1B | IPv6 PXE Support | [Menu Ẩn / Không liên kết] > Network Stack Configuration | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) | Menu ẩn (Orphan), Chung offset (2 mục) | `0x369` |
| `0x4` | `00 / 00 / 04` | 1B | PXE boot wait time | Setup > Advanced > PCIe/PCI/PnP Configuration | Numeric | Khoảng `0x0`..`0x5`, Step `1` [Dec] | `0x0` | Ẩn có ĐK, Chung offset (2 mục) | `0x365` |
| `0x4` | `00 / 00 / 04` | 1B | PXE boot wait time | [Menu Ẩn / Không liên kết] > Network Stack Configuration | Numeric | Khoảng `0x0`..`0x5`, Step `1` [Dec] | `0x0` | Menu ẩn (Orphan), Chung offset (2 mục) | `0x36A` |
| `0x5` | `00 / 00 / 05` | 1B | Media detect count | Setup > Advanced > PCIe/PCI/PnP Configuration | Numeric | Khoảng `0x1`..`0x32` (1..50), Step `1` [Dec] | `0x1` | Ẩn có ĐK, Chung offset (2 mục) | `0x366` |
| `0x5` | `00 / 00 / 05` | 1B | Media detect count | [Menu Ẩn / Không liên kết] > Network Stack Configuration | Numeric | Khoảng `0x1`..`0x32` (1..50), Step `1` [Dec] | `0x1` | Menu ẩn (Orphan), Chung offset (2 mục) | `0x36B` |

<a id="vs-0x38"></a>
### VarStore `0x38`: `SecureBootSetup`

- **GUID:** `7B59104A-C00D-4158-87FF-F04D6396A915` · **Size:** `0x7` (7 bytes) · **Phân loại:** NVRAM
- **Mô tả:** Cấu hình chế độ Secure Boot (Standard / Custom)
- **Số mục:** **3** (3 có tên, 0 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | Secure Boot | Setup > Security > Secure Boot | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) / MFG: `0x1` | Mờ có ĐK | `0x2827` |
| `0x1` | `00 / 00 / 01` | 1B | Secure Boot Mode | Setup > Security > Secure Boot | One Of | `0x0` = Standard · **`0x1` = Customized** | `0x1` (Customized) / MFG: `0x0` | Mờ có ĐK | `0x282A` |
| `0x2` | `00 / 00 / 02` | 1B | Provision Factory Default keys | Setup > Security > Secure Boot > Key Management | One Of | **`0x0` = Disabled** · `0x1` = Enabled | `0x0` (Disabled) / MFG: `0x1` | Hiển thị | `0x282D` |

<a id="vs-0x39"></a>
### VarStore `0x39`: `SecureVarPresent`

- **GUID:** `7B59104A-C00D-4158-87FF-F04D6396A915` · **Size:** `0x6` (6 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Cờ báo tồn tại khóa Secure Boot (PK/KEK/db/dbx)
- **Số mục:** **6** (0 có tên, 6 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC4C` |
| `0x1` | `00 / 00 / 01` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC4B` |
| `0x2` | `00 / 00 / 02` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC4A` |
| `0x3` | `00 / 00 / 03` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC4D` |
| `0x4` | `00 / 00 / 04` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC4E` |
| `0x5` | `00 / 00 / 05` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC4F` |

<a id="vs-0x3a"></a>
### VarStore `0x3A`: `VendorKeys`

- **GUID:** `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` · **Size:** `0x1` (1 bytes) · **Phân loại:** Read-Only (UEFI Global)
- **Mô tả:** Trạng thái Vendor Keys
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC54` |

<a id="vs-0x3b"></a>
### VarStore `0x3B`: `SetupMode`

- **GUID:** `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` · **Size:** `0x1` (1 bytes) · **Phân loại:** Read-Only (UEFI Global)
- **Mô tả:** Trạng thái Secure Boot Setup Mode (0=User, 1=Setup)
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC51` |

<a id="vs-0x3c"></a>
### VarStore `0x3C`: `SecureBoot`

- **GUID:** `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` · **Size:** `0x1` (1 bytes) · **Phân loại:** Read-Only (UEFI Global)
- **Mô tả:** Trạng thái Secure Boot đang kích hoạt (0=Off, 1=On)
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC55` |

<a id="vs-0x3d"></a>
### VarStore `0x3D`: `AuditMode`

- **GUID:** `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` · **Size:** `0x1` (1 bytes) · **Phân loại:** Read-Only (UEFI Global)
- **Mô tả:** Trạng thái Secure Boot Audit Mode
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC53` |

<a id="vs-0x3e"></a>
### VarStore `0x3E`: `DeployedMode`

- **GUID:** `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` · **Size:** `0x1` (1 bytes) · **Phân loại:** Read-Only (UEFI Global)
- **Mô tả:** Trạng thái Secure Boot Deployed Mode
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC52` |

<a id="vs-0x3f"></a>
### VarStore `0x3F`: `UsbMassDevNum`

- **GUID:** `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` · **Size:** `0x2` (2 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Số thiết bị USB Mass Storage đang gắn
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCB2` |

<a id="vs-0x40"></a>
### VarStore `0x40`: `UsbMassDevValid`

- **GUID:** `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` · **Size:** `0x10` (16 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Cờ hợp lệ cho từng thiết bị USB Mass Storage (0..15)
- **Số mục:** **16** (0 có tên, 16 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCB1` |
| `0x1` | `00 / 00 / 01` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCB0` |
| `0x2` | `00 / 00 / 02` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCAF` |
| `0x3` | `00 / 00 / 03` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCAE` |
| `0x4` | `00 / 00 / 04` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCAD` |
| `0x5` | `00 / 00 / 05` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCAC` |
| `0x6` | `00 / 00 / 06` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCAB` |
| `0x7` | `00 / 00 / 07` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCAA` |
| `0x8` | `00 / 00 / 08` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCA9` |
| `0x9` | `00 / 00 / 09` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCA8` |
| `0xA` | `00 / 00 / 0A` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCA7` |
| `0xB` | `00 / 00 / 0B` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCA6` |
| `0xC` | `00 / 00 / 0C` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCA5` |
| `0xD` | `00 / 00 / 0D` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCA4` |
| `0xE` | `00 / 00 / 0E` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCA3` |
| `0xF` | `00 / 00 / 0F` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCA2` |

<a id="vs-0x41"></a>
### VarStore `0x41`: `UsbControllerNum`

- **GUID:** `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` · **Size:** `0x4` (4 bytes) · **Phân loại:** Volatile / Nội bộ
- **Mô tả:** Số lượng bộ điều khiển USB (EHCI/XHCI...)
- **Số mục:** **4** (0 có tên, 4 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCB6` |
| `0x1` | `00 / 00 / 01` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCB5` |
| `0x2` | `00 / 00 / 02` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCB4` |
| `0x3` | `00 / 00 / 03` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xCB3` |

<a id="vs-0x42"></a>
### VarStore `0x42`: `UsbSupport`

- **GUID:** `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` · **Size:** `0x21` (33 bytes) · **Phân loại:** NVRAM
- **Mô tả:** Cấu hình USB Legacy, XHCI Hand-off, Port, Mass Storage
- **Số mục:** **27** (27 có tên, 0 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | USB Support | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0x374` |
| `0x1` | `00 / 00 / 01` | 1B | Legacy USB Support | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x0` = Enabled** · `0x1` = Disabled · `0x2` = Auto | `0x0` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0x375` |
| `0x7` | `00 / 00 / 07` | 1B | Port 60/64 Emulation | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0x37A` |
| `0x8` | `00 / 00 / 08` | 1B | Device reset time-out | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | `0x0` = 10 sec · **`0x1` = 20 sec** · `0x2` = 30 sec · `0x3` = 40 sec | `0x1` (20 sec) | Menu ẩn (Orphan), Mờ có ĐK | `0x37C` |
| `0x9` | `00 / 00 / 09` | 1B | USB transfer time-out | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | `0x1` = 1 sec · `0x5` = 5 sec · `0xA` = 10 sec · **`0x14` = 20 sec** | `0x14` (20 sec) | Menu ẩn (Orphan), Mờ có ĐK | `0x37B` |
| `0xA` | `00 / 00 / 0A` | 1B | N/A | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x0` = Auto** · `0x1` = Floppy · `0x2` = Forced FDD · `0x3` = Hard Disk · `0x4` = CD-ROM | `0x0` (Auto) | Menu ẩn (Orphan), Mờ có ĐK | `0x37F` |
| `0xB` | `00 / 00 / 0B` | 1B | N/A | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x0` = Auto** · `0x1` = Floppy · `0x2` = Forced FDD · `0x3` = Hard Disk · `0x4` = CD-ROM | `0x0` (Auto) | Menu ẩn (Orphan), Mờ có ĐK | `0x380` |
| `0xC` | `00 / 00 / 0C` | 1B | N/A | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x0` = Auto** · `0x1` = Floppy · `0x2` = Forced FDD · `0x3` = Hard Disk · `0x4` = CD-ROM | `0x0` (Auto) | Menu ẩn (Orphan), Mờ có ĐK | `0x381` |
| `0xD` | `00 / 00 / 0D` | 1B | N/A | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x0` = Auto** · `0x1` = Floppy · `0x2` = Forced FDD · `0x3` = Hard Disk · `0x4` = CD-ROM | `0x0` (Auto) | Menu ẩn (Orphan), Mờ có ĐK | `0x382` |
| `0xE` | `00 / 00 / 0E` | 1B | N/A | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x0` = Auto** · `0x1` = Floppy · `0x2` = Forced FDD · `0x3` = Hard Disk · `0x4` = CD-ROM | `0x0` (Auto) | Menu ẩn (Orphan), Mờ có ĐK | `0x383` |
| `0xF` | `00 / 00 / 0F` | 1B | N/A | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x0` = Auto** · `0x1` = Floppy · `0x2` = Forced FDD · `0x3` = Hard Disk · `0x4` = CD-ROM | `0x0` (Auto) | Menu ẩn (Orphan), Mờ có ĐK | `0x384` |
| `0x10` | `00 / 10 / 00` | 1B | N/A | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x0` = Auto** · `0x1` = Floppy · `0x2` = Forced FDD · `0x3` = Hard Disk · `0x4` = CD-ROM | `0x0` (Auto) | Menu ẩn (Orphan), Mờ có ĐK | `0x385` |
| `0x11` | `00 / 10 / 01` | 1B | N/A | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x0` = Auto** · `0x1` = Floppy · `0x2` = Forced FDD · `0x3` = Hard Disk · `0x4` = CD-ROM | `0x0` (Auto) | Menu ẩn (Orphan), Mờ có ĐK | `0x386` |
| `0x12` | `00 / 10 / 02` | 1B | N/A | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x0` = Auto** · `0x1` = Floppy · `0x2` = Forced FDD · `0x3` = Hard Disk · `0x4` = CD-ROM | `0x0` (Auto) | Menu ẩn (Orphan), Mờ có ĐK | `0x387` |
| `0x13` | `00 / 10 / 03` | 1B | N/A | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x0` = Auto** · `0x1` = Floppy · `0x2` = Forced FDD · `0x3` = Hard Disk · `0x4` = CD-ROM | `0x0` (Auto) | Menu ẩn (Orphan), Mờ có ĐK | `0x388` |
| `0x14` | `00 / 10 / 04` | 1B | N/A | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x0` = Auto** · `0x1` = Floppy · `0x2` = Forced FDD · `0x3` = Hard Disk · `0x4` = CD-ROM | `0x0` (Auto) | Menu ẩn (Orphan), Mờ có ĐK | `0x389` |
| `0x15` | `00 / 10 / 05` | 1B | N/A | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x0` = Auto** · `0x1` = Floppy · `0x2` = Forced FDD · `0x3` = Hard Disk · `0x4` = CD-ROM | `0x0` (Auto) | Menu ẩn (Orphan), Mờ có ĐK | `0x38A` |
| `0x16` | `00 / 10 / 06` | 1B | N/A | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x0` = Auto** · `0x1` = Floppy · `0x2` = Forced FDD · `0x3` = Hard Disk · `0x4` = CD-ROM | `0x0` (Auto) | Menu ẩn (Orphan), Mờ có ĐK | `0x38B` |
| `0x17` | `00 / 10 / 07` | 1B | N/A | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x0` = Auto** · `0x1` = Floppy · `0x2` = Forced FDD · `0x3` = Hard Disk · `0x4` = CD-ROM | `0x0` (Auto) | Menu ẩn (Orphan), Mờ có ĐK | `0x38C` |
| `0x18` | `00 / 10 / 08` | 1B | N/A | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x0` = Auto** · `0x1` = Floppy · `0x2` = Forced FDD · `0x3` = Hard Disk · `0x4` = CD-ROM | `0x0` (Auto) | Menu ẩn (Orphan), Mờ có ĐK | `0x38D` |
| `0x19` | `00 / 10 / 09` | 1B | N/A | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x0` = Auto** · `0x1` = Floppy · `0x2` = Forced FDD · `0x3` = Hard Disk · `0x4` = CD-ROM | `0x0` (Auto) | Menu ẩn (Orphan), Mờ có ĐK | `0x38E` |
| `0x1A` | `00 / 10 / 0A` | 1B | XHCI Legacy Support | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x1` = Enabled** · `0x0` = Disabled | `0x1` (Enabled) | Menu ẩn (Orphan), Ẩn cứng, Mờ có ĐK | `0x377` |
| `0x1B` | `00 / 10 / 0B` | 1B | XHCI Hand-off | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | `0x1` = Enabled · **`0x0` = Disabled** | `0x0` (Disabled) | Menu ẩn (Orphan), Mờ có ĐK | `0x378` |
| `0x1C` | `00 / 10 / 0C` | 1B | Device power-up delay | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x0` = Auto** · `0x1` = Manual | `0x0` (Auto) | Menu ẩn (Orphan), Mờ có ĐK | `0x37D` |
| `0x1D` | `00 / 10 / 0D` | 1B | Device power-up delay in seconds | [Menu Ẩn / Không liên kết] > USB Configuration | Numeric | Khoảng `0x1`..`0x28` (1..40), Step `1` [Dec] | `0x5` | Menu ẩn (Orphan), Mờ có ĐK | `0x37E` |
| `0x1E` | `00 / 10 / 0E` | 1B | USB 2.0 Controller Mode | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | **`0x1` = HiSpeed** · `0x0` = FullSpeed | `0x1` (HiSpeed) | Menu ẩn (Orphan), Ẩn cứng, Mờ có ĐK | `0x376` |
| `0x1F` | `00 / 10 / 0F` | 1B | USB Mass Storage Driver Support | [Menu Ẩn / Không liên kết] > USB Configuration | One Of | `0x0` = Disabled · **`0x1` = Enabled** | `0x1` (Enabled) | Menu ẩn (Orphan), Mờ có ĐK | `0x379` |

<a id="vs-0x43"></a>
### VarStore `0x43`: `FixedBoot`

- **GUID:** `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` · **Size:** `0x200` (512 bytes) · **Phân loại:** NVRAM
- **Mô tả:** Cấu hình Fixed Boot Order
- **Số mục:** **1** (0 có tên, 1 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Boot | One Of | **`0x0`** = *(trống)* · `0x1` = *(trống)* | `0x0` | Ẩn có ĐK | `0xBED` |

<a id="vs-0x44"></a>
### VarStore `0x44`: `FixedBootGroup`

- **GUID:** `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` · **Size:** `0xF` (15 bytes) · **Phân loại:** NVRAM / Nội bộ
- **Mô tả:** Nhóm thiết bị Fixed Boot (dùng cho điều kiện hiển thị)
- **Số mục:** **15** (0 có tên, 15 biến nội bộ không tên)

| Offset | RU.efi (`Pg/Row/Col`) | Size | Tên tùy chọn (Prompt) | Form / Menu | Loại | Giá trị / Tùy chọn (Hex) | Mặc định | Hiển thị / Ghi chú | QID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0x0` | `00 / 00 / 00` | 1B | *(biến nội bộ không tên)* | Setup > Boot | One Of | **`0x0`** = *(trống)* · `0x1` = *(trống)* | `0x0` | Ẩn có ĐK | `0xBEE` |
| `0x1` | `00 / 00 / 01` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC48` |
| `0x2` | `00 / 00 / 02` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC47` |
| `0x3` | `00 / 00 / 03` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC46` |
| `0x4` | `00 / 00 / 04` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC44` |
| `0x5` | `00 / 00 / 05` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC43` |
| `0x6` | `00 / 00 / 06` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC45` |
| `0x7` | `00 / 00 / 07` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC42` |
| `0x8` | `00 / 00 / 08` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC41` |
| `0x9` | `00 / 00 / 09` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC40` |
| `0xA` | `00 / 00 / 0A` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC3F` |
| `0xB` | `00 / 00 / 0B` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC3E` |
| `0xC` | `00 / 00 / 0C` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC3D` |
| `0xD` | `00 / 00 / 0D` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC3C` |
| `0xE` | `00 / 00 / 0E` | 1B | *(biến nội bộ không tên)* | Setup > Save & Exit | Numeric | Khoảng `0x0`..`0xFF` (0..255), Step `0x0` [Dec] | — | DisableIf | `0xC3B` |

---

## 5. Các VarStore Được Khai Báo Nhưng Không Có Câu Hỏi IFR Trực Tiếp (21 VarStore)

> Các VarStore dưới đây có khai báo trong header IFR của `Setup` nhưng không có câu hỏi `One Of` / `Numeric` / `Checkbox` / `String` / `Password` nào tham chiếu trực tiếp trong file dump này.

| VarStoreId | Tên VarStore | GUID | Size | Phân loại | Ghi chú |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `0x02` | `PlatformLang` | `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` | `0x2` (2B) | NVRAM (UEFI Global) | Ngôn ngữ hệ thống UEFI (không có câu hỏi IFR riêng) |
| `0x03` | `PlatformLangCodes` | `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` | `0x2` (2B) | Read-Only (UEFI Global) | Danh sách ngôn ngữ hỗ trợ |
| `0x09` | `BootOrder` | `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` | `0x2` (2B) | NVRAM (UEFI Global) | Thứ tự ưu tiên Boot UEFI |
| `0x0C` | `LegacyDev` | `A56074DB-65FE-45F7-BD21-2D2BDD8E9652` | `0x2` (2B) | Nội bộ | Danh sách thiết bị Legacy |
| `0x0D` | `LegacyGroup` | `A56074DB-65FE-45F7-BD21-2D2BDD8E9652` | `0x2` (2B) | Nội bộ | Nhóm thiết bị Legacy |
| `0x0E` | `LegacyDevOrder` | `A56074DB-65FE-45F7-BD21-2D2BDD8E9652` | `0x2` (2B) | NVRAM | Thứ tự ưu tiên thiết bị Legacy |
| `0x16` | `PNP0700_0_VV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x9` (9B) | Volatile (Super IO) | Trạng thái tạm/phát hiện cho thiết bị Super IO (PNP0700_0_VV) — ghi đè khi reboot |
| `0x17` | `PNP0700_0_NV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x3` (3B) | NVRAM (Super IO) | Cấu hình lưu NVRAM cho thiết bị Super IO (PNP0700_0_NV) |
| `0x18` | `PNP0400_0_VV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x9` (9B) | Volatile (Super IO) | Trạng thái tạm/phát hiện cho thiết bị Super IO (PNP0400_0_VV) — ghi đè khi reboot |
| `0x19` | `PNP0400_0_NV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x3` (3B) | NVRAM (Super IO) | Cấu hình lưu NVRAM cho thiết bị Super IO (PNP0400_0_NV) |
| `0x1A` | `PNP0510_0_VV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x9` (9B) | Volatile (Super IO) | Trạng thái tạm/phát hiện cho thiết bị Super IO (PNP0510_0_VV) — ghi đè khi reboot |
| `0x1B` | `PNP0510_0_NV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x3` (3B) | NVRAM (Super IO) | Cấu hình lưu NVRAM cho thiết bị Super IO (PNP0510_0_NV) |
| `0x20` | `PNP0501_C_VV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x9` (9B) | Volatile (Super IO) | Trạng thái tạm/phát hiện cho thiết bị Super IO (PNP0501_C_VV) — ghi đè khi reboot |
| `0x21` | `PNP0501_C_NV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x3` (3B) | NVRAM (Super IO) | Cấu hình lưu NVRAM cho thiết bị Super IO (PNP0501_C_NV) |
| `0x24` | `PNP0501_E_VV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x9` (9B) | Volatile (Super IO) | Trạng thái tạm/phát hiện cho thiết bị Super IO (PNP0501_E_VV) — ghi đè khi reboot |
| `0x25` | `PNP0501_E_NV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x3` (3B) | NVRAM (Super IO) | Cấu hình lưu NVRAM cho thiết bị Super IO (PNP0501_E_NV) |
| `0x26` | `PNP0501_F_VV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x9` (9B) | Volatile (Super IO) | Trạng thái tạm/phát hiện cho thiết bị Super IO (PNP0501_F_VV) — ghi đè khi reboot |
| `0x27` | `PNP0501_F_NV` | `560BF58A-1E0D-4D7E-953F-2980A261E031` | `0x3` (3B) | NVRAM (Super IO) | Cấu hình lưu NVRAM cho thiết bị Super IO (PNP0501_F_NV) |
| `0x29` | `DebuggerSerialPortsEnabledVar` | `97CA1A5B-B760-4D1F-A54B-D19092032C90` | `0x1` (1B) | Volatile / Nội bộ | Cờ cổng Serial Debugger |
| `0x2A` | `NBPlatformData` | `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` | `0x11` (17B) | Volatile / Nội bộ | Dữ liệu nền tảng North Bridge |
| `0x30` | `SetupAmtFeatures` | `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9` | `0x1` (1B) | Volatile / Nội bộ | Cờ tính năng Intel AMT phát hiện lúc boot |
