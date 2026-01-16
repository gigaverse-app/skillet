# Skill Directory Patterns

When to use different organizational patterns for skills.

## Pattern 1: Standalone Skill (Simplest)

```
skill-name/
  SKILL.md
```

**Use when:**
- Topic is focused and atomic
- All content fits in one readable file
- No need for deep reference material

**Example:** A skill for a specific command or simple pattern.

## Pattern 2: Skill with References

```
skill-name/
  SKILL.md           <- Quick rules, 80% case
  references/
    deep-topic-1.md  <- Optional deep dive
    deep-topic-2.md  <- Optional deep dive
```

**Use when:**
- Core skill is clear but has nuances
- Some users need deep dives, others don't
- Deep content supports (doesn't replace) main skill

**Example:** Testing skill with deep dives on mocking, fixtures, etc.

**Key insight:** References are OPTIONAL reading. Put critical rules in SKILL.md body!

## Pattern 3: Skill Group (Plugin)

```
plugin-name/
├── .claude-plugin/
│   └── plugin.json
├── skills/
│   ├── topic-core/
│   │   └── SKILL.md
│   ├── topic-aspect-a/
│   │   └── SKILL.md
│   └── topic-aspect-b/
│       └── SKILL.md
├── agents/               <- Optional
│   └── helper-agent.md
└── README.md
```

**Use when:**
- Topic has 3+ distinct concerns
- Different users approach from different angles
- Each concern has its own trigger keywords
- You want N× trigger opportunities

**Example:** This skill-authoring plugin!

See `/skill-authoring-group` for comprehensive guidance.

## Pattern 4: Skill Group with Shared References

```
plugin-name/
├── .claude-plugin/
│   └── plugin.json
├── skills/
│   ├── topic-core/
│   │   ├── SKILL.md
│   │   └── references/    <- Skill-specific references
│   ├── topic-aspect-a/
│   │   └── SKILL.md       <- Can reference topic-core/references/
│   └── shared/            <- Cross-skill resources
│       └── common.md
└── README.md
```

**Use when:**
- Skill group with some skills needing deep dives
- Shared resources across multiple skills
- Complex domain requiring both breadth and depth

## Decision Tree

```
Is your topic focused and atomic?
├── YES → Pattern 1: Standalone Skill
└── NO → Does it have 3+ distinct concerns with different triggers?
    ├── YES → Pattern 3: Skill Group
    └── NO → Do you need deep reference material?
        ├── YES → Pattern 2: Skill with References
        └── NO → Pattern 1: Standalone Skill
```

## File Naming Conventions

### SKILL.md
- Always named `SKILL.md` (capitalized)
- Contains frontmatter + body content

### References
- Use lowercase with hyphens: `topic-name.md`
- Be descriptive: `mocking-strategies.md` not `mocking.md`
- Group related: `prefect-testing.md`, `prefect-flows.md`

### Agents
- Use lowercase with hyphens: `trigger-tester.md`
- Name describes what it does: `code-reviewer.md`

### Plugin Manifest
- Always `.claude-plugin/plugin.json`
- Use semantic versioning: `"version": "1.0.0"`

## Common Mistakes

### Over-structuring

```
# ❌ Too deep - hard to navigate
skill/
  references/
    category-a/
      subcategory-1/
        file.md

# ✅ Flat and scannable
skill/
  references/
    category-a-topic-1.md
    category-a-topic-2.md
```

### Critical Content in References

```
# ❌ Critical rule buried in optional file
references/advanced.md:
  "NEVER use patch() with string paths"

# ✅ Critical rules in mandatory SKILL.md
SKILL.md:
  "NEVER use patch() with string paths"
  "For deep mocking patterns, see references/mocking.md"
```

### Single Skill for Complex Topic

```
# ❌ Monolithic skill trying to do too much
big-testing-skill/
  SKILL.md  <- 500 lines covering everything

# ✅ Skill group with focused skills
testing-plugin/
  skills/
    testing-basics/
    testing-mocking/
    testing-tdd/
```

## Cross-Referencing

### Within Skill Group

Each skill body should reference siblings:

```markdown
## Related Skills

- For trigger optimization, see `/skill-authoring-trigger`
- For skill groups, see `/skill-authoring-group`
```

### To References

Link from SKILL.md to references:

```markdown
## Reference Files

- [references/content-template.md](references/content-template.md) - SKILL.md boilerplate
- [references/directory-patterns.md](references/directory-patterns.md) - This file
```

### To External Skills

Reference skills outside your plugin:

```markdown
For testing patterns, see `/testing`
```
