# ═══════════════════════════════════════════════════════════════════
#  miner-env-setup — Windows Edition
#  Installs: Node.js, Python, Git, Rust, Go, GPU tools
# ═══════════════════════════════════════════════════════════════════

Write-Host ""
Write-Host "══════════════════════════════════════════════════════" -ForegroundColor Green
Write-Host "  miner-env-setup — Windows Mining Environment" -ForegroundColor Green
Write-Host "══════════════════════════════════════════════════════" -ForegroundColor Green
Write-Host ""

function Test-Command($cmd) { return [bool](Get-Command $cmd -ErrorAction SilentlyContinue) }

# ─── Winget check ─────────────────────────────────────────────
$hasWinget = Test-Command "winget"
if (-not $hasWinget) {
    Write-Host "  [!] winget not found. Install from Microsoft Store (App Installer)" -ForegroundColor Yellow
    Write-Host "  Falling back to manual downloads..." -ForegroundColor Gray
}

# ─── Node.js ──────────────────────────────────────────────────
Write-Host "[1/7] Node.js..." -ForegroundColor Yellow
if (Test-Command "node") {
    $ver = (node -v)
    Write-Host "  ~ Node.js $ver (skip)" -ForegroundColor Gray
} else {
    if ($hasWinget) { winget install OpenJS.NodeJS.LTS --accept-package-agreements --accept-source-agreements }
    else { Write-Host "  Download: https://nodejs.org" -ForegroundColor Cyan }
}

# ─── Python ───────────────────────────────────────────────────
Write-Host ""
Write-Host "[2/7] Python..." -ForegroundColor Yellow
if (Test-Command "python") {
    $ver = python --version 2>&1
    Write-Host "  ~ $ver (skip)" -ForegroundColor Gray
} else {
    if ($hasWinget) { winget install Python.Python.3.12 --accept-package-agreements --accept-source-agreements }
    else { Write-Host "  Download: https://python.org (check Add to PATH!)" -ForegroundColor Cyan }
}

# ─── Git ──────────────────────────────────────────────────────
Write-Host ""
Write-Host "[3/7] Git..." -ForegroundColor Yellow
if (Test-Command "git") {
    $ver = git --version
    Write-Host "  ~ $ver (skip)" -ForegroundColor Gray
} else {
    if ($hasWinget) { winget install Git.Git --accept-package-agreements --accept-source-agreements }
    else { Write-Host "  Download: https://git-scm.com" -ForegroundColor Cyan }
}

# ─── Rust ─────────────────────────────────────────────────────
Write-Host ""
Write-Host "[4/7] Rust..." -ForegroundColor Yellow
if (Test-Command "rustc") {
    $ver = rustc --version
    Write-Host "  ~ $ver (skip)" -ForegroundColor Gray
} else {
    Write-Host "  Installing rustup..." -ForegroundColor Gray
    Invoke-WebRequest -Uri "https://win.rustup.rs/x86_64" -OutFile "$env:TEMP\rustup-init.exe"
    & "$env:TEMP\rustup-init.exe" -y 2>$null
    Write-Host "  ✓ Rust installed (restart terminal to use)" -ForegroundColor Green
}

# ─── Go ───────────────────────────────────────────────────────
Write-Host ""
Write-Host "[5/7] Go..." -ForegroundColor Yellow
if (Test-Command "go") {
    $ver = go version
    Write-Host "  ~ $ver (skip)" -ForegroundColor Gray
} else {
    if ($hasWinget) { winget install GoLang.Go --accept-package-agreements --accept-source-agreements }
    else { Write-Host "  Download: https://go.dev/dl/" -ForegroundColor Cyan }
}

# ─── GPU Check ────────────────────────────────────────────────
Write-Host ""
Write-Host "[6/7] GPU..." -ForegroundColor Yellow
if (Test-Command "nvidia-smi") {
    $info = nvidia-smi --query-gpu=name,driver_version --format=csv,noheader 2>$null
    Write-Host "  ~ NVIDIA: $info (skip)" -ForegroundColor Gray
    # Check OpenCL
    if (Test-Path "C:\Windows\System32\OpenCL.dll") {
        Write-Host "  ~ OpenCL.dll present (skip)" -ForegroundColor Gray
    } else {
        Write-Host "  [!] OpenCL.dll missing — update GPU driver" -ForegroundColor Yellow
    }
} else {
    Write-Host "  [!] nvidia-smi not found. Install GPU driver from nvidia.com" -ForegroundColor Yellow
}

# ─── Docker ───────────────────────────────────────────────────
Write-Host ""
Write-Host "[7/7] Docker..." -ForegroundColor Yellow
if (Test-Command "docker") {
    $ver = docker --version
    Write-Host "  ~ $ver (skip)" -ForegroundColor Gray
} else {
    if ($hasWinget) { winget install Docker.DockerDesktop --accept-package-agreements --accept-source-agreements }
    else { Write-Host "  Download: https://docker.com/products/docker-desktop" -ForegroundColor Cyan }
}

# ─── Summary ──────────────────────────────────────────────────
Write-Host ""
Write-Host "══════════════════════════════════════════════════════" -ForegroundColor Green
Write-Host "  Summary:" -ForegroundColor Green
Write-Host "══════════════════════════════════════════════════════" -ForegroundColor Green
Write-Host ""
$tools = @("node","npm","python","pip","git","rustc","go","docker","nvidia-smi")
foreach ($t in $tools) {
    if (Test-Command $t) {
        $v = & $t --version 2>&1 | Select-Object -First 1
        Write-Host "  ✓ $t — $v" -ForegroundColor Green
    } else {
        Write-Host "  ✗ $t — not found" -ForegroundColor Red
    }
}
Write-Host ""
Write-Host "  Done! Restart terminal if newly installed tools aren't found." -ForegroundColor Cyan
Write-Host ""
