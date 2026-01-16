# SKILL.md Content Template

Copy this template when creating new skills.

## Minimal Template

```markdown
---
name: skill-name
description: <Action verb> <what>. Use when <conditions>. Triggers on "<keyword1>", "<keyword2>", "<keyword3>".
---

# Skill Title

## Core Philosophy

<1-2 sentences: What problem does this solve? Key insight?>

## Quick Start

<The 80% case - most common use>

```bash
# Example command
example_command --flag
```

## Critical Rules

### Do This

```python
# ✅ CORRECT
good_pattern()
```

### Not This

```python
# ❌ INCORRECT
bad_pattern()
```

## Checklist

Before completing:
- [ ] Essential item 1
- [ ] Essential item 2

## Related Skills

- For X, see `/related-skill`
```

## Full Template with References

```markdown
---
name: skill-name
description: <Action verb> <what>. Use when <conditions>. Triggers on "<keyword1>", "<keyword2>", "<keyword3>", or when <situation>.
allowed-tools: Read, Edit, Bash(specific:*)
---

# Skill Title

## Core Philosophy

<1-2 sentences: What problem does this solve? Key insight?>

## Quick Start

<The 80% case - most common use>

### Check Existing Patterns

```bash
# Look for existing code
grep -r "pattern" src/
```

### Common Command

```bash
example_command --flag value
```

## Critical Rules

### Rule Category A

```python
# ✅ CORRECT - Explanation why
def good_example():
    return proper_approach()

# ❌ INCORRECT - Why this fails
def bad_example():
    return problematic_approach()
```

### Rule Category B

```python
# ✅ ALWAYS do this
correct_pattern()

# ❌ NEVER do this
incorrect_pattern()
```

## Common Patterns

### Pattern 1: Name

```python
def pattern_one():
    """Brief explanation."""
    return implementation()
```

### Pattern 2: Name

```python
def pattern_two():
    """Brief explanation."""
    return other_implementation()
```

## Checklist

Before completing:
- [ ] Critical check 1
- [ ] Critical check 2
- [ ] Critical check 3
- [ ] Verification step

## Reference Files

For detailed patterns and examples:
- [references/topic-a.md](references/topic-a.md) - Deep dive on A
- [references/topic-b.md](references/topic-b.md) - Deep dive on B
- [references/topic-c.md](references/topic-c.md) - Deep dive on C

## Related Skills

- For X optimization, see `/related-skill-x`
- For Y patterns, see `/related-skill-y`

**Remember**: <Key takeaway in one sentence.>
```

## Style Guidelines

### Code Blocks

Always use `✅ CORRECT` and `❌ INCORRECT` markers:

```python
# ✅ CORRECT - Brief reason
good_code()

# ❌ INCORRECT - Brief reason
bad_code()
```

### Section Ordering

1. Core Philosophy (why this matters)
2. Quick Start (immediate value)
3. Critical Rules (must-know)
4. Common Patterns (how-to)
5. Checklist (verification)
6. References (deep dives)
7. Related Skills (cross-links)

### Language

- Lead with verbs: "Use", "Check", "Verify", "Run"
- Be direct: "Do this" not "You should consider doing this"
- Bullets over paragraphs
- Action before theory

### Length Guidelines

| Section | Target Length |
|---------|---------------|
| Core Philosophy | 1-2 sentences |
| Quick Start | 5-10 lines |
| Each Critical Rule | 1 code block + 1 sentence explanation |
| Checklist | 5-10 items |
| Related Skills | 2-4 links |
