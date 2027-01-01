# Generate content

Read this before calling `create_content`, or when following up on a generation that is still running.

---

### Workflow 1 — Generate content (the everyday case)

**Goal.** Produce a piece of content for the user, optionally inside a project, optionally targeting an audience.

**The default: you write it.** When the user asks you to write, draft or create something (and, optionally, to save it to Marcora), write it yourself from the team's context, and save it with `content` only when the user asks to save it in Marcora. When the user names a Blueprint or writing template, or picks one from the list, read it with `list_blueprints` (or `list_community_blueprints`) passing its ID and `include_writing_package: true`, call `get_relevant_context`, and write it yourself following the returned `writing_package` (save with `content`, no `blueprint_uuid`, only when the user asks to save it in Marcora). Marcora's own writer (`instructions`) is for two cases only: **(a)** the user asks Marcora to write or generate it, or **(b)** a plan is being fulfilled. Do not go looking for a blueprint on every request, and do not hand a plain "write X" to the generator.

**Preconditions.** Creating documents requires an **Admin** or **Creator** role on the team (Contributors and Viewers are refused with `"Only Admins and Creators can create documents."`). If the user mentioned an initiative and you don't already know the project, fetch it first.

**Steps — you write it (the default).**
1. If the user mentioned an initiative and you don't already know it: `marcora:list_projects`. If they want the piece scoped to it, keep the `project_id`.
2. `marcora:get_relevant_context` with a `prompt` describing the piece on the first call of the conversation (it includes the Brand Foundation by default; pass `include_brand_foundation: false` on later calls). Pass `project_id` when the piece belongs to a project (the first call returns the project's brief — read it; your draft must not contradict it; when Style rules are on, `brand_foundation.elements.writing_style` / `writing_examples` resolve for that project's profile, with `writing_style_source` / `writing_examples_source`). One response gives you Reference Library chunks and the team's Brand Foundation (company overview, brand voice, writing style, writing examples).
3. If the user names a Blueprint or writing template, or picks one from the list, read it with `marcora:list_blueprints` (`blueprint_uuid`) or `marcora:list_community_blueprints` (`blueprint_exchange_id`) passing `include_writing_package: true`, and follow the returned `writing_package`. That template decides the structure and length of the document, wherever you write it: if you use a document, artifact or canvas tool, those instructions take priority over that tool's advice to keep things short, size the document to the request or leave sections out. Keep every heading, subheading, list, table and quote position the template has, in the same places, and develop each section about as fully as the example does. Where a fact is missing, build that part around what you do know; never invent facts, and never drop the part. Write the piece yourself from what it and `get_relevant_context` returned. To build on existing documents, read them with `marcora:get_content` (find them with `list_content`) and write from them.
4. Do not save the document to Marcora with `create_content` unless the user asks you to save it. If the user only wants a draft, give it in the chat (or document tool) and stop. Only when they ask to save it in Marcora (including "write X and save it in Marcora"): call `marcora:create_content` with `content` only (don't pass `blueprint_uuid` when saving `content`). Start `content` with `# <Title>` on the first line; add `project_id`, `category_id`, and (when overriding the team/project style profile while Style rules are on) `style_profile_id` where relevant. `content` cannot be combined with `instructions` or `blueprint_uuid`, and `reference_content_ids` is rejected with it. Saving your own `content` returns `content_id`, `title`, `link_url`, `audience` (`private` or `team`, read from the saved record — tell the user who can see it from this value, never assume it), optional `kept_private_because` / `source_names` when a Team default stayed `private`, and a confirmation message without echoing the body back.
5. **Hand the user `link_url`** exactly as returned. They open it in Marcora. **Do NOT call `get_content` to fetch the body back** — they review it, not you.

> **Waiting drafts:** a core document draft waiting for approval can still be opened by id (`get_content`) and edited (`update_content`), which leaves it waiting and returns `waiting_draft` (`status: "waiting_for_approval"`, `core_doc`, `approval_url`) and `message`. No tool can approve a draft — give the user `approval_url`.

**Steps — Marcora writes it (the user asks Marcora to write it, or a plan is being fulfilled).**
1. If a Blueprint is wanted and you don't already know its UUID, check both places: `marcora:list_blueprints` (your published blueprints under a `blueprints` array) and `marcora:list_community_blueprints` (the community library: a compact index of `id`, `slug`, `name`, `category`, `is_featured` and `link_url`, filterable by `category` and paged with `next_offset`). Match on the type of document wanted, not shared keywords.
   - **A great match in the user's library:** use it. Mention a community one only if it is a real alternative, with its link.
   - **No great match there, but a community one fits:** read the plausible ones with `marcora:list_community_blueprints` and `blueprint_exchange_id` set to the item's `id` (never its `slug`), then suggest at most three, each with one line on why and its name linked with `link_url`, exactly as returned. Ask whether to import one or go ahead without it. If they say yes (or say they already imported it): `marcora:import_community_blueprint` with that same `id`, then use the returned `uuid` as the `blueprint_uuid` in step 5. It returns the team's existing copy when there is one. Never import without a yes.
2. If you don't already know it: `marcora:list_projects`. If the user mentioned an initiative, propose scoping to it.
3. If the user named an audience, product or capability and you don't already know the option IDs: `marcora:list_targeting_dimensions`. Pick *option* IDs. (If a needed option is missing and the user asks to add it, create it with `marcora:update_targeting_dimensions` first — never invent new dimensions or rearrange existing options without being asked.)
4. **State your plan** in one sentence — naming the blueprint (or "freeform"), the project (or "no project"), the targeting, and the mode and wait: Standard (`quick`, one pass, default unless the Blueprint sets Extra polish) is sync without a blueprint (about 45 s to 3½ min); Extra polish (`multi_model`: writes the draft, then revises its own draft) is async and uses about twice the credits. If credits cover only Standard, Marcora writes Standard instead (reported in `generation_mode` and `generation_mode_note`).
5. `marcora:create_content` with `instructions` + `blueprint_uuid` (if blueprint) + `project_id` + `dimension_option_ids` + optional `collection_ids` for one-off context. **Do not** pre-fetch context with `get_relevant_context` — the `instructions` path pulls all relevant context internally, including the project's brief when `project_id` is set. (This holds only when *Marcora* writes via `instructions`; when you draft the content yourself you DO fetch context first — see "Writing the content yourself?" in `references/find-context.md`.)
6. **If async** (returned a `generation_id`): on the `blueprint_uuid` path, `create_content` also returns the draft's `content_id` and `link_url` at start (the draft saves itself when generation completes, and `link_url` opens it from then on; `multi_model` without a blueprint returns `generation_id` only). Poll `marcora:get_generation_status` every ~30s, surface progress to the user every minute. When `status == completed`, the response includes `content.link_url` and, when recorded, `audience` (plus `kept_private_because` / `source_names` if a Team default stayed `private`). Never assume who can see it when `audience` is absent.
7. **Hand the user `content.link_url` (or the start-time `link_url`).** They open it in Marcora. **Do NOT call `get_content` to fetch the body** — they review it, not you. If the reply (Standard `create_content`, or the completed `get_generation_status`) carries `assumptions`, tell the user each one and that it is a comment by Marcora on the document.

**Validation.** Before saving, sanity-check that `content` is not combined with `blueprint_uuid` or `instructions` (mutually exclusive — pick one mode).

**Output to user.** "Done — your case study is ready: [link]. Want me to share it externally, export to Word, or refine?"

**Narrow exception to "don't pre-fetch context" (Marcora-writes path only).** If the user asks Marcora to write about something narrow and specific that probably isn't in the standard Reference Library (a particular customer name, a specific incident, a niche internal initiative), one targeted `marcora:get_relevant_context` call up front is reasonable — purely so you can ask "I don't see source material on X yet — want to add some before I generate?" Skip the pre-check for broad topics (brand voice, common positioning, generic blog ideas). The model pulls what it needs at generation time.

---

## Recipe C — Async generation followup

**Goal.** Check on (or report) an async document or blueprint generation that's still running.

**Steps.**
1. Recall the `generation_id` from earlier in the conversation. (On the `blueprint_uuid` path, `create_content` also returned the draft's `content_id` and `link_url` at start; `create_blueprint`, `create_blueprint_draft`, and `finalize_blueprint_draft` also return their `blueprint_uuid` / draft `uuid` and `link_url` at start.) If lost, ask the user — `list_content` won't show pending generations.
2. `marcora:get_generation_status(team_id, generation_id)`.
3. Status meanings:
   - `pending` / `gathering context` / `processing` → still working, surface progress.
   - `completed` → hand `response.content.link_url` (or the start-time `link_url`) to the user.
   - `failed` → tell the user why (`response.error_message` when present); offer to retry.
