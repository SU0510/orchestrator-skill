$ErrorActionPreference = "Stop"
$userHome = $env:USERPROFILE
$skill = Join-Path $userHome ".codex\skills\orchestrator\SKILL.md"
$rules = Join-Path $userHome ".codex\rules\orchestrator.rules"
$configPath = Join-Path $userHome ".codex\orchestrator.json"

if (-not (Test-Path $skill)) {
    throw "orchestrator skill is missing."
}
if (-not ((Get-Content -LiteralPath $skill -Raw -Encoding UTF8) -match "orchestrator")) {
    throw "orchestrator skill is missing the trigger keyword."
}
if (-not (Test-Path $rules)) {
    throw "orchestrator.rules is missing."
}
if (-not (Test-Path $configPath)) {
    throw "orchestrator.json is missing. Run orchestrator-skill init-agent."
}
$config = Get-Content -LiteralPath $configPath -Raw -Encoding UTF8 | ConvertFrom-Json
$agentName = if ($config.default_agent -match '^[a-zA-Z0-9._-]+$') { $config.default_agent } else { "deepseek-flash" }
$agent = Join-Path $userHome ".codex\agents\$agentName.toml"
if (-not (Test-Path $agent)) {
    throw "$agentName.toml is missing. Run orchestrator-skill init-agent to generate it from your config.toml."
}
Write-Host "orchestrator skill, $agentName agent, and global trigger rule are installed."
