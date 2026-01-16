# plugin.json Schema Reference

Complete reference for all fields in the plugin manifest file.

## Required Fields

| Field | Type | Description |
|-------|------|-------------|
| `name` | string | Plugin identifier (kebab-case, no spaces) |
| `version` | string | Semantic version (MAJOR.MINOR.PATCH) |
| `description` | string | Brief plugin description |

## Recommended Metadata Fields

| Field | Type | Description |
|-------|------|-------------|
| `author` | object | Author information (see below) |
| `license` | string | SPDX license identifier (e.g., MIT, Apache-2.0) |
| `keywords` | array | Tags for discovery (array of strings) |
| `repository` | string | Source code repository URL |
| `homepage` | string | Plugin homepage or documentation URL |

## Author Object Fields

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `name` | string | Yes | Author's name |
| `email` | string | No | Author's email address |
| `url` | string | No | Author's website or profile URL |

## Component Configuration Fields

These override default directory scanning:

| Field | Type | Description |
|-------|------|-------------|
| `commands` | string/array | Custom paths to command files (relative, starting with `./`) |
| `agents` | string/array | Custom paths to agent files (relative, starting with `./`) |
| `skills` | string/array | Custom paths to skill directories (relative, starting with `./`) |
| `hooks` | string/object | Path to hooks.json or inline hooks config |
| `mcpServers` | string/object | Path to .mcp.json or inline MCP config |
| `lspServers` | string/object | Path to .lsp.json or inline LSP config |
| `outputStyles` | string/array | Additional output style files/directories |

## Complete Example

```json
{
  "name": "my-plugin",
  "version": "1.0.0",
  "description": "What this plugin does",
  "author": {
    "name": "Your Name",
    "email": "you@example.com",
    "url": "https://github.com/yourname"
  },
  "license": "MIT",
  "keywords": ["productivity", "automation", "coding"],
  "repository": "https://github.com/yourname/my-plugin",
  "homepage": "https://github.com/yourname/my-plugin#readme",
  "commands": ["./commands/"],
  "agents": ["./agents/"],
  "skills": ["./skills/"],
  "hooks": "./hooks/hooks.json",
  "mcpServers": "./.mcp.json"
}
```

## Environment Variables

Available in paths for hooks, MCP servers, etc.:

| Variable | Value |
|----------|-------|
| `${CLAUDE_PLUGIN_ROOT}` | Absolute path to the plugin's installation directory |

## Notes

- All paths must be relative to the plugin root and start with `./`
- Custom component paths supplement (not replace) default directories
- Plugins are copied to a cache directory when installed; external file references won't work
- Follow semantic versioning: MAJOR.MINOR.PATCH
