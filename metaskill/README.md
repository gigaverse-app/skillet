# Metaskill Plugin

Meta-tooling for writing better Claude Code skills with optimal triggering and naming conventions.

## Installation

Load the plugin with Claude Code:

```bash
claude --plugin-dir ./metaskill
```

Or add to your Claude Code settings for persistent loading.

## Skills Included

### `/metaskill-naming`

**Naming convention and brainstorming.** Covers:
- The naming convention (neutral noun prefix, -ing suffix for skills)
- Brainstorming process for plugin and atom names
- Validation checklist for names

**Triggers on:** "name plugin", "name skill", "naming convention", "brainstorm names", "what should I call"

### `/metaskill-authoring`

**Entry point for skill creation.** Covers:
- SKILL.md structure and content templates
- Directory organization patterns
- Progressive disclosure techniques
- When to use references vs skill groups

**Triggers on:** "write skill", "create skill", "author skill", "new skill", "skill structure", "SKILL.md"

### `/metaskill-triggering`

**Trigger optimization specialist.** Covers:
- How triggering actually works (ONLY description matters!)
- The description formula
- Keyword selection and variants
- Debugging non-triggering skills

**Triggers on:** "trigger", "frontmatter", "description", "skill not triggering", "optimize trigger"

### `/metaskill-grouping`

**The skill group pattern (KEY INNOVATION).** Covers:
- Why skill groups beat monolithic skills
- When to use groups vs single skills
- Cross-referencing for progressive disclosure
- Plugin structure for skill groups

**Triggers on:** "plugin", "multiple skills", "related skills", "skill group", "skill family"

### `/metaskill-packaging`

**Plugin packaging and distribution.** Covers:
- Plugin structure (what goes where)
- The critical rule: components at root, NOT in .claude-plugin/
- Dogfooding approaches (--plugin-dir vs marketplace)
- Single vs multiple plugins in a repo
- Internal vs external plugin placement

**Triggers on:** "plugin structure", "plugin.json", "package plugin", "marketplace", "dogfood", "--plugin-dir"

## Agent Included

### `metaskill-trigger-tester`

Analyzes skill descriptions for trigger quality:
- Extracts and analyzes keywords
- Generates test prompts (should/shouldn't trigger)
- Identifies coverage gaps
- Provides specific recommendations

**Usage:** "Analyze the triggers for /testing skill"

## Key Concepts

### The Naming Convention

```
┌──────────────────────────────────────────────────────────────────┐
│  Plugin Name = Common Prefix = NEUTRAL NOUN                      │
│                                                                  │
│  ┌──────────┬────────────────────┬─────────────────────────┐    │
│  │   Type   │   Suffix Form      │   Example               │    │
│  ├──────────┼────────────────────┼─────────────────────────┤    │
│  │ Skill    │ -ing (gerund)      │ metaskill-authoring     │    │
│  │ Agent    │ -er/-or (role)     │ metaskill-trigger-tester│    │
│  │ Command  │ imperative verb    │ /metaskill-create       │    │
│  └──────────┴────────────────────┴─────────────────────────┘    │
│                                                                  │
│  ❌ NO type postfixes: -skill, -agent, -command                  │
│  ❌ NO verb-form prefixes: skill-authoring-, code-reviewing-     │
└──────────────────────────────────────────────────────────────────┘
```

### The Skill Group Pattern

When creating skills for complex topics with 3+ distinct concerns:

```
# ❌ Monolithic skill (limited triggers)
big-skill/
  SKILL.md         # One description
  references/      # Optional deep dives

# ✅ Skill group (multiple trigger opportunities)
metaskill/                       # Neutral noun prefix
  skills/
    metaskill-authoring/         # ends in -ing
    metaskill-triggering/        # ends in -ing
    metaskill-grouping/          # ends in -ing
```

Benefits:
- N descriptions = N× trigger opportunities
- Each skill body is MANDATORY when triggered
- Cross-references teach Claude about siblings

### Trigger Formula

```yaml
description: <What it does> + <Specific actions> + <When to use it> + <Trigger keywords>
```

Only the `description` field affects auto-triggering!

## File Structure

```
metaskill/
├── .claude-plugin/
│   └── plugin.json
├── skills/
│   ├── metaskill-naming/
│   │   └── SKILL.md
│   ├── metaskill-authoring/
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── content-template.md
│   │       └── directory-patterns.md
│   ├── metaskill-triggering/
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── frontmatter-fields.md
│   │       └── description-patterns.md
│   ├── metaskill-grouping/
│   │   └── SKILL.md
│   └── metaskill-packaging/
│       └── SKILL.md
├── agents/
│   └── metaskill-trigger-tester.md
└── README.md
```

## Quick Start

1. **Naming a new plugin?** Ask Claude: "What should I name my plugin?"
   - `/metaskill-naming` will trigger
   - Brainstorm neutral noun prefixes

2. **Creating a new skill?** Ask Claude: "Help me create a skill for X"
   - `/metaskill-authoring` will trigger
   - It will ask: single skill or skill group?

3. **Skill not triggering?** Ask Claude: "Why isn't my skill triggering?"
   - `/metaskill-triggering` will trigger
   - Check description for keyword coverage

4. **Building a plugin?** Ask Claude: "I want to create a plugin with multiple skills"
   - `/metaskill-grouping` will trigger
   - Learn the skill group pattern

5. **Packaging a plugin?** Ask Claude: "How do I structure my plugin for distribution?"
   - `/metaskill-packaging` will trigger
   - Learn plugin structure, dogfooding, and marketplace setup

## Self-Demonstrating

This plugin demonstrates the conventions it teaches:
- **Neutral noun prefix:** `metaskill` (not `skill-authoring`)
- **Skills end in -ing:** `metaskill-authoring`, `metaskill-triggering`, etc.
- **Agent is role noun:** `metaskill-trigger-tester`
- **Five related skills** with distinct triggers
- **Cross-references** in every skill body
- **Multiple entry points** for different user needs

## License

MIT
