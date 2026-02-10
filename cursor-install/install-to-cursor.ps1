param(
  # 目标项目根目录（默认：当前目录）
  [Parameter(Mandatory = $false)]
  [string]$TargetRoot = (Get-Location).Path,

  # 语言代码 / Language code ('zh' or 'en')
  [Parameter(Mandatory = $false)]
  [string]$Lang = "",

  # 是否在安装前备份目标项目已有的 .cursor/
  [Parameter(Mandatory = $false)]
  [switch]$Backup,

  # 覆盖同名文件（默认：不覆盖）
  [Parameter(Mandatory = $false)]
  [switch]$Force
)

$ErrorActionPreference = 'Stop'

# Language Selection
if ([string]::IsNullOrWhiteSpace($Lang)) {
    Write-Host "Please select language / 请选择语言:"
    Write-Host "1) English (en)"
    Write-Host "2) Chinese (zh) - Default"
    $choice = Read-Host "Enter choice [1/2]"
    switch -Regex ($choice) {
        "1|en|En" { $Lang = "en" }
        "2|zh|Zh|^$" { $Lang = "zh" }
        Default { $Lang = "zh" }
    }
}

Write-Host "Selected language: $Lang"

function Copy-Dir {
  param(
    [Parameter(Mandatory = $true)][string]$Source,
    [Parameter(Mandatory = $true)][string]$Dest
  )
  if (!(Test-Path -LiteralPath $Source)) {
    throw "Source path not found: $Source"
  }
  New-Item -ItemType Directory -Force -Path $Dest | Out-Null

  # NOTE:
  # - Do NOT use -LiteralPath with a wildcard (e.g. "C:\x\*") on Windows PowerShell 5.1,
  #   because wildcard expansion will NOT happen and nothing gets copied.
  # - Use -Path so "*" is expanded properly.
  $copyParams = @{
    Path        = (Join-Path $Source '*')
    Destination = $Dest
    Recurse     = $true
    ErrorAction = 'Stop'
  }
  if ($Force) {
    $copyParams.Force = $true
  }
  Copy-Item @copyParams | Out-Null
}

$TemplateRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
# Adjust source paths based on language
$RulesSource = Join-Path $TemplateRoot "rules\$Lang"
$SkillsSource = Join-Path $TemplateRoot "skills\$Lang"

$TargetRoot = (Resolve-Path $TargetRoot).Path
$CursorRoot = Join-Path $TargetRoot '.cursor'
$RulesDest = Join-Path $CursorRoot 'rules'
$SkillsDest = Join-Path $CursorRoot 'skills'

if (!(Test-Path -LiteralPath $RulesSource)) { throw "Template rules/ not found for language '$Lang': $RulesSource" }
if (!(Test-Path -LiteralPath $SkillsSource)) { throw "Template skills/ not found for language '$Lang': $SkillsSource" }
if (!(Test-Path -LiteralPath $TargetRoot)) { throw "TargetRoot not found: $TargetRoot" }

if ($Backup -and (Test-Path -LiteralPath $CursorRoot)) {
  $ts = Get-Date -Format 'yyyyMMdd-HHmmss'
  $bak = Join-Path $TargetRoot ".cursor.bak-$ts"
  Copy-Item -LiteralPath $CursorRoot -Destination $bak -Recurse -Force | Out-Null
  Write-Host "Backed up existing .cursor/ to: $bak"
}

New-Item -ItemType Directory -Force -Path $RulesDest, $SkillsDest | Out-Null

Copy-Dir -Source $RulesSource -Dest $RulesDest
Copy-Dir -Source $SkillsSource -Dest $SkillsDest

Write-Host ""
Write-Host "Done."
Write-Host "Installed rules to:  $RulesDest ($Lang)"
Write-Host "Installed skills to: $SkillsDest ($Lang)"
Write-Host ""
Write-Host "Next steps:"
Write-Host "- Review and edit: $RulesDest\skill-rule.mdc"
Write-Host "- Replace placeholders in skills (e.g., com.yourorg.*) to match your project."

