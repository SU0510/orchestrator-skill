#!/usr/bin/env bash
set -euo pipefail

user_home="${HOME:?HOME is not set}"
skill="$user_home/.codex/skills/orchestrator/SKILL.md"
rules="$user_home/.codex/rules/orchestrator.rules"
config_path="$user_home/.codex/orchestrator.json"

[[ -f "$skill" ]] && grep -q "orchestrator" "$skill" || {
  echo "orchestrator skill is missing or lacks the trigger keyword." >&2
  exit 1
}
[[ -f "$rules" ]] || {
  echo "orchestrator.rules is missing." >&2
  exit 1
}
[[ -f "$config_path" ]] || {
  echo "orchestrator.json is missing. Run orchestrator-skill init-agent." >&2
  exit 1
}
agent="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("default_agent", "deepseek-flash"))' "$config_path" 2>/dev/null || echo deepseek-flash)"
if [[ ! "$agent" =~ ^[a-zA-Z0-9._-]+$ ]]; then agent="deepseek-flash"; fi
[[ -f "$user_home/.codex/agents/$agent.toml" ]] || {
  echo "$agent.toml is missing. Run orchestrator-skill init-agent to generate it from your config.toml." >&2
  exit 1
}

echo "orchestrator skill, $agent agent, and global trigger rule are installed."
