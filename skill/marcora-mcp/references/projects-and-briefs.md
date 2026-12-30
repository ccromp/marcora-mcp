# Projects and project briefs

Read this before creating a project, setting or editing a project brief, renaming / archiving a project, or doing substantive work inside a project.

---

### Workflow 4 — Create a project

**Goal.** Set up a workstream container for an initiative.

**Preconditions.** None hard-required. If you don't already know the user's projects: `marcora:list_projects` to avoid duplicates.

**Steps.**
1. Ask the user whether to seed the brief now (written by Marcora from a prompt via `project_brief_instructions`, or their own finished text via `project_brief_content`) or set up empty (and add a brief later via Workflow 2). Both paths are fine.
2. **State your plan.**
3. `marcora:create_project` with `name`, optional `visibility` (`team` default | `private`; private projects come with the Business plan; a new Free account includes the Business plan for its first 14 days), optional `project_brief_instructions` or `project_brief_content` (if both are sent, `project_brief_content` wins; `project_brief_instructions` uses credits). The brief is saved with the project's audience: readable by the whole team in a Team project, by its members only in a Private one. When a brief is created, the response includes `project_brief: {name, content_id}` — save the `content_id` so the user can edit the brief later via `update_content`.
4. Offer to add project context items next ("Want to add research / competitor materials to this project's context?").

**Output to user.** "Project created: [link]."

---

### Workflow 2 — Set or change a project brief

**Goal.** Make a specific Content item the strategic anchor of a project.

**Preconditions.** A project (you have the `project_id`) and a Content item (you have its UUID). Both must exist; the user must have Creator or Admin access to the team.

**Steps.**
1. If you don't already know the project's UUID: `marcora:list_projects` to resolve it from the name.
2. If the user said "the doc I just made" and you don't already know the Content UUID: `marcora:list_content` and disambiguate with the user.
3. **State your plan** ("I'll set the brief on \[project] to '\[doc title]'.").
4. `marcora:update_project(team_id, project_id, project_brief_id=<content_uuid>)`. If the document is already in this project, it becomes the brief; if it is in no project, it is attached and becomes the brief. A document in another project is refused: check with the user that it should leave that project, move it with `marcora:update_content(team_id, content_id, project_id=…)`, then repeat this call. Inside the Marcora agent and workflow runs `update_content` isn't available: ask the user to move it in the Marcora app.

**Validation.** None required after the call — the tool returns `success: true` with the updated project record.

**Output to user.** "Brief set: [project link]."

**To edit the brief (not change which doc IS the brief):** use `update_content` on the brief's `content_id`. Discover it via `list_projects(team_id, project_id).project_brief.content_id` (`project_brief` is `null` when the project has no brief) or, when the user just created the project, take it directly from the `create_project` response. **Read the current brief before you rewrite it** — `get_content(team_id, content_id)` for the full body — because `update_content` replaces the body in full.

**Pitfalls — this is the founding misfire that motivated this skill:**
- **Don't** fetch the content with `get_content` and re-create it via `create_content(team_id, project_id=...)` to "put it in the project." That creates a duplicate with a fresh UUID, orphaned from the original. Attachment is a relationship, not a copy. `update_project` handles a document that is in this project or in none; one in another project has to be moved first.
- **Don't** call `list_projects` first to check if the doc is in the project. `update_project` handles a document that is in this project or in none, and refuses one in another project. (If the project *already has* a brief and the user is replacing it, it is worth reading the old one first — `list_projects` then `get_content` — so nothing it settled is lost without the user knowing. That is a read for the user's benefit, not an attachment check.)
- **Don't** use `add_context` to set a brief — `add_context` creates a *Context item*, which is a different object than a Content item used as a brief.

---

### Working inside a project — read the brief first

**Goal.** Before you draft, revise, assess, critique or answer questions about work *in* a project, know what the project has already decided.

The brief is the project's authoritative statement of premise, scope and the structural decisions already taken. The project's other documents and context items may be older than it or contradict it — **the brief wins**. Work produced without reading it is likely to contradict decisions the user has already made.

**Two tools hand you the brief — you only need it once per project per conversation:**
> A project created by a playbook cycle that had a topic gets that topic as its brief (a "Project brief" document the cycle stays linked to), so editing the brief and changing the cycle's topic are the same edit. `list_projects` lists such cycles in `runs` with `shares_project_brief: true`.

1. **`marcora:list_projects(team_id, project_id)`** → a `project_brief` block (`null` when there is no brief). Its entry in `documents` is flagged `is_project_brief: true` and sorted first.
2. **`marcora:get_relevant_context(team_id, prompt, project_id=…)`** → the same `project_brief` block, as the **first** key of the response, when the project has a brief. `include_project_brief` defaults to `true`.

**Steps.**
1. On your **first** touch of a project in the conversation, take the brief from whichever of the two calls you make first.
2. Read `content_intro`. If `truncated` is `true`, it is only the opening excerpt — call `marcora:get_content(team_id, content_id)` for the full body **before** doing the work. (This is always a legitimate use of `get_content`.)
3. If `project_brief` includes `settled_facts`, follow the brief's `brief_sentence` over the listed `overrides_library_sentences` in this project only — do not "correct" those facts from the Reference Library. Projects with no settled facts omit `settled_facts`.
4. On **every later** `get_relevant_context` call for the same project in the same conversation, pass `include_project_brief: false` — you already have it. If you got the brief from `list_projects` first, the first `get_relevant_context` call for that project already counts as a later call. The same goes for a brief your environment has already put in your instructions for that project.
5. A **different** project is a fresh start: leave `include_project_brief` at its default for your first call on it.

**When you don't need to read it yourself.** Handing off to `create_content` with `instructions` + `project_id` — Marcora layers the brief in internally (Layer 3 of the context model). Read it when *you* are the one reasoning about the project.

**Output to user.** When the brief shapes your answer, say so in a phrase ("per the project brief, the launch leads with …") so the user can see which decisions you worked from.

---

## Recipe F — Update a project's name / visibility / status

**Goal.** Rename, archive, or change the visibility of a project.

**Steps.**
1. If you don't already know the `project_id`: `marcora:list_projects`.
2. **State your plan** — name the field changing and the new value.
3. `marcora:update_project(team_id, project_id, …)` with ONLY the fields changing (a partial update — omitted fields are untouched).
   - `name` (text)
   - `visibility` enum: `team` | `private`
   - `status` enum: `active` | `archived`

**Note.** Setting `status="active"` requires available active-project usage on the team's plan — call returns a refusal stating the plan's active-project limit if exhausted; relay it as written.

---

## E1 — "Document not found" when resolving a project brief

**Symptom.** `marcora:update_project(team_id, project_id, project_brief_id=<bad-uuid>)` returns `"Document not found"`.

**Cause.** The UUID doesn't match any content document in the team, and this is the error that comes back.

**What to do.** Verify the UUID. Common mistakes:
- Pasting a `project_id` where a content UUID was expected.
- Pasting a project document's numeric id instead of a content UUID.

---

## E2b — The project brief isn't among the chunks

**Symptom.** You searched a project with `get_relevant_context(team_id, prompt, project_id=…)` and none of the chunks come from the project's brief.

**Cause.** The brief is a Content document, not a context item, so relevancy search never indexes it. It reaches you as a separate `project_brief` block instead — on the first call for that project (`include_project_brief` defaults to `true`), or from `list_projects`.

**What to do.** Read the `project_brief` block (and `get_content` when `truncated` is `true`). If you passed `include_project_brief: false` and don't have the brief yet, call again without it, or call `list_projects`.

---

## E7 — Who can read a project's brief, and refusals when you set one

- In a **Team** project everyone on the team can read the brief. In a **Private** project only its members can. "Project" visibility on a document means project members, and on a Team project any admin or creator can join.
- A Team project's brief can't be set to Private or Project-level (`update_content` is refused). To limit who reads it, make the project Private instead: that limits the brief to the project's members.
- Only a document's **author** can turn their own Private document into a Team project's brief, because that lets the whole team read it. On a team with other members, `update_project(project_brief_id=…)` with your user's own Private document is refused until the user agrees. Tell the user the document is Private and that making it the brief lets the whole team read it, ask whether to go ahead, then set the document to `team` with `update_content` and call `update_project` again. If someone else wrote the document, the refusal names the author: ask them. (Someone working alone on an account has nobody to share with, and the call just succeeds.)
- Two refusals can't be cleared with tools: making a Private project Team while its brief is a Private document (the user does that in the Marcora app, where a dialog asks them), and adding a member to a Private project whose brief draws on its author's unreleased private material (the author confirms in the Marcora app, or adds the person from the Members tab there). Relay the refusal's sentence to the user.
- Inside the Marcora agent and workflow runs `update_content` isn't available, so for both document refusals above the user makes the change in the app.

---

## E8 — Featured documents

`marcora:list_projects` (with `project_id`) returns each document with a `featured` boolean. Featured is a person's choice: they star a document in the project in the Marcora app to mark it as one of the project's main pieces of content. Read it to see what the team treats as the project's key content; every other document is simply part of the project's content.

Agents don't set Featured, and there's no MCP tool to change it.

Documents also carry a legacy `purpose` value, kept for compatibility. Ignore it: use `featured`.

**Don't use `purpose` or `featured` to find the brief.** The brief's entry carries `is_project_brief: true` and is sorted first in `documents`; `list_projects` also returns it separately as the top-level `project_brief` block. Use those.
