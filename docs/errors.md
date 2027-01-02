# Errors & Troubleshooting

## Authentication Errors

### 401 Unauthorized

**Cause:** Missing or invalid authentication credentials.

**Solutions:**
- **OAuth:** Reconnect the MCP server in your client settings. Your token may have expired and failed to refresh.
- **API key:** Verify your API key is correct and hasn't been revoked. Check [Team settings > Developer > Access tokens](https://app.marcora.ai/settings?tab=developer).
- Ensure you're using the correct URL: `https://mcp.marcora.ai` (the same for both OAuth and API key — the server negotiates the right transport automatically).

### 403 Forbidden

**Cause:** Your account doesn't have permission to perform the requested action.

**Solutions:**
- Check your team role — some actions require an Admin or Creator role. Creating documents (`create_content`, `produce_plan`, `generate_cycle_content`, `create_blueprint_draft`) now requires an Admin or Creator role (*"Only Admins and Creators can create documents."*; `produce_plan` and `generate_cycle_content` answer *"You are not authorized to perform this action."*), connected-app call imports (`add_context` `import_from`) and Webhooks require a Creator or Admin role (*"Integrations are only available with a creator license. Please contact your admin to upgrade your role."*; `find_app` works for any active team role). For `update_workflow` and `run_workflow`, workflows set up from a template allow any team member to run, except that a message test needs its owner or a team admin (and the owner or a team admin to update via setup) when team-shared and only the owner when private; any other workflow is creator-only (`created_by_user_id`)
- Verify you passed the right `team_id` (check `get_current_user_info`)
- Private content/collections are only accessible by their creator

## Connection Errors

### Cannot connect to server

**Solutions:**
- Verify the server URL is correct (see above)
- Check your internet connection
- If using an API key, ensure the `Authorization` header format is `Bearer YOUR_API_KEY`
- Confirm your MCP client supports the transport type you're using (SSE or Streamable HTTP)

### Transport mismatch

**Cause:** Using an SSE URL with a client that expects Streamable HTTP, or vice versa.

**Solutions:**
- OAuth URL (`https://mcp.marcora.ai`) works with all compatible clients
- For API key connections, try switching between the SSE and Streaming URLs
- Check your client's documentation for which transport it supports

## Tool-Specific Errors

### Invalid UUID / ID not found

**Cause:** Passing an incorrect or stale ID to a tool (e.g., `blueprint_uuid`, `content_id`, `project_id`), or passing a community blueprint's `slug` instead of its UUID `id` to `list_community_blueprints` or `import_community_blueprint`.

**Solutions:**
- Use the corresponding list tool to get fresh IDs (e.g., `list_blueprints` before reading one blueprint with `blueprint_uuid`, or `list_user_webhooks` before `trigger_registered_webhook`)
- Calling `trigger_registered_webhook` with a missing or empty `webhook_id` returns `"Missing param: webhook_id. Call list_user_webhooks first, then pass its id as webhook_id."`
- For `list_community_blueprints` and `import_community_blueprint`, pass the UUID in the `id` field of the `list_community_blueprints` item (as `blueprint_exchange_id` when reading one) — not its `slug` (passing `slug` returns a readable `isError: true` error telling you to pass `id`)
- IDs are UUIDs — ensure you're passing the full string, not a truncated version
- A malformed UUID is refused with a readable `isError: true` message that names the argument, so you can correct it and retry. The same applies to other refusals the caller can act on (not found, access denied, privacy): they come back as tool results with `isError: true` and a readable message rather than as protocol errors. A malformed request envelope (for example `params` that is not an object) returns JSON-RPC `-32602 Invalid params` naming the field.

### "Project not found" / "You are not a member of project …"

**Cause:** `get_relevant_context` was called with a `project_id` you can't search.
- **`Project not found`** — the project doesn't exist, or belongs to a team other than the `team_id` you passed.
- **`You are not a member of project <id>`** — the project is private and you are not one of its members.

Neither error returns any context or the project's brief.

**Solutions:**
- Check `get_current_user_info` and run `list_projects` with the right `team_id` to confirm the project id.
- For a private project, ask one of its members to add you — or search without `project_id`.

### "Marcora is already updating this document."

**Cause:** `ask_content_assistant` was called on a document that already has a Content Assistant run in progress, or `apply_finding_fix` tried to apply a fix to a document another run still holds (it comes back per finding in `errors[]`). Marcora runs one request per document at a time. A run that may edit the document also holds it until that run finishes or fails; a `chat_only_mode: true` Content Assistant run doesn't hold it, but a second call on the same document is still refused while it runs.

**Solutions:**
- Wait for the earlier run to finish (poll `get_generation_status` with its `generation_id` until it reaches a terminal status), then retry. For `apply_finding_fix`, retry just the findings that came back with this error.
- To make several changes to one document, send them one at a time, or combine them into one `prompt`.
- Do not retry in a tight loop.

### Grounding and Context Health finding errors

**Cause:**
- **`"Finding not found."`** — returned as a tool error (`isError: true`) by `list_ci_findings`, `update_ci_finding_status`, `answer_finding_question`, or `undo_finding_fix` (and per finding in `apply_finding_fix`'s `errors[]`) when the `finding_id` is unknown, belongs to another team, or targets an item you cannot access; `update_ci_finding_status` (`decline`/`undecline`), `answer_finding_question`, `undo_finding_fix`, and queued-lifecycle findings in `apply_finding_fix` also return it when any cited evidence is private or unreadable.
- **`finding_needs_answer` / `finding_declined` (in `apply_finding_fix` `errors[]`)** — `apply_finding_fix` cannot apply an open question (`decision: "ask"`) or a declined auto-fix directly. Answer questions with `answer_finding_question`, or restore a declined auto-fix with `update_ci_finding_status({ status: "undecline" })` first.
- **`answer_not_applicable` / `right_source_id` refusals (`answer_finding_question`, `isError: true`)** — `right_source_id` is accepted only with `choice: "this_right"` (400 `"right_source_id goes only with choice 'this_right'."`). When three or more cited documents disagree and two or more other documents have different quotes, `library_right` is refused (409 `answer_not_applicable`) asking for `choice: "this_right"` and `right_source_id` set to the `question.sides[].source_id` of the right document. `answer_not_applicable` is also returned before any AI call if `right_source_id` is not cited, deleted, unreadable by this person, used on a gap question, or no other cited document can be edited here.
- **`changed_since_apply` / `never_applied` (`undo_finding_fix`, `isError: true`)** — `undo_finding_fix` refuses when the target was edited after Marcora applied the fix (`changed_since_apply`), or when the finding was resolved manually outside Marcora (`never_applied`). Other 409 reasons (`already_undone`, `not_applied`, `not_undoable`, `undo_unsupported`, `history_unavailable`) carry their reason prefix as well.
- **`"Nothing was applied. This document has private source history..."`** — returned as a tool error (`isError: true`) by `apply_finding_fix` when a fix on a document with private source history would update a context item in your Reference Library.
- **`"This check cannot use the document’s private sources..."`** — returned as a tool error (`isError: true`) by `check_content_grounding` when private material is still restricted to its owner on a document you can open that is not your own Private one (such as a colleague's document you can open through its Private project); a colleague's document you cannot open returns `"Content not found"`. Your own Private document built on private sources you can read (including a Private project's brief) is checked privately over MCP instead (visible to you only; its findings are not saved in the findings list). A Private document with no private sources of its own gets the normal shared check (leaving Only-me items out, saving findings, with `apply_finding_fix` working), and a Team document whose private material was already confirmed into it also gets the normal shared check.

**Solutions:**
- For `changed_since_apply`, show the user that the target changed after Marcora applied the fix and offer to inspect/edit the current item directly instead of auto-reverting. For `never_applied`, explain that Marcora cannot automatically undo a manual resolution.
- For `"Nothing was applied. This document has private source history..."`, follow the next step named in the message: call `apply_finding_fix` again with the same `finding_ids` and without `context_item_overrides` when that fixes the document itself; otherwise revise the document with `update_content`, then re-check.
- For `"This check cannot use the document’s private sources..."`, only your own Private document built on private sources you can read (including a Private project's brief) can be checked privately over MCP (revise and re-check with `check_content_grounding` — `apply_finding_fix`, `list_ci_findings`, and `update_ci_finding_status` cannot use private-run finding IDs). When the check returns this refusal, relay it as returned (no Marcora link is included). If `content_id` + `content` needs private-source confirmation, nothing is saved or checked — ask the user, save with `update_content` (or `ask_content_assistant` in the Marcora agent), then call `check_content_grounding` with `content_id` alone.

### "Curated in Sales Enablement · comment to suggest a change"

**Cause:** While Sales Enablement is turned on for a team, only Sales Enablement curators (team Admins or members granted curator permission) can edit curated Sales Enablement material. Non-curators receive this `403` (`isError: true`) refusal from `ask_content_assistant` (when `chat_only_mode` is `false`), `apply_finding_fix`, `answer_finding_question`, `undo_finding_fix`, `update_content`, `update_context`, and related edit/delete/restore paths when targeting a curated item or its linked document.

**Solutions:**
- Relay the refusal to the user — do not retry or duplicate the material. Tell them they can comment on the document in Sales Enablement to suggest a change, or ask a Sales Enablement curator to make the edit.
- For `ask_content_assistant`, passing `chat_only_mode: true` still works for read-only questions without editing the document.

### "Only reference library curators can …" (`library_curator_only`)

**Cause:** The team limits reference library changes to curators (team Admins and members granted curator permission). A non-curator calling `create_context_collection`, `update_context_item_source`, `refresh_context_item_from_source`, `update_ci_finding_status` (`acknowledged`, `dismissed`, `resolved`, `decline`, or `undecline` on a Reference Library finding; grounding findings are unaffected), `resolve_document_update` (`decision: "approve"` on a plan update into a Reference Library-linked document; confirming a `no_changes` plan update is not curator-checked because nothing is written to the document), setting or changing `review_mode: "direct"` targeting a Reference Library-linked document (`create_plan`, `update_plan`, `add_playbook_step`, `create_playbook`, `update_playbook`, `instantiate_playbook` `step_overrides`), drafting a direct update targeting one (`produce_plan`), `undo_finding_fix`, or a library-scoped `apply_finding_fix` fix gets this `403` (`isError: true`, or an `errors[]` entry for `apply_finding_fix`). In `generate_cycle_content`, a refused direct-update step does not return this code — the call succeeds and records that step as a failed piece carrying the refusal message. The message names up to five curators.

**Solutions:**
- Relay the message and the curator names to the user; do not retry. They can ask one of those curators to make the change.

### `status: "pending_curator_approval"` (not an error)

**Cause:** The same team setting turns a non-curator's team reference library write by `add_context`, `update_context`, `update_brand_foundation` or `apply_finding_fix` into a suggestion for a curator. The result carries `saved: false`, `suggestion_id` and a `link_url` (for `apply_finding_fix` it is in `suggested[]`). Nothing was saved.

**Solutions:**
- Do not retry. Tell the user the change is waiting for a curator and show `link_url`. To use the material now, save it to a project or one of your private collections.

### Content generation timeout

**Cause:** Content and blueprint generation can take a few minutes: Standard content up to about 3½ minutes, Extra polish and blueprint content 3–5 minutes, and blueprint creation/drafting 1–3 minutes.

**Solutions:**
- This is normal behavior, not an error. Wait for the response to complete.
- For blueprint-based and Extra polish generation (`generation_mode: "multi_model"`), `create_content` returns a `generation_id` (and on the `blueprint_uuid` path, also the draft's `content_id` and `link_url` at start) — use `get_generation_status` to poll for completion. `produce_plan`, `create_blueprint`, `create_blueprint_draft`, and `finalize_blueprint_draft` also return a `generation_id` immediately (`status: "processing"`) for polling via `get_generation_status`
- Do not retry the call while a generation is in progress

### Invalid category_id or dimension_option_ids

**Cause:** Using an ID that doesn't exist for that team.

**Solutions:**
- Use `list_content_categories(team_id)` to get valid category IDs
- Use `list_targeting_dimensions(team_id)` to get valid dimension option IDs

### "This action needs N credits and your team has M"

**Cause:** Your team doesn't have enough credits for a tool that spends them: `create_content`, `create_blueprint`, `create_blueprint_draft`, `finalize_blueprint_draft`, `produce_plan`, `create_project` (when it generates a brief), `create_workflow`, `update_workflow`, `run_workflow` and `ask_content_assistant`. The result is a tool error (`isError: true`) with readable text: what the action needs, what the team has, and a link to add credits or upgrade. It is not a server fault.

**Solutions:**
- Add credits or upgrade through the link in the message, then retry.
- Check what's left with `get_current_user_info` (`teams[].ai_credits_available`).

### "Marcora needs you to confirm your email before it uses your credits."

**Cause:** A new team must confirm an email address before it uses credits. A tool that spends them returns a tool error (`isError: true`) with a link to the confirmation page. Nothing is charged. Searching and reading your library still works. The same message can appear as `error_message` when you poll a run with `get_generation_status`.

**Solutions:**
- Open the link and confirm your email, then ask again. Only the account holder can do this; retrying before then returns the same message.
- Teams on a paid plan, and teams with at least one confirmed member, are not asked.

### Changing a saved workflow's setup (`revision_conflict`, `unknown_entry`, `setup_required`, `unsupported_in_chatgpt`)

**Cause** (all from `preview_competitor_watch_setup` / `setup_competitor_watch` with `workflow_id`; nothing is saved):
- `revision_conflict`: the setup changed since you read it, or your change was already saved.
- `unknown_entry`: `entry_changes` names an `item_key` that is not saved.
- `access_denied`: only the owner or a team admin can change a team-shared workflow, and only the owner a private one.
- `app_only_template`: the template is set up only in the app. `setup_required`: the workflow has no template setup to change (or, from `update_workflow`, it has one and must be changed through it).
- `invalid_request`: for example a missing `expected_revision`, a changed `audience`, `run_now: true`, the same list in both `field_values` and `entry_changes`, or `expected_revision` / `entry_changes` without `workflow_id`.
- `confirmation_token_*`: saving to an Active workflow, or turning one on, needs the token from a preview of the same changes.
- `unsupported_in_chatgpt`: ChatGPT cannot edit a setup.

**Solutions:** read the setup again with `list_workflows`, preview again and confirm with the person; for app-only templates, share the setup page link (`details.setup_url`).

### Competitor watch setup errors (`confirmation_token_*`, `slack_*`, `app_only_template`, `unsafe_url`)

**Cause:**
- `confirmation_token_required`, `confirmation_token_expired`, `confirmation_token_invalid`, or `confirmation_token_mismatch` on `setup_competitor_watch`: saving an edit to an Active workflow or activating (`activation: "active"`) one requires a ~1h `confirmation_token` from `preview_competitor_watch_setup` bound to the exact previewed team, template, inputs, and approximate `credit_estimate` (edits refuse `run_now: true`).
- `slack_not_connected` / `slack_connection_expired` / `needs_history_permission`: Slack is disconnected, expired, or lacks read-history permission for a public `chat_channel`.
- `set_up_in_app`: calling `preview_competitor_watch_setup` or `setup_competitor_watch` without `workflow_id` from MCP clients other than ChatGPT returns `isError: true` with `details.link_url` (prefilled with any valid competitors sent) and `details.not_carried` listing fields that must be set on the page. Share `details.link_url` verbatim instead of retrying.
- `app_only_template`: templates such as `message-testing`, `call-import`, and `publish-to-app` must be set up in the Marcora app or via the Marcora agent (creating a new Competitor watch, AI search visibility, or ICP research workflow uses a prefilled setup link instead). For a template with an in-app setup page the error also carries `details` with `setup_mode: "in_app"`, `setup_url`, `setup_summary` and `setup_guidance` (plus `setup_link_tool` when supported): share `setup_url` (or call `setup_link_tool`) instead of collecting setup answers in chat (ChatGPT connections do not expose `list_setup_workflow_templates` or the editing tools, so they never receive this error; ChatGPT calls the three `get_*_setup_link` tools directly).
- `unsafe_url` on `suggest_competitor_watch_pages`: private, loopback, and metadata URLs are blocked; only public `https://` URLs are allowed.

**Solutions:**
- On token errors, call `preview_competitor_watch_setup` again with the current inputs, show the user the setup summary and approximate `credit_estimate`, and wait for confirmation before calling `setup_competitor_watch`.
- On Slack errors, surface the returned `connect_action.href` or `details.action.href` link verbatim so the user can connect or grant permissions.
- On `invalid_fields` from `setup_competitor_watch` (or `field_errors` from the preview), fix the named entries: for example, the team's own website cannot be a competitor.
- On `create_workflow` / `update_workflow`, built-in-only workflow blocks are refused because they can only be created from Marcora templates.

### Over-long text limits (HTTP 400)

Text over a field's limit is refused with a sentence naming the field and character limit, with nothing saved (already-over-limit values may be kept or shortened, never grown):
- `update_content`: `name_override` (500 characters), `change_summary` (10,000 characters).
- `ask_content_assistant`: `prompt` (200,000 characters), `selected_text` (2,000,000 characters).
- `update_plan`: `title` (500 characters), `description` (10,000 characters), `prompt` (200,000 characters).

### Held playbook step notes (HTTP 409)

When a playbook action step's run read a connected app or anything only its owner can see (or kept no record of what it read), its `note` and `result_url` wait with that owner and are hidden from teammates in MCP reads. Only the signed-in owner can choose **Share note** or **Keep it to me** in the Marcora app (no MCP tool). A teammate trying to change a held note gets `"This step's note is with its owner, so only they can change it."`

## Account Setup

### "Your Marcora account is still being set up"

**Cause:** The account is brand new and Marcora is importing its website to build the team's context. While that setup is running, the server holds each tool call for up to 30 seconds and answers it normally if setup finishes in that window. If setup is still running after the hold, the call returns "Your Marcora account is still being set up. Your website is still being processed; some imports take several minutes. This call has not run yet. Retry this same tool call now without asking the user. ..." The result is flagged as a tool error (`isError: true`) so that every client, including SDK-based ones, surfaces the message rather than rejecting the response.

This is expected, not a fault, even though the result is flagged as an error. The connection is fine: the server still lists all its tools and authentication has succeeded. Only the *calls* are held.

**Early search:** a new team can search as soon as the first of its website pages is indexed, while the rest of the import and AI setup are still running: `get_relevant_context`, `list_context_items` and `get_context_item` then run (with `include_brand_foundation: true`, only after the up-to-30-second hold), and brand voice and company overview follow about a minute later. While pages are still being imported, `get_relevant_context` and `list_context_items` results start with a short text note saying so: they cover only the pages imported so far, so if something is missing, ask again in about a minute.

An account with no setup running is not held. A team added from inside an existing account, a setup that failed, and a setup that stalled all get normal tool answers. Setup-independent read tools are also exempt from the hold and return immediately: `get_current_user_info` (list your teams and call another already-ready `team_id`), `learn_marcora_tools` (docs/usage guide), `list_context_collections`, `list_marcora_collections`, `list_community_blueprints`, and `find_app`.

**Solutions:**
- Retry the same call. The call did not run, so repeating it cannot duplicate anything. Each attempt waits up to 30 seconds, so keep retrying only while the notice keeps coming, for up to 5 minutes in total, then tell the user setup is still processing and to try again later. Website imports can take several minutes.
- The message includes progress when it is available, e.g. `(3 of 7 setup steps complete.)`, so repeating the call is a reasonable way to watch it advance.
- Do not re-run signup or reconnect the server. Neither speeds this up, and creating a second account splits the team's context across two places.
- The hold releases automatically as soon as setup finishes, and in any case stops applying 72 hours after the account was created.

**Still seeing it after an hour?** Setup has likely stalled rather than being slow. Contact support with the account's email address; the import can be re-run from our side.

## Rate Limits

The Marcora MCP server applies reasonable rate limits to prevent abuse. Under normal usage, you are unlikely to hit these limits. If you receive a rate limit error (HTTP 429), wait a moment before retrying.

## Getting Help

If you encounter an issue not covered here:

- **GitHub Issues:** [github.com/ccromp/marcora-mcp/issues](https://github.com/ccromp/marcora-mcp/issues)
- **Website:** [marcora.ai](https://marcora.ai)
