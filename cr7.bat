<# :
@echo off
chcp 65001 >nul

:: =====================================================================
::  CHON NGAY + KHUNG GIO + CHO LUU FILE
::  (1) NHAY DUP FILE -> bat hoi 3 cau, chi can ENTER 3 LAN de quet HOM NAY (ca ngay, luu root C:\):
::        Nhap NGAY THANG NAM khao sat (vi du 18/10/2026):   <- go ngay roi Enter
::        Nhap KHUNG GIO (vi du 0800-1700), Enter de quet CA NGAY:  <- Enter = ca ngay
::        Nhap CHO LUU bang chung, Enter = C:\, go "chon" = mo hop thu muc:
::  (2) CHI MOT DONG LENH (truyen tham so thi KHONG hoi nua):
::        cr7.bat                     -> hom nay, ca ngay
::        cr7.bat 18/10               -> ngay 18/10/2026, ca ngay
::        cr7.bat 18/10/2026 0800-1700-> chi quet 08:00 den 17:00 ngay 18/10
::        cr7.bat 18/10 22-06         -> 22:00 hom nay den 06:00 hom sau (qua nua dem)
::        cr7.bat hom qua             -> ngay hom qua, ca ngay
::        cr7.bat 18/10 full          -> quet ca C:\Windows (CHAM hon nhieu lan)
::        cr7.bat 18/10 0800-1700 D:\xuly  -> luu bao cao vao D:\xuly (khong dau cach)
::    Cach ghi gio hop le: 0800-1700 | 08:00-17:00 | 8.00-17.00 | 8-17 | 8h-17h | 8 gio - 17 gio
::    Khung gio qua nua dem (22-06) van tinh dung (den 06:00 ngay hom sau).
::    Cho luu: nhan duong dan tuyet doi (D:\xuly, C:\Users\PC\Desktop), "~\Desktop",
::             "%USERPROFILE%\Desktop", duong dan TUONG DOI thi tinh theo thu muc file .bat.
::             Duong dan co dau cach: o chuyen len thi boc nhay kep ("D:\De Xuat"), o hoi thi go thang.
:: =====================================================================
set "ARGS="
set "KHOI="
set "LUU="
if not "%~1"=="" set "ARGS=%~1"
if not "%~2"=="" set "ARGS=%ARGS% %~2"
if not "%~3"=="" set "ARGS=%ARGS% %~3"
if not "%~4"=="" set "ARGS=%ARGS% %~4"
:askDate
if not "%ARGS%"=="" goto gotDate
set /p "ARGS=Nhap NGAY THANG NAM khao sat (vi du 18/10/2026), Enter = HOM NAY: "
if "%ARGS%"=="" set "ARGS=hom-nay"
set /p "KHOI=Nhap KHUNG GIO (vi du 0800-1700), Enter de quet CA NGAY: "
set /p "LUU=Nhap CHO LUU bang chung, Enter = %~d0\, go 'chon' de mo hop thu muc: "
:gotDate
set "FULLARG=%ARGS%"
if not "%KHOI%"=="" set "FULLARG=%FULLARG%#%KHOI%"
if "%KHOI%"=="" if not "%LUU%"=="" set "FULLARG=%FULLARG%#"
if not "%LUU%"=="" set "FULLARG=%FULLARG%#%LUU%"

net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [!] Dang yeu cau quyen Quan tri vien ^(Administrator^)...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -ArgumentList '\"%FULLARG%\"' -Verb RunAs"
    exit /b
)

title TRICH XUAT BANG CHUNG - %FULLARG%
powershell -NoProfile -ExecutionPolicy Bypass -Command "$env:CR7_ARGS='%FULLARG%'; $env:CR7_SCRIPT='%~f0'; Invoke-Expression (Get-Content -LiteralPath '%~f0' -Raw -Encoding UTF8)"

echo ========================================================
echo HOAN TAT! Duong dan luu bang chung da in o ben tren.
echo ========================================================
pause
exit /b
#>

$ErrorActionPreference = 'SilentlyContinue'
$swAll = [System.Diagnostics.Stopwatch]::StartNew()

function Convert-Cr7Date([string]$raw) {
    if ([string]::IsNullOrWhiteSpace($raw)) { return $null }
    $t = $raw.Trim().ToLower()
    $now = Get-Date
    if (@('hom nay', 'homnay', 'hom-nay', 'hom_nay', 'today', 'hn') -contains $t) { return $now.Date }
    if (@('hom qua', 'homqua', 'qua', 'yesterday') -contains $t) { return $now.Date.AddDays(-1) }
    $s = $t -replace '[/._ ]', '-'
    $y = 0; $mo = 0; $dd = 0
    if     ($s -match '^(\d{4})-(\d{1,2})-(\d{1,2})$') { $y = [int]$Matches[1]; $mo = [int]$Matches[2]; $dd = [int]$Matches[3] }
    elseif ($s -match '^(\d{1,2})-(\d{1,2})-(\d{4})$') { $dd = [int]$Matches[1]; $mo = [int]$Matches[2]; $y = [int]$Matches[3] }
    elseif ($s -match '^(\d{1,2})-(\d{1,2})$')         { $dd = [int]$Matches[1]; $mo = [int]$Matches[2]; $y = $now.Year }
    elseif ($s -match '^(\d{4})(\d{2})(\d{2})$')       { $y = [int]$Matches[1]; $mo = [int]$Matches[2]; $dd = [int]$Matches[3] }
    elseif ($s -match '^(\d{2})(\d{2})(\d{4})$')       { $dd = [int]$Matches[1]; $mo = [int]$Matches[2]; $y = [int]$Matches[3] }
    else { return $null }
    try { return ([datetime]::new($y, $mo, $dd)).Date } catch { return $null }
}

function Convert-Cr7Clock([string]$s) {
    if ([string]::IsNullOrWhiteSpace($s)) { return $null }
    $t = $s.Trim()
    $h = -1; $m = -1
    if     ($t -match '^(\d{1,2})[:.](\d{2})$') { $h = [int]$Matches[1]; $m = [int]$Matches[2] }
    elseif ($t -match '^(\d{1,2})$')            { $h = [int]$Matches[1]; $m = 0 }
    elseif ($t -match '^(\d{3,4})$')            { $p = $Matches[1].PadLeft(4, '0'); $h = [int]$p.Substring(0, 2); $m = [int]$p.Substring(2, 2) }
    else { return $null }
    if ($h -lt 0 -or $h -gt 23 -or $m -lt 0 -or $m -gt 59) { return $null }
    return [TimeSpan]::FromMinutes($h * 60 + $m)
}

function Convert-Cr7Range([string]$s) {
    if ([string]::IsNullOrWhiteSpace($s)) { return $null }
    $t = ($s -replace '[^0-9\-\.:]', '')
    if ($t -match '^(\d{1,2}[:.]\d{2}|\d{1,4})-(\d{1,2}[:.]\d{2}|\d{1,4})$') {
        $a = Convert-Cr7Clock $Matches[1]
        $b = Convert-Cr7Clock $Matches[2]
        if ($null -ne $a -and $null -ne $b) { return , @($a, $b) }
    }
    return $null
}

function Convert-Cr7Rot13([string]$s) {
    if ([string]::IsNullOrEmpty($s)) { return $s }
    $out = New-Object System.Text.StringBuilder
    foreach ($ch in $s.ToCharArray()) {
        if ($ch -cmatch '[A-Z]') { [void] $out.Append([char] ((([int] $ch - 65 + 13) % 26) + 65)) }
        elseif ($ch -cmatch '[a-z]') { [void] $out.Append([char] ((([int] $ch - 97 + 13) % 26) + 97)) }
        else { [void] $out.Append($ch) }
    }
    return $out.ToString()
}

function H([string]$s, [int]$max = 0) {
    if ([string]::IsNullOrEmpty($s)) { return '' }
    $v = ($s -replace '\s+', ' ').Trim()
    if ($max -gt 0 -and $v.Length -gt $max) { $v = $v.Substring(0, $max) + ' [...]' }
    return $v.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;')
}

function Show-Cr7FolderPicker([string]$msg) {
    try {
        $shell  = New-Object -ComObject Shell.Application
        $picked = $shell.BrowseForFolder(0, $msg, 0x0050, 0)
        if (-not $picked) { return $null }
        $p = [string]$picked.Self.Path
        if ([string]::IsNullOrWhiteSpace($p)) { return $null }
        return $p
    } catch {
        Write-Host '[!] Mo hop chon thu muc that bai -> nhap duong dan bang tay.' -ForegroundColor Yellow
        return $null
    }
}

function Resolve-Cr7OutDir([string]$p, [string]$fallback) {
    if ([string]::IsNullOrWhiteSpace($p)) { return $fallback }
    $t = ('' + $p).Trim().Trim('"').Trim()
    if ($t -imatch '^(mac-dinh|macdinh|default|root)$') { return $fallback }
    if ($t -imatch '^(chon|pick|dialog)$') {
        $c = Show-Cr7FolderPicker 'Chon thu muc de luu bang chung'
        if ([string]::IsNullOrWhiteSpace($c)) {
            $c = Read-Host '  Nhap duong dan thu muc khac (Enter = mac dinh)'
            if ([string]::IsNullOrWhiteSpace($c)) { return $fallback }
        }
        $t = $c
    }
    $t = [Environment]::ExpandEnvironmentVariables($t)
    if ($t -like '~\*' -or $t -like '~/*') { $t = Join-Path ([string]$HOME) (($t.Substring(1)) -replace '^[\\/]', '') }
    try {
        if (-not [System.IO.Path]::IsPathRooted($t)) {
            $base = try { Split-Path -Parent $scriptPath } catch { (Get-Location).Path }
            $t = Join-Path $base $t
        }
    } catch { }
    while ($t.Length -gt 3 -and ($t.EndsWith('\') -or $t.EndsWith('/'))) { $t = $t.Substring(0, $t.Length - 1) }
    if ($t -match '^[A-Za-z]:\\?$') { $t = ($t.Substring(0, 2)) + '\' }
    try {
        if (Test-Path -LiteralPath $t -PathType Leaf) {
            Write-Host ("[!] '{0}' la FILE, khong phai thu muc -> ve mac dinh {1}" -f $t, $fallback) -ForegroundColor Yellow
            return $fallback
        }
        if (-not (Test-Path -LiteralPath $t)) { [void] (New-Item -ItemType Directory -Path $t -Force -ErrorAction Stop) }
        $probe = Join-Path $t ('.cr7_probe_{0}.tmp' -f $PID)
        Set-Content -LiteralPath $probe -Value 'x' -Encoding ASCII -ErrorAction Stop
        Remove-Item -LiteralPath $probe -Force -ErrorAction SilentlyContinue
        return $t
    } catch {
        Write-Host ("[!] Khong ghi duoc vao '{0}' -> luu ve mac dinh {1}" -f $t, $fallback) -ForegroundColor Yellow
        try { Remove-Item -LiteralPath (Join-Path $t ('.cr7_probe_{0}.tmp' -f $PID)) -Force -ErrorAction SilentlyContinue } catch { }
        return $fallback
    }
}

# ================= 0. CHON NGAY + KHUNG GIO + CHO LUU + CHE DO QUET =================
$rawArgs = ('' + $env:CR7_ARGS).Trim().Trim('"').Trim()
$khoiRaw = ''
$outRaw  = ('' + $env:CR7_OUTDIR)
$segs = @($rawArgs -split '#')
if ($segs.Count -ge 2) { $khoiRaw = ('' + $segs[1]).Trim() }
if ($segs.Count -ge 3) { $t3 = (($segs[2..($segs.Count - 1)] -join '#')).Trim(); if ($t3 -ne '') { $outRaw = $t3 } }
$rawArgs = ('' + $segs[0]).Trim()
$quick = ($env:CR7_QUET -ne 'full')
$dateParts = [System.Collections.Generic.List[string]]::new()
$tokList = @($rawArgs -split '\s+')
for ($ti = 0; $ti -lt $tokList.Count; $ti++) {
    $tk = $tokList[$ti]
    if ([string]::IsNullOrWhiteSpace($tk)) { continue }
    if ($tk -imatch '^(full|day-du|daydu)$') { $quick = $false; continue }
    if ($tk -imatch '^(nhanh|fast)$') { $quick = $true; continue }
    if ($tk -imatch '^(chon|pick|dialog|mac-dinh|macdinh|default)$') {
        if ([string]::IsNullOrWhiteSpace($outRaw)) { $outRaw = $tk }
        continue
    }
    if ($tk -match '^([A-Za-z]:[\\/]|\\\\|~[/\\]|\.[/\\]|%[A-Za-z_]+%)') {
        # Duong dan: nuoi luon cac token con lai (duong dan co dau cach), ngoai tru gio/ngay/che do
        $tail = @()
        if ($ti -lt ($tokList.Count - 1)) { $tail = @($tokList[($ti + 1)..($tokList.Count - 1)]) }
        $keep = [System.Collections.Generic.List[string]]::new()
        foreach ($x in $tail) {
            if ([string]::IsNullOrWhiteSpace($x)) { continue }
            if ($x -imatch '^(full|day-du|daydu)$') { $quick = $false; continue }
            if ($x -imatch '^(nhanh|fast|chon|pick|dialog|mac-dinh|macdinh|default)$') { continue }
            if ($x -match '^(\d{1,2}[:.]\d{2}|\d{3,4})-(\d{1,2}[:.]\d{2}|\d{3,4})$') { if ([string]::IsNullOrWhiteSpace($khoiRaw)) { $khoiRaw = $x }; continue }
            if ($x -match '^\d{1,4}[/.-]\d{1,4}([/.-]\d{1,4})?$') { [void] $dateParts.Add($x); continue }
            if (@('hom', 'qua', 'nay', 'hom-nay', 'homnay', 'today', 'hn') -contains $x.ToLower()) { [void] $dateParts.Add($x); continue }
            [void] $keep.Add($x)
        }
        if ([string]::IsNullOrWhiteSpace($outRaw)) { $outRaw = if ($keep.Count) { (@($tk) + $keep) -join ' ' } else { $tk } }
        $ti = $tokList.Count
        continue
    }
    if ($tk -match '^(\d{1,2}[:.]\d{2}|\d{3,4})-(\d{1,2}[:.]\d{2}|\d{3,4})$' -or
        ($dateParts.Count -gt 0 -and $tk -match '^\d{1,4}-\d{1,4}$')) {
        if ([string]::IsNullOrWhiteSpace($khoiRaw)) { $khoiRaw = $tk }
        continue
    }
    [void] $dateParts.Add($tk)
}
$rawDate = ($dateParts -join ' ')
if ([string]::IsNullOrWhiteSpace($rawDate)) { $rawDate = (Get-Date).ToString('yyyy-MM-dd') }
$day = Convert-Cr7Date $rawDate
if (-not $day) {
    Write-Host "[!] Nguyen '$rawArgs' khong doc duoc ngay. Hop le: 18/10/2026 | 18/10 | 2026-10-18 | hom qua" -ForegroundColor Yellow
    $day = Convert-Cr7Date (Read-Host '  Nhap lai ngay khao sat')
    if (-not $day) { $day = (Get-Date).Date }
}
if ($day -gt (Get-Date).Date) { Write-Host "[!] Ngay $day thuoc TUONG LAI -> chuyen ve hom nay." -ForegroundColor Yellow; $day = (Get-Date).Date }

# Khung gio: mac dinh = ca ngay (00:00:00 -> 23:59:59). Nhap 0800-1700 / 08:00-17:00 de hep hon.
$start = $day
$end   = $day.AddDays(1).AddTicks(-1)
$custom = $false
$crosses = $false
$rg = Convert-Cr7Range ('' + $khoiRaw)
if ($rg -and $rg[0] -eq $rg[1]) { Write-Host "[!] Khung gio '$khoiRaw' co gio bat dau = gio ket thuc -> quet CA NGAY." -ForegroundColor Yellow; $rg = $null; $khoiRaw = '' }
if ($rg) {
    $start  = $day.Add($rg[0])
    $end    = $day.Add($rg[1])
    $custom = $true
    if ($end -le $start) {
        $end = $end.AddDays(1); $crosses = $true
        Write-Host ("[!] Khung gio qua nua dem -> tinh den {0}." -f $end.ToString('dd/MM/yyyy HH:mm')) -ForegroundColor Yellow
    }
    if ($end -gt (Get-Date).AddDays(1)) { Write-Host '[!] Khung gio nam hoan toan o TUONG LAI -> khong the co bang chung.' -ForegroundColor Yellow }
} elseif (-not [string]::IsNullOrWhiteSpace($khoiRaw)) {
    Write-Host "[!] Khung gio '$khoiRaw' khong hieu. Vi du hop le: 0800-1700 | 08:00-17:00 | 8-17. Quet CA NGAY." -ForegroundColor Yellow
}

function Test-Cr7InRange([Nullable[datetime]]$dt) {
    if (-not $dt) { return $false }
    return ($dt -ge $start -and $dt -le $end)
}

$stamp  = $day.ToString('dd_MM_yyyy')
if ($custom) {
    $stamp = $stamp + '_' + $start.ToString('HHmm') + 'h-' + $end.ToString('HHmm') + 'h'
    if ($crosses) { $stamp = $stamp + '_quadem' }
}
$ngayVN = $day.ToString('dd/MM/yyyy')
if ($custom) {
    $rangeVN = "$ngayVN, tu luc $($start.ToString('HH:mm')) den $($end.ToString('HH:mm'))"
    if ($crosses) { $rangeVN = "$ngayVN, tu luc $($start.ToString('HH:mm')) den $($end.ToString('HH:mm')) ngay $($end.ToString('dd/MM/yyyy'))" }
} else {
    $rangeVN = "$ngayVN (ca ngay)"
}
$utcS   = $start.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
$utcE   = $end.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ')

$scriptPath = if ($env:CR7_SCRIPT -and (Test-Path -LiteralPath $env:CR7_SCRIPT)) { $env:CR7_SCRIPT } else { 'C:\cr7.bat' }
$driveRoot  = (Split-Path -Qualifier $scriptPath) + '\'
$parentDir  = Resolve-Cr7OutDir $outRaw $driveRoot
$targetDir  = Join-Path $parentDir ("BangChung_{0}_{1}" -f $stamp, $env:COMPUTERNAME)
if (-not (Test-Path -LiteralPath $targetDir)) { [void] (New-Item -ItemType Directory -Path $targetDir -Force) }

Write-Host '========================================================'
Write-Host ("  BANG CHUNG DINH DANH + GIAN LAN + LENH TERMINAL : {0}" -f $rangeVN)
Write-Host ("  Che do quet : {0}" -f $(if ($quick) { 'NHANH (bo qua C:\Windows)' } else { 'DAY DU (ca C:\Windows)' }))
Write-Host ("  Luu tai     : {0}" -f $targetDir)
Write-Host '========================================================'

function Get-Cr7Events([string]$channel, [string]$evtxName) {
    $evtx = Join-Path $targetDir $evtxName
    $xp = "*[System[TimeCreated[@SystemTime>='$utcS' and @SystemTime<='$utcE']]]"
    & wevtutil epl "`"$channel`"" "`"$evtx`"" "/q:$xp" /ow:true 2>$null | Out-Null
    $evts = $null
    if (Test-Path -LiteralPath $evtx) { $evts = Get-WinEvent -Path $evtx -ErrorAction SilentlyContinue }
    if (-not $evts) { $evts = Get-WinEvent -FilterHashtable @{ LogName = $channel; StartTime = $start; EndTime = $end } -ErrorAction SilentlyContinue }
    return @($evts | Where-Object { $_ -and $_.TimeCreated -ge $start -and $_.TimeCreated -le $end })
}
function Add-Row($list, $thoiGian, $nguon, $ma, $thongTin) {
    [void] $list.Add([PSCustomObject]@{ ThoiGian = $thoiGian; NguonLog = $nguon; EventID = $ma; ThongTin = ((('' + $thongTin) -replace '\s+', ' ').Trim()) })
}
function New-Cap([string]$name) {
    $f = Join-Path $targetDir $name
    if (Test-Path -LiteralPath $f) { Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue }
    return $f
}

# ================= [1/7] DINH DANH MAY =================
Write-Host '[1/7] Lay thong tin dinh danh phan cung...'
$fId = New-Cap "01_DinhDanh_May_$stamp.txt"
@"
TRICH XUAT BANG CHUNG : $rangeVN  (may: $env:COMPUTERNAME)
Thoi gian chay : $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')
User hien tai  : $env:USERNAME
He dieu hanh   : $((Get-CimInstance Win32_OperatingSystem).Caption) build $((Get-CimInstance Win32_OperatingSystem).BuildNumber)
Múi gio        : $((Get-TimeZone).Id) (UTC$((Get-Date).ToString('zzz')))
Dinh danh ngay : Su kien UTC $utcS -> $utcE
"@ | Set-Content -LiteralPath $fId -Encoding UTF8
& getmac /v /fo list 2>$null | Add-Content -LiteralPath $fId -Encoding UTF8
Get-CimInstance Win32_BIOS | Select-Object Manufacturer, SerialNumber | Format-List | Out-String -Width 4096 | Add-Content -LiteralPath $fId -Encoding UTF8
Get-CimInstance Win32_ComputerSystemProduct | Select-Object Name, IdentifyingNumber, UUID | Format-List | Out-String -Width 4096 | Add-Content -LiteralPath $fId -Encoding UTF8
Get-CimInstance Win32_DiskDrive | Select-Object Model, SerialNumber, Size, InterfaceType |
    Export-Csv -Path (New-Cap "01_O_Dia_$stamp.csv") -NoTypeInformation -Encoding UTF8

# ================= [2/7] USB / THIET BI =================
Write-Host '[2/7] Trich xuat dau vet USB va thiet bi...'
& reg export 'HKLM\SYSTEM\CurrentControlSet\Enum\USB'     (New-Cap "02_USB_$stamp.reg")     /y 2>$null | Out-Null
& reg export 'HKLM\SYSTEM\CurrentControlSet\Enum\USBSTOR' (New-Cap "02_USBSTOR_$stamp.reg") /y 2>$null | Out-Null
& reg export 'HKLM\SYSTEM\CurrentControlSet\Control\DeviceClasses' (New-Cap "02_DeviceClasses_$stamp.reg") /y 2>$null | Out-Null
Get-CimInstance Win32_LogicalDiskToStorage -ErrorAction SilentlyContinue | Select-Object Antecedent, Dependent |
    Export-Csv -Path (New-Cap "02_DiaLogicUSB_$stamp.csv") -NoTypeInformation -Encoding UTF8
$devRows = [System.Collections.Generic.List[object]]::new()
foreach ($e in @(Get-Cr7Events 'Microsoft-Windows-DriverFrameworks-UserMode/Operational' "02_Driver_$stamp.evtx")) {
    Add-Row $devRows $e.TimeCreated.ToString('dd/MM/yyyy HH:mm:ss') $e.LogName $e.Id $e.Message
}
foreach ($e in @(Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Kernel-PnP/Configuration'; StartTime = $start; EndTime = $end } -ErrorAction SilentlyContinue)) {
    Add-Row $devRows $e.TimeCreated.ToString('dd/MM/yyyy HH:mm:ss') 'Kernel-PnP (cai/tao ket noi thiet bi)' $e.Id $e.Message
}
if ($devRows.Count -eq 0) { Add-Row $devRows $ngayVN 'He thong' 'NONE' "Khong ghi nhan su kien thiet bi/USB trong Event Log theo khung: $rangeVN (log co the bi tat)." }
$devRows | Export-Csv -Path (New-Cap "02_ThietBi_$stamp.csv") -NoTypeInformation -Encoding UTF8

# ================= [3/7] WIFI / MANG =================
Write-Host '[3/7] Trich xuat log Wi-Fi va mang...'
& netsh wlan show all 2>$null | Out-File -FilePath (New-Cap "03_WLAN_All_$stamp.txt") -Encoding UTF8
$wifiRows = [System.Collections.Generic.List[object]]::new()
foreach ($log in @('Microsoft-Windows-WLAN-AutoConfig/Operational', 'Microsoft-Windows-NetworkProfile/Operational')) {
    $tag = if ($log -like '*WLAN*') { '03_WLAN' } else { '03_NetProfile' }
    foreach ($e in @(Get-Cr7Events $log "${tag}_$stamp.evtx")) {
        Add-Row $wifiRows $e.TimeCreated.ToString('dd/MM/yyyy HH:mm:ss') $e.LogName $e.Id $e.Message
    }
}
function Convert-Cr7RegDate([byte[]]$b) {
    if (-not $b -or $b.Length -lt 16) { return $null }
    try {
        return [datetime]::new([BitConverter]::ToUInt16($b, 0), [BitConverter]::ToUInt16($b, 2), [BitConverter]::ToUInt16($b, 4),
            [BitConverter]::ToUInt16($b, 6), [BitConverter]::ToUInt16($b, 8), [BitConverter]::ToUInt16($b, 10))
    } catch { return $null }
}
$netRows = [System.Collections.Generic.List[object]]::new()
foreach ($p in @(Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\NetworkList\Profiles\*' -ErrorAction SilentlyContinue)) {
    $dc = Convert-Cr7RegDate $p.DateCreated
    $dl = Convert-Cr7RegDate $p.DateLastConnected
    $cStr = $(if ($dc) { $dc.ToString('dd/MM/yyyy HH:mm:ss') } else { 'Khong ro' })
    $lStr = $(if ($dl) { $dl.ToString('dd/MM/yyyy HH:mm:ss') } else { 'Khong ro' })
    $inDay = (Test-Cr7InRange $dc) -or (Test-Cr7InRange $dl)
    [void] $netRows.Add([PSCustomObject]@{ ProfileName = $p.ProfileName; Description = $p.Description; DateCreated = $cStr; DateLastConnected = $lStr; TrongNgay = $(if ($inDay) { 'CO' } else { 'KHONG' }) })
    if ($inDay) {
        Add-Row $wifiRows $lStr 'Registry-NetworkList' 'REG' "SSID: $($p.ProfileName) | Mo ta: $($p.Description) | Tao luc: $cStr | Ket noi cuoi: $lStr"
    }
}
$netRows | Export-Csv -Path (New-Cap "03_WiFi_Profiles_All_$stamp.csv") -NoTypeInformation -Encoding UTF8
if ($wifiRows.Count -eq 0) { Add-Row $wifiRows $ngayVN 'He thong' 'NONE' "Khong ghi nhan su kien Wi-Fi/mang theo khung: $rangeVN." }
$wifiRows | Export-Csv -Path (New-Cap "03_WiFi_KetNoi_$stamp.csv") -NoTypeInformation -Encoding UTF8

# ================= [4/7] WEB / DNS =================
Write-Host '[4/7] Sao chep lich su web va DNS Cache...'
& ipconfig /displaydns 2>$null | Out-File -FilePath (New-Cap "04_DNS_Cache_$stamp.txt") -Encoding UTF8
foreach ($b in @(@('Chrome', "$env:LOCALAPPDATA\Google\Chrome\User Data"), @('Edge', "$env:LOCALAPPDATA\Microsoft\Edge\User Data"), @('CocCoc', "$env:LOCALAPPDATA\CocCoc\Browser\User Data"))) {
    foreach ($prof in @(Get-ChildItem -LiteralPath $b[1] -Directory -Filter 'Default*' -ErrorAction SilentlyContinue)) {
        foreach ($db in @('History', 'Favicons', 'Cookies')) {
            $src = Join-Path $prof.FullName $db
            if (Test-Path -LiteralPath $src) { Copy-Item -LiteralPath $src -Destination (Join-Path $targetDir ("04_{0}_{1}_{2}.db" -f $b[0], $prof.Name, $db)) -Force -ErrorAction SilentlyContinue }
        }
    }
}

# ================= [5/7] LENH TERMINAL =================
Write-Host '[5/7] Quet LENH TERMINAL (PowerShell / CMD / Windows Terminal / Run)...'
$t0 = [datetime]::Now
$termRows = [System.Collections.Generic.List[object]]::new()
function Add-Term($loai, $thoiGian, $nguon, $lenh, $ghiChu) {
    [void] $termRows.Add([PSCustomObject]@{ Loai = $loai; ThoiGian = $thoiGian; Nguon = ('' + $nguon); Lenh = ((('' + $lenh) -replace '[\x00-\x1F]', ' ').Trim()); GhiChu = ('' + $ghiChu) })
}

# --- 5a. PSReadLine: toan bo lenh da go trong cua so PowerShell ---
$psCmdRows = [System.Collections.Generic.List[object]]::new()
$psMeta = [System.Collections.Generic.List[object]]::new()
foreach ($hr in @(@('WinPS', "$env:APPDATA\Microsoft\Windows\PowerShell\PSReadLine"), @('PS7', "$env:LOCALAPPDATA\Microsoft\Windows\PowerShell\PSReadLine"))) {
    foreach ($hf in @(Get-ChildItem -LiteralPath $hr[1] -File -ErrorAction SilentlyContinue)) {
        $lines = @()
        try { $lines = [System.IO.File]::ReadAllLines($hf.FullName) } catch { continue }
        $dst = Join-Path $targetDir ("05_Terminal_{0}_{1}_{2}.txt" -f $hr[0], ($hf.BaseName -replace '\W', ''), $stamp)
        Copy-Item -LiteralPath $hf.FullName -Destination $dst -Force -ErrorAction SilentlyContinue
        $inDay = Test-Cr7InRange $hf.LastWriteTime
        [void] $psMeta.Add([PSCustomObject]@{ Nguon = "PSReadLine-$($hr[0])"; File = $hf.FullName; SoLenh = $lines.Count;
                NgayTao = $hf.CreationTime.ToString('dd/MM/yyyy HH:mm:ss'); NgaySuaCuoi = $hf.LastWriteTime.ToString('dd/MM/yyyy HH:mm:ss');
                ThuocNgay = $(if ($inDay) { 'CO' } else { 'KHONG' }); BanSao = (Split-Path $dst -Leaf) })
        for ($i = 0; $i -lt $lines.Count; $i++) {
            if ([string]::IsNullOrWhiteSpace($lines[$i])) { continue }
            [void] $psCmdRows.Add([PSCustomObject]@{ Nguon = "PSReadLine-$($hr[0])"; ThuTu = $i + 1; Lenh = $lines[$i];
                    FileSuaCuoi = $hf.LastWriteTime.ToString('dd/MM/yyyy HH:mm:ss'); ThuocNgay = $(if ($inDay) { 'CO' } else { 'KHONG' }) })
        }
    }
}
$psMeta | Export-Csv -Path (New-Cap "05_Terminal_PSReadLine_DanhGia_$stamp.csv") -NoTypeInformation -Encoding UTF8
$psCmdRows | Export-Csv -Path (New-Cap "05_Terminal_PSReadLine_Lenh_$stamp.csv") -NoTypeInformation -Encoding UTF8
foreach ($m in $psMeta) {
    Add-Term 'PSReadLine (lenh PowerShell da go)' $m.NgaySuaCuoi $m.File ("{0} lenh da go trong file {1}" -f $m.SoLenh, $m.Nguon) ("Nam trong khung khao sat : $($m.ThuocNgay) | File nay Windows KHONG luu timestamp tung dong lenh")
}
if ($psMeta.Count -eq 0) { Add-Term 'PSReadLine (lenh PowerShell da go)' '-' 'ConsoleHost_history.txt' 'Khong tim thay file lich su PowerShell' 'May chua tung dung cua so PowerShell' }

# --- 5b. UserAssist: lenh/ung dung da chay (CO timestamp -> lloc dung ngay) ---
$uaAll = [System.Collections.Generic.List[object]]::new()
foreach ($k in @(Get-ChildItem 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\UserAssist' -ErrorAction SilentlyContinue)) {
    $cntPath = Join-Path $k.PSPath 'Count'
    if (-not (Test-Path -LiteralPath $cntPath)) { continue }
    $key = Get-Item -LiteralPath $cntPath
    foreach ($nm in @($key.GetValueNames())) {
        if ([string]::IsNullOrWhiteSpace($nm)) { continue }
        $v = $key.GetValue($nm)
        if (-not $v -or $v.Length -lt 68) { continue }
        $name = Convert-Cr7Rot13 $nm
        $last = try { [datetime]::FromFileTime([BitConverter]::ToUInt64($v, 60)) } catch { $null }
        if (-not $last -or $last.Year -lt 2000) { continue }
        $runs = [BitConverter]::ToUInt32($v, 56)
        $kind = $(if ($name -like '*\System32\*' -or $name -like '*.exe') { 'Ung dung/lenh da chay' } elseif ($name -like '*.lnk') { 'Shortcut da mo' } else { 'Muc UserAssist khac' })
        [void] $uaAll.Add([PSCustomObject]@{ UserAssist = "$($k.PSChildName)"; Loai = $kind; Ten = $name; LanChayCuoi = $last; SoLan = $runs; TrongNgay = $(if (Test-Cr7InRange $last) { 'CO' } else { 'KHONG' }) })
    }
}
$uaSorted = @($uaAll | Sort-Object LanChayCuoi -Descending)
$uaSorted | Select-Object UserAssist, Loai, Ten,
    @{n = 'LanChayCuoi'; e = { $_.LanChayCuoi.ToString('dd/MM/yyyy HH:mm:ss') }}, SoLan, TrongNgay |
    Export-Csv -Path (New-Cap "05_Terminal_UserAssist_All_$stamp.csv") -NoTypeInformation -Encoding UTF8
foreach ($u in @($uaSorted | Where-Object { $_.TrongNgay -eq 'CO' })) {
    Add-Term 'UserAssist (Windows ghi nhan lenh/app da chay)' $u.LanChayCuoi.ToString('dd/MM/yyyy HH:mm:ss') "HKCU\UserAssist\$($u.UserAssist)" $u.Ten "Loai: $($u.Loai) | So lan chay: $($u.SoLan)"
}
foreach ($u in @($uaSorted | Select-Object -First 25 | Where-Object { $_.TrongNgay -ne 'CO' })) {
    Add-Term 'UserAssist (moc ngoai ngay de doi chieu)' $u.LanChayCuoi.ToString('dd/MM/yyyy HH:mm:ss') "HKCU\UserAssist\$($u.UserAssist)" $u.Ten "So lan chay: $($u.SoLan)"
}

# --- 5c. RunMRU (hop Run Win+R) ---
$runRows = [System.Collections.Generic.List[object]]::new()
$runKey = 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\RunMRU'
if (Test-Path -LiteralPath $runKey) {
    $rk = Get-Item -LiteralPath $runKey
    $mru = '' + $rk.GetValue('MRUList')
    foreach ($ch in @($mru.ToCharArray())) {
        $c = [string] $ch
        $val = '' + $rk.GetValue($c)
        if ([string]::IsNullOrWhiteSpace($val)) { continue }
        $cmd = $val -replace '\\\d+$', ''
        [void] $runRows.Add([PSCustomObject]@{ ThuTu = $mru.IndexOf($c) + 1; Key = $c; Lenh = $cmd })
        Add-Term 'RunMRU (lenh go vao hop Run Win+R)' 'Windows khong luu timestamp' 'HKCU\...\Explorer\RunMRU' $cmd "Thu tu su dung: $($mru.IndexOf($c) + 1)"
    }
}
if ($runRows.Count -eq 0) { Add-Term 'RunMRU (lenh go vao hop Run Win+R)' '-' 'HKCU\...\Explorer\RunMRU' 'Cay RunMRU rong: chua tung go lenh Run' '-' }
$runRows | Export-Csv -Path (New-Cap "05_Terminal_RunMRU_$stamp.csv") -NoTypeInformation -Encoding UTF8

# --- 5d. Event log PowerShell + ScriptBlock + tien trinh (Security 4688) ---
foreach ($e in @(Get-Cr7Events 'Windows PowerShell' "05_WindowsPowerShell_$stamp.evtx")) {
    Add-Term 'Event Log Windows PowerShell' $e.TimeCreated.ToString('dd/MM/yyyy HH:mm:ss') $e.LogName ('ID ' + $e.Id) $e.Message
}
foreach ($e in @(Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-PowerShell/Operational'; StartTime = $start; EndTime = $end } -ErrorAction SilentlyContinue)) {
    Add-Term 'PowerShell Operational (4103/4104)' $e.TimeCreated.ToString('dd/MM/yyyy HH:mm:ss') $e.LogName ('ID ' + $e.Id) $e.Message
}
$sec = @(Get-WinEvent -FilterHashtable @{ LogName = 'Security'; StartTime = $start; EndTime = $end; Id = 4688 } -ErrorAction SilentlyContinue)
foreach ($e in @($sec | Select-Object -First 400)) {
    Add-Term 'Security 4688 (lenh/tien trinh khoi chay)' $e.TimeCreated.ToString('dd/MM/yyyy HH:mm:ss') 'Security' 'ID 4688' $e.Message
}
if ($sec.Count -eq 0) { Add-Term 'Security 4688 (lenh/tien trinh khoi chay)' $ngayVN 'Security' 'NONE' 'Chua bat Audit Process Creation nen Security Log khong co ten lenh. (Enabling: auditpol /set /subcategory:"Process Creation" /success:enable)' }

# --- 5e. Lich su shell khac + Windows Terminal ---
foreach ($f in @("$env:USERPROFILE\.bash_history", "$env:USERPROFILE\.zsh_history", "$env:USERPROFILE\.python_history", "$env:USERPROFILE\.node_repl_history", "$env:USERPROFILE\.mysql_history", "$env:USERPROFILE\.lesshst")) {
    if (-not (Test-Path -LiteralPath $f)) { continue }
    $it = Get-Item -LiteralPath $f
    $lines = @()
    try { $lines = [System.IO.File]::ReadAllLines($f) } catch {}
    Copy-Item -LiteralPath $f -Destination (Join-Path $targetDir ("05_Terminal_" + $it.Name + "_$stamp")) -Force -ErrorAction SilentlyContinue
    foreach ($ln in $lines) { if (-not [string]::IsNullOrWhiteSpace($ln)) { Add-Term ("Lich su shell (" + $it.Name + ")") $it.LastWriteTime.ToString('dd/MM/yyyy HH:mm:ss') $f $ln 'File khong luu timestamp tung dong' } }
}
$wtPkg = @(Get-ChildItem "$env:LOCALAPPDATA\Packages" -Directory -Filter 'Microsoft.WindowsTerminal*' -ErrorAction SilentlyContinue | Select-Object -First 1)
foreach ($pkg in $wtPkg) {
    $sj = Join-Path $pkg.FullName 'LocalState\settings.json'
    if (-not (Test-Path -LiteralPath $sj)) { continue }
    $it = Get-Item -LiteralPath $sj
    Copy-Item -LiteralPath $sj -Destination (New-Cap "05_Terminal_WindowsTerminal_settings_$stamp.json") -Force -ErrorAction SilentlyContinue
    Add-Term 'Windows Terminal (cau hinh)' $it.LastWriteTime.ToString('dd/MM/yyyy HH:mm:ss') $sj 'settings.json: profile/cmd mac dinh cua Windows Terminal' ("Thuoc khung khao sat : " + $(if (Test-Cr7InRange $it.LastWriteTime) { 'CO' } else { 'KHONG' }))
}
Add-Term 'cmd.exe (doskey)' 'N/A' 'He thong' 'CMD khong luu lich su lenh theo mac dinh nen khong the trich xuat lenh cmd cu' 'Chung minh lenh cmd: UserAssist (5b) + Security 4688 (5d)'
$termRows | Export-Csv -Path (New-Cap "05_Terminal_Lenh_TongHop_$stamp.csv") -NoTypeInformation -Encoding UTF8
$termInDay = @($termRows | Where-Object {
    $t = $_.ThoiGian
    if ($t -match '^\d{2}/\d{2}/\d{4} \d{2}:\d{2}:\d{2}$') {
        $dt = [datetime]::MinValue
        try { $dt = [datetime]::ParseExact($t, 'dd/MM/yyyy HH:mm:ss', [System.Globalization.CultureInfo]::InvariantCulture) } catch { return $false }
        return Test-Cr7InRange $dt
    }
    return (-not $custom) -and ($t -like "*$ngayVN*")
})
Write-Host ("      -> {0} dong terminal | {1} dong trong khung khao sat | {2:N1} giay" -f $termRows.Count, $termInDay.Count, ((Get-Date) - $t0).TotalSeconds)

# ================= [6/7] THU MUC + RECENT =================
Write-Host '[6/7] Quet thu muc tao/sua trong ngay (che do nhanh)...'
$t1 = [datetime]::Now
$pruneFull = @('c:\windows', 'c:\$recycle.bin', 'c:\system volume information', 'c:\recovery', 'c:\$winreagent', 'c:\perflogs', 'c:\$upgrade',
               'd:\$recycle.bin', 'd:\system volume information', 'd:\windows', 'd:\$winreagent', 'd:\recovery')
$pruneName = @('WinSxS', 'WindowsApps', 'MSOCache', 'SecureTemp', 'DeliveryOptimization')
$roots = [System.Collections.Generic.List[string]]::new()
foreach ($dl in @('C:\', 'D:\', $driveRoot)) {
    if (-not (Test-Path -LiteralPath $dl)) { continue }
    foreach ($d1 in @(Get-ChildItem -LiteralPath $dl -Directory -Force -ErrorAction SilentlyContinue)) {
        $p = $d1.FullName.ToLower()
        if ($pruneFull -contains $p) { continue }
        if ($quick -and $d1.Name -eq 'Windows') { continue }
        if ($d1.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
        [void] $roots.Add($d1.FullName)
    }
}
$folders = [System.Collections.Generic.List[object]]::new()
$stack = [System.Collections.Generic.Stack[string]]::new()
foreach ($r in $roots) { $stack.Push($r) }
$visited = 0
while ($stack.Count -gt 0) {
    $cur = $stack.Pop()
    try { $children = [System.IO.Directory]::EnumerateDirectories($cur) } catch { continue }
    try {
        foreach ($s in $children) {
            $di = [System.IO.DirectoryInfo] $s
            $visited++
            if ($visited % 100000 -eq 0) { Write-Host ("      ... {0:N0} thu muc da dieu khiem" -f $visited) }
            if ($di.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
            if ($pruneName -contains $di.Name) { continue }
            if ((Test-Cr7InRange $di.CreationTime) -or (Test-Cr7InRange $di.LastWriteTime)) {
                [void] $folders.Add([PSCustomObject]@{ FullName = $di.FullName; CreationTime = $di.CreationTime; LastWriteTime = $di.LastWriteTime })
            }
            $stack.Push($di.FullName)
        }
    } catch { continue }
}
@($folders | Sort-Object FullName) | Select-Object FullName,
    @{n = 'CreationTime'; e = { $_.CreationTime.ToString('dd/MM/yyyy HH:mm:ss') }},
    @{n = 'LastWriteTime'; e = { $_.LastWriteTime.ToString('dd/MM/yyyy HH:mm:ss') }} |
    Export-Csv -Path (New-Cap "06_Folder_Ngay_$stamp.csv") -NoTypeInformation -Encoding UTF8
$swScan = ((Get-Date) - $t1).TotalSeconds
Write-Host ("      -> {0:N0} thu muc khop / {1:N0} thu muc dieu khiem trong {2:N1} giay" -f $folders.Count, $visited, $swScan)

$recDir = "$env:APPDATA\Microsoft\Windows\Recent"
$recAll = @(Get-ChildItem -LiteralPath $recDir -File -ErrorAction SilentlyContinue)
$recent = @($recAll | Where-Object { (Test-Cr7InRange $_.CreationTime) -or (Test-Cr7InRange $_.LastWriteTime) } | Sort-Object LastWriteTime -Descending)
if ($recent.Count -eq 0) { $recent = @($recAll | Sort-Object LastWriteTime -Descending | Select-Object -First 40) }
$recent | Select-Object Name,
    @{n = 'CreationTime'; e = { $_.CreationTime.ToString('dd/MM/yyyy HH:mm:ss') }},
    @{n = 'LastWriteTime'; e = { $_.LastWriteTime.ToString('dd/MM/yyyy HH:mm:ss') }} |
    Export-Csv -Path (New-Cap "06_Recent_Ngay_$stamp.csv") -NoTypeInformation -Encoding UTF8

# ================= [7/7] BAO CAO WORD =================
Write-Host '[7/7] Xuat file Word bao cao tong hop...'
$sysInfo = Get-Content -LiteralPath $fId -Raw -ErrorAction SilentlyContinue
$doc = New-Object System.Text.StringBuilder
[void] $doc.AppendLine("<html xmlns:o='urn:schemas-microsoft-com:office:office' xmlns:w='urn:schemas-microsoft-com:office:word' xmlns='http://www.w3.org/TR/REC-html40'>")
[void] $doc.AppendLine("<head><meta charset='utf-8'><title>Bao Cao $rangeVN</title>")
[void] $doc.AppendLine("<style>body{font-family:'Times New Roman',serif;font-size:12pt;line-height:1.4;} h1{color:#1a365d;text-align:center;font-size:16pt;} h2{color:#2b6cb0;border-bottom:1px solid #2b6cb0;padding-bottom:4px;margin-top:18px;font-size:13pt;} table{border-collapse:collapse;width:100%;margin-top:8px;font-size:10pt;} th,td{border:1px solid #718096;padding:4px;text-align:left;word-break:break-all;} th{background-color:#e2e8f0;font-weight:bold;} pre{background-color:#f7fafc;border:1px solid #cbd5e0;padding:8px;font-family:Consolas,monospace;font-size:10pt;white-space:pre-wrap;}</style></head><body>")
[void] $doc.AppendLine("<h1>BAO CAO TONG HOP LICH SU TRUY CAP, DAU VET THIET BI<br/>VA LENH TERMINAL - $rangeVN</h1>")
[void] $doc.AppendLine("<p><b>Ten may:</b> $(H $env:COMPUTERNAME) &nbsp;|&nbsp; <b>Tai khoan:</b> $(H $env:USERNAME) &nbsp;|&nbsp; <b>Trich xuat:</b> $((Get-Date).ToString('dd/MM/yyyy HH:mm:ss'))<br/><b>Che do quet:</b> $(if ($quick) { 'NHANH - bo qua C:\Windows va junction de toc do' } else { 'DAY DU - toan bo C:\ va D:\' }) &nbsp;|&nbsp; <b>Thu muc dieu khiem:</b> $visited &nbsp;|&nbsp; <b>Thoi gian:</b> $([Math]::Round($swAll.Elapsed.TotalSeconds, 1)) giay</p>")

[void] $doc.AppendLine("<h2>I. THONG TIN DINH DANH PHAN CUNG &amp; DIA CHI MAC</h2>")
[void] $doc.AppendLine("<pre>$(H $sysInfo)</pre>")

[void] $doc.AppendLine("<h2>II. DAU VET THIET BI / USB ($rangeVN)</h2>")
[void] $doc.AppendLine("<table><tr><th style='width:15%'>Thoi Gian</th><th style='width:27%'>Nguon Log</th><th style='width:8%'>Ma ID</th><th style='width:50%'>Chi Tiet</th></tr>")
foreach ($r in $devRows) { [void] $doc.AppendLine("<tr><td>$(H $r.ThoiGian)</td><td>$(H $r.NguonLog 60)</td><td>$(H $r.EventID)</td><td>$(H $r.ThongTin 350)</td></tr>") }
[void] $doc.AppendLine("</table>")

[void] $doc.AppendLine("<h2>III. LICH SU KET NOI WI-FI &amp; MANG ($rangeVN)</h2>")
[void] $doc.AppendLine("<table><tr><th style='width:15%'>Thoi Gian</th><th style='width:24%'>Nguon Du Lieu</th><th style='width:8%'>Ma ID</th><th style='width:53%'>Chi Tiet (SSID / Profile / Trang Thai)</th></tr>")
foreach ($w in $wifiRows) { [void] $doc.AppendLine("<tr><td>$(H $w.ThoiGian)</td><td>$(H $w.NguonLog 60)</td><td>$(H $w.EventID)</td><td>$(H $w.ThongTin 350)</td></tr>") }
[void] $doc.AppendLine("</table>")

[void] $doc.AppendLine("<h2>IV. LENH TERMINAL DA GO VA DA CHAY ($rangeVN)</h2>")
[void] $doc.AppendLine("<p><b>Cach doc bang chung terminal:</b> PowerShell luu <i>noi dung</i> lenh da go trong <code>ConsoleHost_history.txt</code> (PSReadLine) nhung <b>khong luu gio cho tung dong</b>; cmd.exe va Windows Terminal mac dinh <b>khong luu</b> lich su lenh. Nguoi dung cu the tung lenh co gio chinh xac la <b>UserAssist</b>, event log PowerShell va Security 4688.</p>")
if ($psMeta.Count -gt 0) {
    [void] $doc.AppendLine("<table><tr><th style='width:18%'>Nguon</th><th style='width:8%'>So Lenh</th><th style='width:20%'>Lan Sua Cuoi</th><th style='width:12%'>Trong Khung</th><th style='width:42%'>File Ban Goc / Ban Sao</th></tr>")
    foreach ($m in $psMeta) { [void] $doc.AppendLine("<tr><td>$(H $m.Nguon)</td><td>$(H $m.SoLenh)</td><td>$(H $m.NgaySuaCuoi)</td><td><b>$(H $m.ThuocNgay)</b></td><td>$(H $m.File) &rarr; $(H $m.BanSao)</td></tr>") }
    [void] $doc.AppendLine("</table>")
}
$showPS = @($psCmdRows | Where-Object { $_.ThuocNgay -eq 'CO' })
if ($showPS.Count -eq 0) { $showPS = @($psCmdRows | Select-Object -Last 80) }
[void] $doc.AppendLine("<p><b>Cac lenh PowerShell da go</b> (hien $(H $showPS.Count)/$(H $psCmdRows.Count) dong, day du trong file 05_Terminal_PSReadLine_Lenh_$stamp.csv):</p>")
[void] $doc.AppendLine("<table><tr><th style='width:6%'>STT</th><th style='width:64%'>Lenh Da Go</th><th style='width:16%'>File Sua Cuoi</th><th style='width:14%'>Trong Khung</th></tr>")
foreach ($c in @($showPS | Select-Object -First 200)) { [void] $doc.AppendLine("<tr><td>$(H $c.ThuTu)</td><td><code>$(H $c.Lenh 220)</code></td><td>$(H $c.FileSuaCuoi)</td><td>$(H $c.ThuocNgay)</td></tr>") }
[void] $doc.AppendLine("</table>")
[void] $doc.AppendLine("<p><b>Bang tung hop su kien terminal co thoi gian</b> ($(H $termInDay.Count)/$(H $termRows.Count) dong nam trong khung khao sat):</p>")
[void] $doc.AppendLine("<table><tr><th style='width:14%'>Thoi Gian</th><th style='width:19%'>Loai Chung</th><th style='width:20%'>Nguon</th><th style='width:28%'>Lenh / Chuong Trinh</th><th style='width:19%'>Ghi Chu</th></tr>")
foreach ($t in @($termInDay | Select-Object -First 250)) { [void] $doc.AppendLine("<tr><td>$(H $t.ThoiGian)</td><td>$(H $t.Loai 60)</td><td>$(H $t.Nguon 70)</td><td><code>$(H $t.Lenh 200)</code></td><td>$(H $t.GhiChu 260)</td></tr>") }
[void] $doc.AppendLine("</table>")
[void] $doc.AppendLine("<p><i>Chu thich: o may in la '<code>[...]</code>' nghĩa là noi dung dài bị cắt de de doc; gia tri day du nam trong các file .csv cùng thu muc.</i></p>")
if ($termInDay.Count -eq 0) { [void] $doc.AppendLine("<p><i>Khong co su kien terminal co timestamp trong khung khao sat. Danh sach lenh PowerShell o bang tren van duoc trich xuat day du (Windows khong luu gio cho tung dong).</i></p>") }

[void] $doc.AppendLine("<h2>V. DANH SACH THU MUC TAO MOI HOAC CHINH SUA - $rangeVN</h2>")
[void] $doc.AppendLine("<table><tr><th style='width:58%'>Duong Dan Thu Muc</th><th style='width:21%'>Thoi Gian Tao</th><th style='width:21%'>Lan Sua Cuoi</th></tr>")
foreach ($f in @($folders | Sort-Object FullName | Select-Object -First 500)) {
    [void] $doc.AppendLine("<tr><td>$(H $f.FullName)</td><td>$($f.CreationTime.ToString('dd/MM/yyyy HH:mm:ss'))</td><td>$($f.LastWriteTime.ToString('dd/MM/yyyy HH:mm:ss'))</td></tr>")
}
[void] $doc.AppendLine("</table>")

[void] $doc.AppendLine("<h2>VI. FILE/THU MUC MO GAN DAY (RECENT ITEMS) - $rangeVN</h2>")
if ($recent.Count -gt 0) {
    [void] $doc.AppendLine("<table><tr><th style='width:58%'>Ten File / Shortcut</th><th style='width:21%'>Thoi Gian Tao</th><th style='width:21%'>Lan Mo Cuoi</th></tr>")
    foreach ($r in $recent) { [void] $doc.AppendLine("<tr><td>$(H $r.Name)</td><td>$($r.CreationTime.ToString('dd/MM/yyyy HH:mm:ss'))</td><td>$($r.LastWriteTime.ToString('dd/MM/yyyy HH:mm:ss'))</td></tr>") }
    [void] $doc.AppendLine("</table>")
} else { [void] $doc.AppendLine("<p>Khong co ghi nhan trong thu muc Recent trong khung khao sat.</p>") }
[void] $doc.AppendLine("<h2>VII. DANH MUC BA CHUNG VA NIEM PHONG</h2>")
[void] $doc.AppendLine("<p>Bang chung tho (evtx/reg/txt/csv) va file Word luu tai <code>$(H $targetDir)</code>. Ma bam SHA-256 niem phong: <code>Checksum_NiemPhong_$stamp.csv</code>.</p>")
[void] $doc.AppendLine("</body></html>")

$docPath = Join-Path $targetDir ("00_BaoCao_TongHop_{0}_LenhTerminal.doc" -f $stamp)
Set-Content -LiteralPath ($docPath + '.html') -Value $doc.ToString() -Encoding UTF8
[System.IO.File]::WriteAllText($docPath, $doc.ToString(), [System.Text.Encoding]::UTF8)
try {
    $word = New-Object -ComObject Word.Application
    $word.Visible = $false
    $wd = $word.Documents.Open($docPath)
    $wd.SaveAs([ref] ($docPath -replace '\.doc$', '.docx'), [ref] 16)
    $wd.Close(); $word.Quit()
} catch {}
Get-ChildItem -LiteralPath $targetDir -Recurse -File | Where-Object { $_.Name -notlike 'Checksum_*' } |
    Get-FileHash -Algorithm SHA256 | Export-Csv -Path (New-Cap "Checksum_NiemPhong_$stamp.csv") -NoTypeInformation -Encoding UTF8

Write-Host '========================================================'
Write-Host ("  HOAN TAT trong {0:N1} giay. Toan bo bang chung nam tai:" -f $swAll.Elapsed.TotalSeconds)
Write-Host ("    {0}" -f $targetDir)
Write-Host ("    File Word: 00_BaoCao_TongHop_{0}_LenhTerminal.doc(x)" -f $stamp)
Write-Host '========================================================'
