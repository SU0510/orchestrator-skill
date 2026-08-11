$ErrorActionPreference = "Stop"
$userHome = $env:USERPROFILE
$skillDir = Join-Path $userHome ".codex\skills\orchestrator"
$rulesDest = Join-Path $userHome ".codex\rules\orchestrator.rules"
$configPath = Join-Path $userHome ".codex\orchestrator.json"
$agent = "deepseek-flash"
if (Test-Path $configPath) {
$config = Get-Content -LiteralPath $configPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($config.default_agent -match '^[a-zA-Z0-9._-]+$') { $agent = $config.default_agent }
}
$agentDest = Join-Path $userHome ".codex\agents\$agent.toml"

if (Test-Path $agentDest) {
    Write-Host "$agent.toml already exists; kept it to avoid overwriting another manager's config."
} else {
    Write-Host "$agent.toml is missing. Run `orchestrator-skill init-agent` to generate it from your config.toml."
}
if (-not (Test-Path $rulesDest)) {
    Copy-Item -Force -Path (Join-Path $skillDir "orchestrator.rules") -Destination $rulesDest
}

Write-Host "orchestrator skill ready at $skillDir"
Write-Host "default agent: $agent"
