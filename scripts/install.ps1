<#
.SYNOPSIS
  keel 安装脚本（Windows）

.DESCRIPTION
  公开仓库（一行）：
    irm https://raw.githubusercontent.com/Flow-Locus/keel/main/scripts/install.ps1 | iex

  私有仓库（需要 token；装了 gh 并已登录时脚本会自动取 gh auth token）：
    $t = gh auth token
    irm "https://api.github.com/repos/Flow-Locus/keel/contents/scripts/install.ps1" `
        -Headers @{ Authorization = "Bearer $t"; Accept = "application/vnd.github.raw" } | iex

  可选参数（脚本直跑时）：
    -Version    指定版本（默认 latest）
    -Repo       GitHub 仓库（默认 Flow-Locus/keel）
    -BinDir     安装目录（默认 %LOCALAPPDATA%\keel\bin）
    -Token      GitHub token（私有仓库必需；默认取 KEEL_TOKEN / GITHUB_TOKEN / gh auth token）
    -BaseUrl    镜像/本地目录（不走 GitHub，测试用）
    -DryRun     只打印计划，不下载不写盘
#>
[CmdletBinding()]
param(
  [string]$Version = "latest",
  [string]$Repo = "Flow-Locus/keel",
  [string]$BinDir = "$env:LOCALAPPDATA\keel\bin",
  [string]$BaseUrl = $env:KEEL_BASE_URL,
  [string]$Token = $(if ($env:KEEL_TOKEN) { $env:KEEL_TOKEN } else { $env:GITHUB_TOKEN }),
  [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# 没显式给 token 时，装了 gh 就借它的登录态（私有仓库必需）
if (-not $Token -and (Get-Command gh -ErrorAction SilentlyContinue)) {
  try { $Token = (& gh auth token 2>$null | Select-Object -First 1) } catch { $Token = $null }
}

$arch = "x86_64"
if ($env:PROCESSOR_ARCHITECTURE -eq "ARM64") { $arch = "aarch64" }
$target = "$arch-pc-windows-msvc"
$asset = "keel-cli-$target.zip"

$source = ""
if ($BaseUrl) {
  $base = $BaseUrl.TrimEnd('/')
  if ($Version -eq "latest") { $url = "$base/$asset" } else { $url = "$base/$Version/$asset" }
  $sumUrl = "$url.sha256"
  $source = "镜像/本地：$base"
} elseif ($Token) {
  $source = "GitHub API（token）"
  $url = $null
  $sumUrl = $null
} else {
  $rel = if ($Version -eq "latest") { "latest/download" } else { "download/$Version" }
  $url = "https://github.com/$Repo/releases/$rel/$asset"
  $sumUrl = "$url.sha256"
  $source = "GitHub 公开下载"
}

Write-Host "keel 安装计划"
Write-Host "  平台：windows/$arch → $target"
Write-Host "  版本：$Version"
Write-Host "  来源：$source"
if ($url) { Write-Host "  产物：$url" }
Write-Host "  目录：$BinDir"

if ($DryRun) {
  Write-Host "（-DryRun：未下载、未写盘）"
  return
}

$tmp = Join-Path $env:TEMP ("keel-install-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tmp -Force | Out-Null
try {
  $expected = $null
  if ($Token -and -not $BaseUrl) {
    # 私有仓库：走 API 取发布 → 按资产 id 下载（Release 直链对匿名请求是 404）
    $apiHeaders = @{
      Authorization          = "Bearer $Token"
      Accept                 = "application/vnd.github+json"
      "X-GitHub-Api-Version" = "2022-11-28"
      "User-Agent"           = "keel-install"
    }
    $api = if ($Version -eq "latest") {
      "https://api.github.com/repos/$Repo/releases/latest"
    } else {
      "https://api.github.com/repos/$Repo/releases/tags/$Version"
    }
    try {
      $rel = Invoke-RestMethod -Uri $api -Headers $apiHeaders
    } catch {
      throw "取发布信息失败（$Repo @ $Version）：$($_.Exception.Message)`n确认仓库名/版本，以及 token 有 repo 读权限"
    }
    $item = $rel.assets | Where-Object { $_.name -eq $asset } | Select-Object -First 1
    if (-not $item) {
      throw "该版本里没有 $asset`n可用资产见：$($rel.html_url)"
    }
    if ($item.digest -like "sha256:*") { $expected = $item.digest.Substring(7) }

    Write-Host "→ 下载 $asset（$([math]::Round($item.size / 1MB, 1)) MB）"
    try {
      Invoke-WebRequest -Uri $item.url -OutFile (Join-Path $tmp $asset) -UseBasicParsing -Headers @{
        Authorization = "Bearer $Token"
        Accept        = "application/octet-stream"
        "User-Agent"  = "keel-install"
      }
    } catch {
      throw "下载失败：$($item.url)`n$($_.Exception.Message)"
    }
  } else {
    Write-Host "→ 下载 $asset"
    try {
      Invoke-WebRequest -Uri $url -OutFile (Join-Path $tmp $asset) -UseBasicParsing
    } catch {
      $hint = "检查网络/版本号，或到 https://github.com/$Repo/releases 手动下载"
      if (-not $Token) {
        $hint += "`n若仓库是私有的，请传 -Token（或先 gh auth login），匿名请求会得到 404"
      }
      throw "下载失败：$url`n$hint"
    }

    try {
      Invoke-WebRequest -Uri $sumUrl -OutFile (Join-Path $tmp "$asset.sha256") -UseBasicParsing
      $expected = ((Get-Content (Join-Path $tmp "$asset.sha256") -First 1) -split '\s+')[0]
    } catch {
      $expected = $null
    }
  }

  if ($expected) {
    $actual = (Get-FileHash (Join-Path $tmp $asset) -Algorithm SHA256).Hash.ToLower()
    if ($expected.ToLower() -ne $actual) {
      throw "校验和不匹配，已中止（期望 $expected，实际 $actual）"
    }
    Write-Host "→ 校验和 OK"
  } else {
    Write-Host "· 未取到校验和，跳过校验"
  }

  # 用 .NET 解压：Expand-Archive 在 5.1 下会刷一屏进度条
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  [System.IO.Compression.ZipFile]::ExtractToDirectory((Join-Path $tmp $asset), $tmp)
  $exe = Get-ChildItem -Path $tmp -Filter "keel.exe" -Recurse | Select-Object -First 1
  if (-not $exe) { throw "产物里没找到 keel.exe" }

  New-Item -ItemType Directory -Path $BinDir -Force | Out-Null
  Copy-Item $exe.FullName (Join-Path $BinDir "keel.exe") -Force
  Write-Host "✓ 已安装到 $BinDir\keel.exe"

  $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
  if ($userPath -notlike "*$BinDir*") {
    [Environment]::SetEnvironmentVariable("Path", "$userPath;$BinDir", "User")
    Write-Host "· 已把 $BinDir 加入用户 PATH（新开终端生效）"
  }

  & (Join-Path $BinDir "keel.exe") --version
} finally {
  Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
