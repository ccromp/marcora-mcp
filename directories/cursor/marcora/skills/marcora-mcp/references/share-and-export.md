# Share and export content

Read this before creating an external share link or exporting a document to Word.

---

## Recipe D — Share content externally

**Goal.** Generate a public share URL for a piece of content.

**Steps.**
1. `marcora:create_external_share(team_id, content_id, expires_at?, confirm_private_sources?, recipient_name?, recipient_email?, show_name?, show_title?, button_mode?, button_text?, button_url?)` — `expires_at` is an optional Unix timestamp in milliseconds; `recipient_name` and `recipient_email` optionally tie the link to a recipient (`null` or `""` omits). The last five set what the page shows about the person sharing (see **What the page shows**); pass only what the user asked for.
2. If `status` is `awaiting_approval` or `already_waiting`, give the user `link_url` verbatim to review and confirm in Marcora (available for 15 minutes outside workflows) and do not retry or try another way. After the user confirms, repeat the same call, with the same name, title and button choices, to get `share_link`: for 15 minutes from when the link was made (not from when `link_url` was sent), repeating returns `status: "handled"` with it as `share_link`. If Marcora could not confirm whether the link was created, a repeat returns `status: "handled"` with `share_link: null` — check `get_share_link_activity` (list mode) instead of creating another (if `tracking_locked: true`, have the user find the link in Marcora). After a decline, failure, or expiry, or more than 15 minutes after the link was made, a repeat raises a new approval request, so do not repeat unless the user asks again (for an older link, use `get_share_link_activity` in list mode; if `tracking_locked: true`, have the user find the link in Marcora). When send confirmation is off, hand the returned `share_link` to the user.
3. Later, when the user asks whether it was opened (or who a link was created for): `marcora:get_share_link_activity(team_id, share_link)` with the link or its token, or omit `share_link` (`marcora:get_share_link_activity(team_id, filter?, query?)`) to list every link in that team. On paid plans with tracking enabled, each link includes `recipient_name` and `recipient_email` (or `null`) for who the link was created for; report `summary` (from `link_detail`), and if `opened` is true but the viewer list is short or empty, say some opens predate open details (`coverage_note`). Viewers are anonymous numbers, so never claim a named recipient opened it. Never open the link yourself to check.

**What the page shows.** The page can show the sharer's name, job title and one button. Anything you leave out follows the user's own default.
- "Without my name" → `show_name: false`. Always pass it when the user asks; don't rely on their default. Their job title, photo and LinkedIn link are left off too, and so is their default button. A button written for this link (`button_mode: "own"`) stays. `button_mode: "default"` puts the default button back, and its web address may still show whose it is.
- "Show my job title" → `show_title: true` (`false` hides it). Refused if their profile has no job title: tell them to add one on their profile in Marcora, under **Your name on share pages**. With no name, no title is shown.
- A button for this link → `button_mode: "own"` with both `button_text` (at most 30 characters) and `button_url` (a full `https://` address the user gave). `"none"` removes the button; `"default"` uses theirs.
- The Marcora confirmation card lists, under **The page shows**, the name, job title and button the page will have.
- These tools set the choices only when a link is made. To change a link already sent, or to save a default, the user does it in the Marcora app. The link's address stays the same.

**Rules & Preconditions.**
- Content must be `completed` — async generations need to finish first.
- Anyone with the link can read it without a Marcora account, and it always shows the document's current text.
- Documents marked **Internal only** cannot be shared outside the workspace (refused directly).
- Any unreleased `only_me` material is listed on the same Marcora confirmation card (no 5-minute token while send confirmation is on); `confirm_private_sources` is ignored when confirmation is enabled. Only when send confirmation is off does the call return a 5-minute `confirm_private_sources` token — ask the user, and only if they agree repeat the call with that token.

---

## Recipe E — Export content to Word

**Goal.** Produce a `.docx` download for a content item.

**Steps.**
1. `marcora:get_content(team_id, content_id)` — fetch the markdown body. (This is one of the few legitimate uses of `get_content`.)
2. `marcora:convert_markdown_to_word_doc(team_id, markdown_content, filename?, document_url?)` — `document_url` embeds as a footer link to the original.
3. Hand the returned `download_url` to the user.

---

## E11 — `convert_markdown_to_word_doc` doesn't auto-fetch by ID

**Symptom.** Calling the conversion tool with a content ID instead of markdown content fails.

**Cause.** This tool takes `markdown_content` as a parameter — it does not pull content by ID.

**What to do.** Two-step: `marcora:get_content(team_id, content_id)` → `marcora:convert_markdown_to_word_doc(team_id, markdown_content=...)`. Optionally pass `document_url` (the original content's `link_url`) so the .docx footer links back.

---

## Recipe F — Publish a document to a connected app destination

**Goal.** Publish a Marcora document to a configured destination (e.g. Google Docs, Notion), update all linked copies, or link an existing external copy.

**Steps.**
1. Call `marcora:publish_content(team_id, content_id, mode="status")` first to inspect `destinations[]` (`workflow_id`, `app`, `first_run`), `published_to[]`, `is_private`, and `is_owner`.
   - If `destinations[]` is empty, tell the user that publish destinations can only be set up in the Marcora app (`setup_url`), not over MCP.
2. Call `marcora:publish_content(team_id, content_id, mode="publish", workflow_id=...)` (or `mode="update_everywhere"` to refresh all current copies).
   - **Started:** a publish returns `status: "started"` right away. Poll `publish_content(mode="status")` and read the destination's `last_run.status`, `last_run.error_summary` and `link.external_url`; never publish again just because the run is still running.
   - **Which file is it linked to?** A linked existing file has `link.label` null and `link.file_name` (the name when it was linked); `get_content` `published_copies[]` carries the same `file_name`. If it is null, give the `external_url`; if that is null too (a copy linked by ID only), say the file has no saved name or link. Don't guess either.
   - **Private documents:** if `private_document_needs_confirmation` is returned (as an error on `publish`, or per destination in `failed[]` on `update_everywhere`) (or `status` shows `is_private: true, is_owner: true`), ask the owner to confirm before repeating with `confirm_private_document: true`. Never retry `private_document_owner_required`.
   - **First-run approval:** if the run returns `awaiting_approval`, tell the user to approve it in Marcora (`link_url`) — do **not** retry.
   - **Suggest edits:** if the destination's `suggest_edits` is `true` (Google Docs), an update to an existing Doc creates suggestions, not a direct change. Tell the user "suggestions created, waiting for the Doc owner to accept", never "updated"; `last_run.result_summary` confirms what happened. If `last_run.error_reason` is `publish_unconfirmed`, do **not** retry; ask the user to check the Google Doc. While `pending_suggestions` is `true` (stored read reflecting the last status check once the ~10-minute refresh window expires), do not update that copy again unless `edited_since_suggested` is `true`.
   - **Outside edits / already sent / unrecorded:** surface `needs_decision` (`outside_edit` → ask `skip` vs `replace`) or `blocked` (`already_sent` → offer `new_copy: true`; `created_unlinked` / `publish_unrecorded` → do not publish again; use `mode="link"` with `reference` or link in Marcora, except Notion below).
   - **Google Drive destinations (`googledrive`):** the publish writes a native Google Doc in the folder chosen at setup, and later publishes update that same Doc. A Doc with more than one tab, or a copy in Drive's trash, is not updated: `blocked` with `multi_tab_doc` / `copy_in_trash` (or `not_a_google_doc`), nothing changed; tell the user and, only if they agree, offer `new_copy: true`. `status` shows it as `outside_edit.refusal`. An update detaches comments already on the text (Google lists them under "Original content deleted"): warn the user before updating a Doc that has comments.
   - **Notion destinations (`notion`):** Marcora creates a new Notion page for each document and keeps that page up to date. Linking an existing Notion page is not supported (`mode="link"` returns `link_not_supported`). On `created_unlinked` or `publish_unrecorded` (`offer: "new_copy"`), do **not** publish again and do **not** use `mode="link"`: Marcora already re-checks its own record of the page; if it still reports `created_unlinked`, ask the user to check Notion for the page first, and pass `new_copy: true` only if they want a new page.

