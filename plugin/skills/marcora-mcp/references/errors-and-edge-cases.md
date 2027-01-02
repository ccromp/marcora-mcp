# Errors and edge cases

Read this when a tool returns an error or an unexpected result.

---

## Error runbook

When things go wrong, surface the raw error to the user — don't silently retry.

- **A refusal you can act on (a wrong id, a malformed UUID, a permission or privacy refusal) comes back as a tool result with `isError: true` and a readable message**, not a protocol failure. Read the message and tell the user what it says; if it names a bad argument, correct it (re-list to get a fresh id, or pass the full UUID) and make one corrected call. Do not blindly retry. A malformed request envelope (for example a non-object `params`) returns JSON-RPC `-32602 Invalid params` naming the field.
- **`"Document not found"`** (from `update_project` with `project_brief_id`) → the UUID doesn't match any content document. Verify with the user; common mistake is pasting a project_id where a content UUID was expected.
- **`"This document already belongs to another project."`** (from `update_project` with `project_brief_id`) → nothing was saved. Check with the user that the document should leave that project, move it with `update_content` (`project_id`), then repeat the call. Inside the Marcora agent and workflow runs `update_content` isn't available: ask the user to move it in the Marcora app.
- **`"Project not found in your current team."`** (from `update_project`) → the project belongs to another team. Call `get_current_user_info` to find its `team_id` and retry with that `team_id`.
- **`"Project not found"`** (from `get_relevant_context` with `project_id`) → the project doesn't exist, or belongs to a different team than the `team_id` you passed. Check `get_current_user_info` and `list_projects` for the right `team_id` and retry. No context or brief comes back.
- **`"You are not a member of project <id>"`** (from `get_relevant_context` with `project_id`) → the project is private and the user isn't one of its members. Tell the user; they can ask a project member to add them, or you can search without `project_id`. No context or brief comes back.
- **`"Marcora is already updating this document."`** (from `ask_content_assistant`, or per finding in `apply_finding_fix`'s `errors[]`) → another run on that document is still in progress. Wait for it to finish (poll `get_generation_status` if you have its `generation_id`), then retry once (for `apply_finding_fix`, retry just those findings). Don't retry in a tight loop.
- **`"Finding not found."`** (from `list_ci_findings`, `update_ci_finding_status`, `answer_finding_question`, `undo_finding_fix`, or per finding in `apply_finding_fix`'s `errors[]`) → the `finding_id` is unknown, cross-team, or targets an inaccessible item; for `update_ci_finding_status` (`decline`/`undecline`), `answer_finding_question`, `undo_finding_fix`, and queued-lifecycle items in `apply_finding_fix`, it also fires when cited evidence is private or unreadable.
- **`finding_needs_answer` / `finding_declined`** (per finding in `apply_finding_fix`'s `errors[]`) → use `answer_finding_question` for open questions (`decision: "ask"`), or `update_ci_finding_status({ status: "undecline" })` before applying a declined auto-fix.
- **`answer_not_applicable` / `right_source_id` refusals** (from `answer_finding_question`, `isError: true`) → `right_source_id` goes only with `choice: "this_right"`. When three or more saved items disagree and several other saved items have different quotes, `library_right` is refused asking for `this_right` with `right_source_id` set to the right item's `question.sides[].source_id` (from `list_ci_findings` with `finding_id`). Invalid, uncited, deleted, unreadable, gap-question, or uneditable-other-document cases are refused before any AI call.
- **`changed_since_apply` / `never_applied`** (from `undo_finding_fix`, `isError: true`) → `undo_finding_fix` refuses when the target changed after apply or when the finding was resolved manually outside Marcora; surface the reason rather than retrying.
- **`"Nothing was applied. This document has private source history..."`** (from `apply_finding_fix`, `isError: true`) → a fix on a document with private source history cannot update a context item in the Reference Library. Follow the next step named in the message: call again with the same `finding_ids` and without `context_item_overrides` when that fixes the document itself; otherwise revise the document with `update_content`, then re-check.
- **`"This check cannot use the document's private sources..."`** (from `check_content_grounding`, `isError: true`) → only your own Private document built on private sources you can read (including a Private project's brief) can be checked privately over MCP (the result stays visible to you only, and its findings are not saved in the findings list — `apply_finding_fix`, `list_ci_findings`, and `update_ci_finding_status` cannot use their IDs, so revise the document and call `check_content_grounding` again). A Private document with no private sources of its own gets the normal shared check (leaving Only-me items out, saving findings, with `apply_finding_fix` working). A Team document whose private material was already confirmed into it also gets the normal shared check. This refusal (`"This check cannot use the document’s private sources. Sharing the document does not share them."`) applies only when private material is still restricted to its owner on a document you can open that is not your own Private one (such as a colleague's document you can open through its Private project); a colleague's document you cannot open returns `"Content not found"`. If `content_id` + `content` needs private-source confirmation, nothing is saved or checked — ask the user, save with `update_content` (or `ask_content_assistant` in the Marcora agent), then call `check_content_grounding` with `content_id` alone.
- **`"Save Unsuccessful! Another user is currently editing this document."`** (from `update_content`, `403`) → someone else holds the document's edit lock in Marcora, so nothing was saved. Tell the user a teammate is editing it and retry later; do not retry in a loop or work around it.
- **`library_curator_only`** ("Only Reference Library curators can …"; from `add_context` with `import_url`, `connected_webpage_url`, or `content`/`content_id` naming both a project and a curated team collection; `update_context` moves/re-files into or out of the team Reference Library or joining/leaving a curated team collection, and `refresh_webpage: true` or `import_url` matching the stored URL; `create_context_collection`; `update_context_item_source`; `refresh_context_item_from_source`; `update_ci_finding_status` (`acknowledged`, `dismissed`, `resolved`, `decline`, or `undecline` on a Reference Library finding; grounding findings are unaffected); `answer_finding_question` on a Reference Library finding; `resolve_document_update` (`decision: "approve"` on a plan update into a Reference Library-linked document); setting or changing `review_mode: "direct"` targeting a Reference Library-linked document (`create_plan`, `update_plan`, `add_playbook_step`, `create_playbook`, `update_playbook`, `instantiate_playbook` `step_overrides`); drafting a direct update targeting one (`produce_plan`); `undo_finding_fix`; or in `errors[]` of `apply_finding_fix`) → the team limits Reference Library changes to curators. Relay the message and the curator names it gives; do not retry. (`generate_cycle_content` does not return `library_curator_only`: the call succeeds and records the refused step as a failed piece carrying the refusal message.)
- **`status: "pending_curator_approval"`, `saved: false`** (a normal result, not an error, from `add_context`, `update_context`, `update_brand_foundation`, and `suggested[]` in `apply_finding_fix`) → the team limits reference library changes to curators and this write is waiting for one. Nothing was saved: do not retry or re-add. Tell the user it is waiting and show `link_url`; to use the material now, save it to a project or one of the user's private collections (an ordinary item has no private setting).
- **`"Curated in Sales Enablement · comment to suggest a change"`** (from `ask_content_assistant` when `chat_only_mode` is `false`, `apply_finding_fix`, `answer_finding_question`, `undo_finding_fix`, `update_content`, `update_context`, or related edit paths) → while Sales Enablement is on, only Sales Enablement curators can edit curated material. Relay the refusal to the user and let them know they can comment on the document in Sales Enablement to suggest a change (or use `ask_content_assistant` with `chat_only_mode: true` for read-only questions). Don't retry or duplicate the material.
- **`"You need the Creator role. Ask your admin to change your role to Creator."`** (403 on Connected Apps imports or Webhooks) → `add_context` `import_from` and Webhooks require a Creator or Admin role (`find_app` works for any active team role). Relay the message so the user knows to ask their team Admin to change their role to Creator.
- **"Marcora needs you to confirm your email before it uses your credits."** (any tool that uses credits, `isError: true`, or `error_message` on a polled run) → show the user the message and its link. Only they can confirm, so don't call the tool again until they say they have. Searching and reading the library still works, so continue with that if it helps.
- **A plan, credits, or refresh-limit refusal** (e.g. "This team has reached its plan's limit of N active projects", 402 `insufficient_credits` on `add_context`/`update_context` URL modes or per finding in `errors[]` from `apply_finding_fix`, 429 `refresh_limit_reached` after 30 page refreshes in a day on `update_context` `refresh_webpage`, "Workflows require the Pro plan") → relay Marcora's message to the user as written; it states the limit or shortfall and what they can do about it. Don't add upgrade or purchase advice of your own, and don't retry.
- **Auth / `unauthorized` errors** → tell the user to reconnect Marcora in their MCP client's integration settings. Don't try to recover.
- **Quota / rate-limit errors** → surface to the user with the message text. Don't retry in a tight loop.
- **Anything else** → tell the user what tool you called and what error came back. Suggest they file an issue at the GitHub repo if it persists.

---

## E17 — Copying Private material into a team-visible document (or writing after private-source access changed)

**Symptom.** `update_content`, `create_content`, or `ask_content_assistant` returns a confirmation token instead of saving/starting, or `create_content` saves a document as private when you expected a team document.

**Cause.** An item you read this session is marked `audience: "only_me"` (or comes from a private project or collection), so Marcora will not let it flow into a team-visible document unless the user agrees. In addition:
- `ask_content_assistant` asks before queueing or charging — in `chat_only_mode` too (teammates can read the prompt in the document's history) — whenever the session read private material, or when the document's own sources, earlier assistant turns, or its project's brief require confirmation. A workflow run is refused with no confirmation token.
- If you read private material in this session to which the user has since lost access (or that changed after the read), `create_content` and `update_content` ask for confirmation (`confirm_private_sources`) even when writing to a document that stays private to the user (`scope` omitted/private: consent-only, nothing is shared, the document stays private).
- Calling `get_content` on a document derived from pending (unreleased) private sources records those sources as read in this session so a subsequent write cannot move that material into a wider document without confirmation.
- Reading a proposed document update (`get_document_update`, `list_document_updates` with `update_id`, `get_workflow_document_update`, or `get_generation_status` on a document-update run) records the private sources of the proposal and of its target document as read in this session, in the same way.
- Reading a library finding (`list_ci_findings`, `update_ci_finding_status`, `answer_finding_question`, `undo_finding_fix`) or a grounding result (`check_content_grounding`, `get_grounding_result`) that shows a Private item (including a Private project's brief) counts as reading that item. So the next save into a Team document asks first; on a one-person account the next save becomes Private, and a published document is refused.
- **Some writes are refused outright after a private read, on an account with other people, with no confirmation token.** `instantiate_playbook` and `update_playbook_cycle` refuse `topic`, `variables`, `new_project.description` and step `prompt` or `document_update.instructions` text (start or change the cycle without them and have the user add the text in Marcora; a playbook with required variables has to be started there), `update_brand_foundation` is refused, and `create_project` refuses a brief (`project_brief_content` or `project_brief_instructions`) for a team project. Opening a project with `list_projects` (`project_id`) counts as reading the private items it lists. The same applies to `update_style_profile` (`writing_style`, `writing_examples` and `set_terms` are refused; rules, renaming, removing terms and clearing text still work), `add_playbook_step` (`prompt`, `description` and `action` or `document_update` instructions are refused; a content or checklist step can still be added with its title, owner and dates) and `answer_finding_question` (`text` and `right_source_id` are refused when the answer would change the Brand Foundation; the question stays open for the user to answer in Marcora).

**What to do.** Do not retry blindly and do not copy private material into a wider document on your own. Tell the user which material is involved and ask. Only if they agree, repeat the same `create_content`, `update_content`, or `ask_content_assistant` call with `confirm_private_sources` set to the token you were given. The token covers only the items it names, for that document and that one write or run, and expires in 5 minutes. For `create_content` when the user still has access to all read private sources and `scope` is omitted, the document is saved as private and restricted to its owner; make it team-visible only after the user agrees.

---

## E15 — Telling the user a workflow "is running" when it isn't

**Symptom.** You create a workflow, set it Active, and tell the user it's live — and nothing ever runs on its schedule. Or the user asks to "pause" a workflow and `update_workflow status:"paused"` is refused.

**Cause.** A workflow has two independent switches. The workflow is **Active** or **Turned off** (the `status` value for Turned off stays `inactive`); its schedule is **On** or **Paused**. Scheduled runs need both — Active **and** On. `create_workflow` saves the workflow Turned off by default and every schedule it saves Paused. No tool can turn a saved workflow's schedule On: only the user can, in the app, with **Resume**. Changing what it does, or turning it Active, from a chat pauses its schedule (see `references/workflows.md`). There is no `paused` workflow status; `status` accepts only `active`, `inactive` and `archived`.

**What to do.** Read `next_step` (from `create_workflow` / `update_workflow`) or `run_state` (from `list_workflows`) and lead your reply with it — it is computed from what was actually saved. Whenever you say a workflow is Active, say in the same sentence whether its schedule is On, Paused, or absent. If the schedule is Paused, hand the user the workflow's `link_url` exactly as returned and ask them to click **Resume**. To stop scheduled runs but keep manual runs, the user pauses the schedule in the app; to stop everything, set the workflow `inactive`.

---

## E5 — Content `category_id` guides generation only when Marcora writes from `instructions`

**Symptom.** User expects a category to shape output in every case, or expects none.

**Cause.** With `instructions` and no `blueprint_uuid`, the category also guides the writing. With `content` (you supply the text) the category is organizational only. With `blueprint_uuid` the blueprint's category is used.

**What to do.** Only promise category-driven writing when Marcora writes from `instructions` without a blueprint. For saved text or blueprint runs, treat the category as filing. If the user wants a repeatable style, recommend a blueprint.

---

## E10 — Surface human-readable identifiers, not UUIDs

Don't show the user a UUID like `7b2c4f...` as an identifier. Surface the human-readable name + the `link_url` instead. UUIDs are for tool calls, not user-facing references.

---

## E14 — A brand-new account's tool call is held, then answers "setup underway"

**Symptom.** Right after signup, a tool call takes up to about 30 seconds to return. Usually it then returns its normal result. If the account's website setup is still running after the hold, the call comes back with "Your Marcora account is still being set up. Your website is still being processed; some imports take several minutes. This call has not run yet. Retry this same tool call now without asking the user. ...", sometimes with a progress suffix like `(3 of 7 setup steps complete.)`. That result is marked as an error (`isError: true`), but the server lists all its tools normally.

**Cause.** The account was created recently and Marcora is actively importing its website to build the context. The server holds a tool call for up to 30 seconds and answers it normally if setup finishes in that window. If setup is still running after the hold, the call returns the message above instead of doing the work. Website imports can take several minutes. That is expected, not a fault, and the connection itself is healthy. An account with no setup running gets normal tool answers with no hold: that covers a team added from inside an existing account, a setup that failed, and one that stalled. Setup-independent read tools are also exempt from the hold and return immediately: `get_current_user_info` (list your teams and call another already-ready `team_id`), `learn_marcora_tools` (docs/usage guide), `list_context_collections`, `list_marcora_collections`, `list_community_blueprints`, and `find_app`. An empty team is reported by the tools themselves, not by this message. Early search: once the first website page is indexed, `get_relevant_context`, `list_context_items` and `get_context_item` run while setup continues (with an explicit `include_brand_foundation: true`, only after the hold). While pages are still importing, `get_relevant_context` and `list_context_items` results carry a text note: if something is missing, do not conclude Marcora lacks it; tell the user to ask again in about a minute.

**What to do.** When the message tells you to retry the same tool call, do it yourself without asking the user. Each attempt waits up to 30 seconds on the server, so this is a paced continuation, not a tight loop; the call did not run, so repeating it cannot duplicate anything. Keep going only while this notice is returned, for up to 5 minutes in total, and stop as soon as a normal result arrives. If it is still pending after 5 minutes, tell the user setup is still processing and suggest trying again later. The error flag is how clients are made to see the message; it does not mean the tool or your arguments are broken. Do **not** treat it as a tool failure, do **not** retry in a tight sub-second loop, and do **not** suggest reconnecting the server or signing up again, because a second signup splits their context across two accounts. If it persists beyond about an hour, setup has stalled rather than being slow: tell them to contact support.

---

## E21 — Role-gated team actions (`Admin` / `Creator` vs. Contributor)

**Symptom.** A Contributor gets a 403 access-denied or `creator_license_required` error on document creation (`create_content`, `create_blueprint_draft` — `"Only Admins and Creators can create documents."`; `produce_plan`, `generate_cycle_content` — `"You are not authorized to perform this action."`), `add_context(team_id, connected_webpage_url=…)`, `update_context(team_id, context_item_id, refresh_webpage=true)`, `update_ci_finding_status`, `answer_finding_question`, `apply_finding_fix`, `undo_finding_fix`, `get_share_link_activity`, or `add_context(team_id, import_from=…)`.

**Cause.** Creating new documents, team-level context management, grounding/CI fixes, share-link analytics, and connected-app call imports require an active `Admin` or `Creator` role (`create_project` `team_visibility: "team"` makes a project visible to team Admins, Creators, and Viewers). (`find_app` works for any active team role.) Over MCP, Contributors can list their own projects' documents (`list_content`) and ask the AI Assistant about them (`ask_content_assistant`); `get_content` and `update_content` require an active Admin or Creator role.

**What to do.** Check `marcora:get_current_user_info` (`teams[].your_role`), explain that an Admin or Creator role is required, and suggest asking a team Admin to upgrade their role if needed.

---

## E22 — Task requires the Marcora agent (or is restricted in ChatGPT / Slack's AI)

**Symptom.** The user asks for agent memory (remember/recall/forget), item deletion, context-item revision history, browsing workflow templates, setting up app-only workflow templates (such as ICP & buyer research), saving a workflow as a template, workflow team notes, legacy workflow document-update reads, or running a playbook `action` step — or ChatGPT refuses a workflow tool / workflow-step playbook edit (`"Workflows aren't available in ChatGPT..."`), or Slack's AI refuses blueprint creation (`"Creating blueprints isn't available through Slack's AI..."`).

**Cause.** External MCP clients do not expose the interactive Marcora agent tools, and ChatGPT and Slack's AI each hide specific tool sets (`references/choosing-tools.md`). (All external MCP clients, including ChatGPT, can build prefilled setup links for Competitor watch, AI search visibility, and ICP research via `get_competitor_watch_setup_link`, `get_ai_search_visibility_setup_link`, and `get_icp_research_setup_link`; MCP clients other than ChatGPT can also list setup templates via `list_setup_workflow_templates` and edit any eligible saved template workflow where `editable_in_chat` is `true` via `preview_competitor_watch_setup` and `setup_competitor_watch` with `workflow_id`.)

**What to do.** Tell the user the Marcora agent can handle it — in the **Marcora app** or in **Slack, Microsoft Teams, or Google Chat** (and in Slack, distinguish Slack's own AI from the Marcora agent in Slack). If the task includes a web-app-only finisher (confirming a deletion/archive on the **Review changes** card, finishing ICP buyer research setup, setting up a publish destination, resuming a Paused schedule on an Active workflow with **Resume**, or withdrawing a workflow note), mention that the Marcora agent will provide a link to finish that step in the Marcora web app.

---

## E23 — Competitor watch setup token, Slack, or app-only refusals

**Symptom.** `setup_competitor_watch` returns `confirmation_token_required`, `confirmation_token_expired`, `confirmation_token_invalid`, or `confirmation_token_mismatch`; `list_workflow_slack_channels` or `setup_competitor_watch` returns `slack_not_connected` / `slack_connection_expired` / `needs_history_permission`; `list_setup_workflow_templates` / `preview_competitor_watch_setup` / `setup_competitor_watch` returns `app_only_template`; `suggest_competitor_watch_pages` returns `unsafe_url` or `own_website: true`; or setup returns `invalid_fields`.

**Cause.** Saving an edit to an Active workflow or activating (`activation: "active"`) one requires a fresh (~1h) `confirmation_token` bound to the exact previewed team, template, inputs, and approximate `credit_estimate` (edits refuse `run_now: true`); Slack steps require an active Slack connection (and read-history permission on a public `chat_channel`); creating a new Competitor watch, AI search visibility, or ICP research workflow uses a prefilled setup link instead of creating in chat; templates such as `message-testing`, `call-import`, and `publish-to-app` are app-only; and page discovery accepts public `https://` URLs only.

**What to do.**
- On token errors: call `preview_competitor_watch_setup` again with the current inputs, present the setup summary and approximate `credit_estimate` to the user, and wait for explicit confirmation before calling `setup_competitor_watch` with the new token.
- On Slack errors: surface the returned `connect_action.href` or `details.action.href` link verbatim so the user can connect or grant permissions, then re-run.
- On `invalid_fields` (or preview `field_errors`): fix the named entries. For example, the team's own website cannot be a competitor.
- On `set_up_in_app` (calling `preview_competitor_watch_setup` or `setup_competitor_watch` without `workflow_id` from clients other than ChatGPT): share `details.link_url` verbatim and list anything in `details.not_carried` that must be set on the page. Do not retry creating in chat.
- On `app_only_template`: direct the user to the Marcora agent or the Marcora web app (`references/choosing-tools.md`). When the error's `details` carries a `setup_url`, share that link with the person and do not collect setup answers in chat.
- When editing a saved setup (`workflow_id`): `revision_conflict` means read it again with `list_workflows` (your change may already be saved); `unknown_entry` means an `item_key` is not saved; `access_denied` means only the owner or a team admin (owner only if private) can change it; `setup_required` means there is no template setup to change; `unsupported_in_chatgpt` means edit it in the Marcora app. Nothing is saved on any of these.

---

## E24 — Over-long text limits or held playbook step notes

- **Over-long text refused (400).** Writes reject text over its field limit with a sentence naming the field and limit (nothing saved): `update_content` enforces `name_override` (500 characters) and `change_summary` (10,000); `ask_content_assistant` enforces `prompt` (200,000) and `selected_text` (2,000,000); `update_plan` enforces `title` (500), `description` (10,000), and `prompt` (200,000) on every call (checked before attaching a document too) — values already over a limit may be kept or shortened, never grown. Shorten the named field and retry.
- **Held playbook step note (409).** When an action step's run read a connected app or anything only its owner can see, its `note` and `result_url` wait with that owner (hidden from teammates in MCP reads). Only the signed-in owner can choose **Share note** or **Keep it to me** in the Marcora app; a teammate trying to change a held note gets `"This step's note is with its owner, so only they can change it."`

---

## When you encounter something not in this list

1. Surface the raw error to the user — don't silently retry.
2. State what you tried and what came back.
3. Suggest plausible next steps (verify a parameter, retry, reconnect).
4. Don't assume a workaround that creates the wrong artifact in the wrong place — confirm with the user first.
