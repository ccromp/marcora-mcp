# Brand Foundation

Read this before reading or changing the team's Brand Foundation (company overview, brand voice, writing style, writing examples), or linking the user to it.

---

## Recipe H — Read the team's Brand Foundation directly

When Marcora writes (`create_content` with `instructions`) you don't need to call `marcora:get_brand_foundation`: that path pulls Brand Foundation in automatically (Layer 1 of the four-layer model). `create_content` with `content` saves your markdown verbatim and consults no context, so when you write the piece yourself, read the Brand Foundation first (this tool, or `get_relevant_context`, which includes it).

Call it explicitly when:
- The user asks "what brand voice does the AI use?"
- You're generating content *outside* Marcora (drafting a tweet in their voice elsewhere) and need the brand context.
- You're debugging "why does the content sound off?" — maybe Brand Foundation is stale.
- The user wants to update one of the four elements — fetch first with `marcora:get_brand_foundation({ team_id, elements: ["<element>"] })` so the user can confirm what's being replaced, then call `marcora:update_brand_foundation`.

Returns structured JSON with per-element fields (`company_overview`, `brand_voice`, `writing_style`, `writing_examples`), plus a `link_url` that opens the Brand Foundation section in Marcora. Pass `elements` to scope the response; omit to return all four. Empty string is returned for any element the team has not filled out yet.

**Brand kit (`brand_kit`, read-only).** When the team has a logo or brand color saved, the response also includes `brand_kit: { logo_url, logo_kind, logo_tone, colors: { main, second, accent } }` (even when `elements` is passed). It is absent when the team has neither (or if the brand kit cannot be read), so do not assume every team has one. `logo_url` opens without signing in; `logo_kind` is `"horizontal"`, `"icon"`, or `null`; `logo_tone` is `"normal"`, `"darkened"` (a darkened copy for light backgrounds), `"mixed"` (needs a dark plate behind it), or `null`; each color is uppercase `#RRGGBB` or `null`. There is no MCP tool to edit `brand_kit` — Admins change it in **Team settings > Branding**.

---

## Recipe H2 — Update a Brand Foundation element

When the user wants to change one of the four Brand Foundation elements:

1. Read the current value: `marcora:get_brand_foundation({ team_id, elements: ["<element>"] })`.
2. Confirm with the user what's being replaced (Brand Foundation shapes every generation — unintended overwrites are costly).
3. Write: `marcora:update_brand_foundation({ team_id, element: "<element>", content: "<new markdown>" })`. Always full-replace — no patch semantics.
4. Hand the user the `link_url` from the response — it opens the Brand Foundation section in Marcora. Use it **exactly as returned**; never build a Brand Foundation URL yourself. There is no `/brand-foundation` route (a hand-built link 404s and bounces them to `/home`, losing the chat).

**Pending curator approval.** If the result has `saved: false` and `status: "pending_curator_approval"`, the team limits reference library changes to curators and nothing was changed yet. Do not retry. Tell the user it is waiting for a curator; in this case `link_url` opens the waiting suggestion, not the Brand Foundation section.

Per-element character limits: `company_overview` 10,000; `brand_voice`, `writing_style`, `writing_examples` 20,000 each. Overflow returns an input error naming the limit, and nothing is saved.

---

## Recipe H3 — Style rules and style profiles

Style rules are the team's writing conventions (dashes, spelling, numbers, never-use terms and more), kept as **style profiles**: House style is the team default, and other profiles can build on it. They are rolling out team by team. **They exist for a team only when `get_brand_foundation` returns `style_profile`, `style_profiles` and `can_edit_profiles`.** If those fields are absent, the team has no Style rules yet: do not call the style tools or offer them. If a style tool returns "not available for this team yet", say so plainly and continue without it.

- **Read the profile to write by:** `get_brand_foundation({ team_id, project_id })` returns the project's profile in `style_profile` (House style if the project has none); pass `profile_id` instead to read a specific profile. When Style rules are on, `writing_style` and `writing_examples` also resolve to the selected profile's text, with `writing_style_source` and `writing_examples_source` (`"house"` or `"profile"`). `get_relevant_context` also carries `style_profile` and resolves `brand_foundation.elements.writing_style` / `writing_examples` (with `writing_style_source` / `writing_examples_source`) for its `project_id` when the Brand Foundation is included. When you write the piece yourself, follow its `rules`, `terms`, and resolved writing text.
- **Check a draft:** `marcora:check_style({ team_id, text })` (add `project_id` or `profile_id`, not both; `content_type: "social"` for social posts). It is free and stores nothing. Use `exact.text` (every safe fix applied), then fix the `reword` and `flag` issues yourself. Offsets are UTF-16 positions in the text you sent.
- **Create, rename, or change a profile:** `marcora:update_style_profile({ team_id, profile_id, name, rules, set_terms, remove_terms, writing_style, writing_examples })`. To create a new profile (up to 10 including House style; unique name ignoring case; delete or reuse in Marcora at the cap), omit `profile_id` and pass `name` plus optional `rules`, `set_terms`, `writing_style`, and `writing_examples` (`remove_terms` and `null` rule values are edit-only). To edit or rename an existing profile, pass its `profile_id` from `style_profiles` and any changes (including `name` to rename a variant; House style cannot be renamed): it overwrites what is there, so in outside AI tools say what will change and confirm with the user first (in Marcora web chat, creating or editing shows an approval card and saves nothing until confirmed). Check `can_edit_profiles` before offering it. On edit, a `null` rule value clears the rule. `writing_style` and `writing_examples` (max 20,000 chars) apply to variant profiles only (`null` or `""` clears back to House style); edit House style text via `update_brand_foundation`.
- **Give a project or document its own profile:** `create_project`, `update_project`, `create_content`, or `update_content` with `style_profile_id` (from `style_profiles`). On `update_project` or `update_content`, `style_profile_id: null` resets to House style (or project/House on documents); on `update_content` it does not rewrite document text.

---

## Recipe H4 — Bring your brand setup into Marcora

Move a brand setup from another AI writing tool into Marcora (Brand Foundation, style profiles, Targeting personas, product tree, and reference library context items).

1. **Read the current setup.** Call `marcora:get_brand_foundation({ team_id })`, `marcora:list_targeting_dimensions({ team_id })`, and (if filing into collections) `marcora:list_context_collections({ team_id })`. Style rules exist only when `style_profile`, `style_profiles`, and `can_edit_profiles` are returned. When they are, read each profile by calling `marcora:get_brand_foundation({ team_id, profile_id })` for each `profile_id` in `style_profiles` so the plan can show what will change. Don't search, list or open context items in this chat (`marcora:list_context_items`, `marcora:get_relevant_context`, `marcora:get_context_item`), not even to look for an earlier backup. On an account with other people, once a result includes one of the user's Private items (a name in a list is enough), Brand Foundation text and a style profile's `writing_style`, `writing_examples` and `set_terms` are refused for the rest of the session. Write nothing in this step.
2. **Gather material.** Accept pasted text or attached exports: brand voices/tones, style rules and terms, audiences/personas, products and features, knowledge files (positioning docs, one-pagers, case studies, FAQs), and 3–5 writing examples. If the user asks you to use their browser and your client supports it, open the tool they are leaving while they are signed in and collect those materials.
3. **Map and check limits.**
   - **Brand Foundation** (`update_brand_foundation`, full-replace): `brand_voice`, `writing_style`, `writing_examples` (20,000 chars each), `company_overview` (10,000 chars). House style text always goes here, never in `update_style_profile`.
   - **Style profiles** (`update_style_profile`, only when `can_edit_profiles` is `true` — Admin, Editor, or Creator on a team-wide reference library, curator if curated): edit House rules/terms via its `profile_id`; create variants by omitting `profile_id` and passing `name` (1–80 chars, unique ignoring case; max 10 profiles including House style). `remove_terms` and `null` rule values are edit-only (rejected on create). A variant profile can't repeat a House style term: it gets a 409 `style_term_conflict`, `"The term X already exists in House style."` House terms already apply to every profile, so give a variant only terms House style doesn't already have; if two voices need different guidance for the same term, take it out of House style and put a version in each profile. Variant `writing_style`/`writing_examples` max 20,000 chars. A variant has no voice field, so a voice description goes in its `writing_style`.
   - **Targeting & product tree** (`update_targeting_dimensions`): `add_dimension`, `rename_dimension`, `add_option`, `update_option`. Tree max 3 levels; only `Capabilities` options under `Product` or another `Capabilities` option; no cycles; `description` max 300 chars. Save longer persona/product detail as a context item. If `list_targeting_dimensions` returns `pending_suggestions`, those are not in the tree yet: include them in the plan and use `accept_suggestions` (any number of additions, or one move at a time) or `dismiss_suggestions` only for the ones the user says yes to, then report `already` and `skipped`.
   - **Knowledge files:** save as context items via `add_context` (optional `collection_id`/`collection_ids`).
   - **App-only & curated-library limits:** Deleting a style profile or Targeting entry is app-only. On curated teams, non-curators get `pending_curator_approval` (`saved: false`) from `update_brand_foundation` and `add_context` (do not retry; show `link_url`, or offer a project/private collection for immediate use) and `library_curator_only` from `update_style_profile`, `update_targeting_dimensions`, and team `create_context_collection` (relay curator names; do not retry).
4. **Show plan, wait for OK.** List every piece, its destination, and any flags (detail over 300 chars moved to a context item, House-term duplicates removed, 10-profile cap, role/curator limits). Write nothing until the user says OK.
5. **Back up, write, and report.** Immediately after the user says OK and before replacing anything, save one context item titled `"Brand setup before import"` via `marcora:add_context({ team_id, name: "Brand setup before import", content: ... })` holding Brand Voice, Writing Style, and Writing Examples, plus each style profile's Writing Style, Writing Examples, rules, and terms. Verify the backup succeeded (not `saved: false` / `status: "pending_curator_approval"`): if it returns `saved: false`, `status: "pending_curator_approval"`, do not retry — wait for a curator before overwriting Brand Foundation or style profiles. Once the backup is saved, write Brand Foundation (one element at a time), style profiles (optionally run `check_style` on a short draft to verify), Targeting/product tree (passing each response's `tree_revision` to the next call), and context items. Return everything created/changed with exact `link_url` values, anything awaiting curator approval, and anything skipped and why. If a write is refused with `private_session_read`, don't retry and don't create the profile without its text. Finish what still works (Targeting, product tree, context items), then have the user start a new chat and paste the prompt again with the pieces that are left, or add them in the app.

---

## Linking the user to their Brand Foundation

**Symptom.** You update the user's Brand Foundation, link them to it, and the link 404s — they land on `/home` and the conversation they were in is gone.

**Cause.** Guessing the URL. `https://app.marcora.ai/brand-foundation` reads like the obvious route but does not exist. Brand Foundation is a tab of the Context Hub, not a page of its own.

**What to do.** Use the `link_url` that `update_brand_foundation` and `get_brand_foundation` return, exactly as returned — it points at `/context-hub?tab=brand-foundation`. This holds generally: every Marcora tool that returns a `link_url` returns the correct one. Never assemble a Marcora URL from a pattern you inferred. A `link_pattern` that a tool result gives you (as `list_context_items` does) is not inferred: use it as that result says.
