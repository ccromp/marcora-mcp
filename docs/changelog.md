# Changelog

All notable changes to the Marcora MCP server will be documented in this file.

## Unreleased

## 2027-01-02 (Draft quality, former-member admin access, reference_content_ids, answer_finding_question wording)

### Skill → v0.8.38 · Plugin → v1.3.38 · `server.json` stays v1.0.28

### Changed
- **Draft quality (`Standard` / `Extra polish`) replaces Quick / Multi-model across document generation, Blueprints, plans, and playbooks:** `generation_mode` keeps the values `"quick"` (Standard: one pass, default) and `"multi_model"` (Extra polish: writes the draft, then revises its own draft). When omitted, generation follows the step's or plan's saved pick, then the Blueprint's setting, then Standard (having a Blueprint no longer defaults to `multi_model`). If credits cover only Standard, Marcora writes Standard instead rather than refusing. `create_content` returns `generation_mode` (plus `generation_mode_note` on a credit fallback). `ai_provider` and `use_extended_thinking` on `create_content` and `produce_plan` no longer have any effect (kept so existing callers do not break). `list_blueprints` and `list_community_blueprints` return each Blueprint's effective `generation_mode`; `create_blueprint` and `finalize_blueprint_draft` accept optional `generation_mode`.
- **`reference_content_ids` (`create_content`, `instructions` only):** also takes Reference Library items and calls, not only documents.
- **`answer_finding_question` wording:** conflicts are described as between saved items, not only documents.
- **Admin access to former members' shared work (`update_content`, `update_plan`, `update_playbook`, `update_playbook_step_status`):** updated descriptions and docs where they stated only the creator could change visibility or edit a step. Once the creator is no longer active on the team (Inactive, removed, account deleted including its 7-day window, or paused by a smaller plan), an active team admin may perform those actions on shared work. Ordinary (non-template) workflows remain creator-only over MCP (an admin takes them over in the app first). No new or removed tools or parameter changes.

## 2027-01-01 (Blueprint writing packages, project brief choices, one-card rule and not_fixable refusal)

### Skill → v0.8.37 · Plugin → v1.3.37 · `server.json` stays v1.0.28

### Added
- **`project_brief.settled_facts` (`list_projects` with `project_id`, `get_relevant_context`):** when a project has fresh settled facts choosing its brief over team-readable Reference Library sentences, `project_brief` now includes `settled_facts` (`[{ brief_sentence, overrides_library_sentences }]`) and instructs assistants to follow the brief on those facts in that project only. Omitted when there are none.
- **`update_ci_finding_status` (`status: "use_brief"`):** records that a team project brief wins over conflicting Reference Library sentence(s) on a Grounding conflict finding (`content_conflict`) in that project only, with no AI and no credits. Private briefs, non-team-shared library sources, documents briefing more than one project, and Undo stay in the Marcora app.

### Changed
- **Document Blueprint writing packages (`list_blueprints`, `list_community_blueprints`, `create_content`):** when a user names or picks a Blueprint, read it with `include_writing_package: true`, call `get_relevant_context`, and write the document yourself from `writing_package`, saving via `create_content` (`content` only, no `blueprint_uuid`) only when asked. `instructions` (optionally with `blueprint_uuid`) remains for when the user asks Marcora to write the piece or a plan is being fulfilled.
- **One-card rule for `list_ci_findings` (and `content_id` reads on `get_grounding_result`):** `list_ci_findings` hides a grounding conflict when every open document issue covering it is in the same list (before pagination), reports settled conflicts as `resolved` or `dismissed` (including under `status` filters; mapping `fixed` to `resolved`), and leaves stored findings untouched. Conflicts remain visible when `severity` excludes document issues or when the caller cannot see the covering card. `get_grounding_result` and `check_content_grounding` also report `resolved` instead of `fixed`. Because `get_grounding_result` read by `scan_id` returns the saved snapshot without applying the one-card rule (for both shared and private checks), one-card agreement with `list_ci_findings` holds only for reads by `content_id`.
- **Immediate refusal for unfixable document issues in `apply_finding_fix`:** open document issues with a suggested fix where both `can_apply` and `can_send_to_curator` are `false` (and no active non-undone fix is already queued, applying, or applied) now return immediately in `errors[]` with no `generation_id` — `reason: "context_changed"` when a source item was edited after the issue was raised, or `reason: "not_fixable"` otherwise — instead of queueing and waiting for `get_generation_status` to report `not_applied`.

## 2026-12-30 (Document issues through finding tools, undo_finding_fix reopens answered questions, wording fixes)

### Skill → v0.8.36 · Plugin → v1.3.36 · `server.json` stays v1.0.28

### Changed
- **The finding tools also work on document issues:** content that still states a fact your team changed or deleted. `list_ci_findings` lists and reads them, `apply_finding_fix` fixes them (new optional `confirm_private_sources`), `get_generation_status` reports how the fix is going (`flow_type: "document_fix"`), `undo_finding_fix` reverts it, and `update_ci_finding_status` dismisses one (new optional `dismiss_reason` and `note`). No new tools.
- **`undo_finding_fix` reopens answered questions:** undoing an answered Context Health question (`decision: "ask"`) restores the text and reopens the finding with `status: "pending"`, its original question and choices, and `undone_at: null` so it can be answered again with `answer_finding_question` (and undone again). Automatic and suggested fixes still stay `dismissed` with `undone_at` set, and document issues still queue (`status: "undo_queued"`).
- **`answer_finding_question` wording:** clarifies that answering a question changes only this team's own content inside Marcora.
- **`get_share_link_activity` wording:** `tracking_locked` description says "the team's plan" instead of "the team plan".

## 2026-12-29 (right_source_id, Quick or Multi-model step writing, starting visibility, weekend dates, undated runs)

### Skill → v0.8.35 · Plugin → v1.3.35 · `server.json` stays v1.0.28

### Added
- **Keep or move weekend dates on playbook runs:** `instantiate_playbook` takes optional `move_weekend_dates` (default `true`: step due and goes-out dates that land on a weekend move to Friday before the launch day or Monday after; dates on the launch day stay; no holidays). Pass `false` only when the user asks to keep weekend dates (`run.move_weekend_dates` is returned as `false` only then). `update_playbook_cycle` follows the run's weekend setting when `move_steps: true`.

### Changed
- **Quick or Multi-model setting on playbook and plan tools:** existing playbook, cycle-step, and plan tools (`create_playbook`, `get_playbook`, `update_playbook`, `instantiate_playbook` `step_overrides`, `get_playbook_cycle`, `add_playbook_step`, `create_plan`, `get_plan`, `list_plans`, `update_plan`) accept and return `generation_mode` (`"quick"` Quick or `"multi_model"` Multi-model; absent/null = automatic). `update_plan` preserves a saved `generation_mode` when omitted or when `generation_settings: null` is sent; pass `{ generation_mode: null }` to reset to automatic. `produce_plan` now follows the step's saved setting when `generation_mode` is omitted (caller override wins; document updates stay Quick). `generate_cycle_content` accepts optional `writing` (`"step_settings"` default or `"quick"` to write every step on Quick without changing saved settings), and both `generate_cycle_content` and `get_cycle_generation` return `batch.writing`.
- **`answer_finding_question` accepts optional `right_source_id` (with `this_right` only):** when three or more cited documents disagree, pass `choice: "this_right"` and `right_source_id` set to the `question.sides[].source_id` (from `list_ci_findings` with `finding_id`; a UUID for a context item or a numeric string for a Brand Foundation part) of the document that is right. Every other cited document that can be edited here is brought to agree with it; if every other document already agrees, nothing is edited and `can_undo` is `false`. **Compatibility change:** `library_right` is now refused (409 `answer_not_applicable`) when two or more other cited documents have different quotes; pass `this_right` with `right_source_id` instead. After a private read in this session on an account with other people, `right_source_id` (like `text`) is refused when the answer would change the Brand Foundation.
- **Starting visibility follows each person's default:** `create_content` and `create_plan` (for `cora_requested` and `user_added` when `visibility` is omitted) follow the person's Private or Team default for new documents, and return `kept_private_because` (`"private_source"` or `"private_project"`) and `source_names` when a Team default stays private. `get_generation_status` returns `audience` (plus `kept_private_because` and `source_names` when kept private) on completed document runs where recorded.
- **`update_playbook_cycle` dates undated runs:** with `move_steps: true` and no previous launch day, each missing due or goes-out date gets the playbook's date from `anchor_date` (existing dates stay; steps with no offset or whose playbook step is gone stay undated; `moved_steps` counts moved or dated steps). Clearing `anchor_date` still moves nothing.
- **`update_targeting_dimensions` tag-retention wording:** aligned the note in `docs/tools.md` with current server behavior (documents and plans keep a renamed or moved option; adding or editing an option, or renaming a dimension, rebuilds all context item tags).

## 2026-12-29 (Share link page choices, assumptions in replies, email confirmation refusal, brand_kit, Sales Enablement naming)

### Skill → v0.8.34 · Plugin → v1.3.34 · `server.json` stays v1.0.28

### Added
- **Choose what a share link's page shows:** `create_external_share` takes five optional inputs, `show_name`, `show_title`, `button_mode`, `button_text` and `button_url`, so a link can be made without the sharer's name, with or without their job title, and with a chosen button. Without them a link follows the user's own default. When send confirmation is enabled, the card shows what the page will have. Changing a link later is done in the Marcora app.
- **Read-only `brand_kit` on `get_brand_foundation` and `get_relevant_context`:** returns `{ logo_url, logo_kind, logo_tone, colors }` (with `colors: { main, second, accent }` as `#RRGGBB` or `null`) when the team has a logo or brand color saved. It is absent when a team has neither (or if the brand kit cannot be read). `get_brand_foundation` still includes it when `elements` is passed; `get_relevant_context` includes it at the top level only when `brand_foundation.included` is `true`. `logo_url` opens without signing in; `logo_kind` is `"horizontal"`, `"icon"`, or `null`; `logo_tone` is `"normal"`, `"darkened"` (saved dark, for light backgrounds), `"mixed"` (needs a dark plate behind it), or `null`. Read-only; Admins change logo and colors in **Team settings > Branding**.

### Changed
- **Marcora's assumptions reach the assistant:** when Marcora had to assume something in a new document, such as the country, `create_content` and `get_generation_status` list it in `assumptions` with `assumptions_instruction`. Each is also a comment on the document.
- **Email confirmation before using credits:** new teams that have not confirmed an email receive `"Marcora needs you to confirm your email before it uses your credits."` (with a confirmation link; `isError: true`, or `error_message` on a polled run) before credit-costing tools run. Searching and reading the library still work; paid teams and teams with a confirmed member are not asked.
- **Sales Enablement naming:** aligned current docs and error references to **Sales Enablement** and `"Curated in Sales Enablement · comment to suggest a change"`.

## 2026-12-28 (Running playbook limits, curator and Contributor wording, style profile approval, brand setup recipe, US English)

### Skill → v0.8.33 · Plugin → v1.3.33 · `server.json` stays v1.0.28

### Changed
- **Playbook and running playbook plan limits:** playbooks are available on every plan; Free and Pro run one playbook at a time, and Business and Enterprise have no limit. Automatic steps pause when their owner's access is paused. Hidden steps in `get_cycle_generation` are omitted and quoted as `"another step"` in messages.
- **Curator, Contributor, and role refusal wording:** added `answer_finding_question` to `library_curator_only` guidance on curated Reference Library teams; clarified Contributor MCP access (`list_content` and `ask_content_assistant` cover their own projects' documents, while `get_content` and `update_content` require an active Admin or Creator role); aligned the Creator role refusal quote (`"You need the Creator role. Ask your admin to change your role to Creator."`).
- **Style profile approval and private Blueprints:** documented that `update_style_profile` shows an approval card in Marcora web chat and saves nothing until confirmed; noted private Blueprint handling on plan tools and URL/credit/refresh-limit refusals (`402 insufficient_credits`, `429 refresh_limit_reached`) on `add_context`, `update_context`, and `apply_finding_fix`.
- **Naming and US English cleanup:** aligned Sales Enablement, AI Assistant, team (instead of workspace), Reference Library capitalization, brand setup recipe wording for private items and style profile voice, and US English (`continue` instead of `carry on`, `anymore` instead of `any more`).

## 2026-12-27 (Send confirmation, curator checks, solo wording)

### Skill → v0.8.32 · Plugin → v1.3.32 · `server.json` stays v1.0.28

### Changed
- **`create_external_share` asks in Marcora first:** when send confirmation is enabled (default), calling `create_external_share` returns `status: "awaiting_approval"` (or `"already_waiting"`), `link_url` (valid for 15 minutes outside workflows), and `share_link: null` without creating a link. Public share links always show the document's current text, and any unreleased Private material is named on the same confirmation card (`confirm_private_sources` is ignored while confirmation is on; the 5-minute token applies only when confirmation is off). Repeating the same call after approval returns `status: "handled"` with `share_link` for 15 minutes from when the link was made (`share_link: null` if creation could not be confirmed; check `get_share_link_activity` in list mode, or ask the user in Marcora if `tracking_locked: true`). `outputSchema` widens `share_link` to `string | null` and adds optional `status`, `request_id`, `link_url`, and `message`.
- **`send_webhook` asks in Marcora first:** when send confirmation is enabled (default), returns `ok: false`, `status: "awaiting_approval"` (or `"already_waiting"`), `link_url`, and `message` while waiting for confirmation in Marcora. A repeat call after confirming still returns `ok: false` with `status: "handled"` and does not send again. `outputSchema` adds optional `status`, `request_id`, `link_url`, `message`, and `error`.
- **Approval-card expiry time zone:** public link confirmation cards show the link's expiration in the user's local time zone alongside UTC when known.
- **Curator checks for Reference Library findings and plan updates:** on teams that restrict Reference Library changes to curators, only a Reference Library curator can close or change a Reference Library finding via `update_ci_finding_status` (`acknowledged`, `dismissed`, `resolved`, `decline`, or `undecline`; grounding findings are unaffected), approve a plan's document update into a document linked to a Reference Library item via `resolve_document_update`, set or change a step to `review_mode: "direct"` targeting a Reference Library-linked document (`create_plan`, `update_plan`, `add_playbook_step`, `create_playbook`, `update_playbook`, `instantiate_playbook` `step_overrides`), or generate a direct update targeting one (`produce_plan`, `generate_cycle_content`).
- **One-person account wording:** restored full tool descriptions and schema notes without Private/Team choice wording, updated help-page wording, and updated waiting playbook action-step note wording for solo accounts.
- **Preview and reply wording updates:** `invite_user` preview skips expired invitations; paused-teammate connector replies reflect current plan wording.
- **Claude install steps & plugin descriptions:** updated README install steps for uploading `marcora-mcp.skill` under Plugins, aligned Cursor/ChatGPT install notes with `marcora.ai/docs/mcp-overview`, and removed "for paid Claude plans" from `plugin/.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`.

## 2026-12-26 (Setup links, text-length limits, held step notes, role checks)

### Skill → v0.8.31 · Plugin → v1.3.31 · `server.json` stays v1.0.28

### Added
- **Read-only setup-link tools:** `get_competitor_watch_setup_link`, `get_ai_search_visibility_setup_link`, and `get_icp_research_setup_link` build prefilled Marcora setup page links (writes, fetches, and charges nothing; refuses your own website and links over 2,048 characters; not exposed in ChatGPT by default).

### Changed
- **Edit-only Competitor watch tools (outside ChatGPT):** `preview_competitor_watch_setup` and `setup_competitor_watch` edit a saved Competitor watch or another template workflow that allows editing in chat (`editable_in_chat: true`; `workflow_id` required; `setup_competitor_watch` also requires `expected_revision`; app-only templates such as ICP & buyer research and AI search visibility are refused with `app_only_template`). Creating a new Competitor watch uses `get_competitor_watch_setup_link` instead. Updated `references/workflows.md` plan guidance to match setup links.
- **Navigation place names:** updated connector and token setup instructions to **Team settings > Developer** and **Connections > Connect your AI**.
- **Over-long text refusals:** documented 400 text-length limits naming the field on `update_content` (`name_override` 500, `change_summary` 10,000), `ask_content_assistant` (`prompt` 200,000, `selected_text` 2,000,000), and `update_plan` (`title` 500, `description` 10,000, `prompt` 200,000 — now checked before attaching a document as well).
- **Held playbook step notes:** when an action step's run read a connected app or anything only its owner can see, its `note` and `result_url` wait with its owner (hidden from teammates in MCP reads; `update_playbook_step_status` notes that they are waiting; non-owners get 409 trying to change them; **Share note** / **Keep it to me** is app-only).
- **Multi-team `setup_url` links:** for callers in more than one enabled team, `list_setup_workflow_templates` wraps `setup_url` through `/team-access?switch=<team_id>&returnTo=…` so it opens in the requested team.
- **Role checks on Blueprint and workflow creation:** `create_blueprint`, `import_community_blueprint`, and `finalize_blueprint_draft` require Admin or Creator (Contributors refused with `"Only Admins and Creators can create blueprints."`); `create_workflow` requires Admin or Creator (Contributors refused with `"Only Admins and Creators can create workflows."`).

## 2026-12-26 (Plans & credits, layout parity, retired multi-format Blueprint guidance, Contributor wording)

### Skill → v0.8.30 · Plugin → v1.3.30 · `server.json` stays v1.0.28

- **Plans & credits wording:** updated docs and skill references for the Free, Pro, and Business plans and the new credit sizing.
- **Layout & connector parity:** documented waiting drafts (`waiting_draft` and `message` on `get_content` and `update_content`), whole-app `bring_in_edits` via `update_context_item_source` (`googledrive`, `notion`, `one_drive`, `confluence`), `add_battlecards_to_library` on `preview_competitor_watch_setup` and `setup_competitor_watch` (with `Free plan: 1 build`), and battlecard approval/discard rules on `resolve_document_update`. Synced `plugin/` and Cursor skill copies.
- **Multi-format Blueprints retired:** removed guidance suggesting creating new multi-format Blueprint campaigns.
- **Contributor role & workflow wording:** updated Collaborator references to Contributor (API value `collaborator` unchanged), clarified schedule pause and Allowed Tools wording, and rolled in the entries below.
- **Also included in this release:** `invite_user` company-domain send rule (`invite_link`/`invite_token` removed), linked `file_name` on `get_content`/`publish_content`, `update_project` brief move rule, editing saved Competitor watch setup (`setup_competitor_watch` `destructiveHint: true`), `get_grounding_patterns`, connected-app document import moved into Marcora (`list_document_apps`, `browse_app_documents`, `import_app_documents` removed for external MCP), targeting capability suggestions, paged `list_content`/`list_context_items`, Context Health rename, custom share domains, and style profile renames.

### Invitations an AI may send

#### Changed

- **`invite_user`** emails an invitation at once only to someone on your own company email domain. For anyone else, or when your own address is unconfirmed or with a shared provider such as Gmail, nothing is created or sent: the answer is `outcome: "not_sent"` with `needs_click: true` and a `link_url` that opens Marcora's invite box filled in, for you to click Send. `preview` returns `needs_click` too. Inputs are unchanged.

#### Removed

- **`invite_user`:** `invite_link` and `invite_token` are no longer returned. The invitation reaches the person by email only. Refresh the Marcora connector to load the new definition.

### Linked file names

#### Added

- **`get_content` and `publish_content`:** a copy that links an existing file now carries `file_name`, its name when it was linked (`published_copies[].file_name`, and `published_to[].link.file_name` in `status`). Null if no name was saved. Copies Marcora created are unchanged.

### Project brief from another project

#### Changed

- **`update_project`:** a document that belongs to another project can no longer be set as the brief. Move it to this project first (`update_content` with `project_id`). A document in no project is still attached for you.

### Change a saved workflow's setup from chat

#### Added

- **Edit a template workflow's setup:** `preview_competitor_watch_setup` and `setup_competitor_watch` accept `workflow_id` plus only what changes (`field_values`, `entry_changes`); a save needs `expected_revision`. Changing an Active workflow, or turning one on, needs the confirmation token from a preview of the same changes. An edit never starts a run. Not available in ChatGPT.
- **`list_workflows`:** reading a template workflow by id now returns its saved `setup`.

#### Changed

- **`setup_competitor_watch`** is now marked as able to overwrite (`destructiveHint: true`), except in ChatGPT, where editing is not offered.
- **`update_workflow`** points template workflows to the setup tools.

### Grounding patterns

#### Added

- **`get_grounding_patterns`:** shows which team facts your content most often contradicts or leaves undocumented. Read-only, no credits.

### Connected-app document import moved into Marcora

#### Changed

- **Connected-app document import moved into Marcora:** `list_document_apps`, `browse_app_documents`, and `import_app_documents` are no longer available to external MCP clients. To bring documents in from connected apps, open **"From your apps"** in Marcora or ask the Marcora agent. Direct calls from a cached tool list return a readable tool error with the same direction. The three source-management tools (`update_context_item_source`, `get_context_item_source_changes`, `refresh_context_item_from_source`) remain unchanged for external clients.

### Capability suggestions

#### Changed

- **`list_targeting_dimensions`:** returns `pending_suggestions` (capability and product additions, and moves, waiting for review) for people who may review them.
- **`update_targeting_dimensions`:** new actions `accept_suggestions` and `dismiss_suggestions` with `suggestion_ids`.

### Usage guide corrections

#### Changed

- **Docs and skill wording only; no tool, parameter or behaviour change.** Corrected: attaching an existing document to a project (`update_content`), archiving projects and workflows over MCP, Multi-model credit cost, Enablement availability, the source re-check interval, the Accepted to Suggested plan move, the **Resume** button name, the chat apps the Marcora agent is available in, when Brand Foundation is pulled in, which plans include grounding, and the refusal a Contributor gets from `produce_plan` and `generate_cycle_content`.

### Context Health rename and "health check" wording

#### Changed

- **Context Intelligence is now Context Health,** and one run of it is called a **"health check"** (replacing "health audit", "health scan", and "library check" in docs, skill references, and user-facing messages). No tool names, parameters, or enum values changed.

### Custom share domains on share-link tools

#### Changed

- **`create_external_share`:** returns `share_link` on the team's active custom share domain when configured (otherwise `https://app.marcora.ai/s/<token>`). Updated `share_link` output description accordingly; no schema shape change.
- **`get_share_link_activity`:** returns `share_url` on the team's active custom share domain when configured (list and detail modes), and accepts `share_link` URLs on either `app.marcora.ai` or the team's own share domain (or a bare UUID token). Updated tool and `share_link` input descriptions accordingly; no schema shape change.

### Rename style profiles via `update_style_profile`

#### Changed

- **`update_style_profile`:** can now rename an existing variant style profile by passing `name` together with `profile_id` (alone or with other edits in the same all-or-nothing call). Reports the rename in `changes.name` (`{ from, to }`) when the name changes, and refuses House style renames, duplicate names (ignoring case), blank names or names over 80 characters, non-editors, and teams with Style off. Deleting a profile stays app-only.

### "Bring your brand setup into Marcora" workflow

#### Changed

- **`marcora-mcp` skill (`SKILL.md`, `references/brand-foundation.md`):** added Recipe H4 ("Bring your brand setup into Marcora"), a plan-then-confirm workflow for moving Brand Foundation, style profiles, Targeting personas, the product tree, and reference library context items into Marcora with role/curator checks, House-term deduplication, field-limit handling, and a verified backup saved after approval before overwriting.

### Project brief audience

#### Changed

- **`create_project`:** a brief saved with `project_brief_content` now keeps the project's audience (Team in a Team project, Private in a Private one) instead of failing with a conflict in a Team project. If the brief can't be saved the project is removed, as with `project_brief_instructions`.
- **`update_project`:** sends only the fields you pass, so a plain rename no longer counts as a fresh visibility or brief choice. On a team with other members, setting your own Private document as a Team project's brief is refused until the user agrees and the document is set to `team`; the refusal says so. Refusals about a brief's audience or private sources are worded for an agent and never ask for a confirmation parameter.
- **`invite_user`:** adding a member to a Private project whose brief draws on its author's unreleased private material now tells the author to add them in the Marcora app.
- **Descriptions and guide:** state who can read a project's brief (Team project: the whole team; Private project: its members) and that a Team project's brief can't be Private or Project-level.

## 2026-12-22 (Targeting dimensions editing, create style profiles, setup-gate exempt tools)

### Skill → v0.8.29

### Added

- **`update_targeting_dimensions`:** adds or renames targeting dimensions and adds, renames, describes, or moves targeting options (`action`: `add_dimension`, `rename_dimension`, `add_option`, `update_option`), including the `Product` › `Capabilities` › sub-capability tree. Enforces the same tree rules (at most 3 levels, only `Capabilities` options under a `Product` or another `Capabilities` option, no cycles, descriptions at most 300 characters) and permissions (Admin, Editor, or Creator; curator when the team reference library is curated). Relevancy scoring updates automatically in the background after creating or editing options. Returns `tree_revision` and accepts it optionally to detect concurrent changes. Deletes are done in the Targeting editor in the app. `list_targeting_dimensions` stays read-only.

### Changed

- **`update_style_profile`:** can now create a new variant style profile in one call (omit `profile_id` and pass `name`, plus optional `rules`, `set_terms`, `writing_style`, and `writing_examples`; `remove_terms` and `null` rule values are edit-only). Enforces the 10-profile cap (including House style), case-insensitive unique names, House-term conflicts, and editor role (`can_edit_profiles`) with actionable refusal messages. No new tool name; `profile_id` is now conditional rather than always required.
- **Setup-gate exempt read tools:** `get_current_user_info`, `learn_marcora_tools`, `list_context_collections`, `list_marcora_collections`, `list_community_blueprints`, `list_document_apps`, and `find_app` can be called during initial signup setup before website indexing completes. `get_brand_foundation`, `list_content_categories`, and `list_targeting_dimensions` remain gated.

## 2026-12-21 (Context item and collection labels, strict `base_revision`, in-place live edits, one-person accounts, US English)

### Skill → v0.8.28

### Added

- **`update_context_item_label`:** changes how Marcora uses one context item (`company_authoritative`, `reference_material`, `unclassified`, or `automatic` to clear a person-set label so Marcora decides again). Refuses `guidance_only` (set on a collection with `update_collection_label`), refuses items whose label comes from a collection, and keeps calls as reference material.
- **`get_collection_label`:** reads a team collection's label (`content_category_default`), lists readable items that disagree with it, previews what a new label would change (`preview_label`, including `unlocking_item_count` when previewing `none`), and polls a running update (`operation_id`).
- **`update_collection_label`:** sets or clears a team collection's label (`company_authoritative`, `reference_material`, `guidance_only`, or `none`, where items keep their current label). Waits up to ~20 seconds and returns `status: "running"` with an `operation_id` if still applying.

### Changed

- **`get_context_item`:** returns `category_label` (how Marcora uses the item, who decided, why, optional `labeled_by`/`labeled_at`/`collection`, and `collections_disagree`).
- **`list_context_collections`:** returns `content_category_default` on each collection (`company_authoritative`, `reference_material`, `guidance_only`, or `null`).
- **`create_workflow`:** updated `tags` description to match behavior (blank or whitespace-only entries are dropped; a non-array or missing value stores `[]`).
- **`update_content`:** `content` writes enforce strict `base_revision` (pass `content_revision` from `get_content`, `create_content`, or `update_content`, or rely on a same-session read; missing or stale bases return 409 `content_base_required` / `content_base_stale`) and return `content_revision` on every `content` write. When only the user has the document open, small changes apply in place without moving their view (`live_patch_uncertain` 409 means call `get_content` and retry only what is missing).
- **`check_content_grounding`:** whole-body replace (`content_id` + `content`) now enforces the same strict `base_revision` rule as `update_content` — pass the `content_revision` from your last `get_content`, `create_content`, or `update_content` reply (or rely on a same-session read). Missing or stale bases return the same 409 refusal without writing or scanning. If a live patch skips any passage (zero-applied or partial apply), the call returns `isError: true` (`grounding_update_skipped`) with the skipped details and queues or charges no grounding scan; re-read with `get_content` and retry. `content_id` alone and `content` alone are unchanged. Added optional `base_revision` parameter to the schema — refresh/rescan your connector once released so clients see the new parameter.
- **One-person accounts:** while you are the only person on the account, `get_relevant_context` searches your own Private items by default, writes and workflows made from Private material stay Private without a Private/Team question, and `invite_user` can show what a new person will see (`preview`). Workflow tools gain an optional `confirm_solo_slack` input. With anyone else on the account or invited, behavior is unchanged.
- **Skill and docs:** document `library_curator_only` refusals for `add_context`, `update_context`, and `import_app_documents`; update tool docs, quickstart, and skill references to US English (keeping API/enum literals such as `cancelled` and `user_cancelled` unchanged).

## 2026-12-20 (Context Intelligence on paid plans, style profile writing text, playbook blueprint UUIDs)

### Skill → v0.8.27

### Removed

- **`trigger_health_audit_scan`:** Once a team's first library check has run, Marcora checks new and changed reference library items automatically; there is no manual health audit. An app still holding the old tool list gets that message back; refresh or rescan the connector to drop the tool.

### Changed

- **Context Intelligence is part of the paid plans:** teams on Free or in a trial get a readable refusal, document grounding included. The monthly Context Intelligence limit no longer exists.
- **`create_content` and `update_content`:** optional `style_profile_id` assigns a style profile to the document (on `update_content`, `null` resets to project or House style and `""` is ignored, returning `style_profile`; `metadata_applied: false` now covers `style`).
- **`update_style_profile`:** adds optional `writing_style` and `writing_examples` inputs (max 20,000 chars, variants only; `null` or `""` clears back to House style; House style text stays in `update_brand_foundation`), returning resolved `writing_style` / `writing_examples`, `writing_style_source` / `writing_examples_source` (`"house"` | `"profile"`), and `changes.writing_style` / `changes.writing_examples` (`"set"` | `"cleared"`).
- **`get_brand_foundation` and `get_relevant_context`:** when Style rules are on for the team, `writing_style` / `writing_examples` resolve for the selected profile or `project_id`, with `writing_style_source` / `writing_examples_source` (`"house"` | `"profile"`).

### Fixed

- **`create_playbook` and `update_playbook`:** `items[].blueprint_id` accepts blueprint UUIDs from `list_blueprints` and validates team access; malformed, empty, unknown, cross-team, or another member's private blueprint returns 400 (`null` clears).

## 2026-12-19 (Blueprints links, targeting tree, Featured projects, Drive/Notion publish, suggestions, canceled runs, playbook deps)

### Skill → v0.8.26 · plugin → v1.3.26 · server.json → v1.0.28

### Changed

- **`create_content`:** synchronous saves (`content`, and Quick `instructions`) return `audience` (`private` or `team`), read from the saved record; report visibility from that field.
- **`get_content` and `publish_content`:** Google Docs suggest-edits copies return `pending_suggestions` and `edited_since_suggested` (stored read reflecting the last Publish panel or status check once the ~10-minute refresh window expires); do not update a waiting copy again unless `edited_since_suggested` is `true`.
- **`publish_content`:** Google Drive destinations report `copy_in_trash`, `multi_tab_doc`, and `not_a_google_doc` refusals as `blocked` (and under `outside_edit.refusal` in `status`) and warn that updates detach existing comments. Notion destinations create a page per document and do not support `mode: "link"` (`link_not_supported`); on `created_unlinked` / `publish_unrecorded`, check Notion first before passing `new_copy: true`.
- **`list_targeting_dimensions` and targeting wording:** shows the product and capabilities tree (`parent_option_id`, `description`, `path`); targeting option descriptions across content, context, plan, and playbook tools cover products and capabilities.
- **`list_community_blueprints` and skill guidance:** returns `link_url` on list and single-entry reads; skill checks both team and community blueprints and shows returned links.
- **`list_projects`:** `documents` entries carry `featured` (legacy `purpose` kept for compatibility).
- **`create_playbook`:** `plan_ids` preserves Builds-on links, reorders dependencies first, and reports cycle drops in `notes`.
- **`get_workflow_runs`:** `status` filter accepts `"cancelled"` (non-overlapping with `"failed"`; canceled runs still return `status: "failed"` with `error_reason: "user_cancelled"`).
- **`update_content`:** `category_id: null` clears the document's category.

## 2026-12-17 (Style rules tools, rollout-gated)

### Skill → v0.8.25 · plugin → v1.3.25

### Added

- **`check_style`:** checks text against the team's Style rules (dashes, spelling, numbers, never-use terms and more) and returns the issues plus the text with every safe exact fix applied. Free: no credits, nothing stored.
- **`update_style_profile`:** edits one style profile (House style or a variant): rules, terms to add or replace, terms to remove, all or nothing.

### Changed

- **`get_brand_foundation`:** new optional `project_id` and `profile_id` inputs; new `style_profile`, `style_profiles` and `can_edit_profiles` output fields.
- **`get_relevant_context`:** new `style_profile` output field when the Brand Foundation is included.
- **`create_project` and `update_project`:** new optional `style_profile_id` input and a `style_profile` output field.
- **Call placement wording:** the skill and `docs/tools.md` now say calls cannot be filed in the Reference Library (behaviour already live); `add_context` has five body inputs with `name` conditional.
- **Rollout:** Style rules are switched on team by team. Until they are on for a team, the two new tools return a "not available for this team yet" error and the style fields on the other tools are absent or ignored.

## 2026-12-17 (invite_user invitation link, add_context linked reference)

### Skill → v0.8.24 · plugin → v1.3.24

### Changed

- **`invite_user`: `invite_link` for an existing user who still belongs to an active team is now their invitation page link, not the login page.** It opens a page that accepts the invitation (with `project_id` when a project was given), the same link the invitation email carries. New users and existing users with no active team still get the sign-up link. No tool name, input or output field changed; the `invite_link` and `existing_user` descriptions now say this.
- **`add_context` `content_id`: use an existing document as a linked reference.** The item is linked to the document, never a copy: edits show in both, and making the document Private again cuts the link and leaves a standalone version. A Private or not-yet-Ready document first returns `status: "confirmation_required"` with a `confirm_reference` value; repeat the call with it only after the user says yes. Never paste an existing document's text through `content` to add it.
- **`add_context` wording and refusal:** `audience: "only_me"` is a call setting. An ordinary context item has no private setting; the refusal now says so and no longer suggests saving the text as a call. While a team reference library add waits for a curator, save to a project or a private collection to use it now. Behaviour is unchanged.

## 2026-12-15 (Docs corrections)

### Skill → v0.8.23 · plugin → v1.3.23

### Changed

- **`publish_content` setup wording corrected (docs only, no tool change):** publish destinations are set up in the Marcora app, usually from a document's Publish panel (the `setup_url` in `status` links to it), not over MCP.
- **`create_playbook` with `plan_ids`, what is copied (docs and skill only, no tool change):** targeting (dimension options), context collections, dates, owners and reviewers are not copied; set them afterwards with `update_playbook`.

## 2026-12-14 (Reference library curators, ten tool merges)


### Skill → v0.8.22 · plugin → v1.3.22

### Added

- **Reference library curators:** when a team limits reference library changes to curators, a write by someone who is not a curator is not saved. `add_context`, `update_context` and `update_brand_foundation` return `{ saved: false, status: "pending_curator_approval", suggestion_id, link_url, message, suggestion }` (additive fields; tell the user it is waiting, do not retry; `only_me` or a project saves now), and `apply_finding_fix` lists the same shape per finding in a new `suggested[]` array (not in `applied[]` or `jobs[]`). `update_brand_foundation`'s pending `link_url` opens the suggestion. `create_context_collection`, `update_context_item_source`, `refresh_context_item_from_source`, `undo_finding_fix` and library-scoped fixes refuse a non-curator with `library_curator_only` naming up to five curators. Teams without the limit and curators are unchanged. Rescan your connector to pick up the new descriptions.

### Changed

- **Ten tool pairs merged into single tools:** each list tool now also reads one item when you pass its id, and a few create/edit pairs became one call. `list_blueprints` (`blueprint_uuid`), `list_projects` (`project_id`), `list_workflows` (`workflow_id`), `list_ci_findings` (`finding_id`), `list_document_updates` (`update_id`), `list_setup_workflow_templates` (`template_key`) and `list_community_blueprints` (`blueprint_exchange_id`) replace their `get_blueprint`, `get_project`, `get_workflow`, `get_ci_finding`, `get_document_update`, `get_setup_workflow_template` and `get_community_blueprint_details` counterparts; omit the id to list. `create_playbook` now takes `plan_ids` (replacing `create_playbook_from_plans`; never combine it with `items`). `save_call_instruction` replaces `add_call_instruction` and `update_call_instruction` (no `instruction_id` adds; with it, edits, enables or disables). `resolve_document_update` with `decision` `"approve"` or `"discard"` replaces `approve_document_update` and `discard_document_update`. The old names keep working for 60 days; docs and the skill teach only the new names.
- **`create_workflow` no longer accepts `status: "archived"`:** a workflow cannot be created archived, so the call now returns an input error and saves nothing. `active`, `inactive` (and the legacy `draft`) still work, and `update_workflow` still archives an existing workflow, so create it, then archive it with `update_workflow` (or in the app). This tightens a shipped tool's contract and edits its description, so reconnect or Rescan the connector after this release.
- **`draft_lead_days` description corrected** on `create_playbook`, `get_playbook` and `update_playbook`: they no longer say "0 when disabled or not yet customized" or "0 for existing schedules". The field is always present: 0 until a lead is set (and on steps that are not content steps), defaults to 3 when auto-generate is newly enabled without one, and a legacy enabled schedule with no stored lead reads 0.

## 2026-12-12 (Automatic call import)

### Skill → v0.8.21 · plugin → v1.3.21

### Added

- **Automatic call import (docs):** the `call-import` workflow template is app-only to set up: `list_setup_workflow_templates` and `get_setup_workflow_template` return `setup_mode: "in_app"` and a `setup_url` to share. An existing active call import can still be run with `run_workflow` (it returns a `running` run), `get_workflow_runs` lists its import runs, and `get_workflow` shows a paused import's reason in `_latest_run.error_summary`. `list_call_instructions` no longer lists an archived automatic call import or its instructions (its id is a not-found error). Tool descriptions updated; no input or output schema changed. Applies once the template is published.

## 2026-12-11 (Bring in edits, Competitor watch schedule, project context search, playbook task sync)

### Skill → v0.8.20 · plugin → v1.3.20

### Added

- **Bring in edits from connected apps:** a context item brought in from a connected app can now take edits made in the app by itself (one-way; only while nobody has edited the item in Marcora; needs watching on). `import_app_documents` and `refresh_context_item_from_source` take an optional `bring_in_edits`, and `update_context_item_source` takes `bring_in_edits` too (its `watch` is now optional: pass either or both). The `source` object on `get_context_item` and `list_context_items` adds `bring_in_edits`, `last_auto_refreshed_at` and `auto_blocked_reason` (`not_allowed`, `edited_in_marcora`, `no_credits` or `busy`). While an item brings in edits and has not been edited in Marcora, `update_context` (`content` or `import_url`) and `update_content` (`content`) are refused with 409 `bring_in_edits_confirm_required` until the call repeats with the new `confirm_stop_bring_in_edits: true`; ask the user first. All additive; reconnect or rescan the connector to pick up the new schema.
- **Playbook task sync:** `instantiate_playbook` takes an optional `task_sync` destination (and `confirm_private_sources`) to send a playbook's steps to a connected task app. `get_playbook_cycle` returns `task_sync` and per-step `task_link`, `list_my_playbook_steps` returns `task_link`, and `find_app` returns `used_by_playbooks` and `running_playbooks`. All additive; reconnect or rescan the connector to pick up the new schema. If task sync cannot be read, the three read tools leave those fields out and return `task_sync_unavailable`: the status is unknown, not empty.
- **Playbook task sync, freshness:** the task sync status carries `last_synced_at` and `stale` (on `task_sync` in `instantiate_playbook` and `get_playbook_cycle`, and on each `task_link` in `get_playbook_cycle` and `list_my_playbook_steps`). `stale` is `true` when the sync is not active, its last check failed (not on `list_my_playbook_steps`), or it has had no good check for over 2 hours (about 6.5 hours when the app sends live change events).
- **Playbook task sync, personal task apps:** as part of task sync, a step's `task_link` in `get_playbook_cycle` and `list_my_playbook_steps` can also be the step's task in your own Google Tasks or Todoist list, returned only to you (the team's link wins if a step has both). A personal list adds no cycle-level `task_sync` summary, so `task_sync` can be `null` while steps carry a `task_link`. No schema change.

### Changed

- **Competitor watch has no schedule unless one is chosen:** the `schedule` field of `get_setup_workflow_template`, `preview_competitor_watch_setup` and `setup_competitor_watch` is optional; leave it out and the workflow runs only when run. `activation: "active"` sets the workflow Active and no longer turns a schedule on by itself. Tool descriptions and the served field schema changed.
- **Project context is searched, not included whole:** with a `project_id`, `get_relevant_context` searches the project's context items alongside the Reference Library and returns up to 10 of the most relevant passages. (Skill guidance only; no tool schema changed.)

## 2026-12-10 (Documents from connected apps & Brand Foundation by default)

### Skill → v0.8.19 · plugin → v1.3.19

### Changed

- **`get_relevant_context` includes the Brand Foundation by default.** `include_brand_foundation` now defaults to `true`, so the first call of a conversation returns the team's Brand Foundation with the matched context. Pass `include_brand_foundation: false` on later calls once you already have it (the same pattern as `include_project_brief`). Output shape is unchanged: `brand_foundation` is always present, and its `elements` are `null` only when you pass `false`. The Brand Foundation's open questions (`open_questions`) come back whenever it is included.

### Added

- **Documents from connected apps: six new tools.** `list_document_apps`, `browse_app_documents` and `import_app_documents` bring documents from a connected Google Drive, OneDrive or SharePoint, Notion or Confluence in as context items that remember their source (up to 10 per call; a file already brought in comes back as `duplicate`; files not started before the time limit come back as `not_attempted` to send again; may use Studio Credits for files that need text extraction). `update_context_item_source` turns change-watching on or off, `get_context_item_source_changes` shows a line-by-line diff against the app's file now, and `refresh_context_item_from_source` replaces the item's text with the app's (refused with `source_edited_in_marcora` until `confirm_replace_edits: true` when the item was edited in Marcora). The last three work for the person who brought the item in only. `list_context_items` and `get_context_item` return a new `source` object (`null` for items not brought in from an app). All additive; reconnect or rescan the connector to pick up the new tools.

## 2026-12-10 (Sales Enablement Hub in the tools)

### Skill → v0.8.18 · plugin → v1.3.18

### Added

- **Sales Enablement Hub in the tools:** `find_enablement_documents` is now always listed, and ranks by title, category name and meaning (it still matches document text and category descriptions). For a team without the Hub it returns `enabled: false` with `message`, `learn_more_url` and `contact_url` instead of being unavailable. `list_context_items`, `get_context_item` and `get_relevant_context` sources add an `enablement` object (`categories`, `internal_only`, `hub_url`) on items that are published Hub documents.
- **AI search visibility results:** `result_summary` from `get_workflow_runs` now counts and lists off-message claims alongside wrong claims, and labels them "Wrong or off-message claims".
- **Workflow schedule summaries (`create_workflow`, `update_workflow`, `get_workflow`):** `schedule.summary` now describes monthly ("Monthly on day 15 at 09:00, America/New_York") and biweekly ("Every two weeks on Monday at 09:00, America/New_York") schedules instead of calling them daily, and says the schedule could not be summarized when the stored configuration is incomplete or unrecognized.

## 2026-12-09 (Open Context Intelligence questions & AI search visibility)

### Skill → v0.8.17 · plugin → v1.3.17

### Added

- **AI search visibility (docs):** `list_setup_workflow_templates` and `get_setup_workflow_template` now list `ai-search-visibility` as an app-only template (`setup_mode: "in_app"`, `setup_url`); `run_workflow` refuses it with an error result whose text carries its workflow page link; `get_workflow_runs` returns a finished run's results as markdown in `result_summary` (single run, or the newest finished run in list mode), ending with a link to the full report document. Docs only: no tool definition changed.
- **Open Context Intelligence questions are flagged where context is used:** `get_relevant_context` returns top-level `open_questions` (and `open_question` / `open_question_count` on a source) when the returned context has an open question, with a text note. `create_content` (Marcora-written, no blueprint) and `get_generation_status` (completed documents) return `open_context_questions` for the context the document drew on. Resolve them with `get_ci_finding`, `answer_finding_question`, `apply_finding_fix` and `update_ci_finding_status`. A finding appears only if you can read every item it cites. Additive; reconnect or rescan the connector to pick up the new schema.
- **The open-question instruction travels with the data:** `get_relevant_context` adds `open_questions_instruction`, and `create_content` / `get_generation_status` add `open_context_questions_instruction`, so clients that read only structured content still offer to resolve the questions. The server instructions say the same.

## 2026-12-07 (Live shared editing, setup links & private-project wording)

### Skill → v0.8.16 · plugin → v1.3.16

### Added

- **Live shared editing of documents:** `get_content` returns `content_revision`, the version marker of the exact `content` returned. `update_content` takes `base_revision` (that value): when other people are editing the document right now, a `content` write without it is refused (`409 live_document_base_required`; `live_document_stale_base` if the revision is too old), and with it only your changes are applied to the live text. The result adds `applied`, `skipped`, `content_revision` and, when every text change was skipped, `metadata_applied: false` with a `message`. Other 409s on this path: `private_sources_shared_room`, `collab_room_unavailable`. When nobody else is editing, behavior is unchanged and `base_revision` is ignored.

### Changed

- **`ask_content_assistant` in a live shared editing session:** the assistant edits alongside the people in it and does not hold the document; a passage someone changes meanwhile is skipped and the user is told. If the team's setup cannot run alongside a live session the call is refused with `409 collab_room_live`. Outside a live session an edit run still holds the document until it finishes. `update_content`'s edit-lock refusal (`403`) now applies only when the document is not in a live shared editing session.
- **`app_only_template` errors carry the setup link:** when a template can only be set up in the Marcora app and has an in-app setup page, the `app_only_template` error from `suggest_competitor_watch_pages`, `preview_competitor_watch_setup` and `setup_competitor_watch` now includes `details` with `setup_mode`, `setup_url`, `setup_summary` and `setup_guidance`, the same fields `list_setup_workflow_templates` returns. ChatGPT connections do not expose these workflow setup tools by default, so they never receive the link.
- **Private projects read as private sources:** items and calls filed in a private project carry `audience: "only_me"`, are left out of `get_relevant_context` and `list_context_items` unless `include_only_me` is `true` (and then only for projects the user can read), and need the user's OK before they go into a team document. Wire values are unchanged.

> **After release:** these change tool descriptions and schemas, so users on a connector should refresh it (Rescan / reconnect) to see them.

## 2026-12-04 (Playbook cycle owner, project brief, Ready-document steps & edit lock)

### Skill → v0.8.15 · plugin → v1.3.15

### Added

- **Playbook topic and project brief are one document:** when `instantiate_playbook` creates a new project and the topic is not blank, the topic becomes the project's "Project brief" document and the cycle stays linked to it. `update_playbook_cycle` `topic` then rewrites that document (4,000-character input limit; 409 `project_brief_editor_required` when it needs the document editor). `get_playbook_cycle` / `list_playbook_cycles` `topic` return the brief's plain text. `get_project` returns `runs` with each running playbook's progress and `shares_project_brief`.
- **Playbook cycle owner:** `get_playbook_cycle` returns the cycle `owner` (`user_id`, `name`). `instantiate_playbook` takes `owner_user_id` to start a cycle owned by a teammate, and `update_playbook_cycle` takes `owner_user_id` to hand a running cycle over (the response reports `owner_handover`: steps moved and steps that stayed).
- **`list_my_playbook_steps` `handled_by_others`:** open steps with a typed owner name, and teammates' open steps in cycles you own, are listed in `handled_by_others` instead of `items` (nothing appears in both).
- **`get_content` `running_playbook`:** reading a document now also returns the running playbook it belongs to (`name`, plus `link_url` to the document's step on the cycle page), or `null` when there is none or you can't open it.

### Changed

- **`update_content` respects the document edit lock:** if another user is editing the document in Marcora, the save is refused with `403` ("Another user is currently editing this document.") and nothing changes. `stage: "in_progress"` on a plan-linked document moves the plan back to `In_Process`.
- **A written playbook step is done when its document is Ready:** `update_playbook_step_status` `complete` and `update_plan` `target_stage: "Complete"` set the step's document Ready (refused if you cannot edit it); `attach_content_id` gives the step the document's status. `list_plans` `due_before` now includes unfinished `In_Process` drafts. Dismissed steps have no `position` and are not counted in cycle progress.
- **Any playbook step can be left out of a run:** `instantiate_playbook` `skip_item_ids` accepts any step, not only ones marked `optional` (`optional` now marks a step to ask about).
- **`update_playbook_cycle` launch day:** new `anchor_date` (`null` clears) and `move_steps` (shifts unfinished steps' dates by the same number of days); the result adds `owner` and `moved_steps`.
- **`get_playbook_cycle` action-step recovery:** action steps return `recovery_state`, `recovery_reason`, `recovery_changes` and `completed_via` when recovery is available. Recovery actions happen in Marcora, not over MCP.
- **Setup templates that are app-only:** `list_setup_workflow_templates` lists `icp-buyer-research` and `message-testing` (when the team has it) with `setup_mode: "in_app"`, `setup_url`, `setup_summary` and `setup_guidance`; `get_setup_workflow_template` returns the same instead of refusing. Share the link; they are not set up in chat.

### Fixed

- **`list_my_playbook_steps` privacy:** teammates' private steps are no longer listed.

## 2026-12-01 (Competitor watch preview notes & earlier search)

### Skill → v0.8.14 · plugin → v1.3.14

### Changed

- **Early search (`get_relevant_context`, `list_context_items`, `get_context_item`):** these tools now run once the first website page is indexed, instead of waiting for all pages. While pages are still being imported, `get_relevant_context` and `list_context_items` results start with a text note saying so; see [errors](errors.md).
- **Competitor watch setup (`preview_competitor_watch_setup`, `setup_competitor_watch`):** the preview says which competitors a run will skip for a missing profile and shows calls off when no call app is ready; with Reddit on, empty `reddit_terms` default to the quoted name and aliases; a workflow `name` is trimmed and limited to 120 characters; field errors say what to send.

## 2026-12-01 (Competitor watch sources, checklist step links & early search)

### Skill → v0.8.13 · plugin → v1.3.13

### Added

- **Reading AI message testing results (`get_workflow_runs`, `get_content`):** a finished run's result includes a `content_receipt` for the report document; the docs now say how to open it with `get_content`.
- **Competitor watch sources (`preview_competitor_watch_setup`, `setup_competitor_watch`, `suggest_competitor_watch_pages`):** LinkedIn posts, job postings, public ad libraries, YouTube captions and Reddit; per-competitor `linkedin_url`, `facebook_url`, `reddit_terms` and `sources_off`; `suggest_competitor_watch_pages` takes `name` and returns `profiles` and `own_website`. The team's own website is refused as a competitor.
- **Document updates (`list_document_updates`, `get_document_update`):** workflow evidence documents `findings`, `counts` and the new `linkedin_post`, `ad`, `job` and `reddit` source types.
- **Playbook checklist step links and notes (`update_playbook_step_status`, `get_playbook_cycle`, `list_my_playbook_steps`):** new `action: "save_details"` saves a checklist step's link and note without checking it; `reopen` now keeps the saved link and note. Step results and a new `step_link_url` (opens the cycle on that step) appear on cycle and plan steps.
- **`answer_finding_question`:** new 409 reason `finding_redeciding` when a question is being decided again (for example because its cited text changed); nothing is written.
- **Early search (`get_relevant_context`, `list_context_items`, `get_context_item`):** a new team can search once its website pages are indexed, while AI setup is still finishing; see [errors](errors.md).

## 2026-11-30 (Context Intelligence questions and undo, Google Docs suggest edits & workflow guard)

### Skill → v0.8.12 · plugin → v1.3.12

### Added

- **`answer_finding_question` & `undo_finding_fix`:** answer open Context Intelligence question findings (`apply`, `edit` with `text`, `leave_out`, `library_right`, `this_right`, `both_right`) and revert applied Marcora fixes by `finding_id` when `can_undo` is true (surfacing `changed_since_apply` and `never_applied` errors explicitly).

### Changed

- **`publish_content` Google Docs "Suggest edits":** `mode: "status"` adds a boolean `suggest_edits` to each `published_to[]` and `destinations[]` entry and `last_run.result_summary` (additive). When `suggest_edits` is true, updates to an existing Google Doc create suggestions the Doc owner accepts; documents the non-retryable `publish_unconfirmed` reason.
- **Context Intelligence decide → queue → apply / decline → undo (`list_ci_findings`, `get_ci_finding`, `update_ci_finding_status`, `apply_finding_fix`):** `list_ci_findings` adds `bucket` (`questions` | `queued` | `applied` | `cleared`, filtering library findings only), keeps omitted `bucket` returning all non-draft decided library and `content_grounding` findings across statuses while hiding undecided library rows, withholds evidence and target details the caller cannot access, and includes `can_undo`, `declined`, and `target`. `update_ci_finding_status` adds `decline` and `undecline` (requiring full evidence readability). `apply_finding_fix` applies queued library `auto_fix` findings synchronously via optional `applied[]` (`[{ finding_id, can_undo, target? }]`), returns `finding_needs_answer` / `finding_declined` in `errors[]`, and keeps the async `jobs[]` path for `content_grounding` and legacy `health_audit`.
- **`create_workflow`, `update_workflow` & `run_workflow` template-guard docs refinement:** clarified nested built-in-only block refusal on `create_workflow`/`update_workflow` (`steps`-less `update_workflow` edits unaffected) and documented the `409` `link_url` (`https://app.marcora.ai/workflows/<id>`) returned when `run_workflow` requires in-app review and quote acceptance.

## 2026-11-29 (Search docs accuracy fix)

### Skill → v0.8.11 · plugin → v1.3.11

### Fixed
- **`list_content` and `list_context_items` `search`:** unmatched rows (`match: "none"`) are ordered by relevance score (newest first only if the query could not be embedded), not "default order".
- **`get_relevant_context` name matching:** items in the current `project_id` are never surfaced, in addition to Calls and collections passed in `collection_ids`.

## 2026-11-28 (Title-first search ranking, collection discovery & Marcora Collection scopes)

### Skill → v0.8.10 · plugin → v1.3.10

### Changed

- **`get_relevant_context` default-scope collection item name matching:** when `only_these_collections` is not `true`, readable team collection items whose name or a distinctive word of it appears in `prompt` also surface in their own named collection block (`--- From the "<name>" collection: <desc> ---`, up to 3 items, max 3 passages each), alongside library passages; excludes Calls and collections already passed in `collection_ids` (`collection_ids` still searches whole collections).
- **`get_relevant_context` default-scope collection item concept matching:** when `only_these_collections` is not `true`, up to 2 readable team collection items whose meaning matches `prompt` clearly better than the best general-pool match also surface in their own named collection blocks (`--- From the "<name>" collection: <desc> ---`, max 3 passages each), without repeating name-matched items; skips Calls, collections already passed in `collection_ids` (`collection_ids` still searches whole collections), and the current project's items (`project_id`).
- **`list_content` and `list_context_items` title-first `search` ranking and `match` field:** a non-empty `search` ranks all visible rows with no cutoff by title tier first (`title_exact`, `title_prefix`, `title_words`, `title_fuzzy`), then semantic `meaning` (`relevance_score >= 0.4`), then unmatched rows (`none`) ordered by relevance score, adding `match` to every row while leaving `relevance_score` unchanged (omitted if query embedding fails).
- **`get_relevant_context` independent Marcora Collection scopes:** added Marcora Collections no longer compete in the general Reference Library search (they never take Reference Library slots). Pass a collection's ID in `collection_ids` to search the full collection in its own `--- From the "<title>" Marcora Collection: <desc> ---` block; when `only_these_collections` is not `true`, name/concept discovery can also surface matching items from readable team collections or added Marcora Collections in separate blocks (with discovery off, callers pass `collection_ids`).
- **`create_workflow` & `update_workflow` built-in-only block guard:** `steps` containing built-in-only blocks reserved for Marcora templates at any nesting depth are rejected (template-backed workflows continue returning `setup_required` on raw `steps` edits, while `update_workflow` edits omitting `steps` continue working).
- **`run_workflow` in-app confirmation `link_url`:** when a template-backed workflow requires in-app review and quote acceptance before running, the `409` refusal includes `link_url` (`https://app.marcora.ai/workflows/<id>`) pointing directly to the workflow in the Marcora app.

## 2026-11-28 (Competitor watch template setup, v2 local-time workflow schedules, proactive agent-only guidance & free Word export)

### Skill → v0.8.9 · plugin → v1.3.9

### Added

- **Competitor watch external MCP setup (`list_setup_workflow_templates`, `get_setup_workflow_template`, `suggest_competitor_watch_pages`, `list_workflow_slack_channels`, `preview_competitor_watch_setup`, `setup_competitor_watch`):** external MCP clients (other than ChatGPT by default; Admins and Creators only) can now list eligible workflow templates, inspect setup fields and prerequisites, discover public competitor pages (`discovery_cost: null`), list/probe Slack channels (with `connect_action` and `needs_history_permission` links), preview setup with an approximate `credit_estimate` and ~1-hour `confirmation_token`, and create/activate or queue a first-look run after explicit user confirmation of the previewed estimate (`activation: "inactive"` needs no token). App-only templates such as `icp-buyer-research` remain hidden and return `app_only_template`.

### Changed

- **`create_workflow` v2 local-time schedules & default status:** `create_workflow` now prefers v2 calendar `schedule_config` (`{ version: 2, frequency: "daily"|"weekly", time: "HH:MM", timezone: "<IANA>", days?: [0-6] }`) using local wall-clock time and local weekdays with no UTC conversion (preserving minutes and local time across DST); legacy v1 (`hour`, `days_of_week`, `day_of_week`) and interval mode remain accepted. Clarified that new workflows are saved **Inactive** by default (keeping an allowed passed `status`), while any `schedule_config` is still always saved **Paused**.
- **Built-in-only workflow block guard (`create_workflow`, `update_workflow`):** custom workflow creation and step updates refuse steps using built-in-only workflow blocks, which can only be created from Marcora templates.
- **Workflow schedule read-back:** `create_workflow`, `update_workflow`, and `get_workflow` `schedule.summary` now describe v2 schedules in local time and timezone (e.g., `"Weekly on Monday, Wednesday and Friday at 09:30, America/New_York"`), while preserving v1 UTC and interval summaries.
- **Template-sharing permissions (`update_workflow`, `run_workflow`):** updated permission and `setup_required` rules for template-backed vs creator-owned workflows.
- **Workflow-suggested playbooks (`list_playbook_suggestions`, `instantiate_playbook`, `dismiss_playbook_suggestion`):** `list_playbook_suggestions` adds optional `include` (`"calls"` default preserving the legacy call-only shape, `"all"` returning both call and workflow suggestions with `type` and `source`, and `"workflows"` for workflow suggestions only, carrying `workflow`, `competitor`, `change_kind`, `evidence`, and pre-filled `variables`), plus optional `call_context_item_id` filter; `instantiate_playbook` and `dismiss_playbook_suggestion` accept both call and workflow suggestion UUIDs (`instruction` on `dismiss_playbook_suggestion` applies to call suggestions only and is ignored for workflows).
- **Proactive Marcora-agent-only capabilities & chat-app routing (`SKILL.md`, `references/choosing-tools.md`, `references/errors-and-edge-cases.md`):** documents what only the Marcora agent can do (agent memory, deleting/archiving items & context history, browsing/saving workflow templates and app-only templates with the Competitor watch external setup exception, workflow team notes, legacy workflow document-update history, running playbook `action` steps), web-app-only finishers, and ChatGPT / Slack AI limits, routing users to the Marcora agent in the Marcora app or Slack, Microsoft Teams, Google Chat, or Discord.
- **`add_context` (`import_from` Google Meet & Wispr Flow):** dropped the Beta label from Google Meet and Wispr Flow call imports.
- **Claude setup & plugin metadata (`docs/quickstart.md`, `plugin/README.md`, `plugin.json`, `marketplace.json`):** updated for Claude Plugins UI, Auto permission mode, and paid Claude plans.
- **`convert_markdown_to_word_doc` uses no Studio Credits:** Word (`.docx`) export no longer requires or charges Studio Credits; removed the 2 Studio Credits note from the tool description.
- **Tool surface:** up to 93 tools served at `mcp.marcora.ai` (48 read-only, 45 non-read-only; `find_enablement_documents` is listed when Enablement is on for a team, and the 6 external template setup tools are hidden from ChatGPT by default).

## 2026-11-26 (Document updates, Enablement Hub finder, publish_content, playbook workflow steps, Meet Drive transcripts & share recipients)

### Skill → v0.8.8 · plugin → v1.3.8

### Added

- **Unified document-update review tools (`list_document_updates`, `get_document_update`, `approve_document_update`, `discard_document_update`):** inspect, approve/apply (with `expected_base_hash` optimistic locking, optional `edited_body` on plan updates, `no_changes` completion, and interactive-only guards blocking background workflow/action runs), or discard proposed updates across content plans, playbook steps, and workflows (ChatGPT sees plan updates only).
- **`find_enablement_documents`:** finds and browses curated Enablement Hub documents for the caller's team (search by title, category name/description, or body text, or omit `query` to browse categories and their documents). Returns `title`, `categories`, `internal_only`, reading-page `link_url`, `has_more`, and optional `note`. `limit` (1–50, default 25) bounds ranked documents in search mode and total category placements plus uncategorized documents in browse mode; when `has_more` is `true`, narrow with `category_ids` or `query` (no offset). Hidden from `tools/list` when Enablement is off for all of the caller's active non-collaborator teams and refused on `tools/call` for disabled teams.
- **`publish_content`:** check publish status and available destinations (`mode: "status"`), publish or update a document to a connected app destination (`mode: "publish"`), update every linked copy (`mode: "update_everywhere"`), or link an existing external copy (`mode: "link"`). Outcomes come back as data: `started` (poll with `mode: "status"`), `needs_decision` (`outside_edit`: `skip` or `replace`), `blocked` (`already_sent`, `created_unlinked`, `publish_unrecorded`) and `skipped`; a run waiting on first-run approval reports `awaiting_approval`. Refusals (private document, Collaborator) come back as `isError` results with a `reason` in `structuredContent`; in `update_everywhere` mode, private-document refusals are reported per destination in `failed[]` instead. Destinations are set up in the Marcora app, not over MCP.
- **`list_playbook_workflow_options`, `get_playbook_step_workflow`, `run_playbook_step_workflow`, `update_playbook_step_workflow`:** playbook steps can now run a Marcora workflow. List the workflows you can attach, read a step's live workflow state (input readiness, `can_run`, latest run), run it once now (the step completes when the run succeeds), or swap the workflow on an open step. `run_playbook_step_workflow` returns 409 when the workflow is already running or unavailable, inputs are missing, or the step already ran.
- **`kind: "workflow"` playbook steps:** `create_playbook`, `update_playbook` (`items[]`) and `add_playbook_step` accept `kind: "workflow"` with `workflow: { workflow_id, inputs? }`. Workflow steps show `step.workflow` (`workflow_id`, `inputs`, `status`, `run_id`, `error`, `ran_at`, `ran_by`) on `get_playbook_cycle`, `get_plan`, `list_plans`, `update_plan`, `list_my_playbook_steps` and `instantiate_playbook`.

### Changed

- **Update-an-existing-document parity across plans, playbooks, and cycles:** `create_plan`, `update_plan`, `get_plan`, `create_playbook`, `update_playbook`, `get_playbook`, `instantiate_playbook`, `get_playbook_cycle`, and `add_playbook_step` support `document_update` (`{ mode: "create" | "update", target_content_id?, review_mode?: "approval" | "direct", instructions? }`, with `target_document_id` alias on input and `target_content_id` on output). `produce_plan` adds `redraft`, one-off `instructions`, and `confirm_private_sources` for update-mode plans (`get_generation_status` exposes `flow_type: "document_update"` + `update`); `generate_cycle_content` and `get_cycle_generation` report `status: "skipped"`, `reason: "needs_review"` for approval-mode update steps; `update_playbook_step_status` (`action: "complete"`) refuses `409` on a `document_update` step that has no approved/applied update yet or still has a `pending`/`applying` update.
- **`include_workflow_steps` (default `false`):** `get_playbook`, `create_playbook`, `update_playbook` and `create_playbook_from_plans` leave `kind: "workflow"` steps out of the returned `items` and remap `builds_on` to the visible items, so older clients keep working. Pass `true` to include them.
- **`update_playbook` refuses to drop workflow steps by accident:** when `items` is sent without `include_workflow_steps: true` and without a workflow step, and the playbook has a workflow step whose `id` is missing, the call returns 409 ("Nothing was changed") and writes nothing. Pass `include_workflow_steps: true` to remove one on purpose.
- **Manual completion and owner limits on workflow steps:** `update_playbook_step_status` and `update_plan` `target_stage: "Complete"` return 409 on workflow steps (they finish when their workflow runs). A custom-workflow step's owner stays the person who made the workflow: `assigned_to`, `owner_user_id` and `step_overrides.owner` can't change it, and `owner_name` is rejected; team-shared setups allow a teammate who can run them. On `instantiate_playbook`, workflow steps accept only an `owner` override.
- **ChatGPT visibility:** the 4 playbook-workflow tools are hidden and refused alongside the 6 standalone workflow tools (10 hidden total), `include_workflow_steps` / `workflow` / `kind: "workflow"` are removed from the playbook and plan tools, `document_update` workflow fields and `workflow_id` filter are stripped from the 4 document-update tools, workflow steps are omitted from reads, and writes that add one are refused.
- **`get_content` `published_copies`:** `get_content` now includes an additive `published_copies` array listing each connected app copy the document is currently published or linked to (`workflow_id`, `destination_name`, `app`, `external_url`, `label`, `state`, `edited_since_published`, `last_published_at`).
- **`add_context` (`import_from` Google Meet):** Google Meet imports now use saved transcript Docs in Google Drive only (`doc:{document_id}`; bare IDs reject the batch, and native conference-record listing and Google Meet connections are no longer used). Importing by ID requires Google Docs; listing calls and creating, enabling, or running automatic-import rules also require Google Drive (discovering transcript Docs and shortcuts by document creation window, excluding Gemini notes, with 1–2 digit month/day name dates, dated/timestamped or `"Meeting ended after hh:mm:ss"` speaker-labeled content, no attendance filters, and `Only me` automatic imports).
- **`create_external_share`:** accepts optional `confirm_private_sources` (so a 409 private-source confirmation challenge can be completed over MCP) and optional `recipient_name` / `recipient_email` (trimmed, email lowercased and validated, returned on the response or `null`), and documents that `Internal only` documents cannot be shared outside the workspace.
- **`get_share_link_activity`:** on plans with open tracking enabled, every returned link in both list mode (`links_page.links[]`) and detail mode (`link_detail.link`) includes optional `recipient_name` and `recipient_email` (`string | null`); Free plans (`tracking_locked: true`) remain unchanged.
- **Curated Enablement edit guard (`ask_content_assistant`, `apply_finding_fix`, `update_content`, `update_context`):** while Enablement is on, editing curated Enablement material requires Enablement curator permission; non-curators receive `"Curated in Enablement · comment to suggest a change"` (`ask_content_assistant` with `chat_only_mode: true` remains allowed).
- **Tool surface:** up to 87 tools served at `mcp.marcora.ai` (43 read-only, 44 non-read-only; `find_enablement_documents` is listed when Enablement is on for a team).

## 2026-11-24 (HTML cleaning on context content, source labels & collection headers, get_playbook_cycle run_id)

### Skill → v0.8.7 · plugin → v1.3.7

### Changed

- **`get_relevant_context` passage source labels and collection headers:** every passage in `relevant_context` now starts with `<!-- source: company|third_party|unclassified -->` right after its BEGIN marker (`third_party` marks external reference material, another team's shared Marcora Collection item, or calls; `unclassified` is never `third_party`), and blocks carry named headers (`--- From the "<name>" collection: <desc> ---`, `--- From the "<title>" Marcora Collection: <desc> ---` placed in their own blocks after the Reference Library, `--- Calls ---`, or `--- Collection Context ---` fallback, dropping `: <desc>` when empty).
- **`add_context` & `update_context` accept HTML in `content`:** pass Markdown or HTML (full documents or fragments) as-is with no conversion first. The server cleans HTML to Markdown before saving (headings including font-size headings, bold/italic, links, lists, and tables kept; fonts, colors, classes, and scripts dropped; images stripped; stray styling tags removed from Markdown; clean Markdown stored unchanged; code never touched), and refuses content that is empty after cleaning or over 2,000,000 characters with nothing saved.
- **`get_playbook_cycle` `run_id` clarification:** clarified that `run_id` is the integer cycle id from `list_playbook_cycles` / `instantiate_playbook`, not a UUID or cycle `link_url`.

## 2026-11-21 (per-call `team_id`, merged tools, docs-backed `learn_marcora_tools`, collection-only search, playbook/plan/invite parity)

### Skill → v0.8.6 · plugin → v1.3.5

### Added

- **`list_playbook_suggestions` & `dismiss_playbook_suggestion`:** inspect call-detected playbook suggestions (`suggested`, `started`, `dismissed`) and dismiss suggestions (optionally saving a standing call-guidance rule).
- **Per-cycle projects & per-step playbook options:** `create_playbook` / `update_playbook` add `new_project_each_use`, `project_name_pattern`, and per-step `targeting_dimension_ids`, `context_collection_ids`, `use_cycle_source`, and `draft_lead_days`; `instantiate_playbook` adds `new_project`, run-wide `targeting_dimension_ids` / `context_collection_ids`, `suggestion_id`, and `step_overrides` (`owner`, non-blank `prompt`, UUID `blueprint_id`, targeting/collections). `create_plan` / `update_plan` / `add_playbook_step` expose `draft_lead_days` (0–365), `generation_settings` (`use_cycle_source`), and `step.schedule.outcome` (full union including `waiting_content`).

### Changed

- **Per-call `team_id` scoping (replaces `get_team_info` + `set_active_team`):** 71 team-scoped tools require explicit `team_id`; `get_current_user_info` returns `teams[]` with roles (aligned to `creator`), Studio Credit balances, plans, and member rosters; 6 non-team-scoped tools take no `team_id`.
- **`get_share_link_activity` (replaces `list_share_link_activity`):** supports list mode (omit `share_link`) and detail mode (pass `share_link`) with clamped pagination (`links_limit`/`opens_limit` clamped to 1..100).
- **`update_playbook_step_status` (replaces `complete_playbook_step` + `reopen_playbook_step`):** single tool taking `action: "complete" | "reopen"`. `complete` marks `content` or `checklist` steps Complete (`action` steps cannot be completed over external MCP); `reopen` unchecks completed `checklist` steps back to `Accepted` and clears completion evidence (rejects `result_url`/`note`).
- **`apply_finding_fix` (replaces `apply_grounding_fix` + `apply_ci_finding_fix`):** single batch fix-application tool covering both content-grounding findings and Context Intelligence `health_audit` recommendations (`web_freshness` and `impact_scan` findings return in `errors[]` pointing to `update_ci_finding_status`).
- **`learn_marcora_tools`:** upgraded with documentation modes — `{}` returns the Marcora Documentation table of contents (`docs_toc`), `page` reads a full page by slug/title/UUID (`docs_page`), `query` performs semantic search collapsed to <=3 full pages <=28,000 chars (`docs_query`), and `topic` serves one of the 13 compact usage-guide sections (`overview` + 12 topics).
- **`get_relevant_context`:** adds optional `only_these_collections: true` flag to search strictly within specified positive-integer `collection_ids` (excluding the Reference Library; cannot combine with `project_id` or `calls`).
- **Grounding & webpage import clarifications (`get_grounding_result`, `add_context`):** clarifies `get_grounding_result` snapshot vs live status behavior and `add_context` `import_url` rejections for binary files and unreachable webpages.
- **Playbook & plan refinements:** `update_plan` clears `context_collection_ids` / `targeting_dimension_ids` on `[]`, replaces template `prompt` cleanly, and documents `do_on_date` off rules; `update_playbook_cycle` refuses targeting/context fields; `list_playbook_cycles` / `get_playbook_cycle` include `project_id` / `project_name` and `"Deleted template"` `playbook_name`; `reviewer` is deprecated and ignored across MCP playbook/plan tools; `create_plan`, `get_plan`, and `update_plan` declare `blueprint_id` as `["integer", "null"]`.
- **`invite_user`:** refuses `viewer` and `collaborator` callers, verifies writable `project_id` in `team_id` across all invite roles, and enforces email validation parity.
- **Tool description trims & `docs/overview.md`:** trimmed all `brand` tool descriptions strictly under 2,048 characters (`0` tools >= 2,048c), and updated `docs/overview.md` with client visibility notes (ChatGPT omits workflows; Slack hides blueprint creation) and per-call `team_id` scoping.
- Tool surface: 77 tools served at `mcp.marcora.ai` (38 read-only, 39 non-read-only).

## 2026-11-20 (playbook action steps are a plain instruction)

### Skill → v0.8.5 · plugin → v1.3.4

### Changed

- **Playbook `action` steps are now `{ instruction }`:** `create_playbook`, `update_playbook`, `add_playbook_step` and `get_playbook` describe an action step as one or two plain sentences saying what to do (up to 12,000 characters, `{Variable}` allowed). There is no fixed list of actions or apps. When the step's owner presses Run in the Marcora app, their in-app agent carries it out with the owner's own connected apps, asks the owner for exact approval before every write to a connected app or anything that reaches another person, and saves the result on the step. It does not run over MCP.
- **`complete_playbook_step`:** an `action` step needs both a result link and a short note.

## 2026-11-19 (playbook gaps, cycle step links, grounding conflict_check, Admin/Creator document creation, webhook_id validation)

### Skill → v0.8.4 · plugin → v1.3.3

### Added

- **`add_playbook_step`:** add one step (`content`, `checklist`, or `action`) to a running playbook cycle without changing the playbook template (`after_plan_uuid` positions it after a specific step, or at the end; `builds_on` takes `plan_uuid`s of earlier steps in the same cycle; supports `owner_user_id`, typed `owner_name`, `due_date`/`due_time`, `goes_out_date`/`goes_out_time`, `reviewer`, `blueprint_uuid`).
- **`list_playbook_owner_names`:** list the typed owner names (`owner_name`) in use on your team's playbook steps (agents or non-members), alphabetical in the spelling first used.

### Changed

- **Playbook templates & instantiation (`create_playbook`, `update_playbook`, `get_playbook`, `create_playbook_from_plans`, `instantiate_playbook`):** items support `off_by_default` (starts unchecked when run; use `include_item_ids` on `instantiate_playbook` to include), typed `owner_name` (up to 60 chars, content and checklist steps only), `due_time` (`HH:MM`, requires `offset_days`), and `goes_out_time` (`HH:MM`, requires `goes_out_offset_days`). `instantiate_playbook` `run.link_url` uses the cycle's UUID path (`/runs/{playbook_run_uuid}`).
- **Playbook cycles (`get_playbook_cycle`, `list_my_playbook_steps`):** `get_playbook_cycle` returns steps in their cycle order (so steps added via `add_playbook_step` appear where they were placed) and includes `owner_name`, `due_time`, and `goes_out_time` in `step` when set. `list_my_playbook_steps` adds `owner_name` mode to list open steps owned by a typed owner name across running playbooks (returning `due_time`, `owner_name`, and `kind` in that mode).
- **`update_plan`:** adds `attach_content_id` and `replace_attached_content` (attach an existing document as a content step's output; detach by transitioning back to `Accepted`), plus `owner_name`, `due_time`, and `goes_out_time`.
- **Cycle step link rules (`update_plan`, `update_playbook`):** `update_plan` validates `builds_on_plan_ids` and `reference_document_ids` plan UUIDs against earlier steps in the same cycle (`InputError` for self, later, out-of-cycle, or unknown IDs). On `update_playbook`, an `id`-matched item that omits `builds_on` drops links to removed steps and rejects moving a step ahead of a step it still builds on unless `builds_on` is sent.
- **`create_content`:** saving your own text with `content` no longer echoes the markdown body back in the response; it returns `content_id`, `title`, `link_url`, and a short confirmation message (use `get_content` to read it back).
- **Grounding (`check_content_grounding`, `get_grounding_result`):** adds `conflict_check` (`{ available, reason, confirmed_items, unconfirmed_items, message }`) for the content's creator when conflicts could not be checked or were only partly checked (`no_company_overview`, `no_confirmed_sources`, `items_unconfirmed`), and clarifies that MCP grounding refuses documents built from `Only me` / private sources (with an in-app link for the owner) while shared re-checks preserve dismissed findings whose claim and warning evidence are unchanged.
- **Document creation role gate (`create_content`, `produce_plan`, `generate_cycle_content`):** creating documents now requires an Admin or Creator role (`"Only Admins and Creators can create documents."`).
- **`trigger_registered_webhook`:** missing or empty `webhook_id` now returns `"Missing param: webhook_id. Call list_user_webhooks first, then pass its id as webhook_id."` before webhook lookup.
- Tool surface: 79 tools served at `mcp.marcora.ai` (2 added: 39 read-only, 40 non-read-only).

## 2026-11-18 (call instructions, playbook steps & variables, cycle edits, complete_playbook_step overwrite disclosure, add_context plain-fact wording)

### Skill → v0.8.3 · plugin → v1.3.2

### Added

- **Call instructions (`list_call_instructions`, `add_call_instruction`, `update_call_instruction`, `remove_call_instruction`):** manage the user's standing call instructions — the saved `guidance` (steers what Marcora suggests from calls) and `word_fix` (`find` and `replace` for recurring transcription errors) rules they also edit in Settings. Instructions apply to all of the user's calls by default (`scope: "default"`) or to one automatic call import (`automatic_call_import_id`, listed in `list_call_instructions` `automatic_call_imports`). Changes apply to calls processed from now on; already-imported calls are unchanged.
- **`update_playbook_cycle`:** rename a playbook cycle and/or change its topic (`name`, `topic`). Step edits (title, prompt, due date, assignee, dismiss) stay on `update_plan`, and the cycle tool descriptions now say so.
- **`reopen_playbook_step`:** uncheck a completed checklist step (back to `Accepted`, result cleared). Other step kinds are refused.

### Changed

- **`create_playbook` / `update_playbook` / `get_playbook` / `create_playbook_from_plans`:** items declare a step: `kind` (`content`, `checklist`, `action`), `optional`, `owner_user_id`, `reviewer`, `goes_out_offset_days` and, for action steps, `action` (the Slack, Asana and Gmail actions are listed in the tool text); playbooks declare `anchor_label`, `default_project_id` and `variables` (`{Name}` placeholders). `get_playbook` and the write tools return the same fields.
- **`update_playbook` no longer resets steps:** declare the item `id` and send every kept item back with it; a step field sent changes only that field. A list with no current ids that would reset checklist or action steps or step settings is refused and nothing is written; to rewrite steps on purpose, send `kind` on every item.
- **`instantiate_playbook`:** `variables` (values for the playbook's variables) and `skip_item_ids` (optional steps to leave out).
- **`complete_playbook_step`:** `destructiveHint` is now `true`, and the description states that calling it again on an already-Complete step with a newly supplied `result_url` or `note` overwrites the previously recorded one (omit them to leave the recorded result unchanged) and that only a checklist step can be undone, with `reopen_playbook_step`.
- **`add_context`:** description, input schema, and output schema lines reworded as plain facts (no change to arguments, types, or runtime behavior).
- Tool surface: 77 tools served at `mcp.marcora.ai` (6 added: 38 read-only, 39 non-read-only).

## 2026-11-17 (setup hold applies only while setup is running)

### Skill → v0.8.2

- **Accounts with no setup running are no longer held.** The first-call setup hold (pitfall E14) now applies only while a new account's website setup is actually running. A team added from inside an existing account, a setup that failed, and a setup that stalled now get normal tool answers instead of the earlier "importing your top web pages" refusal. A team whose setup really is running is still held up to 30 seconds per call, then gets the retry notice (retry the same call for up to 5 minutes in total). `docs/errors.md`, pitfall E14 and the skill's one-line summary are updated.

## 2026-11-16 (Marcora Collections, playbook cycles, readable errors)

### Skill → v0.8.1 · plugin → v1.3.1

### Added

- **Marcora Collections (`list_marcora_collections`, `add_marcora_collection`):** browse published Marcora Collections (curated reference collections) and add one to the user's library. When a user names a context collection by title that is not in `list_context_collections`, call `list_marcora_collections` (with `search` set to the title), then `add_marcora_collection` without asking, then use the returned `collection_id` with `get_relevant_context` (`collection_ids`) or `list_context_items` (`collection_id`). `add_marcora_collection` is idempotent and reports `already_in_library`.
- **Playbook cycles (`list_playbook_cycles`, `get_playbook_cycle`, `list_my_playbook_steps`, `complete_playbook_step`, `generate_cycle_content`, `get_cycle_generation`):** follow and drive a running playbook cycle (the instance `instantiate_playbook` creates). List cycles with progress, read one with its steps, list the steps assigned to you (soonest due first, `due_by` includes overdue), complete a step with a result link and note, and run "Generate all" for a cycle (uses Studio Credits, one generation per step; poll `get_cycle_generation`).

### Changed

- **`list_context_collections`** now includes the Marcora Collections in the user's library (`source: "marcora_collection"`, with `marcora_collection_id`) alongside the team's own (`source: "team"`). **`list_context_items`** accepts `collection_id`; `get_context_item` and `get_relevant_context` read items in active Marcora Collections.
- **`create_playbook` / `update_playbook` / `get_playbook`:** playbook items carry `builds_on` (0-based positions of earlier items a step builds on, so each step's generation draws on them). **`instantiate_playbook`** accepts `topic`, stored on the cycle as `context`. **`list_plans`** accepts `run_id` and each plan row carries `run_id`.
- **Errors:** actionable refusals (including malformed UUIDs) return `isError: true` with a readable message; a malformed request envelope returns `-32602 Invalid params` naming the field.
- Tool surface: 71 tools served at `mcp.marcora.ai` (8 added).

## Unreleased (skill restructured: short core + one reference file per workflow)

### Changed

- **The Marcora skill is now a short core plus reference files your AI client opens only when a task needs them.** `SKILL.md` keeps what every task needs (what Marcora is, the object model in brief, the four context layers, a table saying which workflow fits which job and which file to read first, and the rules every call follows) and drops from about 28,700 to about 4,900 tokens. Each workflow has its own file under `references/`, each under about 4,300 tokens.
- **Coverage is unchanged.** Every section of the previous `SKILL.md`, `references/workflows.md` and `references/pitfalls.md` (v0.7.36) moved verbatim under its original heading; only cross-references between files were reworded. The old `references/workflows.md` (long-tail recipes) and `references/pitfalls.md` were dissolved into the new files, and `references/workflows.md` now holds the Marcora workflows chapter.
- The skill's `description` (when it triggers) is unchanged. No tool, parameter or server behaviour changed.

### Skill → v0.8.0 · plugin → v1.3.0

## 2026-11-15 (async blueprint creation & draft finalization, multi-collection context items, creator-only workflow updates & runs, Creator/Admin role alignment, and MCP connection labels & rename)

### Skill → v0.7.36 · plugin → v1.2.27

- **Asynchronous blueprint creation and draft finalization (`create_blueprint`, `create_blueprint_draft`, `finalize_blueprint_draft`, `get_blueprint`, `get_generation_status`):**
  - `create_blueprint`, `create_blueprint_draft`, and `finalize_blueprint_draft` now run asynchronously in the background and return immediately with `status: "processing"`, `generation_id`, and start-time identifiers and links (`blueprint_uuid`, `name`, `link_url` on `create_blueprint` and `finalize_blueprint_draft`; `uuid`, `title`, `link_url` on `create_blueprint_draft`).
  - Poll `get_generation_status` with `generation_id` (or `get_blueprint` with `blueprint_uuid` for blueprint creation/finalization) until `status` is `"completed"` (or `"failed"`).
  - `get_generation_status` adds `flow_type: "blueprint_item"` (`create_blueprint` and `finalize_blueprint_draft`) and `flow_type: "blueprint_draft"` (`create_blueprint_draft`), returns top-level `error_message` when `status` is `"failed"`, and populates `content` with the completed blueprint or blueprint-draft fields.
  - `get_blueprint` adds optional `status` (`"processing"` or `"failed"`) and `error_message` fields while a blueprint is still processing or if processing failed.
  - All three blueprint creation tools are offered to Slack MCP clients again.
- **Multi-collection context items (`add_context`, `update_context`, `get_context_item`, `list_context_items`, `list_context_collections`, `get_relevant_context`):**
  - A context item can now belong to multiple shared team collections at once (`collection_ids`, `collections`, with `collection_id` set to the primary home collection).
  - **Placement rule:** a context item is either in the Reference Library (`collection_ids: []`, `collection_id: null`) or in one or more collections — never both. Private collections and call transcripts remain single-collection.
  - `add_context` accepts `collection_ids` (first ID becomes the primary collection; `[]` leaves the item in the Reference Library).
  - `update_context` accepts `collection_ids` (replaces the full list), `add_collection_id` (adds one collection), and `remove_collection_id` (removes one collection), and `collection_id` is now optional when collection membership is not changing.
  - `get_context_item`, `list_context_items`, and `get_relevant_context` (`sources[]`) return `collection_ids` (`integer[]`) and `collections` (`{ id, name }[]`) alongside primary `collection_id`.
  - `list_context_collections` `item_count` counts distinct context items across both primary and secondary memberships.
- **Creator-only workflow updates and manual runs (`update_workflow`, `run_workflow`):** only the workflow's creator (`created_by_user_id`) can update a workflow (`update_workflow`) or run it manually (`run_workflow`); anyone else receives an access-denied error.
- **Creator and Admin role alignment (`get_content`, `update_content`, `add_context`, `update_context`, `update_ci_finding_status`, `apply_grounding_fix`, `check_content_grounding`, `get_grounding_result`, `get_share_link_activity`, `list_share_link_activity`, `create_project`):**
  - Role checks across MCP content, context, grounding, Context Intelligence, and share-link tools admit Creators alongside Admins, and tool descriptions, schemas, and documentation use the canonical `Admin`, `Creator`, `Viewer`, and `Collaborator` role names (`create_project` `team` visibility includes team `Admins, Creators, and Viewers` as well as explicit project members).
- **MCP connection app labels and renaming (`Settings → Integrations → MCP`):** in the Marcora web app (`/integration-settings`), each connected MCP client shows which app connected (`Claude`, `ChatGPT`, `HubSpot`, `Cursor`, `Gong`, or `Other app`), and the connection owner can rename their connection (1–64 characters) via **Rename** → **Rename connection** → **Save name**.

## 2026-11-14 (Collaborator document privacy, blueprint draft finalization, and generation status access)

### Changed

- **Collaborator content visibility (`list_content`, `get_content`, `ask_content_assistant`):** Collaborators now see only documents in the projects they belong to (plus their own); documents outside their projects are omitted from `list_content` and return not found on `get_content` and `ask_content_assistant`.
- **`finalize_blueprint_draft` draft and access checks:** `finalize_blueprint_draft` finalizes drafts only and checks document access and active non-Viewer membership first (Creators included, Viewers refused). Calling it on another team's draft (which previously returned `"belongs to a different team"`), a non-draft document, an unreadable draft, or as a Viewer now returns not found.
- **`get_generation_status` team and document access:** a removed or disabled team member, and anyone polling someone else's generation run that has no document (or a Collaborator polling a run for a document outside their projects), now receives `"Generation not found"`.

## 2026-11-13 (grounding coverage & private-source errors, blueprint start links, list_content blueprint, add_context audience, revoked-reader consent, creator-seat integrations)

### Skill → v0.7.35 · plugin → v1.2.26

- **Grounding coverage and error precision (`check_content_grounding`, `get_grounding_result`, `apply_grounding_fix`, `get_ci_finding`):**
  - `coverage_reason` adds `reader_scope_narrower` (*"you can read fewer sources than the person who ran the check, so results may be incomplete for you; re-check to refresh"*).
  - `apply_grounding_fix` documents per-finding `"Finding not found."` in `errors[]` (unknown or unreadable `finding_id` is skipped while the remaining findings still run), plus the `isError: true` refusal `"Nothing was applied. This document has private source history..."` when a fix on a document with private source history would update a Reference Library context item (with the exact recovery step).
  - `check_content_grounding` documents the `isError: true` refusal `"This check cannot use the document’s private sources..."` when a document was built from Only me sources, including the owner link to check the document privately in Marcora.
  - 400 and 404 refusals on `apply_grounding_fix` and `get_ci_finding` return as readable `isError: true` tool results.
- **Community blueprint exchange IDs (`get_community_blueprint_details`, `import_community_blueprint`):** `blueprint_exchange_id` is required and must be the UUID in the `id` field of a `list_community_blueprints` item, not its `slug` (passing `slug` returns a readable `isError: true` error telling you to pass `id`).
- **`create_content` start-time draft ID and link on blueprint runs, plus `list_content` blueprint field:**
  - On the `instructions` + `blueprint_uuid` async path, `create_content` returns `generation_id` **plus** the draft's `content_id` and `link_url` at start (the draft saves itself when generation completes, and `link_url` opens it from then on; `multi_model` without a blueprint returns `generation_id` only).
  - `list_content` items include `blueprint: { blueprint_uuid, name } | null` (the blueprint the content was generated from, or `null` for freeform content or if the blueprint was deleted).
- **`add_context` returned `audience`:** every successful `add_context` save (ordinary items and calls) returns top-level `audience` (`"team"`, `"project_members"`, or `"only_me"`) showing who can actually see the saved item, whether or not `audience` was passed.
- **Private-source consent after access changes (`create_content`, `update_content`, `get_content`):** if a session read private material to which the user has since lost access (or that changed after the read), `create_content` and `update_content` return a confirmation token (`confirm_private_sources`) even when writing to a document that stays private (consent-only; nothing is shared). Calling `get_content` on a document derived from pending private sources records those sources as read in the session so a subsequent write cannot move that material into a wider document without confirmation.
- **Creator seat required for Connected Apps and Webhooks:** Connected Apps (`find_app`, `add_context` `import_from`) and Webhooks require a creator or admin seat on the workspace (*"Integrations are only available with a creator license. Please contact your admin to upgrade your role."*).
- **`get_current_user_info` Studio Credit output descriptions (`ai_credits_available`, `ai_credits_max`):** `ai_credits_available` clarifies that it reports Studio Credits the team can spend right now (`the current period's remaining allowance plus any unexpired granted credits`), and `ai_credits_max` clarifies that it reports the team's Studio Credit allowance for the current period (`Excludes granted credits, so ai_credits_available can exceed it`).

## 2026-11-13 (share-link activity)

### Added

- **New tool `get_share_link_activity`** (read-only): checks one share link by URL or token: whether it was opened, lifetime opens, recorded viewers, first and last open, and per viewer an approximate place, network and device and whether they came back, plus a paged open log. Viewers are anonymous numbers, never names. Opens recorded before Marcora kept open details are counted but have no viewer details: `opens_without_details` and `coverage_note` say so. Automated opens (email scanners, data centers) are shown separately and never counted. Checking never counts as an open.
- **New tool `list_share_link_activity`** (read-only): lists the active workspace's share links with their activity, filterable by `opened` / `not_opened` and by content title, with workspace counts and a 7-day summary.
- Both are for workspace admins and editors who can open the shared document, and return `tracking_locked: true` on plans without open tracking.

### Skill → v0.7.34 · plugin → v1.2.25

- Recipe D (share content) gains a follow-up step for checking a link's activity, and "Choosing between similar tools" gains a row for it, including the historical-coverage and anonymous-viewer caveats.

## 2026-11-12 (two-pass grounding, battle-card attribution, Studio Credit wording, setup hold)

### Skill → v0.7.33 · plugin → v1.2.24

- **Two-pass content grounding (`check_content_grounding`, `get_grounding_result`, `apply_grounding_fix`):**
  - **Pass 1 (built-from sources) vs. Pass 2 (other collections):** conflicts come only from what the document was built from (pass 1). Other accessible collections checked in pass 2 can support a claim or add a note (`bucket: "note"` when note-only; `summary.notes` count; `claims[].notes[]` with `kind: "other_collection_disagrees"`), never a conflict.
  - **Recorded research as a source:** recorded web research (`source: "web_research"`, `urls[]`) and connected-app records (`source: "connected_app"`, `app_sources[]`) used during generation appear alongside `context_item`, `project_brief` and `brand_foundation` in `claims[].refs[]`, `claims[].notes[].refs[]` and `corpus_items[]`, with `pass: 1 | 2` and collection/source identity metadata. Grounding itself never browses.
  - **Battle-card claim subject and conflict scope (`claim_subject`, `conflict_scope`):** each claim and finding reports `claim_subject` (`{ kind: "team" | "company" | "general" | "unknown", company_name, confidence }`). A claim about another named company is checked against material about that company. On conflicts, `conflict_scope` is `"team_facts"` or `"company_material"`. A company conflict's fix revises the document, never your facts, and a company gap offers no add-to-library (`add_to_library_eligible: false`; the backend refuses it).
  - **New `coverage_reason` values:** `source_access_changed`, `source_content_changed`, `support_lookup_incomplete`. The existing `library_token_budget` value (and the matching `excluded_items` reason) is now documented too.
  - **Errors documented precisely:** `get_grounding_result` returns `Not a valid UUID` (400) for a malformed `scan_id`/`content_id` and a 403 for a collaborator; `check_content_grounding` needs an editor or admin role (403 otherwise). `get_relevant_context` `sources[]` now lists `audience`.
- **Studio Credit estimate and admission wording:** grounding and the Context Intelligence health audit (`trigger_health_audit_scan`) use team Studio Credits. Marcora estimates the cost first and won't start a run the team's balance can't cover. `get_team_info` credit fields (`ai_credits_available`, `ai_credits_max`) describe the team's current balance and allowance rather than a billing-period limit. Teams still on a legacy plan keep that plan's existing eligibility rules.
- **First-call setup hold (pitfall E14):** while a new account's website setup is actively running, the server holds a tool call for up to 30 seconds and answers it normally if setup finishes. If setup is still running afterwards, the reply says to wait about a minute and make the same call again; agents retry on their own without asking the user.
- The companion skill (`Workflow 6`, `Recipe I`, pitfalls E14 and E16) and `docs/tools.md` carry all of the above.

## 2026-11-09 (community blueprints index, Google Meet & Wispr Flow call imports, team-save rule, grounding errors)

### Skill → v0.7.31 · plugin → v1.2.23

- **Google Meet and Wispr Flow call imports (Beta):** `add_context` `import_from` adds Google Meet (`googlemeet`) and Wispr Flow (`wispr_flow_mcp`), both Beta. Documents provider IDs (`conferenceRecords/{id}` bare ID or `doc:{document_id}` for Meet; recorded meeting IDs from search for Wispr), same-user connection requirements, recent and saved Meet transcript limits, and Wispr recorded-meeting search limits.
- **`list_community_blueprints` is now a compact, paged index:** returns `community_blueprints` (`id`, `slug`, `name`, `category`, `is_featured`), `total`, and `next_offset`, with optional `category`, `limit` (default 150, max 300), and `offset` inputs. Summary, contributor details, input instructions, and full sample content are fetched on demand with `get_community_blueprint_details(blueprint_exchange_id)`.
- **`add_context` team-audience rule and readable input refusals:** pass `audience: "team"` on ordinary context items (`content`, `import_url`, `connected_webpage_url`) whenever the user asks to save for the team, even with a `collection_id` or `project_id`. If the target collection or project is private, the call is refused with a readable tool error (`isError: true`) and nothing is saved. Input, placement, and webpage/provider import refusals also return readable tool errors (`isError: true`).
- **Grounding and call-search error messages:** `get_grounding_result` returns `"Grounding result not found."` (tool error) when no accessible scan or document result exists for that `scan_id` or `content_id` in the team. `check_content_grounding` returns readable tool errors when a `content_id` cannot be opened in the team or when a shared document relies on private sources that have not been shared. `get_relevant_context` `calls.companies` matches the whole company name ignoring case and spaces and refuses empty or non-text values.

## 2026-11-04 (calls)

### Skill → v0.7.30 · plugin → v1.2.22

- **New tool `find_app`** (read-only): looks up the apps Marcora offers to connect, by name or by what they do, and reports your own connection state, whether the app can bring in calls, and a link to connect it.
- **`add_context` has a fourth way to add: `import_from`.** Pass `{ toolkit, call_ids }` (`fathom`, `gong` or `fireflies`, 1 to 10 call ids) and Marcora fetches the transcripts through your own connection. The result lists each call as imported, duplicate, not ready or failed, and offers a link to set up automatic import. Transcript text is never returned.
- **`get_relevant_context` has a new optional `calls` input** to search your team's calls by date, kind and company. A Team call filed in a private project or private collection is treated like an Only me call: its source carries `audience: "only_me"`.
- **Grounding results:** a supported claim that rests only on calls carries `support_only_calls`, so you can tell the user it rests on conversations rather than a written source.
- The skill covers all four.

## 2026-11-04 (repository housekeeping)

### Plugin → v1.2.21

- Repository housekeeping: a folder unrelated to the plugin was removed from `main`. The plugin, skill and server did not change.

## 2026-11-03 (plugin README: no credential example)

### Plugin → v1.2.20

- The plugin README no longer shows a command that passes an API token in an `Authorization` header. One sentence now points non-interactive and CI users to the authentication docs.
- The README's sign-in paragraph no longer names where Claude Code stores the token. The skill and tool definitions did not change.

## 2026-11-03 (MIT licence, listing wording)

### Skill -> v0.7.29 · plugin -> v1.2.19

- The documentation, skill, and metadata are now licensed under the MIT License (previously CC BY 4.0). The MCP server implementation remains proprietary and is not covered; the README says so.
- The README description and opening paragraph now use Marcora's current product description, and note the former MarketCore name. Tool definitions did not change.

## 2026-11-03 (skills CLI install)

### Skill → v0.7.28 · plugin → v1.2.18

- The skill's `description` frontmatter is now quoted. A strict YAML parser rejected the unquoted version (it contains `: `), so `npx skills add` skipped the skill. Claude Code was unaffected. The skill text is unchanged.
- The README documents `npx skills add ccromp/marcora-mcp` and no longer links the retired Smithery listing. Tool definitions did not change.

## 2026-11-02 (limit refusals: relay as written)

### Skill → v0.7.27 · plugin → v1.2.17

- The pitfalls list no longer quotes the retired "You have reached your active project limit." message or tells the agent to suggest an upgrade. For any plan-limit or Studio Credits refusal it now says to relay Marcora's message as written: the message states the limit or shortfall and what the user can do. Tool definitions did not change.

## 2026-10-29 (get_generation_status reports the requested run's reply)

### Skill → v0.7.25 · plugin → v1.2.15

- `get_generation_status` on a Content Assistant run returns the assistant reply **that run produced** in `assistant_summary`, and `document_updated` says whether that run's turn changed the document, rather than describing the document's most recent assistant turn. `assistant_summary` is `null` if the run wrote no reply or it predates run tracking, and a reply built on sources the caller can't open still comes back as "This reply used sources you can't open". `content`/`current_content` remain the document's live current state. The skill's `ask_content_assistant` note and `docs/tools.md` are updated to match. Tool definitions did not change.

## 2026-10-29 (update_context keeps the project; list_context_collections includes empty collections)

### Changed

- **`update_context` keeps the item's project when `project_id` is omitted.** Project and collection are independent, so moving an item into a collection (`collection_id` only) no longer takes it out of its project. Pass a project ID to move it to a different project, or `null` to take it out of its project deliberately. Before, an omitted `project_id` wrote `null` and silently detached the item, so a client had to read `get_context_item` and echo the project back on every call. `collection_id` is still required. `refresh_webpage` is unchanged. The input schema is unchanged; the `project_id` and tool descriptions changed.
- **`list_context_collections` includes empty collections.** A collection with no items is listed with `item_count` 0, so a collection created a moment ago is visible before it holds anything. Before, empty collections were left out.

### Skill → v0.7.24 · plugin → v1.2.14

- The `update_context` row in the decision table no longer tells the agent to echo `project_id` back on every call.

## 2026-10-27 (assistant reply visibility in get_generation_status)

### Skill → v0.7.23 · plugin → v1.2.13

- The `ask_content_assistant` note now says `assistant_summary` is the latest reply the caller is allowed to see, and that a reply built on sources the caller can't open comes back as "This reply used sources you can't open". Tool definitions did not change.

## 2026-10-25 (add_context at the plan limit)

### Changed

- **`add_context` at the context-item limit.** When the team's plan limits context items and it is full, a call that would create an item (`content`, `import_url` or a new web page) returns an error stating the limit; deleting an item makes room. Re-adding a `connected_webpage_url` the team already tracks still refreshes it, so a full library can keep its tracked pages current. A processing `import_url` counts in the reply but does not reserve the slot: if another add fills it, the import is refused when it finishes and adds nothing. Tool definitions did not change.

### Skill → v0.7.22 · plugin → v1.2.12

- Plan capacity paragraph in the Context workflow carries the at-limit behaviour.

## 2026-10-24 (generation timings, add_context import wait)

### Changed

- **`add_context` waits for a web-page import.** `import_url` and `connected_webpage_url` now wait up to about 25 seconds. A page that loads in that time returns `import_status: "ready"`. A page that can't be read returns an error and nothing is added. Past 25 seconds the result is `import_status: "processing"`, as before; poll `get_context_item`. Tool definitions did not change.
- **Generation timings.** `create_content` with `instructions` and no blueprint is Quick: about 45 seconds to 3½ minutes. Multi-model and blueprint generation take 3–5 minutes. `produce_plan` takes 1–5 minutes.
- **Workflows wording.** The Workflows intro and the run-history `runner_session_id` row no longer name the underlying runner.

### Skill → v0.7.21 · plugin → v1.2.11

- Content glossary entry, the generation plan step, the pitfalls note and the `produce_plan` entry carry the new timings; the Context workflow documents the import wait.

## 2026-10-24 (the AI client writes new content by default)

### Changed

- **New content is written by your AI client, then saved.** When you ask an assistant to write something grounded in your brand and save it in Marcora, it now calls `get_relevant_context` with `include_brand_foundation: true`, writes the piece itself, and saves it with `create_content` `content` (starting with `# <Title>`). Before, assistants often sent a one-line prompt to Marcora's own writer, which skipped that step.
- **Marcora's own writer (`create_content` with `instructions`) is for three cases:** you ask Marcora to write it, a blueprint is used, or a plan is being fulfilled. Descriptions of `create_content`, `get_relevant_context` and `get_brand_foundation`, the server instructions and `learn_marcora_tools` say so. Assistants no longer look up blueprints on every request.
- No tool names, inputs, outputs or annotations changed.

### Skill → v0.7.20 · plugin → v1.2.10

- Workflow 1, the "pre-fetch" pitfall, the routing rows and the Content glossary entry follow the new default.

## 2026-10-24 (search wording, add_context capacity)

### Changed

- **`list_context_items`, `list_content` and `get_context_item` describe their real roles.** The two list tools browse and filter; their optional `search` re-orders the whole list by similarity and cuts nothing. `get_context_item` opens one item by ID. The "rank, merge and take the top matches" instruction is gone.
- **`get_relevant_context` describes its ranking.** Passages are scored on their own and against their whole document, the scores are blended, and weak matches are dropped.
- **`add_context` reports plan capacity.** When the team's plan limits context items, the result carries `capacity` with `used`, `limit` and `remaining`. It is absent on a plan with no limit.
- **The plan-limit error is neutral.** It states the limit and that deleting an item makes room (for projects, archiving also does, since the limit counts active projects).

### Skill → v0.7.19 · plugin → v1.2.9

- Context section and decision table: discovery guidance matches the tool descriptions above.

## 2026-10-23 (generation modes)

### Added

- **`create_content` and `produce_plan` take a generation mode.** `generation_mode` is `quick` (one model) or `multi_model` (two drafts and a synthesis). When omitted, content with a blueprint runs Multi-model and content without one runs Quick. For Quick only, `ai_provider` (which model family writes the document; allowed values are in the tool's input schema) and `use_extended_thinking` (default `true`) choose the model family and whether it reasons at length; both are ignored with Multi-model. `create_content` with `generation_mode: "multi_model"` and no blueprint is asynchronous: poll `get_generation_status`.
- **`get_generation_status` returns `generation_mode`** (when known), and `flow_type` can now be `document` (generated without a blueprint) alongside `blueprint` and `ai_assistant`.

### Changed

- **Studio Credits needed to start:** 1 for Quick, 5 for Multi-model. Charged at completion at the model's cost (typically Quick 1–2, Multi-model 6–7). Otherwise the call fails with `insufficient_credits` (402) and nothing is generated.
- `create_blueprint_draft` and `create_project` descriptions now state when they use Studio Credits.

## 2026-10-23 (credit errors, plan produced-content shape)

### Changed

- **Running out of Studio Credits now returns a readable tool error** (`isError: true`) on the ten credit-spending tools, stating what the action needs, what the team has, and an upgrade link. It was a generic internal error with no explanation. See [Errors & Troubleshooting](./errors.md).
- **`get_plan` / `list_plans` `_produced_content` is now `{content_id, name, stage, visibility}`.** It uses `content_id` and no longer returns `deliverable_id` or `content_type`. Tool definitions did not change. Use `content_id` with `get_content` for the full item.

## 2026-10-14 (setup-underway notice is now an error result)

### Changed

- **The "account setup is still underway" notice is now returned as a tool error (`isError: true`).** It was a plain success result. Because every Marcora tool declares an output schema, the official MCP SDKs (TypeScript and Python) rejected that success result with "Tool X has an output schema but did not return structured content", so SDK-based clients never saw the message. The text, HTTP status and headers are unchanged; only the `isError` flag is new. Clients should treat it as a transient, retryable notice, not a failure of the tool. See [Errors & Troubleshooting → Account Setup](./errors.md#account-setup).

### Skill → v0.7.18, plugin → v1.2.8

- Pitfall E14 now says the notice arrives flagged as an error and that this does not mean the tool is broken.

## 2026-10-13 (add_context URL wording)

### Changed

- **`add_context` no longer says the import URL is discarded.** The URL given to `import_url` is stored with the item as its source. The item is still a static snapshot that cannot be refreshed; use `connected_webpage_url` for a page that should stay current. Descriptions, the `import_url` parameter text and the usage guide now say so.

### Skill → v0.7.17 · plugin → v1.2.7

- Context section and tools reference: `add_context` `import_url` wording.

## 2026-10-13 (tool wording and annotations)

### Changed

- **`add_context` is marked destructive.** Adding a URL that is already tracked (`connected_webpage_url`) updates that item in place and overwrites its stored content with the fresh fetch. The description now says so and no longer compares the extraction with other tools.
- **Workflow tools describe `allowed_tools` accurately.** It is the list of tools the runner agent is instructed to use. `create_workflow` no longer mentions trigger bindings it cannot create, and `run_workflow` says what a run does.
- **`get_workflow`** opens by saying what it returns.
- **In ChatGPT**, the six workflow tools are not offered, and the three Context Intelligence tools appear as `list_context_intelligence_findings`, `get_context_intelligence_finding` and `update_context_intelligence_finding_status`. Everywhere else the names are unchanged.

### Skill → v0.7.15 · plugin → v1.2.5

- Context section: `add_context` overwrite note. Workflow section: `allowed_tools` wording and the ChatGPT note.

## 2026-11-01 (Only me material, ChatGPT-friendly replies, "being built" reads)

### Added

- **Only me material is fenced on writes.** An item marked `audience: "only_me"` is private to its owner. If a session read one, `create_content` saves the document as private (restricted to its owner), and `update_content` returns a confirmation token instead of writing `content` or `name_override` into a team-visible document. Ask the user; only if they agree, repeat the same call with the new optional `confirm_private_sources` parameter (on both tools) set to that token. The token releases only the items it names, for that document and that one write, and expires in 5 minutes.
- **`message_for_user` on an empty workspace.** `get_brand_foundation` and `get_relevant_context` now also carry plain text written to the user (alongside `workspace_status: "empty"` and `next_step`) that says the workspace is empty and offers to set it up. Pass it on as it is; it is an offer and nothing is saved without the user's OK.
- **`brand_foundation_build` on `add_context`.** A `connected_webpage_url` add that queued a build of the team's blank Brand Foundation sections returns `brand_foundation_build: {status: "queued", message}`. Absent otherwise.
- **`brand_foundation_build` on reads.** While that build is in flight, `get_brand_foundation` and `get_relevant_context` return `brand_foundation_build: {status, message}` (`status` is `queued` or `building`) when a Brand Foundation section is still blank: the sections are being built, not empty, so don't offer to draft them meanwhile. Optional; absent when no build is running.

### Skill → v0.7.26 · plugin → v1.2.16

- New pitfall (E17 in the references, one line in the skill): ask the user before Only me material goes into a team-visible document, then retry with `confirm_private_sources`.

### Changed

- All fields above are optional additions to existing outputs. No tool name, existing parameter or existing field changed.

## 2026-10-13 (v1.1: tool metadata, `learn_marcora_tools`, plan-tool fix)

### Added

- **`learn_marcora_tools`** returns Marcora's guide to its own tools, one topic at a time: the object model, which tool fits which request, the order tools chain in, and the mistakes to avoid. It carries the same guidance as the companion skill, for AI assistants that don't have the skill installed. Read-only, no workspace data, no credits. The server instructions now point skill-less clients to it before multi-step Marcora work.
- **Empty-workspace reply on `get_brand_foundation` and `get_relevant_context`.** When the team has no Brand Foundation and nothing in its reference library yet, both return `workspace_status: "empty"` and a `next_step` string first, telling the assistant to say so and offer to set the workspace up (their website via `add_context`, or a drafted Company Overview and Brand Voice via `update_brand_foundation`), saving nothing without the user's OK. Both fields are absent for any workspace with content, and both are declared in the tools' output schemas.
- **Two tools load up front in Claude Code.** `get_relevant_context` and `get_brand_foundation` are marked to load at the start of a session, so Claude Code doesn't defer them behind tool search.

### Changed

- **Front-loaded tool descriptions.** Claude Code cuts every tool description at 2,048 characters, and 16 brand-server descriptions ran past it. Each now opens with what the tool does, when to use it rather than its neighbours, and the must-know rules, with the rest of the contract after that. Same contract, re-ordered: no tool name, input schema, annotation or behaviour changed.
- **Clearer routing between writing in the chat and saving to Marcora.** `get_relevant_context` is the tool for drafts written in the chat and for questions about the user's own company; `create_content` writes **and saves** a new document in the workspace, so it is for when the user asks Marcora to create or save content. These docs carry the same routing text.

### Fixed

- **`update_plan` and `create_plan` descriptions now match what the server does.** On `update_plan`, an empty array `[]` for `reference_document_ids`, `context_collection_ids` or `targeting_dimension_ids` is **ignored** (a non-empty array still replaces the set), and `null` clears only `blueprint_id` and `due_date`: it is ignored for `project_id` and `category_id`. On `create_plan`, `user_added` plans start in **Suggested**, not Accepted. The server's behaviour did not change; the descriptions and these docs previously said otherwise.

### Skill → v0.7.14 · plugin → v1.2.4

- Plan section: the starting stage by `source` and `update_plan`'s array and `null` rules, corrected as above.
- Run-summary wording: "the summary IS the output".

## 2026-10-11 (Studio Credits wording)

### Changed

- **"AI credits" is now "Studio Credits" in these docs and the skill**, matching the tool, field and error text the server already returns. **No field or parameter name changed:** `ai_credits_available` and `ai_credits_max` keep their exact names and meanings, so no integration needs updating.
- **The Context Intelligence health audit is documented as requiring the Command plan**, matching the tool description and the eligibility message the API returns. The previous text said "Business or Command plan". Wording only: **eligibility is unchanged**.

### Skill → v0.7.13 · plugin → v1.2.3

- `produce_plan`'s cost warning now reads "Consumes Studio Credits".

## 2026-10-11 (`update_context` — honest `project_id` / `collection_id` contract)

### Changed

- **`update_context` now lists `collection_id` in the input schema's `required` array.** The served schema is `["context_item_id", "collection_id"]`. The server has always rejected a missing `collection_id` with `Missing param: collection_id`; the published schema was simply looser than the server. No behaviour change — the schema now matches what the tool already did.
- **`project_id` is documented as destructive-on-omission, and is deliberately NOT in `required`.** There is no "leave unchanged" option for this field: omitting the key does exactly what passing `null` does — it writes `NULL` and **detaches** the item from its project, while the call still returns 200 so nothing warns you. To keep an item in its project, read the current value with `get_context_item` and pass it back on every call. The tool description and the `project_id` property description now agree on this; previously the top-level text called the field "REQUIRED" while the property text described the detach, and only the second was true.

### Fixed

- **The `refresh_webpage` documentation was wrong about `collection_id` / `project_id`.** It previously said you must still pass both on a refresh. That branch re-pulls the page and **reads neither field** — `collection_id` is not required there, and a refresh never moves an item between projects or collections.

## 2026-10-07 (tool results: less internal metadata)

### Changed

- **`get_relevant_context` no longer returns the `retrieval` object.** It only echoed your own inputs plus internal metadata. Count chunks with `context_rag_ids`.
- **`get_relevant_context` `sources[].last_updated` is now a date** (`YYYY-MM-DD`, or `null`) instead of a Unix-ms timestamp.
- **`create_content` no longer returns the integer `id` or `created_at`.** Use `content_id`, which every other tool takes.
- **`add_context` no longer returns `created_at`.**

### Docs

- `docs/tools.md`: the three output tables match. (Documented 2026-10-13.)

## 2026-10-07 (chat-only Content Assistant runs, rejoin invites, grounding coverage wording)

### Changed

- **`ask_content_assistant`: a `chat_only_mode: true` run no longer holds the document**, so people can keep editing it in the app while the assistant replies. A run that may edit the document still holds it until it finishes or fails, and a second call on the same document is still refused while any run is in progress. `get_generation_status` reports chat-only runs with `flow_type: ai_assistant`, as before. The tool description says so.
- **`invite_user`: an existing user with no active team (e.g. a removed teammate) gets the sign-up link**, returned in `invite_link`, to rejoin with their existing password, instead of a login link they could not use. `existing_user` is still `true` for them, and `message` says they are rejoining. Existing users who still belong to an active team get the login link as before. The tool description says so.
- **`coverage_complete` (`check_content_grounding`, `get_grounding_result`): `true` no longer claims the whole library was read.** `false` still means some context items were not read. `excluded_items` lists any item the check left out, and it can be present when `coverage_complete` is `true`, so check both.

### Docs

- `docs/tools.md`: the `ask_content_assistant` one-run rule, the `invite_user` intro plus `invite_link` and `existing_user`, and the `coverage_complete` envelope row and Coverage section. `docs/errors.md`: "Marcora is already updating this document." cause.

### Skill → v0.7.12 · plugin → v1.2.2

- The `ask_content_assistant` note says a chat-only run doesn't hold the document.

## 2026-10-07 (triggering follows the user's request)

### Changed

- **The server's `instructions` no longer tell clients to use Marcora unprompted.** They now say which tool fits which request, and that `create_content` has Marcora write and save the piece while a draft in the chat is written by the client. One text for every client.

### Skill → v0.7.11 · plugin → v1.2.1

- The skill description triggers on Marcora, its objects and `marcora.ai` links. It no longer claims requests that don't involve Marcora, and generic workflow cues ("recurring", "automate this") now count only for Marcora workflows.

## 2026-10-06 (grounding coverage)

### Changed

- **`check_content_grounding` and `get_grounding_result` report coverage.** New fields: `coverage_complete`, `coverage_reason` (`library_catch_up` or `library_extraction_failed`, else `null`) and, when the check skipped context items being edited during it, `excluded_items` (`id`, `reason: sync_lock`, `source`). An item's name is shown only to the person who ran the check.
- Check `coverage_complete` and `excluded_items` before treating a gap as unsupported.

### Docs

- `docs/tools.md`: the result envelope lists the new fields, plus a Coverage section.

### Skill → v0.7.10

- The grounding workflow, Recipe I and a new pitfall (E16) check coverage before calling a gap unsupported.

## 2026-09-30 (apply_grounding_fix: one run per document)

### Changed

- **`apply_grounding_fix` groups findings by document.** Findings whose fixes land in the same document (the same context item, or the same content document when `context_item_id` is null) are applied together in one run, so their jobs share a `generation_id`. Poll that `generation_id` once; its `document_updated` covers all of them. Brand Foundation findings are not grouped.
- **New per-finding error: "Marcora is already updating this document."** It comes back in `errors[]` when another run holds the document. Wait for that run to finish, then retry those findings.
- **`get_generation_status`** lists `apply_grounding_fix` as a source of `generation_id`s: poll each distinct one once.

### Docs

- `docs/tools.md` and `docs/errors.md` cover the grouping, the poll-once guidance and the error.

### Skill → v0.7.9

- The grounding workflow and Recipe I poll each distinct `generation_id` once, and name it as a UUID.
- Error runbook covers "Marcora is already updating this document." from `apply_grounding_fix`.

## 2026-09-29 (skill 0.7.8)

### Skill → v0.7.8

- The tool-choice table row for `ask_content_assistant` also says one run per document at a time: wait for a terminal status before the next request, or combine requests into one `prompt`.

## 2026-09-29 (one Content Assistant run per document)

### Changed

- **`ask_content_assistant` documents that a document takes one run at a time.** While a Content Assistant run is in progress, Marcora holds the document: nobody can edit it in the app, and a second `ask_content_assistant` call on the same document fails with "Marcora is already updating this document." The document is handed back when the run finishes or fails. Wait for the run to finish (`get_generation_status` reaches a terminal status) and retry, or combine requests into one `prompt`.

### Docs

- `docs/tools.md` and `docs/errors.md` cover the one-run-per-document rule and the new error.

### Skill → v0.7.7

- The `ask_content_assistant` guidance says one run per document at a time: wait for a terminal status before the next request, or combine requests.
- Error runbook covers "Marcora is already updating this document."

## 2026-09-24 (project briefs)

### Added

- **`get_relevant_context` returns the project's brief.** With a `project_id`, the response now carries a top-level `project_brief` block as its first key (`content_id`, `name`, `word_count`, `content_intro`, `truncated`, `read_first`) — the same block `get_project` returns. It is absent when the project has no brief.
- **New `get_relevant_context` input `include_project_brief`** (boolean, default `true`). Leave it on for the first call for a project in a conversation; set it `false` on later calls for the same project so the brief isn't re-sent. Ignored without `project_id`.
- **`get_project` returns a readable brief.** `project_brief` gains `word_count`, `content_intro` (the full body up to 600 words, otherwise the opening 400), `truncated` and `read_first`. Each `documents` entry gains `is_project_brief`, and the brief sorts first.

### Changed

- `get_project`, `get_relevant_context`, `get_content` and `update_project` now tell the agent to read a project's brief before drafting, revising, assessing or critiquing work in that project, and how: `get_content` with the brief's `content_id` when `truncated` is `true`.
- `get_relevant_context` documents its two project-access errors: `Project not found` and `You are not a member of project <id>`. Neither returns context or a brief.

### Docs

- `docs/tools.md` now lists `sources[].content_category` and `sources[].is_stale` on `get_relevant_context`, which were already returned but undocumented.
- `docs/errors.md` covers the two project-access errors.

### Skill → v0.7.6

- New section, "Working inside a project — read the brief first": where the brief comes from (`get_project`, or the first `get_relevant_context` call for a project), reading the full body when `truncated`, and passing `include_project_brief: false` once you have it.
- `get_content` is always warranted for a truncated project brief; the brief is read before it is rewritten or replaced.
- Error runbook covers `Project not found` and `You are not a member of project <id>`.
- New pitfall E2b: the brief never appears among relevancy chunks.

## 2026-09-19 (workflow status and schedules)

### Changed

- **A workflow is now Active or Inactive, and its schedule is On or Paused.** The workflow status `draft` is now `inactive`; `update_workflow` and `list_workflows` take `active`, `inactive` or `archived`, and any other status is refused without saving (a legacy `draft` is still accepted and stored as `inactive`). An Inactive workflow never runs, by any route. Setting a workflow Inactive, or archiving it, keeps its schedule.
- **Scheduled runs need both switches:** the workflow Active and the schedule On. New workflows are saved Inactive and every schedule is saved Paused; the user turns a schedule On in the Marcora app with **Resume schedule**.
- **`create_workflow`, `update_workflow` and `get_workflow` now say what will run.** `create_workflow` always returns `next_step`; `update_workflow` returns it when the call sets the workflow Active or Inactive; `get_workflow` returns `run_state`. Each also returns a `schedule` read-back with a plain-language `summary` when the workflow has a schedule.
- **Weekly schedules take several days.** `schedule_config.days_of_week` accepts 1–7 days, so "Monday, Wednesday and Friday" is one schedule.
- **`create_content` titles come from the first heading.** There is no title parameter: start `content` with `# <Title>`, or state the title in `instructions`.
- **Every tool that returns a `link_url` now asks the client to copy it exactly.**

### Fixed

- `docs/tools.md` said `update_workflow` rejects `schedule_config` with an error. It is silently ignored and the call still succeeds.

### Skill → v0.7.5

- The Workflows chapter teaches the two-switch model: Active / Inactive for the workflow, On / Paused for the schedule, never mixed, and always stated together. It follows the tools' `next_step` / `run_state`, allows setting a workflow Active when the user asks, and says when that starts scheduled runs.
- Kept from the previous draft of this guidance: one multi-day schedule via `days_of_week`, document titles from the first heading, and `link_url` copied exactly.
- New pitfall E15: telling the user a workflow is running when its schedule is Paused.
- Clarified how a workflow's final message sets the run's status, and removed implementation details that don't help when using the tools.
- `create_project` brief guidance now names the tool's actual parameters, `project_brief_instructions` and `project_brief_content`.
- `list_plans` filters that are accepted but not yet applied are listed as current limitations.

## 2026-08-03 (Claude connection instructions)

### Fixed

- **Connecting in Claude now starts from Anthropic's connector directory**, where Marcora has been listed since 2026-07-29 — there is no URL or token to paste. The old instructions sent people to `claude.ai/settings/connectors`, which has moved to **Customize → Connectors**, and told them to enable Marcora from the composer, which is not a step a directory connector needs: it is already switched on in every new conversation.
- **Documented the per-tool permission prompt**, which was missing entirely. The first time Claude reaches for each Marcora tool it stops on *"Claude wants to use … from Marcora"* with **Always allow** / **Deny**, and nothing reaches the MCP server until that click. Users who completed OAuth and then saw no tool calls were almost certainly stopped here.

Adding Marcora by URL is unchanged and still documented — it remains the route for a Team or Enterprise workspace, and the MCP Server URL and token instructions are still correct for ChatGPT, Claude Code, Cursor, and VS Code. Documentation only; no tool, schema, or behaviour change.

## 2026-07-26 (wording)

### Changed

- **The `import_url` / `content_url` examples no longer name a specific integration vendor.** The "where a presigned link might come from" example now reads "a Google Doc, or a connected-app sandbox". Wording only — no behaviour, parameter, or schema change.

### Skill → v0.7.3

- Same wording change in the `import_url` guidance. Content-only release.

## 2026-07-26 (doc accuracy)

### Fixed

- **Release tag convention corrected in the README.** It said releases are tagged `skill-vX.Y.Z`; the actual convention has been `marcora-vX.Y.Z` since v0.2.3, so anyone following it was looking for a tag format that no longer exists. The README now also notes that the skill's own `metadata.version` moves independently of the release tag.

## 2026-07-25 (agent name: Cora → Marcora)

### Changed

- **The agent is called Marcora.** The retired pre-rebrand name has been removed from every user-visible string in this repo's docs and companion skill — most visibly the `set_active_team` warning, which now reads "app tabs, Marcora agent sessions, other clients". No behavior change and **no tool, field, or enum was renamed**: `cora_requested` / `cora_proactive` sources and the `cora_session_id` / `cora_message_snippet` metadata keys are unchanged stable identifiers and will stay as they are.

### Skill → v0.7.2

- Agent-name wording only, in the `set_active_team` decision-table row. Content-only release — `version: "latest"` picks it up on the Marcora agent's next session; no agent change needed.

## 2026-07-25 (new-account setup hold documented)

### Documented

- **A brand-new account holds tool calls until its setup finishes.** For up to 72 hours after an account is created, and only until Marcora has finished building its context, every `tools/call` returns "Your Marcora account setup is still underway…" as a *successful result* rather than running the tool. `initialize` and `tools/list` are unaffected, so the connection looks healthy throughout. This shipped with MCP-first signup; it was previously undocumented. See [Errors & Troubleshooting → Account Setup](./errors.md#account-setup).

## 2026-07-22 (content/document language normalization)

### Changed

- **Tool descriptions and schemas normalized to content/document terminology.** Wording across `ask_content_assistant`, `get_generation_status`, `update_content`, `update_context`, and `produce_plan` now refers uniformly to a "content document". This is a wording change on the served surface, not a behavior change.
- **`produce_plan` output `path` values are now `blueprint` and `freeform`.** The two async paths are unchanged — generated from a blueprint vs. no blueprint; the legacy value names were retired in favor of these. Poll `get_generation_status` exactly as before.

### Fixed

- **`get_generation_status` no longer returns a storage-specific `document_type` field** on the Content Assistant flow. It has been removed from both the response and the output schema. Read `document_updated` to tell whether the run changed the document.
- **`create_content` output `generation_id` is a `string` (UUID), not an `integer`.** The value has always been a UUID at runtime — only the advertised type label was wrong; what you poll `get_generation_status` with is unchanged. (Mirrors the earlier `apply_grounding_fix` fix.)

### Skill → v0.7.0

- `produce_plan` guidance updated to the new `path` values, and content/document terminology applied across the `update_content` / `ask_content_assistant` / `produce_plan` guidance. Workflow guidance changed, so this is a skill CONTENT release — `version: "latest"` picks it up on the Marcora agent's next session; no agent change needed.

## 2026-07-21 (content grounding)

### Added

- **Content grounding — three new tools (`check_content_grounding`, `get_grounding_result`, `apply_grounding_fix`).** Grounding checks a document's factual claims against the team's own context library and sorts each into supported, conflict, or gap. Together the three close the agent-writing loop — draft, ground, review, apply, re-ground — without leaving the conversation. Requires the Command plan.
  - `check_content_grounding` scans new or existing content. Three entry modes: an existing document by id, fresh markdown (stored then scanned), or both (revise then re-scan). It waits ~20 seconds inline and hands off to polling if the scan is still running.
  - `get_grounding_result` reads a result and never starts a scan. **Poll it with `scan_id`** — that reads the exact run you started. Passing `content_id` alone returns the latest *completed* grounding and deliberately skips an in-flight scan, so it is the wrong call for polling.
  - `apply_grounding_fix` applies a finding's stored recommendation by id — the agent never composes the fix itself. It serves **both** content-grounding findings and Context Intelligence health-audit recommendations, and returns one job per finding. Poll `get_generation_status` with a job's `generation_id` (a UUID); the `document_updated` field there tells you whether the document actually changed or the recommendation was already covered.

### Changed

- **Findings now carry their full `suggested_fix`, not a presence flag,** plus the `context_item_id` that applying would write to — so a fix can be reviewed with the user before it is applied.
- **Context Intelligence docs corrected:** applying a finding's suggested fix no longer "happens in the Marcora web app only". `apply_grounding_fix` does it from the MCP, for health-audit findings as well as grounding ones.
- **`list_ci_findings` / `get_ci_finding` return a `link_url`,** so every finding-bearing tool links consistently.

## 2026-07-14 (brand-foundation link train)

### Fixed

- **`update_brand_foundation` now returns a `link_url`.** `get_brand_foundation` returned a `link_url` deep-linking the Brand Foundation section; `update_brand_foundation` returned only `{ element, content }`, and its output schema promised nothing more. With a successful write but no link to hand back, agents filled the gap by inventing one — `https://app.marcora.ai/brand-foundation`, which does not exist as a route. It 404s, redirects to `/home`, and the user loses the chat they were in. The update response now carries the same `link_url` as the getter (`/context-hub?tab=brand-foundation`), declared in the output schema; both tools read it from one shared constant so they can't drift apart again. The tool description now also tells the model to use the returned link verbatim rather than construct one.

### Changed

- **Docs:** `docs/tools.md` documents `link_url` on both `update_brand_foundation` and `get_brand_foundation` — the getter has always returned it, but its Output table never listed it.
- **Skill → v0.5.4:** Recipe H2 (update a Brand Foundation element) gained the "hand the user the returned `link_url`" step that every other link-returning recipe already had, plus a matching pitfall entry and decision-table note. Workflow guidance changed, so this is a skill CONTENT release — `version: "latest"` picks it up on the Marcora agent's next session; no agent change needed.

## 2026-07-14 (later train)

### Fixed

- **`update_context` — `collection_id` / `project_id` now accept a JSON `null`.** The tool always documented these as "REQUIRED (but nullable)" with full-replace semantics — pass `null` to move an item back to the top level of the Reference Library or detach it from a project — but the input schema typed them as a bare `integer` / `string`. Strict MCP clients validate arguments against that schema *before sending*, so `null` was rejected client-side ("Value is not a valid integer") and omitting the field returned `Missing param` — meaning the documented detach was impossible to express. The schema now types them `["integer","null"]` / `["string","null"]` (uuid `format` preserved), so `null` reaches the backend, which already handled it. No behavior change on the server — the advertised contract just matches what the tool always did.
- **`add_context` — items created without a `collection_id` are no longer invisible.** Omitting `collection_id` (the normal "add to the Reference Library" case) wrote the item with `collection_id = 0` — a dangling reference the read layer filtered out, so the item was returned by no read path (`list_context_items` omitted it, `get_context_item` 404'd, semantic search never matched it) even though the create call succeeded and echoed the item back. Omitted, `null`, and `0` now all mean the top level of the **Reference Library**, and the item is visible everywhere. `update_context` matches: `collection_id: 0` is coerced to `null` (it previously errored "Collection not found").

  Note the client-visible difference between the two tools: `add_context.collection_id` is still typed as a bare `integer` in the input schema, so a strict MCP client can only **omit** it or pass `0` — it can't send a literal `null`. That costs nothing, because the field is optional there and omitting it is the idiomatic "file at the top level" path. `update_context.collection_id` is the one that needed the nullable type, because it's required-but-nullable with full-replace semantics: without a sendable `null` there was no way to express "detach".

### Changed

- **Docs:** `docs/tools.md` now spells out the Reference-Library filing rule on `add_context`, and on `update_context` documents the `null` (and `0`) detach plus the omit asymmetry — omitting `collection_id` errors, omitting `project_id` silently detaches. No companion-skill change (no workflow changed), so the skill stays at v0.5.3 and the Marcora agent needs no update.

## 2026-07-14

### Changed

- **Playbook tools now return `anchor_date` + `link_url`.** Every playbook read/write tool — `list_playbooks`, `get_playbook`, `create_playbook`, `create_playbook_from_plans`, `update_playbook` — now returns the playbook's persisted `anchor_date` (`YYYY-MM-DD`, or `null`) and a `link_url` that opens it in the Marcora web app. `create_playbook` and `update_playbook` also accept `anchor_date` as an input (the reference date each item's `offset_days` counts from, and the default when instantiating). `instantiate_playbook` now returns the created **cycle** (`run` / `run_id`, with the cycle's `link_url` → `app.marcora.ai/runs/{run_id}`), a `created_count`, and a `plans[]` array in which **each plan carries its own `link_url`** → `app.marcora.ai/plans/{plan_uuid}`. Documented in `docs/tools.md`; the companion skill's **Content Plans & Playbooks** chapter now tells agents to hand these links to the user. No behavior change to what the tools do — only richer, link-carrying responses.
- **`get_team_info` description sharpened.** The tool description now leads with the trigger — always call it when the user asks what teams they have / belong to or wants to switch teams, rather than answering from memory or session context (which knows only the single active team and undercounts). Doc copy reconciled in `docs/tools.md`. Output shape unchanged.
- **Companion skill `marcora-mcp` v0.5.3 + rebuilt `.skill`.** Playbook-chapter guidance for the new `anchor_date` / `link_url` response fields. Content-only — picked up automatically by the Marcora agent at `version: "latest"`, no agent change.

## 2026-07-13

### Added

- **Context Intelligence tools documented.** The four Context Intelligence tools — `list_ci_findings`, `get_ci_finding`, `update_ci_finding_status`, and `trigger_health_audit_scan` — are now documented under a new **Context Intelligence** category in `docs/tools.md` and the README tool table. These tools were already live on the customer server (`mcp.marcora.ai`); this fills a documentation gap. Context Intelligence is Marcora's automated review layer: health-audit and web-freshness scans produce **findings** (stale content, contradictions, outdated web sources, gaps) with a `pending → acknowledged / dismissed / resolved` lifecycle. `trigger_health_audit_scan` is plan-gated (Business/Command, ≥50 credits) and runs in the background; applying a finding's suggested fix is done in the Marcora web app, not through the MCP. No tool behavior changed.
- **`get_team_info` + `set_active_team` — new Account tools.** `get_team_info` (read-only) returns every team you belong to with its full member roster — including each active member's numeric `user_id` (what `assigned_to` expects) plus pending invites — so an agent can resolve "assign this to Sarah" to a real id. `set_active_team` switches your active team and returns `previous_team_id` for a switch → work → restore loop; its description carries a global-effect warning (the change applies everywhere for your account). Excludes credits/subscription (that stays with `get_current_user_info`). Brand server tool count 54 → 56.
- **`list_content` — optional semantic `search`.** Pass a natural-language `search` query and results are ranked by semantic relevance instead of recency; each row then carries a `relevance_score` (cosine `0`–`1`, higher = more relevant). Omitting `search` is unchanged (recency-ordered, no score) — fully backward-compatible.
- **`list_context_items` — optional semantic `search`.** Same addition: pass a natural-language `search` query to rank items by semantic relevance (by each item's best-matching chunk) instead of recency; each item then carries a `relevance_score` (cosine `0`–`1`). Omitting `search` is unchanged.
- **Cross-tool ranking.** The `relevance_score` values from `list_content` and `list_context_items` are **cross-comparable**: call both with the same `search` query, merge the two result arrays, and take the top matches by `relevance_score` — then confirm with the user before pulling full text with `get_content` / `get_context_item`. Documented in `docs/tools.md`.
- **Companion skill `marcora-mcp` v0.5.2 + `.skill` release.** The skill now teaches the semantic-search discovery path (a new bullet + "Steps (semantic-search path)" in Workflow 5 and a decision-table row: rank `list_content` / `list_context_items` by `relevance_score`, merge cross-tool, confirm before opening full text). Content-only — picked up automatically by the Marcora agent at `version: "latest"`, no agent change.

## 2026-07-12

### Changed

- **One server, one skill.** The separate **Content Plans** MCP server has been retired and its 11 tools folded into the main **Brand Context & Writing** server (`mcp.marcora.ai`) — so users connect **one** server. In lockstep, the two companion skills are unified into **one** (`marcora-mcp`, v0.5.0): the former `marcora-workflow-builder` skill is now the skill's **Workflows** chapter, and a new **Content Plans & Playbooks** chapter covers the plans board. The Claude Code plugin + marketplace bundle rebuilt to ship one server + one skill (plugin v1.1.0).

### Added

- **Content Plans & Playbooks tools now on the main server** — `produce_plan` (produce a plan's content — async on both the blueprint→deliverable and no-blueprint→canvas paths; poll `get_generation_status`), plus the six playbook tools `list_playbooks`, `get_playbook`, `create_playbook`, `create_playbook_from_plans`, `update_playbook`, and `instantiate_playbook` (run a playbook into a batch of plans, optionally anchored to a date via `anchor_date` + each item's `offset_days`). Documented in `docs/tools.md` under **Plans & Playbooks**. Plans are `private` by default; playbooks default to `team` and instantiation inherits the playbook's visibility.

## 2026-07-02

### Added

- **`invite_user` — new Account tool.** Invite someone to the team by email as a `creator` or `admin`, or into a specific project as a `collaborator`, without leaving the agent. It wraps the same invitation flow the web app uses (dedupe guards, invitation email, sign-up/login links) and returns the exact `invite_link` in the response, so the agent can share it directly (e.g. paste it into Slack) instead of relying on the email — `emailed: true` confirms the invitation was sent. Authorization matches the app: admins can invite any role, a creator can invite collaborators only, viewers cannot invite. `project_id` is required for a collaborator (the project they'll work in) and optional for a creator/admin (also adds them to that project and deep-links their invite there — it does not limit their access). *Currently on the `dev` server; not yet promoted to the live customer MCP.*

## 2026-06-30

### Changed

- **`update_content` — `change_summary` now asks for skimmable markdown.** The guidance previously said only that markdown was "supported"; agents kept writing flat plain-text run-ons. It now gives a concrete shape — one line for a small edit, or a short bulleted list (each bullet a bold 2–5 word lead, a colon, then the detail) for multi-part edits — so the AI-assistant history sidebar stays scannable. Wording only; no schema change.
- **`create_content` / `update_content` — default to in-place editing for revisions.** Both tool instructions now make clear that revising an existing document should use `update_content` (edit in place), not `create_content` (which forks a new doc). They state edits are non-destructive — Marcora keeps a full version history and the user can revert from the app — so agents stop defensively duplicating a document to "preserve the original." Mirrored in `docs/tools.md` and the `marcora-mcp` skill. No input/output schema changes.
- **`marcora-mcp` skill — tool-anchored trigger + URL→id guidance (v0.4.0).** The skill `description` now leads with "use BEFORE calling any Marcora MCP tool" and names a pasted Marcora URL as a trigger, so agents reach for the workflow guidance instead of driving the raw tools blind. Added a "Starting from a Marcora URL or ID" section: the UUID in an `app.marcora.ai/library/<id>` or `/canvas/<id>` link IS the `content_id` — use `get_content` / `update_content` directly instead of web-browsing the page.
- **`add_context` — `import_url` is now asynchronous.** Importing a URL used to fetch and convert the page inline, which could take 15–60s and **time out** on slow pages — and bulk-importing several URLs back-to-back made it worse. Now the call returns **immediately** with the new item's `id` and `import_status: "processing"`; the content finishes loading in the background a moment later. Poll `get_context_item` to confirm (the content appears and `import_status` flips to `"ready"`). You can fire many imports in a row without timeouts. If an item is still missing a minute or two later, the fetch failed — check the URL and retry. The `content` (paste) and `connected_webpage_url` paths are unchanged.

### Added

- **`update_content` — `change_summary` input.** Pass a summary of what you changed and why (e.g. "Tightened the closing CTA"); it's shown in the document's AI-assistant history sidebar in place of the generic "Content updated via MCP." that every MCP edit otherwise logs — so after several edits the history stays scannable instead of a wall of identical rows. Size it to the change (a sentence to a few paragraphs) and use markdown where it helps. Optional and backward-compatible: omitted or whitespace-only falls back to the generic label. Only recorded when the call also changes the body (`content`).
- **`add_context` — `import_status` output field.** For `import_url` items: `"processing"` immediately after the call, `"ready"` once content has loaded. `null` for pasted content and web pages. (Relatedly, `content` is `null` and `word_count` is `0` in the immediate response for imports — fetch the body with `get_context_item`.)

## 2026-06-28

### Changed

- **`create_content`, `get_relevant_context`, `update_content` — context-fetch guidance is now conditional on who writes.** The instructions previously told agents never to call `get_relevant_context` before `create_content`. That holds only when Marcora does the writing (the `instructions` path, which pulls Brand Foundation + Reference Library + Project Context internally). When the agent composes the content itself and saves it via the `content` parameter — of either `create_content` or `update_content` — those paths store the text verbatim and consult no context, so the agent must call `get_relevant_context` with `include_brand_foundation: true` first or the result is off-brand. Tool instructions, `docs/tools.md`, and the `marcora-mcp` skill were updated to make the rule conditional. No input/output schema changes.
- **MCP server display name** changed to **"Marcora: Brand Context & Writing"** (was "Marcora MCP Server").

## 2026-06-27

### Changed

- **`add_context` / `update_context` — `content_url` renamed to `import_url`** (breaking, on those two tools). The behavior is unchanged — fetch a public URL once, convert to clean markdown server-side, store it as a static snapshot — but the name now makes clear it is a **one-off import** that does NOT retain the URL or create a refreshable item. Callers using `content_url` must switch to `import_url`. (Use the new `connected_webpage_url` / `refresh_webpage` instead when you want a tracked, refreshable web page.)

### Added

- **`add_context` — `connected_webpage_url`.** Pass a URL to create a true, tracked **web-page** context item (`content_type: "webpage"`): the page is fetched, stored, and its URL is **remembered** so it can be re-pulled later. Dedupes by URL — adding a URL that's already tracked updates the existing item in place instead of creating a duplicate. Requires admin or editor role (matches the in-app *Add web page* rule). This brings MCP to parity with the app's *Add web page* feature, which `import_url` (a static snapshot) does not.
- **`update_context` — `refresh_webpage: true`.** Re-pulls a tracked web-page item's content from its stored URL — the same action as the app's refresh button. No content needed; `name` / `content` / `import_url` are ignored when set. Only valid on items created via `connected_webpage_url`; returns a clear input error on any other item. Requires admin or editor role.
- **`list_context_items` / `get_context_item` — `source_url` field.** For `webpage` items this is the tracked page URL (`null` for all other types), so an agent can discover which items are refreshable and re-pull them without the user hand-feeding URLs.

### Fixed

- **`add_context` web-page items created without a collection are no longer hidden.** A web page added via `connected_webpage_url` with no `collection_id` was created successfully but then excluded from `list_context_items` / `get_context_item` (it was stored with `collection_id = 0`, a dangling reference the team-scoped read queries filter out). Now stored as `null`, so new web-page items appear immediately. (Only affected the new web-page path; `content` / `import_url` items were never impacted.)

## 2026-06-19

### Changed

- **`create_workflow` — `allowed_tools` is now required.** A workflow cannot be created without an explicit, non-empty tool allowlist (an empty list would let the runner inherit the full tool set). Omitting it now returns a clean input-validation error. Previously `allowed_tools` was optional, and omitting it produced a fatal error. No change to the success output shape.

### Fixed

- **`create_workflow` no longer returns a fatal error.** Calls now surface backend rejections as clean input errors instead of an internal `ERROR_FATAL`.
- **`create_blueprint_draft` now returns a valid `uuid`.** The draft's identifier (and its `link_url`) were previously `null`, which also broke `finalize_blueprint_draft`. The full `create_blueprint_draft → finalize_blueprint_draft` chain now works end to end.

## 2026-06-11

### Changed

- **Brand Foundation tool-selection guidance (instructions only — no behavior or I/O change).** Tightened the descriptions on two tools so agents reliably reach for Brand Foundation when a user asks about it:
  - `get_brand_foundation` now has an explicit **"When to use it"** trigger (brand voice / company overview / writing style / writing examples questions) and the old note that framed it as an outside-the-flow / external-agent tool was reworded so it no longer discourages direct use.
  - `get_relevant_context` now (a) cross-references `get_brand_foundation` — relevancy search does not surface Brand Foundation elements, so a *"what is our brand voice?"* question can't be answered from relevancy chunks — and (b) recommends defaulting `include_brand_foundation: true` on the **first** call of a conversation (then `false`/omit on subsequent calls), so the agent has company overview + brand voice on hand for the whole session.

  No parameters, output shapes, or annotations changed.

## 2026-06-10

### Changed

- **Output shape — eight list tools now return a JSON object wrapping their array** instead of a bare top-level array, so each can carry a spec-compliant `outputSchema` (the MCP spec requires `outputSchema` to be a top-level `object`). Each wraps its array under one semantic key, and the item fields are otherwise unchanged:
  - `list_blueprints` → `{ "blueprints": [...] }`
  - `list_projects` → `{ "projects": [...] }`
  - `list_content` → `{ "content": [...] }`
  - `list_context_collections` → `{ "collections": [...] }`
  - `list_context_items` → `{ "context_items": [...] }`
  - `list_community_blueprints` → `{ "community_blueprints": [...] }`
  - `list_content_categories` → `{ "categories": [...] }`
  - `list_targeting_dimensions` → `{ "dimensions": [...] }`

  Clients that previously read the bare array must now read `response.<key>` (e.g. `response.projects`).
- **`get_workflow_runs` output schema** is now a single top-level `object` (previously a `oneOf` of two object shapes, which has no top-level `type` and so could not be promoted to `outputSchema`). The returned data is unchanged — list mode still returns `items` + `itemsTotal`; single-run mode still returns the run fields plus `_step_logs` / `_tool_call_logs`.
- **Per-tool `annotations`** (`title`, `readOnlyHint`, `destructiveHint`, `idempotentHint`, `openWorldHint`) are now published on every customer tool, and a valid `outputSchema` is now promoted on all of them.
- **`get_current_user_info` reshaped** — the nested `usage` object is removed. The response now exposes two top-level integer fields: `ai_credits_max` (the plan's AI-credit limit) and `ai_credits_available` (credits remaining = limit minus used). The other fields (`name`, `email`, `active_team_name`, `active_team_role`, `subscription_status`, `plan_name`, `plan_slug`) are unchanged. Annotations and `outputSchema` were also added to this tool (it had been temporarily detached during the annotations pass).

### Added

- **Workflows documentation** — `docs/tools.md` now documents the six workflow tools (`list_workflows`, `get_workflow`, `create_workflow`, `update_workflow`, `run_workflow`, `get_workflow_runs`) under a new **Workflows** section. They were previously undocumented.

### Fixed

- **Documentation tool-name corrections** — several tools had been documented under stale `get_*` names that did not match the live `list_*` tools. Renamed throughout `docs/tools.md`, `docs/errors.md`, and the README tool table: `get_content_categories` → `list_content_categories`, `get_targeting_dimensions` → `list_targeting_dimensions`, `get_community_blueprints` → `list_community_blueprints`, `get_projects` → `list_projects`, and `get_blueprints` → `list_blueprints`. The README "Available Tools" table was also refreshed to list every current tool (adding the missing/renamed Context, Content, Projects, Plans, and Workflows entries).

## 2026-06-09

### Changed

- **`get_relevant_context` response reshaped** to give clients everything they need to cite and link sources in a single call:
  - **New `sources` array** — one entry per parent context item that contributed chunks. Each carries `context_item_id`, `context_item_name`, `content_type`, a `link_url` deep-link into the Marcora app, `collection_id` / `project_id` / `last_updated`, and the `context_rag_ids` from that item (the per-source chunk lists partition the top-level `context_rag_ids`). `webpage` items additionally carry `source_url` (the original external page URL); other content types omit it.
  - **New `retrieval` object** echoing the scope the search ran under: `team_scope`, `project_id`, `collection_ids`, `dimension_option_ids`, `excluded_context_rag_ids`, `returned_count`.
  - **`brand_foundation` reshaped** from a flat object to `{ included, elements, link_url }` — `elements` (the four Brand Foundation fields) is `null` unless `include_brand_foundation: true`, and `link_url` deep-links the Brand Foundation tab when included.
  - **Removed the top-level `context_item_ids`** field — each `sources[]` entry now carries its own `context_item_id`. `relevant_context` and `context_rag_ids` are unchanged.
  - Implementation note: the new per-source metadata is assembled from data already loaded by the existing retrieval queries (no added per-chunk lookups); only a single `webpage`-table lookup is added to resolve `source_url`. Retrieval itself is unchanged — the same chunks/items are returned as before.
- **`get_relevant_context` input docs clarified:** `collection_ids` and `project_id` are **additive** — they broaden the search to also include those collections / that project's context alongside the general reference library; they are not exclusive filters. (Behavior is unchanged; only the wording was misleading.)

## 2026-06-03

### Added

- **`get_relevant_context`** — new optional `include_brand_foundation` parameter (boolean, default `false`). When `true`, the response gains a `brand_foundation` object carrying the team's four Brand Foundation elements (`company_overview`, `brand_voice`, `writing_style`, `writing_examples`), making the tool a one-stop context fetch for clients that write content themselves with their own model. Relevancy scoring would never surface Brand Foundation on its own, so previously a caller had to make a second `get_brand_foundation` call and stitch the two together. The Brand Foundation fetch is gated behind the flag — callers who don't opt in don't pay the extra query. When omitted or `false`, `brand_foundation` is `null`. The bundled Brand Foundation is sourced identically to `get_brand_foundation`, so the two always agree.
- **New tool:** `ask_content_assistant` — drives Marcora's in-document Content Assistant on an existing canvas or deliverable. Send a natural-language `prompt` (plus optional `selected_text`, `collection_ids`, `project_id`, `thinking_mode`, `chat_only_mode`, `ai_provider`) and the assistant edits the document, extends it, or just replies — its choice, unless `chat_only_mode: true` forces a reply-only response. Asynchronous: returns a `generation_id` (UUID) immediately; the reply and any edits stream live into the document's AI Assistant sidebar for users with the doc open, and headless callers poll `get_generation_status` for the result.

### Changed

- **`get_relevant_context` output** now includes a `brand_foundation` field (`object | null`) on every response — `null` unless `include_brand_foundation` is `true`. Existing fields (`relevant_context`, `context_rag_ids`, `context_item_ids`) are unchanged. Docs also now list the `dimension_option_ids` parameter, which the tool already accepted but the table had omitted.
- **`get_generation_status`** now also handles `ask_content_assistant` generations. Every response gains a top-level `flow_type` (`ai_assistant` vs. blueprint). For the Content Assistant flow, once `status` is `complete` the `content` object carries `document_type`, `assistant_summary` (the latest sidebar reply), `document_updated` (whether this changed the body), and `current_content` (the document's current markdown), alongside `content_id`, `name`, and `link_url`. `status` tracks the specific run; `content` reflects the document's current state and the most recent interaction, not a frozen snapshot. Blueprint-flow output is unchanged.

## 2026-06-01

### Fixed

- **`list_blueprints`** no longer errors with `Exception: Please use a numerically indexed array`. The underlying `blueprint_items` endpoint had been refactored to return a structured object (`{ blueprints: [...content categories with nested blueprint_items[]...], blueprint_drafts: [...] }`) instead of a flat list, but the tool still iterated it as a flat array. The tool now flattens the category-grouped structure correctly and sources `content_count` from each blueprint's `deliverable_count`.

### Changed

- **`list_blueprints` output is now a flat top-level array of blueprints** (previously an object wrapper `{ blueprints, blueprint_drafts }`). Each item carries `blueprint_uuid`, `name`, `input_instructions`, `team_visibility`, `exchange_visibility`, `content_count`, `created_at`, `category {id, name}`, and `web_url`. The `blueprint_drafts` array has been removed entirely — the tool no longer returns in-progress drafts.

## 2026-05-25

### Added

- **New tool:** `update_content` — partial-update writer for canvas and deliverable documents. Mutate any combination of body (`content`), display name (`name_override`), stage (`in_progress` / `ready`), visibility (`private` / `team`), category (`category_id`), and project association (`project_id`) in one call. Omit a field to leave it unchanged; at least one mutable field is required. `name_override` locks the title so it won't auto-resync from the body's first header on future edits. Setting `project_id` replaces any existing project association; there is no way to remove a doc from all projects via this tool (use the Marcora app). Documents with `canvas_type` other than `deliverable` (e.g. the canvases that back the context-item editor) are rejected — those are managed by separate sync flows.

### Changed

- **`list_content` output:** canvas-type items now surface their category in the `category` field (previously hard-coded to `null` despite the column existing on the canvas table) and emit `stage` consistently with deliverable items (previously emitted `is_ready` for canvas items, breaking the declared schema).
- **`create_project` response:** the response shape now matches its declared schema — top-level keys are exactly `project_id`, `name`, `link_url`, `project_brief`. The deprecated `system_prompt` and the unhelpful internal-id `project_brief_id` are no longer leaked. When `project_brief_details` is supplied, the response includes a `project_brief: {name, content_id}` object — `content_id` is the brief canvas's UUID, suitable for passing directly to `update_content` later. When no brief was created, `project_brief: null`.
- **`get_project` response:** added top-level `project_brief: {name, content_id} | null` to match `create_project`'s shape. Previously the brief was buried inside `documents[]` with no unambiguous discriminator (the `purpose` field isn't brief-specific). Same field is in addition to — not a replacement for — the existing `documents` array.

## 2026-05-21

### Changed

- **Renamed `get_core_context` → `get_brand_foundation`.** Output shape changed from a single concatenated markdown blob (`core_context` field) to per-element JSON fields (`company_overview`, `brand_voice`, `writing_style`, `writing_examples`), with a new optional `elements` array parameter to scope the response. This matches the app's "Brand Foundation" terminology and gives the calling agent finer control over which elements to fetch. The disabled `Custom Instructions` category is excluded entirely.

### Added

- **New tool:** `update_brand_foundation` — overwrites a single Brand Foundation element with new content. Required `element` enum + `content` text. Always full-replace, no patch semantics. Per-element character limits enforced (10,000 for `company_overview`, 20,000 for the others) with a clear `ERROR_CODE_INPUT_ERROR` response naming the limit and the actual length if exceeded — write is rejected before any DB mutation.

## 2026-05-15

### Enhanced

- `add_context` and `update_context` — new optional `content_url` parameter. Pass a public URL and the backend fetches it and converts the page to clean markdown server-side using a headless browser + Mozilla Readability, then stores the result as the context item body. Use this when the body is large, comes from a presigned-link export (a Google Doc, or a connected-app sandbox), or you'd otherwise have to pull the page into the conversation just to forward it. Mutually exclusive with `content` — exactly one of `content` / `content_url` is required on `add_context`; on `update_context` you may also omit both to leave the body unchanged.

## 2026-05-02

### Added

- **New tool:** `list_context_items` — list context items in your team's library, with `id`, `name`, `content_intro`, `content_type`, `word_count`, `added_by`, `collection_id`, `project_id`, and other metadata. By default returns all items the user can see; set `reference_library_only=true` to return only items not in any project or collection. Honors collection and project privacy: items in private collections you don't own and items in private projects you're not a member of are filtered out.
- **New tool:** `get_context_item` — fetch the full markdown content of a single context item by ID. Same privacy rules as `list_context_items`. IDs can come from `list_context_items`, `get_project`, `list_context_collections`, or `get_relevant_context`.

## 2026-04-29

### Added

- **New category: Plans** — 4 new tools for managing content plans:
  - `list_plans` — paginated list of plans with filters by stage, source, project, and category
  - `get_plan` — fetch a single plan by UUID with full linked data (references, collections, dimensions, produced content)
  - `create_plan` — create a new plan with optional pre-attachments and blueprint prompt
  - `update_plan` — partial update: mutable fields and stage transitions

### Enhanced

- `create_content` — new optional `plan_id` parameter: associates the new content with a plan and triggers an automatic stage transition to `In_Process`. Auto-linking applies when used with `blueprint_uuid`. Do not pass if the plan is in `Complete` stage.

---

## 2026-04-23

### Added

- **New tool:** `update_context` — update an existing context item's name, content, collection, or project association. When the item has a linked editing canvas open in the Marcora sidebar, its title, content, and word count stay in sync automatically, and a realtime event is broadcast to any open editors. `collection_id` and `project_id` use full-replace semantics — you must pass them on every call (pass `null` to clear).

## 2026-04-17

### `create_content` — Direct content support

- **New parameter:** `content` — supply your own text directly as a document, bypassing AI generation
- **Changed:** `instructions` is now optional (was required). You must provide either `content` or `instructions`, but not both
- **Fixed:** `content_id` now returns correctly in the synchronous response (was returning null)

## 2026-04-16

### Enhanced

- `add_context` — Added `link_url` field returning a direct URL to view the new context item in the Marcora app. The URL resolves to the project, collection, or reference library view depending on which scope the item was added to.
- `create_context_collection` — Added `link_url` field returning a direct URL to open the new collection in the Marcora app.
- `get_context_collections` — Added `link_url` field on each returned collection. Documentation expanded to include the full output field table.

## 2026-04-14

### Enhanced

- `get_projects` — Added `link_url` field returning a direct URL to view each project in the Marcora app. Expanded output documentation with full field table.

## 2026-04-09

### Initial Release

First public documentation for the Marcora MCP Server with 25 tools across 7 categories:

**Account**
- `get_current_user_info`

**Context & Resources**
- `get_core_context` *(renamed to `get_brand_foundation` on 2026-05-21)*
- `get_context_collections`
- `create_context_collection`
- `add_context`
- `get_relevant_context`

**Reference**
- `get_content_categories`
- `get_targeting_dimensions`

**Blueprints**
- `get_blueprints`
- `get_blueprint`
- `create_blueprint`
- `create_blueprint_draft`
- `finalize_blueprint_draft`

**Community Blueprints**
- `get_community_blueprints`
- `get_community_blueprint_details`
- `import_community_blueprint`

**Content**
- `create_content`
- `get_generation_status`
- `get_content_list`
- `get_content`

**Sharing & Export**
- `create_external_share`
- `convert_markdown_to_word_doc`

**Projects**
- `get_projects`
- `get_project`
- `create_project`
