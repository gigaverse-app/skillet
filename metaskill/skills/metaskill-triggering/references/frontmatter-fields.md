# Skill Frontmatter Fields Reference

Complete reference for all SKILL.md frontmatter fields.

## Required Fields

### `name`

The skill identifier. Used for manual invocation with `/skill-name`.

```yaml
name: my-skill-name
```

**Rules:**
- Lowercase with hyphens
- No spaces or special characters
- Unique within the plugin/project

### `description`

**THE MOST CRITICAL FIELD.** This is the ONLY field that affects auto-triggering.

```yaml
description: <What it does>. Use when <conditions>. Triggers on "<keyword1>", "<keyword2>".
```

**Rules:**
- Maximum ~1024 characters
- Include action verbs
- Include keyword variants
- Include user phrases
- Include "Use when" clause

See the main SKILL.md for trigger optimization techniques.

## Optional Fields

### `allowed-tools`

Restricts which tools Claude can use when the skill is active.

```yaml
allowed-tools: Read, Edit, Write, Bash(uv run pytest:*), Glob, Grep
```

**Syntax:**
- Comma-separated tool names
- Bash patterns: `Bash(command:*)` allows commands starting with `command`
- Multiple Bash patterns: `Bash(npm test:*), Bash(npm run lint:*)`

**Common Patterns:**

```yaml
# Read-only skill
allowed-tools: Read, Glob, Grep

# Testing skill
allowed-tools: Read, Edit, Write, Bash(uv run pytest:*), Bash(uv run pre-commit:*), Glob, Grep

# Full access (default if omitted)
# (no allowed-tools field)
```

**Effect:** Does NOT affect triggering. Only limits tools after skill activates.

### `disable-model-invocation`

Blocks automatic triggering. Skill can only be invoked manually with `/skill-name`.

```yaml
disable-model-invocation: true
```

**Use when:**
- Skill is dangerous and requires explicit user intent
- Skill is for specific workflows only
- You want to prevent false positives

**Default:** `false` (auto-triggering enabled)

### `skills`

Makes other skills available to this skill. Useful for skill groups or composite skills.

```yaml
skills:
  - skill-authoring
  - skill-authoring-trigger
```

**Note:** Subagents do NOT inherit skills from parent. Use this field explicitly.

### `model`

Override the model used for this skill.

```yaml
model: opus
```

**Values:** `opus`, `sonnet`, `haiku`

**Use when:**
- Skill needs higher reasoning (opus)
- Skill needs speed over depth (haiku)

## Field Effect Summary

| Field | Affects Triggering? | Affects Execution? |
|-------|---------------------|-------------------|
| `name` | Only `/name` invocation | Identification |
| `description` | **YES - MAIN TRIGGER** | Displayed to user |
| `allowed-tools` | No | Restricts available tools |
| `disable-model-invocation` | Blocks auto-trigger | - |
| `skills` | No | Makes other skills available |
| `model` | No | Changes model used |

## Example: Complete Frontmatter

```yaml
---
name: testing
description: Write and review tests following TDD and best practices. ALWAYS use this skill BEFORE writing or modifying any test code. Triggers on "test", "tests", "testing", "TDD", "test-driven", "pytest", "add tests", "write tests", "test this", "unit test", "integration test", "test coverage", "bug fix", "fix bug", "verify", "edge case", or when about to create/edit files in tests/ directory.
allowed-tools: Read, Edit, Write, Bash(uv run pytest:*), Bash(uv run pre-commit:*), Glob, Grep
---
```

## Anti-Patterns

### Trusting Other Fields to Trigger

```yaml
# ❌ WRONG - `allowed-tools` doesn't help triggering
name: my-skill
allowed-tools: Read, Bash(pytest:*)  # This won't trigger on "pytest"

# ✅ CORRECT - Keywords in description
name: my-skill
description: ...triggers on "pytest"...
allowed-tools: Read, Bash(pytest:*)
```

### Empty or Minimal Description

```yaml
# ❌ FAILS - Won't trigger reliably
name: my-skill
description: Testing helper.

# ✅ WORKS - Rich description
name: my-skill
description: Write and review tests. Use when creating tests, debugging failures. Triggers on "test", "tests", "pytest", "mock", "fixture".
```

### Forgetting `disable-model-invocation` Effect

```yaml
# ⚠️ This skill will NEVER auto-trigger
name: dangerous-skill
description: Does dangerous things...  # Good keywords, but...
disable-model-invocation: true         # ...blocked from auto-discovery!
```
