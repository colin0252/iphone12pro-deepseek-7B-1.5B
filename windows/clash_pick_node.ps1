# clash_pick_node.ps1
# List Clash selector groups + nodes (optional delay test), pick one, switch to it, then deploy.
# Usage:  clash_pick_node.bat            (auto find controller port)
#         clash_pick_node.bat -Port 9090 -Secret YOUR_SECRET
param(
    [int]$Port = 0,
    [string]$Secret = ""
)

$ErrorActionPreference = "Stop"

if ($Secret -eq "" -and $env:CLASH_SECRET) { $Secret = $env:CLASH_SECRET }

# ---- 1. find Clash external controller ----
if ($Port -le 0) {
    foreach ($p in @(9090, 9097, 9091, 9876)) {
        try {
            Invoke-RestMethod -Uri "http://127.0.0.1:$p/version" -TimeoutSec 2 | Out-Null
            $Port = $p
            break
        } catch { }
    }
}
if ($Port -le 0) {
    Write-Host ""
    Write-Host "Clash external-controller not found on 9090/9097/9091/9876."
    Write-Host "In Clash: Settings -> External Controller  (Clash for Windows: 127.0.0.1:9090 ; Clash Verge: 9097)"
    $in = Read-Host "Controller port"
    if ($in) { $Port = [int]$in } else { exit 1 }
}
$base = "http://127.0.0.1:$Port"
$headers = @{}
if ($Secret -ne "") { $headers["Authorization"] = "Bearer $Secret" }

# ---- 2. read proxies ----
try {
    $proxies = (Invoke-RestMethod -Uri "$base/proxies" -Headers $headers -TimeoutSec 5).proxies
} catch {
    Write-Host ""
    Write-Host "GET /proxies failed: $($_.Exception.Message)"
    Write-Host "If Clash has an API secret (Clash Verge: Settings -> External Controller -> Secret), run:"
    Write-Host "   clash_pick_node.bat -Port $Port -Secret YOUR_SECRET"
    exit 1
}

$groups = @()
foreach ($prop in $proxies.PSObject.Properties) {
    $v = $prop.Value
    if ($v.type -eq "Selector") { $groups += $v }
}
if ($groups.Count -eq 0) { Write-Host "No Selector group found in /proxies."; exit 1 }

Write-Host ""
Write-Host "=== Clash selector groups ==="
for ($i = 0; $i -lt $groups.Count; $i++) {
    Write-Host ("  {0}) {1}    [now: {2}]" -f ($i + 1), $groups[$i].name, $groups[$i].now)
}
$gi = Read-Host "Choose group number (Enter = 1)"
$gnum = 1
if ($gi -match '^\d+$') { $gnum = [int]$gi }
if ($gnum -lt 1 -or $gnum -gt $groups.Count) { Write-Host "bad number"; exit 1 }
$g = $groups[$gnum - 1]

# ---- 3. list nodes (+ optional delay test) ----
$nodes = @($g.all)
Write-Host ""
Write-Host ("Group [{0}] : {1} nodes, now = {2}" -f $g.name, $nodes.Count, $g.now)

$delay = @{}
$t = Read-Host "Test node latency first? (y/N)"
if ($t -eq "y" -or $t -eq "Y") {
    Write-Host "Testing ... (3s timeout each)"
    foreach ($n in $nodes) {
        try {
            $url = "$base/proxies/" + [System.Uri]::EscapeDataString($n) + "/delay?timeout=3000&url=" + [System.Uri]::EscapeDataString("http://www.gstatic.com/generate_204")
            $r = Invoke-RestMethod -Uri $url -Headers $headers -TimeoutSec 10
            $delay[$n] = $r.delay
        } catch { $delay[$n] = -1 }
    }
}

Write-Host ""
Write-Host "=== nodes ==="
for ($i = 0; $i -lt $nodes.Count; $i++) {
    $extra = ""
    if ($delay.ContainsKey($nodes[$i])) {
        if ($delay[$nodes[$i]] -gt 0) { $extra = "   " + $delay[$nodes[$i]] + " ms" } else { $extra = "   (timeout)" }
    }
    Write-Host ("  {0,3}) {1}{2}" -f ($i + 1), $nodes[$i], $extra)
}

$ni = Read-Host "Choose node number"
if (-not ($ni -match '^\d+$')) { Write-Host "bad number"; exit 1 }
$node = $nodes[[int]$ni - 1]

# ---- 4. switch ----
$payload = @{ name = $node } | ConvertTo-Json
Invoke-RestMethod -Method Put -Uri ($base + "/proxies/" + [System.Uri]::EscapeDataString($g.name)) -Headers $headers -ContentType "application/json" -Body $payload | Out-Null
$after = (Invoke-RestMethod -Uri ($base + "/proxies/" + [System.Uri]::EscapeDataString($g.name)) -Headers $headers).now
Write-Host ""
Write-Host ("switched: [{0}] now = {1}" -f $g.name, $after)

# ---- 5. mixed / http port -> deploy ----
$mixed = 0
try {
    $cfg = Invoke-RestMethod -Uri "$base/configs" -Headers $headers -TimeoutSec 5
    $mixed = $cfg.'mixed-port'
    if (-not $mixed) { $mixed = $cfg.port }
} catch { }

Write-Host ""
if ($mixed -and $mixed -gt 0) { Write-Host ("mixed port = " + $mixed + "  -> next:  0_deploy_clash.bat " + $mixed) }
else { Write-Host "next:  0_deploy_clash.bat (it scans the local proxy port by itself)" }

$run = Read-Host "Run 0_deploy_clash.bat now? (Y/n)"
if ($run -ne "n" -and $run -ne "N") {
    $bat = Join-Path $PSScriptRoot "0_deploy_clash.bat"
    if (Test-Path $bat) {
        if ($mixed -and $mixed -gt 0) { & $bat $mixed } else { & $bat }
    } else {
        Write-Host "0_deploy_clash.bat not found next to this script."
    }
}
