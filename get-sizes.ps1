$TargetFolder = "C:\Path\To\Your\OneDrive\Folder"

Get-ChildItem -Path $TargetFolder -Directory -Force | ForEach-Object {
$Files = Get-ChildItem -Path $_.FullName -Recurse -File -Force -ErrorAction SilentlyContinue

$TotalBytes = 0L
$LocalBytes = 0L

foreach ($File in $Files) {
    $TotalBytes += $File.Length
    # 0x1000 = Offline, 0x400000 = FILE_ATTRIBUTE_RECALL_ON_DATA_ACCESS
    $IsCloudOnly = ([int]$File.Attributes -band 0x1000) -or ([int]$File.Attributes -band 0x400000)
    if (-not $IsCloudOnly) {
        $LocalBytes += $File.Length
    }
}

[PSCustomObject]@{
    FolderName        = $_.Name
    "Total (GB)"      = [math]::Round($TotalBytes / 1GB, 2)
    "On Disk (GB)"    = [math]::Round($LocalBytes / 1GB, 2)
    "Cloud Only (GB)" = [math]::Round(($TotalBytes - $LocalBytes) / 1GB, 2)
}
} | Sort-Object "Total (GB)" -Descending | Format-Table -AutoSize
