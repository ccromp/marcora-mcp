# The Marcora object model (long form)

Read this when you need the precise definition of a Marcora object, how objects relate, their lifecycle states, or how generation layers context. SKILL.md carries the short version.

---

## The Marcora object model

These are Marcora's core nouns. Internalize them before calling any tool.

- **Content** — A document. The unit of output. Created by `marcora:create_content`. Two ways to create one with the same tool. The default: you write the piece yourself from the team's context (`get_relevant_context`) and, only when the user asks to save it in Marcora, pass `content` only, which saves your text verbatim. The alternative is Marcora's own writer: pass `instructions` (Standard by default: one pass, sync without a blueprint, about 45 s to 3½ min; `generation_mode: "multi_model"` for Extra polish writes the draft then revises its own draft, async), or `instructions + blueprint_uuid` for blueprint-driven generation (follows the saved pick of the plan in `plan_id`, then the Blueprint's setting, else Standard; async, returns a `generation_id` plus the draft's `content_id` and `link_url` at start; the draft saves itself when generation completes, and you poll `get_generation_status` until `completed`). When the user names a Blueprint or writing template, or picks one from the list, read it with `include_writing_package: true`, call `get_relevant_context`, and write it yourself from `writing_package` (keep its structure, length and every part; do not save with `create_content` unless the user asks, and never pass `blueprint_uuid` with `content`). Use `instructions` only when the user asks Marcora to write it or a plan is being fulfilled.
  **A document's name comes from the first line of its content — there is no title parameter.** On the `content` path, start the markdown with `# <Title>` on the first line (a heading is recommended, not required; without one, the first line of text is used). On the `instructions` path, state the wanted title inside the instructions text. Never send `content` and `instructions` together (that is rejected), not even to carry a title. The name keeps following the first line unless someone locks it with `update_content name_override`.

- **Blueprint** — A reusable AI template that defines structure, tone, and instructions for a content type (case study, launch one-pager, weekly newsletter, etc.). Has Blueprint DNA — a structural/tonal analysis Marcora uses to guide generation. For a *campaign* (blog + email + in-app), use one Blueprint per document, set up as steps in a playbook.

- **Project** — A workstream container. Groups related content + project-scoped context items + (optionally) a project brief. One project per initiative (a launch, a campaign, a positioning exercise). Projects have **members** (`owner` / `editor` / `viewer`) and a separate **Contributor** role for project-only stakeholders.

- **Project brief** — A piece of Content pinned inside a project as its strategic anchor, and the project's **authoritative** statement of premise, scope and the decisions already taken. Surfaced prominently in the project UI. **Read it before doing substantive work in the project** (see "Working inside a project" in `references/projects-and-briefs.md`). Set at project creation via `create_project` — `project_brief_instructions` (Marcora writes the brief from your prompt) or `project_brief_content` (your finished text, saved as-is) — or on an existing project via `update_project(team_id, project_id, project_brief_id=<content uuid>)`. The latter attaches a document that is in no project; one already in this project just becomes the brief; one in another project is refused and has to be moved here first (`update_content` with `project_id`). Inside the Marcora agent and workflow runs `update_content` isn't available: ask the user to move it in the Marcora app.

- **Context item** — A reference document (brand guidelines, persona research, competitor analysis, product spec, customer interview) that informs AI generation. Lives in one of three places:
  - **Reference Library** — top-level, team-wide. Created by `add_context` with no `project_id` and no collection (`collection_ids: []`, `collection_id: null`). Filtered by relevancy at generation time. An item is either in the Reference Library or in one or more Context Collections (`collection_ids`, `collections`, with `collection_id` set to the primary collection) — never both. Private collections and call transcripts stay single-collection.
  - **Project context** — scoped to a single project. Created by `add_context` with `project_id`. Always pulled in for that project's generations.
  - **Document-specific** — one-off chips passed at generation time as `collection_ids` or `dimension_option_ids` on `create_content`. Not persisted as reusable context.

- **Brand Foundation** — The team's company overview, brand voice, writing style, and writing examples. Read with `marcora:get_brand_foundation`. Always pulled into every content generation. You don't need to read it manually before generating.

- **Context Collection** — A folder for organizing reference items. Optional. Can be private to the creator or shared with the team. A context item can belong to multiple shared team collections at once (`collection_ids`, `collections`, with `collection_id` set to the primary home collection). A project can have **default collections** automatically attached to its generations.

- **Targeting dimension** — A categorical attribute (Buying Stage, Persona, Industry, Product, Capabilities). Each has selectable **options** (e.g. Persona: VP Marketing, Director of Sales). `Product` and `Capabilities` dimensions are a tree: `list_targeting_dimensions` gives each option a `parent_option_id`, `description`, and a `path` (e.g. `Pipeline Pulse › CRM sync › HubSpot`). Pass *option* IDs (not dimension IDs) as `dimension_option_ids` to shape generation, or boost context search, for an audience, product or capability. Use `update_targeting_dimensions` only when the user wants to add or edit dimensions or options (check `list_targeting_dimensions` first to avoid duplicates and get IDs); never reshape or reorganize an existing tree unasked. Tree rules: at most 3 levels, only `Capabilities` options under a `Product` or another `Capabilities` option, no cycles, descriptions at most 300 characters. Deletes are done in the Targeting editor in the app.

- **Content category** — A taxonomy slot for blueprints and content (GTM Strategy, Product Launch, Sales Enablement). Required when creating a blueprint, optional when creating content. When Marcora writes from `instructions` without a Blueprint, the category's system prompt introduction also guides the writing; with `content` it only files the document, and a Blueprint run uses the Blueprint's category.

- **Workflow** — A reusable, multi-step process the user can run on demand or on a schedule. Owns the workflow tools (`create_workflow`, `update_workflow`, `run_workflow`, `list_workflows`, `get_workflow_runs`). See `references/workflows.md` for the output-destination, scheduling, and dedup patterns.

- **Content Plan** — A tracked content idea/intent on the plans board, moving through stages Suggested → Accepted → In_Process → Complete (or Dismissed). Created by `create_plan`, produced into a real Content document by `produce_plan`. Interactive plans follow the person's default visibility (`private` or `team`); proactive/automated sources stay `private`. See `references/plans-and-playbooks.md`.

- **Playbook** — A reusable, ordered template of content-plan items ("save a repeatable content sequence"). Instantiated into a batch of plans by `instantiate_playbook`, optionally anchored to a date. **Team-visible by default.** See `references/plans-and-playbooks.md`.

### Relationship map

- A **Project** contains many **Content** items and many **Context items**, plus optionally one **Project brief** (which is itself a Content item, pinned).
- A **Content** item may belong to a Project (`project_id`) and may be generated from a **Blueprint** (`blueprint_uuid`).
- A **Context item** is either in the top-level **Reference Library** (`collection_ids: []`, `collection_id: null`) or in **one or more Context Collections** (`collection_ids`, `collections`, with `collection_id` set to the primary collection) — never both. Project placement (`project_id`) and collection placement are independent for ordinary context items: an item can belong to a project and to one or more collections at once (calls stay single-destination: either a project or one collection; a call can't be filed in the Reference Library).
- The **Project brief** is a Content item, attached to the project and pinned as its brief. It is NOT a context item — different model, different tool. That is also why relevancy search never surfaces it as a chunk: it reaches you as a dedicated `project_brief` block instead.

### Lifecycle states worth knowing

- **Content `stage`**: `in_progress` (being generated or edited) → `ready` (final).
- **Async generation `status`**: `pending` → `gathering context` → `processing` → `completed` (or `failed`). Applies to blueprint/Extra polish `create_content`, `produce_plan`, `create_blueprint`, `create_blueprint_draft`, and `finalize_blueprint_draft` (AI Assistant runs use `ask_content_assistant` / `apply_finding_fix` and terminate at `complete`). Poll `marcora:get_generation_status` until `completed` (or `complete`).
- **Project `status`**: `active` or `archived`. `Project visibility`: `team` or `private`.

---

## The four-layer context model

When `marcora:create_content` runs **inside a project**, Marcora automatically layers (these are the in-app labels — quote them when explaining context):

1. **Brand Foundation** — *"Includes your company's core context such as company overview, brand voice, and writing style."* Always on. (Pulled internally — you don't fetch it.)
2. **Reference Library** — *"Includes your website content, plus any other context and messaging documents you've added."* Always on. Relevancy-scored against the prompt.
3. **Project Context** — *"Includes project brief and any project-specific context items."* Always on **inside a project**. Both the brief and project context items count; project items are searched against the prompt (up to 10 relevant passages), not included whole.
4. **Context Collections** — User-toggleable per generation via `collection_ids`. A project can have default collections.

Outside a project, only layers 1, 2, and 4 apply.

**Implication:** don't repeat brand voice in your prompt (Layer 1 has it). Don't re-explain a project's strategic angle (Layer 3 has the brief). Your prompt's job is the one-off signal for *this* document — through `dimension_option_ids` (audience, product or capability) or one-time `collection_ids`.

---

## Glossary

- **Blueprint** — Reusable AI content template.
- **Brand Foundation** — Team-wide voice/style/examples context. Auto-injected into every generation.
- **Content** — A document. The unit of output.
- **Context item** — A reference document used to inform AI generation.
- **Context Collection** — Optional folder for organizing context items.
- **Content category** — Taxonomy slot; with `instructions` and no blueprint the category also guides the writing.
- **Project** — A workstream container.
- **Project brief** — A Content item pinned as a project's strategic anchor.
- **Reference Library** — The team-wide top-level set of context items.
- **Targeting dimension** — Categorical attribute (Persona, Industry, Buying Stage…) with selectable options.
- **Workflow** — Reusable multi-step process run by a background agent. See `references/workflows.md`.
- **Content Plan** — A tracked content intent on the plans board (Suggested → Accepted → In_Process → Complete). See `references/plans-and-playbooks.md`.
- **Playbook** — A reusable, ordered template of content-plan items, instantiated as a batch. See `references/plans-and-playbooks.md`.
