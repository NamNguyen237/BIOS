#Requires -Version 5.1
<#
  Supermicro C9Z390-CGW - Tu dong kiem tra 38 offset NVRAM Setup (PASS/FAIL)
  & Chan doan ly do card V100 SXM2 + RTX 2060S bi disabled trong Windows.
  Hoan toan READ-ONLY (khong ghi/sua bat ky du lieu nao).
#>

$ErrorActionPreference = "Continue"

# Check Admin
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "[!] Vui long chay script voi quyen Administrator (hoac click dup file verify_z390_win.bat)!" -ForegroundColor Red
    exit 1
}

$reportPath = Join-Path $PSScriptRoot "z390_diag_report.txt"
$logLines = New-Object System.Collections.Generic.List[string]

function Log($text, $color = "White") {
    Write-Host $text -ForegroundColor $color
    $logLines.Add($text)
}

Log "======================================================================" "Cyan"
Log " Supermicro C9Z390-CGW - AUTO VERIFY NVRAM & MULTI-GPU DIAGNOSTICS" "Cyan"
Log " Thoi gian: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" "Cyan"
Log "======================================================================" "Cyan"

# 1. System / BIOS / Boot Mode Info
Log "`n[1] THONG TIN HE THONG & CHE DO BOOT" "Yellow"
$bb = Get-CimInstance Win32_BaseBoard -ErrorAction SilentlyContinue
$bios = Get-CimInstance Win32_BIOS -ErrorAction SilentlyContinue
$cs = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
Log ("  Mainboard : {0} {1}" -f $bb.Manufacturer, $bb.Product)
Log ("  BIOS      : {0} ({1})" -f $bios.SMBIOSBIOSVersion, $bios.ReleaseDate)
Log ("  RAM       : {0:N1} GB" -f ($cs.TotalPhysicalMemory / 1GB))

$isUefi = $false
$sbText = ""
try {
    $sb = Confirm-SecureBootUEFI -ErrorAction Stop
    $isUefi = $true
    $sbText = "{0}" -f $sb
} catch {
    $sbText = "Unavailable / Disabled ($($_.Exception.Message))"
}

$fwType = (Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control" -Name "PEFirmwareType" -ErrorAction SilentlyContinue).PEFirmwareType
if ($fwType -eq 2 -or $isUefi) {
    Log "  Boot Mode : UEFI (OK)" "Green"
} elseif ($fwType -eq 1) {
    Log "  Boot Mode : LEGACY / BIOS (LOI! Can UEFI)" "Red"
} else {
    Log ("  Boot Mode : Unknown ({0})" -f $fwType) "Yellow"
}
Log ("  SecureBoot: {0}" -f $sbText) $(if ($sbText -eq "False") { "Green" } else { "Yellow" })

# 2. Read live UEFI NVRAM Variable 'Setup' ({ec87d643-eba4-4bb5-a1e5-3f3e36b20da9})
Log "`n[2] TU DONG KIEM TRA 38 OFFSET TRONG NVRAM 'Setup' (PASS / FAIL)" "Yellow"

$csharp = @"
using System;
using System.Runtime.InteropServices;

public static class UefiNvramReader {
    [StructLayout(LayoutKind.Sequential, Pack = 1)]
    struct LUID { public uint LowPart; public int HighPart; }

    [StructLayout(LayoutKind.Sequential, Pack = 1)]
    struct LUID_AND_ATTRIBUTES { public LUID Luid; public uint Attributes; }

    [StructLayout(LayoutKind.Sequential, Pack = 1)]
    struct TOKEN_PRIVILEGES { public uint PrivilegeCount; public LUID_AND_ATTRIBUTES Privileges; }

    [DllImport("advapi32.dll", SetLastError = true)]
    static extern bool OpenProcessToken(IntPtr ProcessHandle, uint DesiredAccess, out IntPtr TokenHandle);

    [DllImport("advapi32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    static extern bool LookupPrivilegeValue(string lpSystemName, string lpName, out LUID lpLuid);

    [DllImport("advapi32.dll", SetLastError = true)]
    static extern bool AdjustTokenPrivileges(IntPtr TokenHandle, bool DisableAllPrivileges, ref TOKEN_PRIVILEGES NewState, uint BufferLength, IntPtr PreviousState, IntPtr ReturnLength);

    [DllImport("kernel32.dll")]
    static extern IntPtr GetCurrentProcess();

    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool CloseHandle(IntPtr hObject);

    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    static extern uint GetFirmwareEnvironmentVariableExW(string lpName, string lpGuid, byte[] pBuffer, uint nSize, out uint pdwAttributes);

    [DllImport("advapi32.dll", CharSet = CharSet.Unicode)]
    static extern int RegOpenKeyExW(IntPtr hKey, string lpSubKey, uint ulOptions, int samDesired, out IntPtr phkResult);

    [DllImport("advapi32.dll", CharSet = CharSet.Unicode)]
    static extern int RegQueryValueExW(IntPtr hKey, string lpValueName, IntPtr lpReserved, out uint lpType, byte[] lpData, ref uint lpcbData);

    [DllImport("advapi32.dll")]
    static extern int RegCloseKey(IntPtr hKey);

    public static byte[] ReadHklmRaw(string subKey, string valueName) {
        IntPtr hKey;
        IntPtr HKEY_LOCAL_MACHINE = new IntPtr(unchecked((int)0x80000002));
        if (RegOpenKeyExW(HKEY_LOCAL_MACHINE, subKey, 0, 0x20019, out hKey) != 0) return null;
        try {
            uint type = 0;
            uint cb = 0;
            int rc = RegQueryValueExW(hKey, valueName, IntPtr.Zero, out type, null, ref cb);
            if (rc != 0 || cb == 0) return null;
            byte[] buf = new byte[cb];
            rc = RegQueryValueExW(hKey, valueName, IntPtr.Zero, out type, buf, ref cb);
            if (rc != 0) return null;
            return buf;
        } finally {
            RegCloseKey(hKey);
        }
    }

    public static bool EnablePrivilege() {
        IntPtr hToken;
        if (!OpenProcessToken(GetCurrentProcess(), 0x0020 | 0x0008, out hToken)) return false;
        try {
            LUID luid;
            if (!LookupPrivilegeValue(null, "SeSystemEnvironmentPrivilege", out luid)) return false;
            TOKEN_PRIVILEGES tp = new TOKEN_PRIVILEGES();
            tp.PrivilegeCount = 1;
            tp.Privileges.Luid = luid;
            tp.Privileges.Attributes = 0x00000002; // SE_PRIVILEGE_ENABLED
            AdjustTokenPrivileges(hToken, false, ref tp, 0, IntPtr.Zero, IntPtr.Zero);
            return Marshal.GetLastWin32Error() == 0;
        } finally {
            CloseHandle(hToken);
        }
    }

    public static byte[] ReadVar(string name, string guid, out int win32Err, out uint attrs) {
        attrs = 0;
        win32Err = 0;
        byte[] buf = new byte[16384];
        uint len = GetFirmwareEnvironmentVariableExW(name, guid, buf, (uint)buf.Length, out attrs);
        if (len == 0) {
            win32Err = Marshal.GetLastWin32Error();
            return null;
        }
        byte[] res = new byte[len];
        Array.Copy(buf, res, len);
        return res;
    }
}
"@

if (-not ("UefiNvramReader" -as [type])) {
    Add-Type -TypeDefinition $csharp -Language CSharp
}

$privOk = [UefiNvramReader]::EnablePrivilege()
$winErr = 0
$attrs = [uint32]0
$setupBytes = [UefiNvramReader]::ReadVar("Setup", "{ec87d643-eba4-4bb5-a1e5-3f3e36b20da9}", [ref]$winErr, [ref]$attrs)

$expected = @(
    # Group 1: Dual Above 4G & Memory
    @{ Off=0x136B; Exp=0x01; Name="Above 4G Decoding (AMI PCI Bus)"; Crit=$true }
    @{ Off=0x0A6D; Exp=0x01; Name="Above 4GB MMIO BIOS Assignment (Intel SA RC)"; Crit=$true }
    @{ Off=0x0B3E; Exp=0x01; Name="Memory Remap"; Crit=$true }
    @{ Off=0x050F; Exp=0x01; Name="MSI Enabled (FADT)"; Crit=$true }
    # Group 2: Pure UEFI & CSM
    @{ Off=0x1397; Exp=0x00; Name="CSM Support (Disabled)"; Crit=$true }
    @{ Off=0x13A2; Exp=0x01; Name="Boot Mode Select (UEFI)"; Crit=$true }
    @{ Off=0x139D; Exp=0x02; Name="Boot Option Filter (UEFI only)"; Crit=$true }
    @{ Off=0x13A0; Exp=0x01; Name="Video OpROM (UEFI)"; Crit=$true }
    @{ Off=0x139F; Exp=0x01; Name="Storage OpROM (UEFI)"; Crit=$false }
    @{ Off=0x000E; Exp=0x00; Name="Fast Boot (Disabled)"; Crit=$false }
    # Group 3: Slot OPROM & Display (Scenario A, no iGPU)
    @{ Off=0x175D; Exp=0x02; Name="CPU SLOT6 OPROM (2060S = EFI)"; Crit=$true }
    @{ Off=0x175A; Exp=0x00; Name="CPU SLOT3 OPROM (V100 = Disabled)"; Crit=$true }
    @{ Off=0x1758; Exp=0x00; Name="CPU SLOT1 OPROM (Empty = Disabled)"; Crit=$false }
    @{ Off=0x0A9A; Exp=0x01; Name="Primary Display (PEG)"; Crit=$true }
    @{ Off=0x0AA0; Exp=0x00; Name="Internal Graphics (Disabled)"; Crit=$true }
    @{ Off=0x1361; Exp=0x03; Name="Primary PEG (CPU SLOT6)"; Crit=$false }
    # Group 4: PEG Stability & Speed
    @{ Off=0x1363; Exp=0x01; Name="Detect Non-Compliance Device (PEG)"; Crit=$true }
    @{ Off=0x09D0; Exp=0x01; Name="PEG0 (SLOT6) Enable Root Port"; Crit=$true }
    @{ Off=0x09D1; Exp=0x01; Name="PEG1 (SLOT3) Enable Root Port"; Crit=$true }
    @{ Off=0x09DC; Exp=0x00; Name="PEG0 Power Down Unused Lanes (Disabled)"; Crit=$false }
    @{ Off=0x09DD; Exp=0x00; Name="PEG1 Power Down Unused Lanes (Disabled)"; Crit=$false }
    @{ Off=0x09D4; Exp=0x03; Name="PEG0 (SLOT6) Max Link Speed (Gen3)"; Crit=$false }
    @{ Off=0x09D5; Exp=0x03; Name="PEG1 (SLOT3) Max Link Speed (Gen3; 0x02=Gen2 ok)"; Crit=$false }
    # Group 5: ASPM, Clock, Power, SGX, VT-d
    @{ Off=0x09C8; Exp=0x00; Name="PEG0 (SLOT6) ASPM (Disabled)"; Crit=$false }
    @{ Off=0x09C9; Exp=0x00; Name="PEG1 (SLOT3) ASPM (Disabled)"; Crit=$false }
    @{ Off=0x09CA; Exp=0x00; Name="PEG2 (SLOT1) ASPM (Disabled)"; Crit=$false }
    @{ Off=0x09F4; Exp=0x00; Name="PEG0 LTR (Disabled)"; Crit=$false }
    @{ Off=0x09F5; Exp=0x00; Name="PEG1 LTR (Disabled)"; Crit=$false }
    @{ Off=0x09F8; Exp=0x00; Name="PEG0 OBFF (Disabled)"; Crit=$false }
    @{ Off=0x09F9; Exp=0x00; Name="PEG1 OBFF (Disabled)"; Crit=$false }
    @{ Off=0x0A96; Exp=0x00; Name="DMI Link ASPM SA (Disabled)"; Crit=$false }
    @{ Off=0x1083; Exp=0x00; Name="DMI Link ASPM PCH (Disabled)"; Crit=$false }
    @{ Off=0x09E3; Exp=0x01; Name="PCIe Spread Spectrum PEG (0x01=Disabled)"; Crit=$false }
    @{ Off=0x0BAB; Exp=0x00; Name="PCIe PLL SSC PCH (0.0%)"; Crit=$false }
    @{ Off=0x0C5D; Exp=0x01; Name="PCIe Clock Gating PCH (0x01=Disabled)"; Crit=$false }
    @{ Off=0x043C; Exp=0x00; Name="ACPI D3Cold Support (Disabled)"; Crit=$false }
    @{ Off=0x07AF; Exp=0x00; Name="SGX (Disabled)"; Crit=$false }
    @{ Off=0x0A6C; Exp=0x00; Name="VT-d (Disabled)"; Crit=$false }
)

if ($null -eq $setupBytes) {
    if ($winErr -eq 203 -and $isUefi) {
        Log ("  [INFO] Bien NVRAM 'Setup' tren Supermicro AMI Aptio V la BS+NV (chi doc duoc o UEFI Boot/modGRUB, khong mo cho Windows Runtime -> Win32Err=203 la BINH THUONG).") "Cyan"
        Log "         Hay xem muc [5] ben duoi de xac nhan Above 4G (256 GB) & PEG1 (16.03 GB) da hoat dong thuc te trong Windows." "Cyan"
    } else {
        Log ("  [LOI] Khong doc duoc bien NVRAM 'Setup' (Win32Err={0}, PrivOk={1})." -f $winErr, $privOk) "Red"
        Log "        Nguyen nhan thuong gap: Windows dang boot che do Legacy (khong phai UEFI) hoac khong phai main C9Z390-CGW." "Red"
    }
} else {
    Log ("  Doc thanh cong bien 'Setup': kich thuoc = {0} byte (0x{0:X}), Attr = 0x{1:X}" -f $setupBytes.Length, $attrs) "Green"
    if ($setupBytes.Length -ne 6080) {
        Log ("  [CANH BAO] Kich thuoc khac 6080 (0x17C0) - co the BIOS khac Rev 1.3!") "Red"
    }
    $pass = 0
    $fails = New-Object System.Collections.Generic.List[object]
    foreach ($item in $expected) {
        if ($item.Off -lt $setupBytes.Length) {
            $actual = $setupBytes[$item.Off]
            # Allow 0x02 (Gen2) as acceptable on PEG1 0x09D5 if user manually lowered speed
            $ok = ($actual -eq $item.Exp) -or ($item.Off -eq 0x09D5 -and $actual -eq 0x02)
            if ($ok) {
                $pass++
            } else {
                $fails.Add([PSCustomObject]@{
                    Offset = ("0x{0:X4}" -f $item.Off)
                    Actual = ("0x{0:X2}" -f $actual)
                    Expect = ("0x{0:X2}" -f $item.Exp)
                    Crit   = $(if ($item.Crit) { "QUAN TRONG" } else { "Khuyen nghi" })
                    Name   = $item.Name
                })
            }
        }
    }
    $total = $expected.Count
    if ($fails.Count -eq 0) {
        Log ("  ==> KET QUA NVRAM: PASS {0}/{1} (100% KHOP CHUAN!)" -f $pass, $total) "Green"
    } else {
        Log ("  ==> KET QUA NVRAM: PASS {0}/{1} | FAIL {2} OFFSET:" -f $pass, $total, $fails.Count) "Red"
        foreach ($f in $fails) {
            Log ("      [FAIL] {0} | Thuc te={1} | Mong doi={2} | ({3}) {4}" -f $f.Offset, $f.Actual, $f.Expect, $f.Crit, $f.Name) "Red"
        }
    }
    if (0x0AA4 -lt $setupBytes.Length) {
        Log ("  [INFO] Max TOLUD (0x0AA4) = 0x{0:X2} (0x00=Dynamic, 0x07=2.5GB, 0x05=2.0GB)" -f $setupBytes[0x0AA4]) "Gray"
        Log ("  [INFO] SR-IOV    (0x136C) = 0x{0:X2} | Peer Mem Write (0x0C60) = 0x{1:X2}" -f $setupBytes[0x136C], $setupBytes[0x0C60]) "Gray"
    }
}

# 3. Diagnose ALL NVIDIA Devices in Windows Device Manager
Log "`n[3] CHAN DOAN TOAN BO CARD NVIDIA TRONG WINDOWS DEVICE MANAGER" "Yellow"

$errMap = @{
    0  = "OK (Hoat dong binh thuong)"
    10 = "Code 10: This device cannot start (Loi khoi tao phan cung/driver/PCIe link)"
    12 = "Code 12: Cannot find enough free resources (THIEU VUNG MMIO/BAR ABOVE 4G hoac Max TOLUD)"
    18 = "Code 18: Reinstall drivers"
    22 = "Code 22: This device is DISABLED (Dang bi TAT thu cong trong Device Manager -> chuot phai chon Enable!)"
    28 = "Code 28: Drivers are not installed (Chua cai driver)"
    31 = "Code 31: Cannot load drivers (Xung dot driver GeForce vs Tesla/Data Center)"
    43 = "Code 43: Windows has stopped this device (LOI KINH DIEN V100+2060S: sai driver, WDDM/TCC, hoac loi link/nguon V100)"
    45 = "Code 45: Not connected"
}

$nvDevs = Get-CimInstance Win32_PnPEntity | Where-Object { $_.PNPDeviceID -like "PCI\VEN_10DE*" }
if (-not $nvDevs) {
    Log "  [LOI] Khong thay bat ky thiet bi PCI\VEN_10DE nao trong Windows!" "Red"
} else {
    foreach ($d in $nvDevs) {
        # Bo qua cac sub-function am thanh / USB-C tren RTX 2060S, hien toan bo GPU / 3D Controller / Unknown device cua NVIDIA
        if ($d.PNPClass -in @("MEDIA", "USB", "UCM") -or $d.Name -match "High Definition Audio|USB|UCSI|Type-C") { continue }
        $code = [int]$d.ConfigManagerErrorCode
        $codeDesc = if ($errMap.ContainsKey($code)) { $errMap[$code] } else { "Code $code" }
        $col = if ($code -eq 0) { "Green" } else { "Red" }

        Log ("  ------------------------------------------------------------------" ) "DarkGray"
        Log ("  Ten thiet bi : {0}" -f $d.Name) $col
        Log ("  Class / Stt  : {0} | Status={1} | {2}" -f $d.PNPClass, $d.Status, $codeDesc) $col
        Log ("  Device ID    : {0}" -f $d.PNPDeviceID) "Gray"

        try {
            $loc = (Get-PnpDeviceProperty -InstanceId $d.PNPDeviceID -KeyName "DEVPKEY_Device_LocationInfo" -ErrorAction SilentlyContinue).Data
            $pstat = (Get-PnpDeviceProperty -InstanceId $d.PNPDeviceID -KeyName "DEVPKEY_Device_ProblemStatus" -ErrorAction SilentlyContinue).Data
            $dver = (Get-PnpDeviceProperty -InstanceId $d.PNPDeviceID -KeyName "DEVPKEY_Device_DriverVersion" -ErrorAction SilentlyContinue).Data
            $dinf = (Get-PnpDeviceProperty -InstanceId $d.PNPDeviceID -KeyName "DEVPKEY_Device_DriverInfPath" -ErrorAction SilentlyContinue).Data
            $svc  = (Get-PnpDeviceProperty -InstanceId $d.PNPDeviceID -KeyName "DEVPKEY_Device_Service" -ErrorAction SilentlyContinue).Data
            $lSpd = (Get-PnpDeviceProperty -InstanceId $d.PNPDeviceID -KeyName "DEVPKEY_PciDevice_CurrentLinkSpeed" -ErrorAction SilentlyContinue).Data
            $lWid = (Get-PnpDeviceProperty -InstanceId $d.PNPDeviceID -KeyName "DEVPKEY_PciDevice_CurrentLinkWidth" -ErrorAction SilentlyContinue).Data
            Log ("  Vi tri PCIe  : {0}" -f $loc) "White"
            if ($lSpd -and $lWid) {
                Log ("  PCIe Link    : Gen{0} x{1}" -f $lSpd, $lWid) "Green"
            }
            Log ("  Driver / Svc : ver={0} | inf={1} | svc={2}" -f $dver, $dinf, $svc) "White"
            if ($null -ne $pstat -and $pstat -ne 0) {
                Log ("  ProblemStatus: 0x{0:X8}" -f ([uint32]$pstat)) "Red"
            }
        } catch {}

        # Check allocated Memory BARs for this GPU!
        $memRes = Get-CimAssociatedInstance -InputObject $d -ResultClassName Win32_DeviceMemoryAddress -ErrorAction SilentlyContinue
        if ($memRes) {
            $hasAbove4G = $false
            foreach ($m in ($memRes | Sort-Object StartingAddress)) {
                $st = [uint64]$m.StartingAddress
                $en = [uint64]$m.EndingAddress
                $sz = ($en - $st) + 1
                $szStr = if ($sz -ge 1GB) { "{0:N2} GB" -f ($sz / 1GB) } elseif ($sz -ge 1MB) { "{0:N1} MB" -f ($sz / 1MB) } else { "{0:N0} KB" -f ($sz / 1KB) }
                $tag = if ($st -ge 0x100000000) { $hasAbove4G = $true; "[ABOVE 4G]" } else { "[<4G]" }
                Log ("  Memory BAR   : 0x{0:X12} - 0x{1:X12} ({2}) {3}" -f $st, $en, $szStr, $tag) $(if ($st -ge 0x100000000) { "Green" } else { "Gray" })
            }
            if (-not $hasAbove4G) {
                Log "  [CANH BAO] Card nay CHUA duoc cap vung Memory BAR > 4GB!" "Yellow"
            }
        } else {
            Log "  Memory BAR   : (KHONG DUOC CAP TAI NGUYEN MEMORY - thuong la Code 12 / Code 22 / Code 43)" "Red"
        }
    }
}

# 4. Check Registry Display Adapters (WDDM vs TCC / AdapterType)
Log "`n[4] KIEM TRA REGISTRY DISPLAY CLASS (AdapterType / WDDM vs TCC)" "Yellow"
$clsBase = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}"
Get-ChildItem $clsBase -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match "^\d{4}$" } | ForEach-Object {
    $p = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
    if ($p.DriverDesc -match "NVIDIA|Tesla|GeForce|3D") {
        Log ("  [{0}] {1} | Ver={2} | AdapterType={3} | MatchingId={4}" -f $_.PSChildName, $p.DriverDesc, $p.DriverVersion, $p.AdapterType, $p.MatchingDeviceId) "White"
    }
}

# 5. Check PCI Root Complex & PEG0/PEG1 Large Memory (>4GB) directly from Registry CM_RESOURCE_LIST
Log "`n[5] KIEM TRA CUA SO LARGE MEMORY (>4GB) TREN ROOT COMPLEX & KHE PEG (REGISTRY)" "Yellow"

function Get-CmMemRanges([byte[]]$raw) {
    $res = New-Object System.Collections.Generic.List[object]
    if ($null -eq $raw -or $raw.Length -lt 20) { return $res }
    $pcnt = [BitConverter]::ToUInt32($raw, 16)
    if ($pcnt -eq 0) { return $res }
    $dsize = [int][Math]::Floor(($raw.Length - 20) / $pcnt)
    if ($dsize -lt 16) { return $res }
    $off = 20
    for ($i = 0; $i -lt $pcnt; $i++) {
        if ($off + 16 -gt $raw.Length) { break }
        $rtype = $raw[$off]
        $flags = [BitConverter]::ToUInt16($raw, $off + 2)
        $start = [BitConverter]::ToUInt64($raw, $off + 4)
        $len32 = [uint64][BitConverter]::ToUInt32($raw, $off + 12)
        if ($rtype -eq 3) {
            $res.Add([PSCustomObject]@{ Kind="MEM32/64"; Start=$start; Len=$len32 })
        } elseif ($rtype -eq 7) {
            $realLen = $len32
            if (($flags -band 0x0200) -ne 0) { $realLen = $len32 -shl 8 }
            elseif (($flags -band 0x0400) -ne 0) { $realLen = $len32 -shl 16 }
            elseif (($flags -band 0x0800) -ne 0) { $realLen = $len32 -shl 32 }
            $res.Add([PSCustomObject]@{ Kind="MEM64-LRG"; Start=$start; Len=$realLen })
        }
        $off += $dsize
    }
    return $res
}

$rcFound64 = $false
$rcRaw = [UefiNvramReader]::ReadHklmRaw("SYSTEM\CurrentControlSet\Enum\ACPI\PNP0A08\0\LogConf", "BootConfig")
if ($rcRaw) {
    foreach ($r in (Get-CmMemRanges $rcRaw)) {
        if ($r.Start -ge 0x100000000) {
            $rcFound64 = $true
            Log ("  Root Complex [{0}] : 0x{1:X12} (len = {2:N2} GB) [ABOVE 4G OK]" -f $r.Kind, $r.Start, ($r.Len / 1GB)) "Green"
        }
    }
}
if (-not $rcFound64) {
    Log "  [LOI NGHIEM TRONG] PCI Root Complex KHONG CO cua so Large Memory (>4GB) trong BootConfig!" "Red"
}

$pegTargets = @(
    @{ Label="PEG0 (CPU SLOT6 - 2060S)"; Match="*DEV_1901*" }
    @{ Label="PEG1 (CPU SLOT3 - V100) "; Match="*DEV_1905*" }
)
foreach ($pt in $pegTargets) {
    $keys = Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Enum\PCI" -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -like $pt.Match }
    foreach ($k in $keys) {
        Get-ChildItem $k.PSPath -ErrorAction SilentlyContinue | ForEach-Object {
            $relPath = ("SYSTEM\CurrentControlSet\Enum\PCI\{0}\{1}\Control" -f $k.PSChildName, $_.PSChildName)
            $ac = [UefiNvramReader]::ReadHklmRaw($relPath, "AllocConfig")
            if ($ac) {
                foreach ($r in (Get-CmMemRanges $ac)) {
                    $szStr = if ($r.Len -ge 1GB) { "{0:N3} GB" -f ($r.Len / 1GB) } else { "{0:N1} MB" -f ($r.Len / 1MB) }
                    $col = if ($r.Start -ge 0x100000000) { "Green" } else { "Gray" }
                    Log ("  {0} Alloc [{1}]: 0x{2:X12} ({3})" -f $pt.Label, $r.Kind, $r.Start, $szStr) $col
                }
            }
        }
    }
}

# 6. Check nvidia-smi
Log "`n[6] KET QUA NVIDIA-SMI" "Yellow"
$nvSmi = Get-Command nvidia-smi -ErrorAction SilentlyContinue
if (-not $nvSmi -and (Test-Path "C:\Windows\System32\nvidia-smi.exe")) { $nvSmi = "C:\Windows\System32\nvidia-smi.exe" }
if ($nvSmi) {
    $out = & nvidia-smi 2>&1
    foreach ($line in $out) { Log ("  " + $line) "Gray" }
} else {
    Log "  Khong tim thay nvidia-smi.exe (chua cai driver NVIDIA hoac khong nam trong PATH)." "Yellow"
}

# 7. Check recent nvlddmkm System Event Log errors (Event ID 14 / Xid 62)
Log "`n[7] KIEM TRA LOI DRIVER KERNEL (nvlddmkm Event ID 14 / Xid)" "Yellow"
$nvEvts = Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='nvlddmkm'} -MaxEvents 5 -ErrorAction SilentlyContinue
if (-not $nvEvts) {
    Log "  Khong co loi nvlddmkm nao trong System Event Log. (OK)" "Green"
} else {
    foreach ($e in $nvEvts) {
        $p0 = if ($e.Properties.Count -ge 1) { $e.Properties[0].Value } else { "" }
        $p1 = if ($e.Properties.Count -ge 2) { $e.Properties[1].Value } else { "" }
        $tag = if ($p1 -match "00000011 00000000") { " <-- Xid 62 (PMU Falcon Halt)" } else { "" }
        Log ("  {0} | ID={1} | {2} | {3}{4}" -f $e.TimeCreated.ToString("yyyy-MM-dd HH:mm:ss"), $e.Id, $p0, $p1, $tag) "Red"
    }
}

$logLines | Set-Content -Path $reportPath -Encoding UTF8
Log "`n======================================================================" "Cyan"
Log (" Da luu bao cao day du tai: {0}" -f $reportPath) "Cyan"
Log " Ban co the copy noi dung file nay gui lai de toi bat benh chinh xac 100%!" "Cyan"
Log "======================================================================" "Cyan"
