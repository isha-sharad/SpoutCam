param([string]$Spec = '1-16')
# Expand a cam-spec string like "5-16", "1,3,7", or "4-8,12,15-16" into a
# space-separated list of "N:HH" pairs (HH = CLSID last byte) for the
# build_all_sixteen.bat outer FOR loop. Exits 1 on invalid spec.

$bytes = @{
     1='33';  2='34';  3='35';  4='36';
     5='37';  6='38';  7='39';  8='3a';
     9='3b'; 10='3c'; 11='3d'; 12='3e';
    13='3f'; 14='40'; 15='41'; 16='42'
}

$nums = @()
foreach ($part in ($Spec -split ',')) {
    $part = $part.Trim()
    if ($part -match '^(\d+)-(\d+)$') {
        $nums += [int]$matches[1]..[int]$matches[2]
    } elseif ($part -match '^\d+$') {
        $nums += [int]$part
    } else {
        [Console]::Error.WriteLine("Bad spec fragment: $part")
        exit 1
    }
}
$nums = @($nums | Sort-Object -Unique | Where-Object { $_ -ge 1 -and $_ -le 16 })
if ($nums.Count -eq 0) { exit 1 }

($nums | ForEach-Object { '{0}:{1}' -f $_, $bytes[$_] }) -join ' '
