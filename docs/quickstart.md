# Quickstart

Get connected to Marcora's MCP server in under 2 minutes.

## Prerequisites

- A Marcora account ([sign up at marcora.ai](https://marcora.ai))
- An MCP-compatible AI client (Claude, ChatGPT, Cursor, VS Code, etc.)

## Option 1: OAuth (Recommended)

Use this method for interactive AI clients. The connection URL is:

```
https://mcp.marcora.ai
```

## Option 2: API Token

For environments where OAuth isn't practical, use an API key with the same connection URL:

```
https://mcp.marcora.ai
```

Pass the key in an `Authorization: Bearer <your-api-key>` header — the server negotiates the right transport automatically. Generate your API key at [Integration Settings](https://app.marcora.ai/integration-settings).

---

## Client Configuration Examples

### Claude

Marcora is in Claude's directory, so there is no URL and no token to paste.

1. Open the [Marcora listing](https://claude.ai/directory/marcora) in Claude's directory (it opens under **Plugins**)
2. Select **Add** at the top right, then select **Connect** under **Connectors**, sign in to Marcora if asked, and select **Allow** on Marcora's authorization screen to finish the OAuth flow
3. Open a chat and ask — e.g., *"What's my brand foundation?"* Marcora should already be switched on in new chats (to check, click **+** then **Plugins**)
4. Whether Claude asks before using a Marcora tool depends on the chat's **Permission mode**, next to the model picker. New chats start in **Auto**: Claude runs on its own and pauses to ask if anything looks unsafe, so you may not see a prompt. In **Manual** mode Claude asks before using new tools. To set it tool by tool, open Marcora's listing, choose the **Permissions** tab, and pick **Always allow**, **Needs approval**, **Always ask**, or **Blocked** for each tool

> **Tip:** In **Auto** mode, Claude's safety check can still stop a Marcora call instead of pausing to ask — when that happens, the call just doesn't run. Name your Marcora team in the request, or switch that chat to **Manual**.

Manage the connection afterwards by opening **Plugins** in Claude ([claude.ai/plugins](https://claude.ai/plugins)) and opening Marcora's listing, where its **Connectors** section shows **Connected**. Anthropic's help articles may still call this page **Customize → Connectors**.

**Adding it by URL instead** — use this for a whole Team or Enterprise workspace, or simply by preference:

1. In Claude, open **Plugins** (in Settings, or at [claude.ai/plugins](https://claude.ai/plugins)), select **Add**, and choose **Add custom connector** (Anthropic's help articles may still call this page **Customize → Connectors**)
2. Enter a name and paste the Marcora connection URL (`https://mcp.marcora.ai`) into **MCP server URL**, then select **Continue**. Claude checks the server and moves to the next screen. Keep the sign-in settings Claude detects and select **Add** — Marcora doesn't need its own OAuth client ID or secret
3. Select **Connect** next to Marcora, sign in to Marcora if asked, and select **Allow** on Marcora's authorization screen

Then carry on from step 3 above. Note that Free Claude accounts are limited to one custom connector; connecting from the directory does not use that slot.

### ChatGPT

1. Open [ChatGPT's Advanced Settings](https://chatgpt.com/#settings/Connectors/Advanced)
2. Turn **Developer mode** on, then click **Create app**
3. Enter the Marcora MCP Server URL: `https://mcp.marcora.ai`
4. In a conversation, open the Developer mode tool picker and select the **Marcora** app

### Gemini Enterprise

Gemini Enterprise connects to Marcora through its **Custom MCP Server** data store. A Gemini Enterprise administrator sets it up once; after that, each person signs in to Marcora as themselves, so everyone sees only what their own Marcora account can see.

**Before you start (Google Cloud)**

- Set the organization policy **Disable custom MCP server connector for Gemini Enterprise** (`constraints/discoveryengine.managed.disableCustomMcpServerConnector`) to *Not enforced* on the project.
- If your organization restricts data sources or egress domains, allow `custom_mcp` and `mcp.marcora.ai`.
- The administrator creating the data store needs the Discovery Engine Editor role.

**Create the data store**

1. In Gemini Enterprise, go to **Apps**, open your app, then **Connected Data Stores → New data store → Custom MCP Server**.
2. Choose **OAuth 2.0** and enter these values:

| Field | Value |
|---|---|
| MCP Server URL | `https://mcp.marcora.ai` |
| Authorization URL | `https://mcp.marcora.ai/oauth/authorize` |
| Authorization URL Parameters | leave empty |
| Token URL | `https://mcp.marcora.ai/oauth/token` |
| Client ID | `d0856bde-fc37-4826-af2f-5f3e99d296a5` |
| Client Secret | `marcora-public-client` |
| Scopes | `mcp offline_access` |
| Enable PKCE Support | **ticked (required)** |
| Use HTTP Basic Authentication | leave ticked |

Gemini Enterprise's form asks for a client secret, so Marcora publishes a placeholder. It is not a credential and protects nothing; sign-in is protected by PKCE and an exact redirect address (`https://vertexaisearch.cloud.google.com/oauth-redirect`).

**Tick Enable PKCE Support.** Google marks it optional, but Marcora requires it. Without it, sign-in stops with `code_challenge is required (PKCE S256)`.

3. Click **Verify Auth**, finish creating the data store, and wait for it to show **Active**.

**Sign in once, then load the actions**

1. **Sign in to Marcora once before loading actions.** With PKCE ticked, **Reload custom actions** fails ("Failed to reload custom actions") until one person has signed in. Open the Gemini Enterprise assistant, find Marcora in the sources list, choose **Authorize**, sign in to Marcora and approve access.
2. Back in the console, open the data store's **Actions** tab and choose **Reload custom actions**. Up to 95 of Marcora's tools import (94 when Enablement is off for a team), which fits within Gemini Enterprise's limit of 100 enabled actions.
3. Actions are off by default. Enable the ones you want. Start with the read-only ones, such as `get_current_user_info`, `get_brand_foundation` and `get_relevant_context`.

**Each person connects themselves**

Each user opens the assistant, chooses **Authorize** next to Marcora, signs in with their own Marcora account and approves access. The approval screen names Gemini Enterprise. To check it worked, ask the assistant "Who am I in Marcora?": it should answer with that person's own Marcora account and team.

To disconnect, open [Integration Settings](https://app.marcora.ai/integration-settings) → MCP Server in Marcora and turn off or delete the connection Gemini uses.

**Removing the connection.** Deleting the data store takes two steps. In the app's **Connected data stores** list, choose **Unlink** first. Then open **Data Stores**, and choose **Delete** on the row. Delete stays greyed out while the store is still linked to an app.

### Claude Desktop

Add to your `claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "marcora": {
      "url": "https://mcp.marcora.ai"
    }
  }
}
```

Claude Desktop will handle the OAuth flow on first connection.

### Cursor

Add to your Cursor MCP settings (`.cursor/mcp.json`):

```json
{
  "mcpServers": {
    "marcora": {
      "url": "https://mcp.marcora.ai"
    }
  }
}
```

### VS Code (Copilot)

Add to your VS Code settings (`.vscode/mcp.json`):

```json
{
  "servers": {
    "marcora": {
      "url": "https://mcp.marcora.ai/"
    }
  }
}
```

### Kiro

Click [![Add to Kiro](https://kiro.dev/images/add-to-kiro.svg)](https://kiro.dev/launch/mcp/add?name=marcora&config=%7B%22url%22%3A%22https%3A%2F%2Fmcp.marcora.ai%2F%22%7D) or add to `~/.kiro/settings/mcp.json` (user) or `.kiro/settings/mcp.json` (workspace):

```json
{
  "mcpServers": {
    "marcora": {
      "url": "https://mcp.marcora.ai/"
    }
  }
}
```

Kiro opens a browser login on first connection to complete OAuth 2.1 with PKCE.

### Hermes Agent

Install the Marcora Portable Agent Plugin v1 package (remote MCP server + companion `marcora-mcp` workflow skill):

```bash
hermes plugins install marcora
```

Or directly from GitHub:

```bash
hermes plugins install https://github.com/ccromp/marcora-mcp
```

### API Token Configuration (Any Client)

If your client requires an API key instead of OAuth, use the same connection URL with your API key in an `Authorization` header:

```json
{
  "mcpServers": {
    "marcora": {
      "url": "https://mcp.marcora.ai",
      "headers": {
        "Authorization": "Bearer YOUR_API_KEY"
      }
    }
  }
}
```

Replace `YOUR_API_KEY` with the key from [Integration Settings](https://app.marcora.ai/integration-settings).

---

## Verify Connection

After connecting, try asking your AI client:

> "What's my brand foundation?"

If authentication was successful, the client will use the `get_brand_foundation` tool to retrieve your team's Brand Foundation.

Other things to try:

- "Show me my blueprints"
- "What plan am I on?"
- "List my projects"
