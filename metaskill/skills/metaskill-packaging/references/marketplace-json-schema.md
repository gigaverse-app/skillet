# marketplace.json Schema Reference

Complete reference for all fields in the marketplace manifest file.

## Top-Level Required Fields

| Field | Type | Description |
|-------|------|-------------|
| `name` | string | Marketplace identifier (kebab-case, no spaces). Used in install commands: `/plugin install marketplace-name@plugin` |
| `owner` | object | Marketplace maintainer information (see below) |
| `plugins` | array | List of available plugin entries |

## Owner Object Fields

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `name` | string | **Yes** | Name of the maintainer or team |
| `email` | string | No | Contact email for the maintainer |

## Optional Metadata Object

| Field | Type | Description |
|-------|------|-------------|
| `metadata.description` | string | Brief marketplace description |
| `metadata.version` | string | Marketplace version (semantic versioning) |
| `metadata.pluginRoot` | string | Base directory prepended to relative plugin source paths |

## Plugin Entry Required Fields

| Field | Type | Description |
|-------|------|-------------|
| `name` | string | Plugin identifier (kebab-case). Used in install: `/plugin install marketplace@plugin-name` |
| `source` | string/object | Plugin location (see Source Options below) |

## Plugin Entry Optional Fields

| Field | Type | Description |
|-------|------|-------------|
| `description` | string | Brief plugin description |
| `version` | string | Plugin version (semantic versioning) |
| `author` | object | Author info: `name` (required), `email` (optional), `url` (optional) |
| `homepage` | string | Plugin homepage or documentation URL |
| `repository` | string | Source code repository URL |
| `license` | string | SPDX license identifier (e.g., MIT, Apache-2.0) |
| `keywords` | array | Tags for discovery (array of strings) |
| `category` | string | Plugin category for organization |
| `tags` | array | Additional tags for searchability |
| `strict` | boolean | When `true` (default), plugin must have plugin.json. When `false`, marketplace entry defines the plugin. |

## Plugin Entry Component Fields

| Field | Type | Description |
|-------|------|-------------|
| `commands` | string/array | Custom paths to command files |
| `agents` | string/array | Custom paths to agent files |
| `skills` | string/array | Custom paths to skill directories |
| `hooks` | string/object | Hooks configuration or path |
| `mcpServers` | string/object | MCP server config or path |
| `lspServers` | string/object | LSP server config or path |
| `outputStyles` | string/array | Output style files/directories |

## Source Options

### Relative Path (for local/git-based distribution)

```json
"source": "./plugins/my-plugin"
```

### GitHub Source

```json
"source": {
  "source": "github",
  "repo": "owner/plugin-repo"
}
```

### Git URL Source

```json
"source": {
  "source": "url",
  "url": "https://gitlab.com/team/plugin.git"
}
```

## Complete Example

```json
{
  "name": "my-marketplace",
  "owner": {
    "name": "Your Name",
    "email": "you@example.com"
  },
  "metadata": {
    "description": "A collection of productivity plugins",
    "version": "1.0.0",
    "pluginRoot": "./plugins"
  },
  "plugins": [
    {
      "name": "code-formatter",
      "source": "./formatter",
      "description": "Automatic code formatting",
      "version": "2.1.0",
      "author": {
        "name": "Your Name",
        "email": "you@example.com",
        "url": "https://github.com/yourname"
      },
      "homepage": "https://docs.example.com/formatter",
      "repository": "https://github.com/yourname/formatter",
      "license": "MIT",
      "keywords": ["formatting", "code-quality"],
      "category": "productivity",
      "strict": true
    },
    {
      "name": "external-plugin",
      "source": {
        "source": "github",
        "repo": "otheruser/their-plugin"
      },
      "description": "A plugin from another repo",
      "version": "1.0.0"
    }
  ]
}
```

## Reserved Marketplace Names

These names cannot be used:

- `claude-code-marketplace`
- `claude-code-plugins`
- `claude-plugins-official`
- `anthropic-marketplace`
- `anthropic-plugins`
- `agent-skills`
- `life-sciences`
- Any name impersonating official marketplaces

## Notes

- Relative path sources only work with Git-based distribution
- For URL-based distribution, use GitHub or git URL sources
- When `pluginRoot` is set, plugin sources are relative to that directory
- Plugins are copied to cache on install; external references won't work
- Use `strict: false` when the marketplace entry fully defines the plugin (no separate plugin.json needed)
