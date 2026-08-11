#!/usr/bin/env bash
set -euo pipefail

user_home="${HOME:?HOME is not set}"
skill_dir="$user_home/.codex/skills/orchestrator"
rules_dest="$user_home/.codex/rules/orchestrator.rules"
config_path="$user_home/.codex/orchestrator.json"
agent="deepseek-flash"
if [[ -f "$config_path" ]]; then
  configured_agent="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("default_agent", ""))' "$config_path" 2>/dev/null || true)"
  if [[ "$configured_agent" =~ ^[a-zA-Z0-9._-]+$ ]]; then agent="$configured_agent"; fi
fi
agent_dest="$user_home/.codex/agents/$agent.toml"

if [[ -f "$agent_dest" ]]; then
  echo "$agent.toml already exists; kept it to avoid overwriting another manager's config."
else
  echo "$agent.toml is missing. Run orchestrator-skill init-agent to generate it from your config.toml."
fi
mkdir -p "$(dirname "$rules_dest")"
[[ -f "$rules_dest" ]] || cp "$skill_dir/orchestrator.rules" "$rules_dest"

echo "orchestrator skill ready at $skill_dir"
echo "default agent: $agent"
