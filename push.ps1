param(
  [Parameter(Mandatory = $true)][string]$Token,
  [string]$Repo = 'douyin-chat-viewer',
  [string]$Description = '群聊查询页（抖音私信导出）',
  [string]$Branch = 'main',
  [switch]$Private = $false
)

$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot

$hdr = @{ Authorization = "Bearer $Token"; Accept = 'application/vnd.github+json'; 'User-Agent' = 'dsh' }

Write-Host '1/6 校验 token…' -ForegroundColor Cyan
$me = Invoke-RestMethod -Uri 'https://api.github.com/user' -Headers $hdr
Write-Host "    登录为 $($me.login)"

Write-Host '2/6 建仓库（已存在就跳过）…' -ForegroundColor Cyan
$body = @{ name = $Repo; description = $Description; private = [bool]$Private; has_issues = $true; auto_init = $false } | ConvertTo-Json
try {
  $r = Invoke-RestMethod -Method Post -Uri 'https://api.github.com/user/repos' -Headers $hdr -Body $body -ContentType 'application/json'
  Write-Host "    已创建 $($r.full_name)"
} catch {
  if ($_.Exception.Response.StatusCode.value__ -eq 422) { Write-Host '    仓库已存在，继续' }
  else { throw }
}

Write-Host '3/6 本地提交…' -ForegroundColor Cyan
if (-not (Test-Path .git)) { git init -q; git checkout -q -b $Branch }
git config user.name  ($me.name ?? $me.login)
git config user.email ($me.email ?? "$($me.id)+$($me.login)@users.noreply.github.com")
git add -A
git commit -q -m "chat viewer: $(Get-Date -Format yyyy-MM-dd)" 2>$null
if ($LASTEXITCODE -ne 0) { Write-Host '    没有新改动，继续' }

Write-Host '4/6 推送…' -ForegroundColor Cyan
git remote remove origin 2>$null
git remote add origin "https://x-access-token:$Token@github.com/$($me.login)/$Repo.git"
git push -u origin $Branch --force
git remote set-url origin "https://github.com/$($me.login)/$Repo.git"

Write-Host '5/6 开启 Pages…' -ForegroundColor Cyan
$pagesBody = @{ source = @{ branch = $Branch; path = '/' } } | ConvertTo-Json
try {
  Invoke-RestMethod -Method Post -Uri "https://api.github.com/repos/$($me.login)/$Repo/pages" -Headers $hdr -Body $pagesBody -ContentType 'application/json' | Out-Null
  Write-Host '    Pages 已开启'
} catch {
  try {
    Invoke-RestMethod -Method Put -Uri "https://api.github.com/repos/$($me.login)/$Repo/pages" -Headers $hdr -Body $pagesBody -ContentType 'application/json' | Out-Null
    Write-Host '    Pages 已更新'
  } catch { Write-Host "    Pages 开启失败（可能是权限/免费额度）：$($_.Exception.Message)" -ForegroundColor Yellow }
}

Write-Host '6/6 完成' -ForegroundColor Green
$url = "https://$($me.login).github.io/$Repo/"
Write-Host "仓库：https://github.com/$($me.login)/$Repo"
Write-Host "网址：$url   （首次构建约 1 分钟）"
