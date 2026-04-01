# Wedding Photo Selection Script
# Copies selected images to "final selections" folder with subfolders per group

$sourceFolder = "E:\Weddz wedding backups\Kavindu aiya wedding thissa"
$destRoot     = "E:\Weddz wedding backups\Kavindu aiya wedding thissa\final selections"

# ── Groups ────────────────────────────────────────────────────────────────────
$groups = @{
    "Group 1 - KNP" = @(
        "07532","07548","07565","07570","07571","07576",
        "07592","07599","07608","07717","07807"
    )
    "Group 2 - DSC 1039-1225" = @(
        "1039","1041","1043","1049","1050","1051","1052","1053","1054","1055",
        "1060","1064","1070","1072","1073","1076","1079","1085","1088","1092",
        "1098","1103","1107","1113","1119","1123","1126","1127","1130","1132",
        "1133","1140","1142","1153","1154","1156","1159","1160","1162","1165",
        "1169","1171","1172","1176","1178","1184","1185","1187","1191","1192",
        "1196","1199","1201","1202","1203","1205","1208","1209","1210","1214",
        "1215","1216","1218","1221","1225"
    )
    "Group 3 - DSC 1237-1484" = @(
        "1237","1239","1249","1263","1272","1283","1289","1300","1304","1308",
        "1314","1324","1327","1334","1359","1361","1362","1364","1365","1367",
        "1369","1376","1379","1400","1404","1423","1427","1429","1430","1435",
        "1438","1440","1442","1443","1447","1453","1456","1460","1461","1462",
        "1464","1469","1472","1474","1478","1480","1484"
    )
    "Group 4 - DSC 1526-1676" = @(
        "1526","1547","1584","1594","1597","1603","1614","1620","1624","1627",
        "1629","1630","1631","1639","1642","1645","1650","1653","1662","1668",
        "1670","1672","1675","1676"
    )
}

# ── Helpers ───────────────────────────────────────────────────────────────────
function Find-ImageByNumber {
    param($folder, $number)
    # Match files whose name contains the number (handles DSC_1234, KNP_07532, etc.)
    Get-ChildItem -Path $folder -Recurse -File |
        Where-Object { $_.BaseName -match "(^|[^0-9])$([regex]::Escape($number))([^0-9]|$)" }
}

# ── Main ──────────────────────────────────────────────────────────────────────
$totalCopied  = 0
$totalMissing = 0
$missing      = @()

foreach ($groupName in $groups.Keys) {
    $destFolder = Join-Path $destRoot $groupName
    if (-not (Test-Path $destFolder)) {
        New-Item -ItemType Directory -Path $destFolder | Out-Null
        Write-Host "Created folder: $groupName"
    }

    foreach ($num in $groups[$groupName]) {
        $files = Find-ImageByNumber -folder $sourceFolder -number $num

        if ($files) {
            foreach ($file in $files) {
                $dest = Join-Path $destFolder $file.Name
                Copy-Item -Path $file.FullName -Destination $dest -Force
                Write-Host "  Copied: $($file.Name)  -->  $groupName"
                $totalCopied++
            }
        } else {
            Write-Warning "  NOT FOUND: $num  (group: $groupName)"
            $missing += "$groupName : $num"
            $totalMissing++
        }
    }
}

# ── Summary ───────────────────────────────────────────────────────────────────
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Done!  Copied : $totalCopied  |  Missing: $totalMissing" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

if ($missing.Count -gt 0) {
    Write-Host ""
    Write-Host "Missing files:" -ForegroundColor Yellow
    $missing | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }

    # Save missing list to a text file next to the script
    $missing | Out-File -FilePath (Join-Path $destRoot "missing_files.txt") -Encoding UTF8
    Write-Host ""
    Write-Host "Missing list saved to: $destRoot\missing_files.txt" -ForegroundColor Yellow
}
