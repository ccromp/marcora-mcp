#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

TARGETS=(
  "README.md"
  "docs"
  "skill/marcora-mcp"
  "plugin"
  "directories"
)

PATTERN='integration settings|app\.marcora\.ai/integration-settings|settings[[:space:]]*→[[:space:]]*integrations'

ALLOWED_CHANGELOG='- **MCP connection app labels and renaming (`Settings → Integrations → MCP`):** in the Marcora web app (`/integration-settings`), each connected MCP client shows which app connected (`Claude`, `ChatGPT`, `HubSpot`, `Cursor`, `Gong`, or `Other app`), and the connection owner can rename their connection (1–64 characters) via **Rename** → **Rename connection** → **Save name**.'
ALLOWED_SKILL_LINE='- **Auth / `unauthorized`** → tell the user to reconnect Marcora in their MCP client'\''s integration settings.'
ALLOWED_ERRORS_LINE='- **Auth / `unauthorized` errors** → tell the user to reconnect Marcora in their MCP client'\''s integration settings. Don'\''t try to recover.'

is_allowed() {
  local file="$1"
  local text="$2"

  case "$file" in
    "docs/changelog.md")
      [[ "$text" == "$ALLOWED_CHANGELOG" ]]
      ;;
    "skill/marcora-mcp/SKILL.md"|\
    "plugin/skills/marcora-mcp/SKILL.md"|\
    "directories/cursor/marcora/skills/marcora-mcp/SKILL.md")
      [[ "$text" == "$ALLOWED_SKILL_LINE" ]]
      ;;
    "skill/marcora-mcp/references/errors-and-edge-cases.md"|\
    "plugin/skills/marcora-mcp/references/errors-and-edge-cases.md"|\
    "directories/cursor/marcora/skills/marcora-mcp/references/errors-and-edge-cases.md")
      [[ "$text" == "$ALLOWED_ERRORS_LINE" ]]
      ;;
    *)
      return 1
      ;;
  esac
}

matches="$(grep -rnHIEi -- "$PATTERN" "${TARGETS[@]}" || true)"

bad=0
while IFS= read -r line; do
  [[ -z "$line" ]] && continue
  file="${line%%:*}"
  rest="${line#*:}"
  lineno="${rest%%:*}"
  text="${rest#*:}"
  if ! is_allowed "$file" "$text"; then
    echo "FAIL: old place name found at ${file}:${lineno}:" >&2
    echo "  ${text}" >&2
    bad=1
  fi
done <<< "$matches"

if [[ "$bad" -ne 0 ]]; then
  cat >&2 <<'EOF'

Use the current place names instead:
  - Team settings > Developer > Access tokens (https://app.marcora.ai/settings?tab=developer)
  - Connections > Connect your AI (https://app.marcora.ai/connections?tab=ai)
EOF
  exit 1
fi

echo "OK: no disallowed old Integration Settings place names found"
