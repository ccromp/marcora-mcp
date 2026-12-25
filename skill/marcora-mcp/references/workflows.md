# Workflows (reusable multi-step processes)

Read this before calling any workflow tool (`create_workflow`, `update_workflow`, `run_workflow`, `list_workflows`, `get_workflow_runs`), or whenever the user wants something reusable, recurring or scheduled ("every Monday", "automate this", "make this a reusable process").

---

## Workflows — reusable, multi-step processes

A **workflow** lets the user describe a multi-step process once and run it reliably afterwards — manually on demand, on a schedule, or both — without re-explaining the steps each time.

> **Mindset:** a workflow is a *reusable, named process*. Some are scheduled (a daily digest, a weekly competitor sweep); many are not (a launch playbook, a customer-onboarding routine run on demand). **Both are first-class** — don't assume "workflow = recurring scheduled task."

### Signals the user wants a workflow

- **Process encapsulation / reusability** — "make this a reusable thing", "I do this every time we launch", "build me a playbook for…", "I want an agent that does X."
- **Re-running with different inputs** — "run this for our next competitor", "do this for each of these 5 customers."
- **Scheduling cues** — "every day", "every Monday morning", "weekly", "recurring", "automate this."
- **Watching for new things** — "whenever a new X appears, do Y with it" → a scheduled workflow with a `since_last_run` input binding.
- **Explicit mentions** of cron, webhooks, runners, or triggers.

If intent is ambiguous, ask: *"Do you want to run this once, or set it up as a reusable process you can run again later — manually, on a schedule, or both?"*

> **Workflow vs. Playbook — pick the right surface.** A **Playbook** (see `references/plans-and-playbooks.md`) produces a *batch of content plans* — an ordered set of things to write, landing on the plans board for a human to produce. A **Workflow** runs an *agent through arbitrary steps* (search, summarize, create content, send an email) in a background session. "Save this content sequence as a template" → playbook. "Every Monday, sweep competitor blogs and email me a digest" → workflow.

### The workflow tools

(Not available in ChatGPT, where these tools aren't offered; ask the Marcora agent in the Marcora app or in Slack, Microsoft Teams, or Google Chat. Every other client sees them.)

- **`create_workflow`** — Create a template. Inputs: `name`, `steps`, `description`, `inputs`, `allowed_tools`, `tags`, optional `schedule_config`. Saves the workflow **Turned off** by default (or keeps an allowed passed `status`) and any schedule **Paused**; the response carries a `next_step` saying what will and won't run. Steps containing built-in-only blocks reserved for Marcora templates at any nesting depth are rejected; those workflows can only be created from Marcora templates in the app.
- **`list_workflows`** — List the user's workflows (`status`, `search`, pagination), or pass `workflow_id` to read one in full. Call with `search:` before creating to spot duplicate names. The list does not show schedules — `status: "active"` in it does not mean a workflow is running. With `workflow_id` it is read-only and returns one workflow's name, description, status (Active / Turned off), steps, inputs, `allowed_tools` and tags, plus its triggers (including the schedule, if any) and latest run, and `run_state` (one sentence covering both switches) and `schedule` (its read-back, when it has one); the list filters are then ignored. A workflow set up from a template also returns `setup` (saved values, `revision`, `runs_as`) if you may view it. Read one this way before changing it, before `update_workflow` to avoid clobbering unknown fields, and before saying whether a workflow runs.
- **`update_workflow`** — Partial update; send only keys you want to change. Who can update it: for a workflow set up from a template, the owner or a team admin if it is shared with the team, only the owner if it is private, and it changes through its setup (a direct edit returns `setup_required`; see "Changing a saved workflow's setup" below); for any other workflow, only its creator (`created_by_user_id`). Anyone else gets an access-denied error. Sending `steps` containing built-in-only blocks reserved for Marcora templates at any nesting depth is rejected (template-backed workflows continue returning `setup_required` on raw `steps` edits; edits that omit `steps`, such as renaming or changing `status`, still work). `status` accepts `"active"`, `"inactive"` or `"archived"` (soft-delete); anything else is refused and nothing is saved. It cannot edit a schedule or switch one On. When the call changes the status to Active or Turned off, the response carries a `next_step`.
- **`run_workflow`** — Manually run a workflow: creates a run record and starts an automated agent session that carries out the steps, using Marcora tools and the user's connected apps, instructed to use only the tools in `allowed_tools`. Who can run it: for a workflow set up from a template and shared with the team, any team member, except that a message test needs its owner or a team admin; if it is private, only its owner; for any other workflow, only its creator (`created_by_user_id`). Anyone else gets an access-denied error. Only an **Active** workflow runs; the schedule plays no part in a manual run. When a template-backed workflow requires in-app review and quote acceptance before running, `run_workflow` refuses with `409` and a `link_url` (`https://app.marcora.ai/workflows/<id>`) — share `link_url` with the user so they can review and confirm in the Marcora app before retrying. Inspect `.status`: `"running"` = success, `"failed"` = check `.error_reason`. An **AI search visibility** workflow (set up in the Marcora app) is not run from chat: `run_workflow` returns an error result (`isError: true`) whose text says to run it from its workflow page in Marcora, where the person sees the credit cost and presses Run, and contains that page's link (`https://app.marcora.ai/workflows/<id>`). Share the link as returned instead of retrying; nothing runs and no credits are spent.
- **`get_workflow_runs`** — Run history. Pass `run_id` for single-run detail (step logs + tool-call logs); omit for a paginated list. For an AI message testing or AI search visibility result, see below.

### Reading an AI message testing result

An **AI message testing** run (set up in the Marcora app) saves its report as a Marcora document. The finished run's result (`get_workflow_runs` with `run_id`) includes a `content_receipt` for that document: call `get_content` with its `content_id` for the report, and hand over its `link_url` as returned. If you see more than one receipt, each opens a report document; one adds executive commentary.

- The result is only written when the run ends; while it is still going there is no receipt yet.
- A partial test (for example, not every trial completed) can end `failed` and still have a report. Check for the receipt first, and say the test did not complete.
- A canceled run, or one that stopped before testing finished, has no receipt.
- A private workflow saves its report as a private document.

### Reading an AI search visibility result

A finished (`succeeded`) run of an **AI search visibility** workflow (set up in the Marcora app) returns its results in `result_summary` from `get_workflow_runs`, as compact markdown: mention rate and recommended-first rate (each with the change in points since the previous run), how often the company's site is cited, the most-named company, wrong or off-message claims (new and fixed), a by-assistant breakdown, and up to five wrong or off-message claims, pages cited instead of the company, and suggested fixes. It ends with a link to the full report document: read it with `get_content` using the content id shown, and hand over the link as returned.

- Pass `run_id` for one run. In list mode only the newest finished run on the page carries this summary.
- A run that is still going, failed or was canceled keeps its normal `result_summary`; say the run is not finished rather than reporting rates.
- The summary shows no credit or cost figures.

### Setting up Competitor watch from a template (external setup tools)

*(Available to external MCP clients; hidden from the in-app Marcora agent — which has its own template tools — and not offered in ChatGPT by default. Requires an **Admin** or **Creator** role; Collaborators are refused.)*

- **`list_setup_workflow_templates`** — Read-only. Lists published workflow templates eligible for external MCP setup (`scope`: `all` | `global` | `team` | `private`, `category`, `search`, `cursor`, `limit`). `publish-to-app` is excluded. App-only templates (`icp-buyer-research`, `message-testing` when the team has it, `ai-search-visibility`, and `call-import`) are listed with `setup_mode: "in_app"` and a `setup_url` to share; they cannot be set up from here.
- **`list_setup_workflow_templates`** — Read-only. Returns setup `fields` schema, channel options, `capabilities`, the optional `schedule` field (no schedule unless the person asks for one, so it runs only when run), and current `prerequisites` / `prerequisite_state` with absolute connect links. `template_key` (UUID or URL-safe slug, never an integer id) defaults to `competitor-watch`; optional `version_id` defaults to the latest published version. App-only templates (`icp-buyer-research`, `message-testing`, `ai-search-visibility`, `call-import`) return `setup_mode: "in_app"` and a `setup_url`: share the link, never set them up in chat.
- **`suggest_competitor_watch_pages`** — Read-only, free (`discovery_cost: null`). Pass a public `https://` `website` URL (and the competitor's `name`) to get suggested competitor pages (`pricing`, `changelog`, `docs`, `blog`, `features`), company name aliases, a YouTube channel, and the competitor's LinkedIn, Facebook and YouTube pages (`profiles`, each `found`, `not_found` or `failed`). `own_website: true` means the address is the team's own website, which cannot be a competitor. Private, loopback, and metadata addresses are refused (`unsafe_url`).
- **`list_workflow_slack_channels`** — Read-only. Lists the caller's Slack connections and channels for digest posting or monitoring. Pass `channel_id` to probe read-history permission (`needs_history_permission` with an absolute `update_permissions=slack` link). If Slack is not connected or expired, calling without `channel_id` returns `connect_action` with a link for the user; calling with `channel_id` refuses with `slack_not_connected` or `slack_connection_expired` instead.
- **`preview_competitor_watch_setup`** — Read-only (writes nothing). Validates `field_values` (`competitors`, optional `schedule` (omit it for "Only when I run it", the default), `digest_enabled`, `slack_enabled`, `slack_channel`, `calls_enabled`, `calls_toolkit`, `chat_enabled`, `chat_channel`, `news_enabled`, `youtube_enabled`, `youtube_transcripts_enabled`, `linkedin_posts_enabled`, `ads_enabled`, `ads_platforms`, `job_postings_enabled`, `reddit_enabled`, `battlecard_enabled`, `meaningful_change_bar`, among others — `list_setup_workflow_templates` lists every field) and optional `audience` (`team` | `private`), resolves source readiness with connect links, computes an approximate `credit_estimate` (first-look, per-run, and monthly low/typical/high ranges alongside `available_credits`), and returns a ~1-hour signed `confirmation_token` bound to user, team, template, normalized inputs, and `credit_estimate` (`null` when `field_errors` is non-empty).
- **`setup_competitor_watch`** — Creates the Competitor watch workflow (`audience`: `team` | `private`, optional `name`, optional UUID `request_key` for safe retries). `activation` defaults to `"inactive"` (saves without turning on; needs no token). Passing `activation: "active"` (workflow Active; a schedule runs only if `field_values.schedule` was passed) or `run_now: true` (also queues an initial first-look run; requires `activation: "active"`) requires `confirmation_token` from `preview_competitor_watch_setup`.
- **Adding battlecards to the Reference Library (`add_battlecards_to_library: true`):** optional boolean on both `preview_competitor_watch_setup` and `setup_competitor_watch` (default `false`; never inferred from `update_mode: "direct"`). For a new team Competitor watch only (private watches and edits are refused). Enforces plan limits (Free: 1 build, up to 3 competitors, no weekly repeat; a schedule on a non-weekly plan is ignored), requires curator rights for `update_mode: "direct"`, binds into `confirmation_token`, and forces `activation: "active"` with `run_now: true`.

**Set it up the way the app's setup page does:**
1. Call `suggest_competitor_watch_pages` for each competitor with its `website` and `name`.
2. Put the chosen pages and profiles on each `competitors[]` entry: `item_key` (new UUID), `name`, `website`, `pages[]` (`target_key` UUID, `label`, `url`, `enabled`), and optionally `aliases`, `youtube_channel`, `linkedin_url`, `facebook_url`, `reddit_terms` (up to 10) and `sources_off` (sources to skip for that competitor). LinkedIn posts and job postings are read only for competitors with a `linkedin_url`; never guess one.
3. Sources are on by default (news, calls, YouTube and captions, LinkedIn posts, ads, job postings); Reddit and Slack chat are off.
4. Your own website as a competitor is refused with a field error.
5. Read each preview `sources[].message` and tell the user which competitors a run will skip for a missing `linkedin_url` or YouTube channel. Meta ads still run without a `facebook_url`: the page is looked up by company name and may need confirming.
6. With Reddit on, a competitor sent with no `reddit_terms` (or `[]`) gets its quoted name and aliases. `normalized_values.calls_enabled` is `false` when no call app is ready. A workflow `name` is trimmed and can be up to 120 characters.

The preview and the saved setup return one `sources` row per source, including `linkedin_posts`, `ads`, `job_postings` and `reddit`. A source Marcora cannot read at the moment shows as Unavailable or Paused; runs skip a paused source and say so.

**Required confirmation & Slack rules for Competitor watch:**
- **Show the estimate first — never preview and activate in one turn.** Always present the normalized setup summary and `credit_estimate` (explicitly labeled **approximate**) to the user and wait for explicit confirmation of **that** preview before calling `setup_competitor_watch` with `activation: "active"` or `run_now: true`. Never pass a `confirmation_token` from a preview the user has not seen: if anything changed after their last confirmation (even if they said "add X and go ahead" in one message), re-preview and ask again. Missing, expired, invalid, or mismatched tokens are refused (`confirmation_token_required`, `confirmation_token_expired`, `confirmation_token_invalid`, `confirmation_token_mismatch`).
- **Slack channels.** With `slack_enabled` or `chat_enabled` true and no active Slack connection, `setup_competitor_watch` refuses (`slack_not_connected` or `slack_connection_expired`) with an absolute link in `details.action.href`. Only a **public** channel can be read (`chat_channel`), while the digest (`slack_channel`) can post to a private one.
- **App-only templates** (such as `icp-buyer-research`) stay Marcora-agent-only and are refused with `app_only_template`. `ai-search-visibility` is one: `list_setup_workflow_templates` returns `setup_mode: "in_app"` and a `setup_url` (`https://app.marcora.ai/workflows/templates/ai-search-visibility`); share the link and do not collect setup answers, preview, create or run it in chat. Once it is set up in the app, read its results with `get_workflow_runs` (see "Reading an AI search visibility result").
- **`call-import` (automatic call import)** is app-only to set up: the person connects their call app and turns the import on from its setup page, so share the `setup_url` (it saves nothing and imports nothing) and do not set it up, preview or create it in chat. Once one exists and is active, `run_workflow` runs it now and returns a `running` run; `get_workflow_runs` lists its import runs (`result_summary` counts what was imported, skipped as already saved, and filtered out). If the importer paused it, the workflow is inactive and `list_workflows` shows the reason in `_latest_run.error_summary`.
- Present every returned link (`workflow_url`, connect links, permission links) verbatim.

### Changing a saved workflow's setup

*(MCP clients other than ChatGPT. Requires an **Admin** or **Creator** role.)*

A workflow set up from a template is changed through its **setup**, not with `update_workflow`: competitors and pages, sources, schedule, Slack channel and the other setup choices. Use `preview_competitor_watch_setup` and `setup_competitor_watch` with the workflow's `workflow_id`. Despite their names, they edit any saved template workflow that could also be set up from chat, not only Competitor watch.

1. **Read it:** `list_workflows` with `workflow_id` returns `setup`: `revision`, `field_values`, `fields` (the saved version's own field list), `slack_channels`, `runs_as`, `editable_in_chat`, `not_editable_reason` and `setup_url`. You need to be able to view the workflow. When `editable_in_chat` is `false`, the saved values are left out: give the reason and the `setup_url` link.
2. **Preview:** call `preview_competitor_watch_setup` with `workflow_id` and **only what changes**.
   - `field_values` holds the settings that change. Each one is replaced whole, and `null` clears it.
   - `entry_changes` changes a list and keeps the rest: `{"competitors": {"remove": [item_key], "update": [{item_key, ...changed keys}], "add": [full entries]}}`. Send a list in `field_values` or in `entry_changes`, never both.
   - Run `suggest_competitor_watch_pages` before adding a competitor. Never send `meta_page_id`, `meta_page_dismissed` or `linkedin_page_confirmed`; answers already saved are kept unless that page address changes.
3. **Show the person what would happen:** `edit.changes`, `edit.notice` when set (who it runs as, and whether the save Pauses the schedule or switches it On), the schedule, and the `credit_estimate` when present (labeled **approximate**). Preview writes nothing.
4. **Save** after they agree: `setup_competitor_watch` with `workflow_id`, `expected_revision` (the `setup.revision` you read), the same changes and, when needed, the `confirmation_token` from that preview.

**What to know:**
- **When a token is needed:** for any save to an Active workflow (a rename included) and for turning one on. Turning one off with no other change, and editing a Turned off workflow that stays off, need none. A token from a create preview never confirms an edit.
- **`activation`:** leave it out to keep the current state.
- **An edit never starts a run.** `run_now: true` is refused. Use `run_workflow` if the person asks for a run.
- **Schedules:** on a workflow that stays Active, a Paused schedule stays Paused, but a schedule you **add** is saved **On**. A setup save that leaves the workflow **Turned off** (turning it off this way, or any edit while it is off) **Pauses** its schedule, and `update_workflow status:"active"` leaves it Paused. Turning a Turned off workflow on through the setup save (`activation: "active"`) switches its schedule **On**, including one that was Paused. Say what will happen before saving.
- **Who it runs as:** if someone else saves the edit (for example a team admin), the workflow runs as them from the next run, with their connected apps; the owner stays the same. The preview's `edit.notice` says this. Tell the person before they agree.
- **Cannot change here:** who the workflow is for (`audience`) and the template version.
- **Not editable from chat:** templates set up only in the app (ICP buyer research, AI message testing, AI search visibility, call import, publish destinations). Share the setup page link.
- **ChatGPT** cannot edit a setup; the person edits it in the Marcora app.
- **The Marcora agent** makes the same changes with its own template tools.

### Building well

1. **Confirm intent before creating.** Restate the workflow in one or two sentences; call `create_workflow` only after the user agrees.
2. **Confirm where the result lands — BEFORE creating.** Workflows run in a background runner with no live chat surface. Every run writes a markdown summary to its run-detail page, but most workflows also send output somewhere. Ask which of:
   - **(a) An external destination** — depending on the user's connected integrations: `create_content`, `add_context`, `create_project`, `update_context`, `create_external_share`, or connected apps: send an email (Gmail), post a message (Slack, Teams, Discord), create a task (Google Tasks, Asana, Linear), or write to Google Docs, Sheets or Notion.
   - **(b) Run summary only** — the user just reads the result on the run-detail page. Legitimate for "look something up / summarize / find me" workflows. Restate it back so they know where to look.
3. **Translate steps into plain-language `{name, description}` entries** specific enough that a fresh agent can act without follow-up. Add `agent_hint` for non-obvious guidance. Tool names in step descriptions render as chips — write them in canonical `SCREAMING_SNAKE_CASE`. Steps using built-in-only workflow blocks are refused on `create_workflow` and `update_workflow` — those blocks can only come from Marcora templates.
4. **Set `allowed_tools` narrowly** (3–6 tools). It is the list of tools the runner agent is instructed to use. The call is rejected if `allowed_tools` is missing or empty — even summary-only workflows need read tools spelled out (e.g. `web_search`, `web_browse`).
5. **Two switches, two vocabularies — never mix them.** The workflow is **Active** or **Turned off** (or Archived); the `status` value for Turned off stays `inactive`. Its schedule, if it has one, is **On** or **Paused**. Never call a schedule "active" or "inactive", and never call a workflow "paused" or "on". Whenever you say a workflow is Active, say in the same sentence whether its schedule is On, Paused, or absent — "Active" alone only means the workflow is *allowed* to run.
   - **What runs needs both switches:** a scheduled run needs the workflow Active **and** the schedule On. A manual run (`run_workflow`) needs only Active.
   - Turned off → nothing runs, by any route (manual runs are refused too). Active with no schedule → runs only when started manually. Active with the schedule Paused → manual runs work, but it won't run on its schedule until the user clicks **Resume** in the app. Active with the schedule On → runs on its schedule. Turned off with the schedule On → nothing runs until the workflow is set Active.
   - **`create_workflow` saves the workflow Turned off by default** (unless an allowed `status` is passed) and any schedule Paused. Setting it Active is fine once the user has asked for that — call `update_workflow status:"active"` and describe the state after *that* call (its `next_step`), not the state `create_workflow` reported.
   - **Lead your reply with the tool's `next_step` / `run_state`.** They are computed from what was actually saved, so they are the authority on what will and won't run. If the schedule is already On, activating the workflow starts its scheduled runs — say so before you do it, and after.
6. **Scheduling is optional — and `create_workflow` always saves a schedule Paused.** Skip `schedule_config` entirely for manual/on-demand workflows.
   - **Preferred (v2 local-time calendar) shape:** `{"version": 2, "frequency": "daily"|"weekly", "time": "HH:MM", "timezone": "<the user's IANA zone>", "days": [<0=Sun…6=Sat, local>]}` (`days` is required for `weekly` with 1–7 distinct local weekdays, e.g. `[1,3,5]` for Mon/Wed/Fri; omit for `daily`). Pass the user's local 24-hour `HH:MM` time, local weekdays, and IANA timezone directly — do **not** convert to UTC (v2 preserves exact minutes and local time across daylight saving changes).
   - **Legacy v1 calendar / interval shapes:** older clients may still send v1 (`hour` 0–23 UTC + `days_of_week`/`day_of_week` UTC, with display-only `timezone`) or interval mode (omit `version: 2` and `hour`, pass `interval_hours` from 1 to 8784, or rely on 1h / 24h / 168h default for hourly / daily / weekly). Interval mode runs every N hours with no fixed time of day (first run one interval after switching On) and cannot be shown or edited in the app's editor — use it only when calendar mode can't express the need.
   - **`create_workflow` and `update_workflow` cannot switch a schedule On.** `update_workflow` silently ignores `schedule_config` and still returns success. (Template setups are the exception: see "Changing a saved workflow's setup".) For a custom workflow, tell the user the schedule is Paused, hand them the workflow's `link_url` exactly as returned, and ask them to review it and click **Resume**. Quote `schedule.summary` when you describe what was saved.
   - **The app's editor offers:** Daily at a set time, or Weekly on one or more days at a set time (it has a weekday picker). It cannot hold a second time of day or an every-N-hours interval, and cron expressions are not supported. If the user asks for something it genuinely can't express ("twice a day"), say exactly what you saved and that it is an approximation.
7. **For workflows that process entities over time** ("summarize new content each week"), be explicit about dedup BEFORE creating: use a `since_last_run` input binding (Marcora computes the window from the last successful run — don't compute it yourself), match schedule cadence to lookback, and write source entity IDs into downstream artifacts so a future run can tell what it already processed. Raise this proactively if the user doesn't.

### What the runner writes to its run summary

The runner agent's FINAL message becomes the run's summary (rendered as markdown on the run-detail page). Instruct it to: format in markdown, lead with a one-line conclusion, and **link back to anything created** (most Marcora tools return a `url`/`link` — include it). For summary-only workflows, the summary IS the output — make it complete.

**Setting the run's status:** tell the runner to start its final message with one of these prefixes — `Workflow complete: <md>` → succeeded · `Partial completion: <md>` → succeeded (partial) · `SKIP: <reason>` → skipped · `FAIL: <reason>` → failed. With no prefix, the final message is used as the run summary as-is.

### Risk warnings

- **Set a workflow Active when the user has asked for it, and tell them what that does.** Activating is not the risk; an inaccurate reply is. With the schedule On, activating starts scheduled runs — say so. With it Paused, the workflow can be run manually but still won't run on its schedule. Never tell the user a workflow will run on its own unless it is Active and its schedule is On.
- **Turning a workflow off with `update_workflow` keeps its schedule exactly as it was.** A schedule that was On is still On and fires again as soon as the workflow is Active. (Turning a template workflow off through its setup Pauses the schedule instead.) To stop scheduled runs but keep manual runs, the user pauses the schedule in the app — there is no `"paused"` workflow status.
- **Hard-delete isn't exposed** — use `update_workflow status:"archived"`. Restore with `status:"inactive"` or `status:"active"`.
- **Duplicate names aren't prevented** — `list_workflows search:"<name>"` first if re-creating is possible.
- **`update_workflow` cannot edit a schedule.** For a custom workflow, changing a schedule and switching it On or Paused happen in the app: direct the user there with the workflow's `link_url`. For a workflow set up from a template, the schedule is a setup setting (see "Changing a saved workflow's setup"); a setup save that leaves the workflow Turned off Pauses the schedule, and turning a Turned off workflow on through the setup save switches it On. A Paused schedule on an Active workflow is resumed only in the app (**Resume**).
- **Built-in-only workflow blocks** are refused on `create_workflow` and `update_workflow` — those blocks can only be created from Marcora templates.
- **Document update proposals from workflows** — inspect with `list_document_updates` and approve or discard interactively with `resolve_document_update` (not available in ChatGPT; background runner sessions cannot approve or discard).
- **Runner sessions don't author workflows** — these tools are for interactive sessions; a runner executing a scheduled run uses a different tool set and must not call `create_workflow`/`update_workflow`.

---

## E20 — Updating or manually running a teammate's workflow (`update_workflow` / `run_workflow`)

**Symptom.** `marcora:update_workflow` or `marcora:run_workflow` returns an access-denied error even though the caller is an Admin or Creator, `marcora:update_workflow` returns `setup_required` or a built-in-only-blocks error, or `marcora:run_workflow` returns a `409` refusal with `link_url` asking to review and confirm in the app.

**Cause.**
- **Workflow set up from a template:** for `run_workflow`, any team member can run it when shared with the team (except a message test, which needs its owner or a team admin), while only its owner can run a private one; for `update_workflow`, the owner or a team admin can update a team-shared one and only the owner can update a private one, and it changes through its setup (a direct edit returns `setup_required`). Some template-backed workflows also require in-app review and quote acceptance before `run_workflow` can start them.
- **Built-in-only blocks:** `create_workflow` and `update_workflow` reject `steps` using built-in-only blocks reserved for Marcora templates.
- **Any other workflow:** only its creator (`created_by_user_id`) can update it or run it manually; anyone else gets an access-denied error.

**What to do.** If `update_workflow` returns `setup_required`, make the change through the setup preview and save tools (see "Changing a saved workflow's setup"); where that is not available (ChatGPT, app-only templates), hand the user `link_url` to edit it in the app. If `run_workflow` returns a `409` in-app confirmation refusal with `link_url`, share it so they can review and confirm in the Marcora app. If `create_workflow` or `update_workflow` rejects built-in-only blocks, tell the user those workflows can only be created from Marcora templates in the app. Otherwise check `created_by_user_id` on `list_workflows` against `get_current_user_info`, explain who can run or update the workflow, or offer to create a new workflow (`create_workflow`).
