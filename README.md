# Marcora MCP Server

> Marcora is the context layer for go-to-market teams: your positioning, brand voice, and product facts in one source of truth that your AI tools read from.

**Learn more:** [marcora.ai](https://marcora.ai) · **Docs:** [marcora.ai/docs/mcp-overview](https://marcora.ai/docs/mcp-overview)

[![Add to Kiro](https://kiro.dev/images/add-to-kiro.svg)](https://kiro.dev/launch/mcp/add?name=marcora&config=%7B%22url%22%3A%22https%3A%2F%2Fmcp.marcora.ai%2F%22%7D) [![Marcora MCP connector](https://glama.ai/mcp/connectors/ai.marcora.mcp/marcora/badges/score.svg)](https://glama.ai/mcp/connectors/ai.marcora.mcp/marcora)

## About

This is the **public documentation and plugin repository** for Marcora's hosted MCP server. The server itself is a commercial, closed-source remote service. This repo provides Portable Agent Plugin v1 metadata (`plugin.json` + `mcp.json`), the companion `marcora-mcp` workflow skill, connection instructions, tool documentation, and support resources.

| | |
|---|---|
| **Type** | Hosted remote MCP server |
| **Implementation** | Closed-source (commercial) |
| **Transport** | Streamable HTTP |
| **Authentication** | OAuth 2.1 (PKCE) or API token |
| **Status** | Production |

## What It Does

Marcora is the context layer for go-to-market teams. Build your source of truth once: a Brand Foundation (positioning, brand voice, and writing style) plus a Reference Library of product docs, buyer personas, competitive analysis, and messaging. Claude, ChatGPT, and any AI tool that supports MCP connections read from it, so what you write stays on-brand and accurate.

Marcora was formerly called MarketCore.

Marcora's MCP server enables AI clients to:

- Manage brand and company context and reference materials
- Create and manage blueprints for content generation
- Generate marketing content from context and blueprints
- Organize work with projects and collections
- Browse and import community blueprints and templates
- Plan content on the plans board and produce it, individually or from reusable playbooks (available on every plan; the Free plan and the Pro plan run one at a time, and the Business and Enterprise plans have no limit)
- Automate recurring work with reusable, multi-step workflows (workflows come with the Pro plan and higher)
- Share content externally and export to Word

A new Free account includes the Business plan for its first 14 days.

## Connection

**Server URL (OAuth):** `https://mcp.marcora.ai/`

**Authentication options:**
- **OAuth 2.1 with PKCE** (recommended for interactive clients) — connect using `https://mcp.marcora.ai/`
- **API Token** (for non-interactive environments) — generate a key at [Team settings > Developer > Access tokens](https://app.marcora.ai/settings?tab=developer) and connect to the same URL (`https://mcp.marcora.ai/`), passing the key in an `Authorization: Bearer <your-api-key>` header. The server negotiates the right transport automatically.

## Quickstart

Add to your MCP client config (`mcp.json` / `.kiro/settings/mcp.json` / `claude_desktop_config.json`):

```json
{
  "mcpServers": {
    "marcora": {
      "url": "https://mcp.marcora.ai/"
    }
  }
}
```

- **Kiro:** Click **Add to Kiro** above, or add the snippet to `~/.kiro/settings/mcp.json` (user) or `.kiro/settings/mcp.json` (workspace). Kiro signs in via browser OAuth on first connection.
- **Hermes Agent:** Run `hermes plugins install marcora` (or `hermes plugins install https://github.com/ccromp/marcora-mcp`) to install both the remote MCP server connection and the bundled `marcora-mcp` workflow skill.

See [docs/quickstart.md](docs/quickstart.md) for setup instructions for Claude, ChatGPT, Claude Desktop, Cursor, Kiro, Hermes Agent, and VS Code.

## The Marcora AI Workflows Skill (recommended)

The **Marcora AI Workflows** Anthropic Skill ships alongside this server. It teaches your AI client Marcora's mental model, the right tool sequencing, the questions to ask the user before acting, and the pitfalls to avoid — so the agent stops misfiring on tasks that look ambiguous from tool descriptions alone.

| Skill | What it covers | Source |
|---|---|---|
| **Marcora AI Workflows** (`marcora-mcp`) | A short core (object model, the 4-layer context model, which workflow fits which job, the rules every call needs) plus one reference file per workflow: generating content, projects and briefs, adding and finding context, Brand Foundation, grounding, content plans and playbooks, reusable multi-step workflows, blueprints, sharing and export, and choosing between similar tools | [`skill/marcora-mcp/`](skill/marcora-mcp/) |

Your AI client picks the skill up on demand based on the task.

### Install with the skills CLI

```bash
npx skills add ccromp/marcora-mcp
```

This installs the `marcora-mcp` skill for Claude Code and other agents that read `SKILL.md` skills. To preview first, run `npx skills add ccromp/marcora-mcp --list`.

### Download

Get the `.skill` file from the [latest release](https://github.com/ccromp/marcora-mcp/releases/latest):

- `marcora-mcp.skill` — the Marcora skill (a zip archive containing a short `SKILL.md` core plus one reference file per workflow under `references/`, which your AI client opens only when a task needs it).

### Install

**Claude Code:**

```bash
# Download and unzip into your skills directory
mkdir -p ~/.claude/skills
unzip ~/Downloads/marcora-mcp.skill -d ~/.claude/skills/
```

Restart Claude Code. The skill loads automatically on any matching task.

**Claude (web and desktop):**

1. Download `marcora-mcp.skill` from the [latest release](https://github.com/ccromp/marcora-mcp/releases/latest).
2. In Claude, open [**Plugins**](https://claude.ai/plugins), select **Add**, then **Upload plugin**, and choose the file. If your sidebar shows **Customize** instead, go to **Customize > Skills**, select **+**, then **Create skill**, then **Upload a skill**.

Skills need code execution turned on in Claude's settings. See [Use skills in Claude](https://support.claude.com/en/articles/12512180-use-skills-in-claude), which also covers Team and Enterprise.

This adds the skill only. If you haven't connected Marcora yet, start from [claude.ai/directory/marcora](https://claude.ai/directory/marcora). For now, skip the listing marked **Connector & skill**: its copy of the skill is out of date.

**Cursor:**

Cursor reads Agent Skills, including from `~/.claude/skills/` and `~/.cursor/skills/`. We haven't tested the Marcora skill in Cursor. See the [Cursor connect guide](https://marcora.ai/platform/mcp/connect/cursor) for the connection itself.

**ChatGPT and clients without skill support:**

Workaround: ask your assistant to call the `learn_marcora_tools` tool before multi-step Marcora work. Pass `{}` for the documentation table of contents, `page` or `query` for full workflow guides, or `topic` for a compact skill section. Alternatively, unzip the `.skill` file and paste `SKILL.md` plus the reference file for the workflow you use into your client's custom instructions or system-prompt slot.

### Power-user install (clone and symlink)

If you'd rather track `main` directly:

```bash
git clone https://github.com/ccromp/marcora-mcp.git
ln -s "$(pwd)/marcora-mcp/skill/marcora-mcp" ~/.claude/skills/marcora-mcp
```

The unbundled skill source lives under [`skill/`](skill/).

### Releases

Releases are tagged `marcora-vX.Y.Z` — see [Releases](https://github.com/ccromp/marcora-mcp/releases). Each release attaches the bundled skill as `marcora-mcp.skill`. The skill's own version is the `metadata.version` field in its `SKILL.md`, and it moves independently of the release tag.

## Available Tools

| Category | Tool | Description |
|---|---|---|
| Account | `get_current_user_info` | Get profile, enabled `teams[]`, roles, subscription plans, credits, and member rosters |
| Account | `invite_user` | Invite a teammate or project Contributor to a team by email |
| Context & Resources | `get_brand_foundation` | Get team's Brand Foundation (company overview, voice, style, examples), its style profiles when Style rules are on, and read-only `brand_kit` (logo and colors, when set) |
| Context & Resources | `update_brand_foundation` | Overwrite one Brand Foundation element |
| Style | `check_style` | Check text against the team's Style rules and get the safe fixes applied (free; rolling out team by team) |
| Style | `update_style_profile` | Create, rename, or edit one style profile: name (create, or rename a variant), rules, terms, and variant Writing Style / Writing Examples (rolling out team by team) |
| Context & Resources | `list_context_collections` | List context collections |
| Context & Resources | `create_context_collection` | Create a new context collection |
| Context & Resources | `get_collection_label` | Read a team collection's label, preview a change, or check a running update |
| Context & Resources | `update_collection_label` | Set or clear how Marcora uses every item in a team collection |
| Context & Resources | `list_marcora_collections` | Browse published Marcora Collections (curated reference collections) |
| Context & Resources | `add_marcora_collection` | Add a Marcora Collection to your library |
| Context & Resources | `add_context` | Add a context item to your library |
| Context & Resources | `update_context` | Update an existing context item |
| Context & Resources | `update_context_item_label` | Change how Marcora uses one context item (`company_authoritative`, `reference_material`, `unclassified`, or `automatic`) |
| Context & Resources | `list_context_items` | List context items in your library (optional semantic `search`) |
| Context & Resources | `get_context_item` | Get a context item's full markdown content |
| Context & Resources | `get_relevant_context` | Search context library by prompt (with optional `only_these_collections` filter; with a `project_id`, also returns the project's brief; when Brand Foundation is included, also returns read-only `brand_kit` when set) |
| Context & Resources | `list_call_instructions` | List your standing call instructions (guidance and word fixes) and automatic call imports |
| Context & Resources | `save_call_instruction` | Save a standing call instruction (`guidance` or `word_fix`) for future calls, or edit/switch on or off an existing one with `instruction_id` |
| Context & Resources | `remove_call_instruction` | Permanently remove a standing call instruction |
| Context & Resources | `find_app` | Look up available third-party apps connected to Marcora |
| Context & Resources | `update_context_item_source` | Turn change-watching and/or "bring in edits" on or off for a context item brought in from an app |
| Context & Resources | `get_context_item_source_changes` | Show what changed in the app's file since a context item was brought in |
| Context & Resources | `refresh_context_item_from_source` | Replace a context item's text with the file's current text from its app |
| Sales Enablement | `find_enablement_documents` | Find and browse curated Sales Enablement documents (always listed; returns `enabled: false` with a message when the team does not have Sales Enablement, which comes with the Business plan) |
| Context Health | `list_ci_findings` | List findings by queue/lifecycle `bucket` (`questions`, `queued`, `applied`, `cleared`) or `status`, or pass `finding_id` to read one finding in full detail |
| Context Health | `update_ci_finding_status` | Acknowledge, dismiss, resolve, decline, undecline, or record `use_brief` on a Grounding conflict finding |
| Context Health | `answer_finding_question` | Answer an open question finding (`apply`, `edit`, `leave_out`, `library_right`, `this_right` with optional `right_source_id`, `both_right`) |
| Context Health | `undo_finding_fix` | Revert an applied Marcora fix when `can_undo` is true |
| Content Grounding | `check_content_grounding` | Check a document's claims against your context library |
| Content Grounding | `get_grounding_result` | Read a grounding scan's result (poll with `scan_id`) |
| Content Grounding | `get_grounding_patterns` | See which team facts your content most often contradicts or leaves undocumented |
| Content Grounding | `apply_finding_fix` | Apply queued auto-fixes synchronously (`applied[]`) or grounding/legacy fixes async (`jobs[]`) |
| Reference | `list_content_categories` | List content categories |
| Reference | `list_targeting_dimensions` | List targeting dimensions and options |
| Reference | `update_targeting_dimensions` | Add or rename targeting dimensions; add, rename, describe, or move targeting options; accept or dismiss capability suggestions |
| Reference | `learn_marcora_tools` | Search/read Marcora Documentation pages (`{}`, `page`, `query`) or compact `topic` sections |
| Blueprints | `list_blueprints` | List all blueprints, or pass `blueprint_uuid` to read one blueprint's full details |
| Blueprints | `create_blueprint` | Create a reusable content template |
| Blueprints | `create_blueprint_draft` | Create an AI-assisted blueprint draft |
| Blueprints | `finalize_blueprint_draft` | Publish a blueprint draft |
| Community Blueprints | `list_community_blueprints` | Browse community templates, or pass `blueprint_exchange_id` to read one in full |
| Community Blueprints | `import_community_blueprint` | Import a community blueprint |
| Content | `create_content` | Save a new document in the workspace: your own text by default, or written by Marcora (with or without blueprint) |
| Content | `get_generation_status` | Check async generation status |
| Content | `list_content` | List all content (optional semantic `search`) |
| Content | `get_content` | Get full content by ID |
| Content | `update_content` | Update a content document |
| Content | `publish_content` | Check publish status, publish a document to a connected app destination, update all linked copies, or link an existing external copy |
| Content | `ask_content_assistant` | Run the in-document Content Assistant on a document |
| Sharing & Export | `create_external_share` | Request a public share link — asks to confirm in Marcora first (optional recipient name/email; Private items named on card; refused for Internal only documents) |
| Sharing & Export | `get_share_link_activity` | List workspace share links (`share_link` omitted) or inspect one link's viewers, recipient, and opens |
| Sharing & Export | `convert_markdown_to_word_doc` | Export markdown as Word doc |
| Projects | `list_projects` | List all projects, or pass `project_id` to read one project's details, including its brief |
| Projects | `create_project` | Create a new project (optionally assigning a style profile) |
| Projects | `update_project` | Update mutable fields on a project (including its style profile) |
| Plans & Playbooks | `list_plans` | List content plans (with filters) |
| Plans & Playbooks | `get_plan` | Get plan details by UUID |
| Plans & Playbooks | `create_plan` | Create a new content plan |
| Plans & Playbooks | `update_plan` | Update a plan or transition its stage |
| Plans & Playbooks | `produce_plan` | Produce (generate) the content a plan describes |
| Plans & Playbooks | `list_playbooks` | List content playbooks |
| Plans & Playbooks | `get_playbook` | Get a playbook and its ordered items |
| Plans & Playbooks | `create_playbook` | Author a reusable playbook of plan items, or pass `plan_ids` to capture existing plans as a playbook |
| Plans & Playbooks | `update_playbook` | Rename, re-describe, or restructure a playbook |
| Plans & Playbooks | `instantiate_playbook` | Run a playbook into a cycle of plans (optionally anchored to a date, with a topic, or from a `suggestion_id`) |
| Plans & Playbooks | `list_playbook_suggestions` | List playbook suggestions (`calls` default; `include: "all"` adds workflow suggestions) |
| Plans & Playbooks | `dismiss_playbook_suggestion` | Dismiss a call or workflow playbook suggestion (optionally saving a call rule for call suggestions) |
| Plans & Playbooks | `list_playbook_cycles` | List running playbook cycles with progress |
| Plans & Playbooks | `get_playbook_cycle` | Read one cycle with its ordered steps |
| Plans & Playbooks | `list_my_playbook_steps` | List open playbook steps assigned to you (or to a typed `owner_name`), soonest due first |
| Plans & Playbooks | `list_playbook_owner_names` | List the typed owner names in use on the team's playbook steps |
| Plans & Playbooks | `add_playbook_step` | Add a step to a running playbook cycle without changing its template |
| Plans & Playbooks | `update_playbook_step_status` | Mark a cycle step Complete (`action: "complete"`) or reopen a completed checklist step (`action: "reopen"`); workflow steps finish by running |
| Plans & Playbooks | `list_playbook_workflow_options` | List the workflows you can attach to a playbook workflow step |
| Plans & Playbooks | `get_playbook_step_workflow` | Read a workflow step's live state, input readiness and latest run |
| Plans & Playbooks | `run_playbook_step_workflow` | Run a workflow step's workflow once, now (completes the step on success) |
| Plans & Playbooks | `update_playbook_step_workflow` | Swap the workflow and input mappings on an open workflow step |
| Plans & Playbooks | `update_playbook_cycle` | Rename a cycle and change its topic |
| Plans & Playbooks | `generate_cycle_content` | Generate the content for every step of a cycle that has none (uses credits) |
| Plans & Playbooks | `get_cycle_generation` | Check the progress of a cycle's "Generate all" batch |
| Document Updates | `list_document_updates` | List document update proposals across plans, playbook steps, and workflows (ChatGPT sees plan updates only), or pass `update_id` to read one with proposed/current body, diff, and evidence |
| Document Updates | `resolve_document_update` | Approve and apply a pending update proposal (or confirm `no_changes` on a plan update), or discard it, via `decision` |
| Workflows | `list_workflows` | List workflows, or pass `workflow_id` to read one workflow's full definition |
| Workflows | `create_workflow` | Create a new workflow template |
| Workflows | `update_workflow` | Update, activate, or archive a workflow |
| Workflows | `run_workflow` | Run a workflow now |
| Workflows | `get_workflow_runs` | Inspect workflow run history |
| Workflows | `list_setup_workflow_templates` | List published workflow templates eligible for external MCP setup (with `setup_url` and `setup_link_tool` where supported), or pass `template_key` to get setup fields, capabilities, and prerequisites |
| Workflows | `get_competitor_watch_setup_link` | Build a read-only prefilled link to open the Competitor watch setup page (1–10 competitors) |
| Workflows | `get_ai_search_visibility_setup_link` | Build a read-only prefilled link to open the AI search visibility setup page (company and up to 15 competitors) |
| Workflows | `get_icp_research_setup_link` | Build a read-only prefilled link to open the ICP & buyer research setup page with supported setup choices |
| Workflows | `suggest_competitor_watch_pages` | Suggest public competitor pages, company name aliases, and a YouTube channel for a competitor website URL |
| Workflows | `list_workflow_slack_channels` | List Slack connections and channels, or probe read-history permission for a `channel_id` |
| Workflows | `preview_competitor_watch_setup` | Edit-only outside ChatGPT: preview changes to any eligible saved template workflow (`workflow_id`, where `editable_in_chat` is true), resolve source readiness, compute approximate `credit_estimate`, and issue `confirmation_token` |
| Workflows | `setup_competitor_watch` | Edit-only outside ChatGPT: save changes to any eligible saved template workflow (`workflow_id`, `expected_revision`, where `editable_in_chat` is true); creating a new Competitor watch uses `get_competitor_watch_setup_link` |

See [docs/tools.md](docs/tools.md) for the complete tool reference.

## Documentation

- [Overview](docs/overview.md)
- [Quickstart](docs/quickstart.md)
- [Authentication](docs/authentication.md)
- [Tools Reference](docs/tools.md)
- [Errors & Troubleshooting](docs/errors.md)
- [Security & Privacy](docs/security.md)
- [Changelog](docs/changelog.md)
- [Support](docs/support.md)
- [Marcora Website Documentation](https://marcora.ai/mcp)

## AI Processing and Data Flow

Some Marcora tools send your request, with the brand context, documents or text it needs, to AI models that write, rewrite or check the result. Marcora does not run these models itself.

- **Anthropic (Claude)** runs workflows and agent sessions, and reads uploaded images and documents.
- **OpenAI and Anthropic** write and rewrite content, plans, blueprints and assistant edits.
- **OpenAI, TypeSafe and Anthropic** check content against your library (grounding).
- **Google (Gemini)** processes call transcripts and Context Health checks.
- **Perplexity** answers Live Research questions.
- **OpenAI, Anthropic, Google and Perplexity** answer AI Search Visibility questions.

Most of these calls go through OpenRouter. Some OpenAI models are hosted on Microsoft Azure.

Marcora's [privacy policy](https://marcora.ai/privacy-policy) and [Security & Trust Center](https://marcora.ai/security) describe how these services handle your data.

## Security, Privacy & Runtime Disclosures

- **External service & authentication:** This package connects over HTTPS to Marcora's hosted MCP server at `https://mcp.marcora.ai/`. Connecting requires a Marcora account (the Free plan is permanent; see [marcora.ai/pricing](https://marcora.ai/pricing)) authenticated via OAuth 2.1 with PKCE (`/oauth/authorize`, `/oauth/token`, `/oauth/register`, `/oauth/revoke`) or a user-generated Bearer API token from [Team settings > Developer > Access tokens](https://app.marcora.ai/settings?tab=developer).
- **Runtime tool surface & credit costs:** At runtime, `https://mcp.marcora.ai/` serves the tools listed above: the read-only tools (`readOnlyHint: true`, `destructiveHint: false`) are always free to call, and the non-read-only tools (`readOnlyHint: false`) either have `destructiveHint: false` or have `destructiveHint: true` because they overwrite existing records in place, trigger scans/workflows/publishes, undo fixes, or send team invites; `find_enablement_documents` is listed for every team (it returns `enabled: false` when Sales Enablement is off), and the template setup and editing tools are hidden from ChatGPT (the three read-only setup-link tools — `get_competitor_watch_setup_link`, `get_ai_search_visibility_setup_link`, and `get_icp_research_setup_link` — are available in ChatGPT). The non-read-only tools create or update team records or consume team Marcora credits when AI generation or scans run (`create_content` on the `instructions` generation path, `produce_plan`, `generate_cycle_content` (one generation per step), `create_blueprint_draft`, `create_project` with `project_brief_instructions`, `ask_content_assistant`, `check_content_grounding`, `run_workflow`, and `run_playbook_step_workflow`; `setup_competitor_watch` is edit-only outside ChatGPT and never starts a run, though a saved workflow with an `On` schedule consumes credits when it runs). Every team-scoped tool requires an explicit numeric `team_id` (and team-scoped writes echo `team: { id, name }`).
- **Server-side background agents, scheduled workflows & connected apps:** Calling `run_workflow` starts an automated agent session on Marcora's backend that executes the workflow's steps using Marcora tools and any third-party apps the user has connected in Marcora (`allowed_tools` on a workflow is a prompt instruction to the workflow runner, not a separate hard permission check). Workflows created (`create_workflow`) or activated (`update_workflow` with `status: "active"`) that have an `On` schedule are dispatched automatically by Marcora's server-side scheduler independently of the local MCP client. Calling `ask_content_assistant` starts an asynchronous background AI assistant run on an existing document that may edit the document body in place.
- **Advisory nature of MCP annotations & Hermes `trust: "untrusted"` scope:** MCP `ToolAnnotations` (`readOnlyHint`, `destructiveHint`, `idempotentHint`, `openWorldHint`) are advisory hints; each MCP host decides whether and how to prompt for confirmation. In Hermes Agent, `plugin.json` declares `"trust": "untrusted"` and `"timeout": 180` on the `marcora` server so Hermes's host policy prompts before client-initiated calls to non-read-only tools, but client-side `trust: "untrusted"` and MCP annotations only govern calls initiated by the local client and do not prevent server-side scheduled workflow runs or background agent execution once a workflow is started or activated on Marcora.
- **Privacy Policy:** [marcora.ai/privacy-policy](https://marcora.ai/privacy-policy)
- **Terms of Service:** [marcora.ai/terms](https://marcora.ai/terms)
- **Security & Trust Center:** [marcora.ai/security](https://marcora.ai/security) and [docs/security.md](docs/security.md)

## Support

- **Email support:** [support@marcora.ai](mailto:support@marcora.ai)
- **Security disclosures:** [security@marcora.ai](mailto:security@marcora.ai)
- **Bug reports & feature requests:** [GitHub Issues](https://github.com/ccromp/marcora-mcp/issues)
- **Website:** [marcora.ai](https://marcora.ai)

## License

The documentation, skill, and metadata in this repository are licensed under the [MIT License](LICENSE). The Marcora MCP server implementation is proprietary and is not covered by that license or included in this repository.
