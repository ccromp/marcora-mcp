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

PATTERN='sales[[:space:]]+enablement[[:space:]]+hub|enablement[[:space:]]+hub|(^|[^[:alnum:]_])the[[:space:]]+hub([^[:alnum:]_]|$)|curated[[:space:]]+in[[:space:]]+enablement|(^|[^[:alnum:]_])hub[[:space:]]+(documents?|categor(y|ies))([^[:alnum:]_]|$)'

ALLOWED_CHANGELOG_LINES=(
  '## 2026-12-10 (Sales Enablement Hub in the tools)'
  '- **Sales Enablement Hub in the tools:** `find_enablement_documents` is now always listed, and ranks by title, category name and meaning (it still matches document text and category descriptions). For a team without the Hub it returns `enabled: false` with `message`, `learn_more_url` and `contact_url` instead of being unavailable. `list_context_items`, `get_context_item` and `get_relevant_context` sources add an `enablement` object (`categories`, `internal_only`, `hub_url`) on items that are published Hub documents.'
  '## 2026-11-26 (Document updates, Enablement Hub finder, publish_content, playbook workflow steps, Meet Drive transcripts & share recipients)'
  '- **`find_enablement_documents`:** finds and browses curated Enablement Hub documents for the caller'\''s team (search by title, category name/description, or body text, or omit `query` to browse categories and their documents). Returns `title`, `categories`, `internal_only`, reading-page `link_url`, `has_more`, and optional `note`. `limit` (1–50, default 25) bounds ranked documents in search mode and total category placements plus uncategorized documents in browse mode; when `has_more` is `true`, narrow with `category_ids` or `query` (no offset). Hidden from `tools/list` when Enablement is off for all of the caller'\''s active non-collaborator teams and refused on `tools/call` for disabled teams.'
  '- **Curated Enablement edit guard (`ask_content_assistant`, `apply_finding_fix`, `update_content`, `update_context`):** while Enablement is on, editing curated Enablement material requires Enablement curator permission; non-curators receive `"Curated in Enablement · comment to suggest a change"` (`ask_content_assistant` with `chat_only_mode: true` remains allowed).'
)

is_allowed() {
  local file="$1"
  local text="$2"

  if [[ "$file" == "docs/changelog.md" ]]; then
    local allowed
    for allowed in "${ALLOWED_CHANGELOG_LINES[@]}"; do
      if [[ "$text" == "$allowed" ]]; then
        return 0
      fi
    done
  fi

  return 1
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
    echo "FAIL: old Enablement Hub name found at ${file}:${lineno}:" >&2
    echo "  ${text}" >&2
    bad=1
  fi
done <<< "$matches"

if [[ "$bad" -ne 0 ]]; then
  cat >&2 <<'EOF'

Use the current name instead:
  - Sales Enablement
  - "Curated in Sales Enablement · comment to suggest a change"

("Context Hub" is a different feature and is allowed.)
EOF
  exit 1
fi

echo "OK: no disallowed old Enablement Hub names found"
