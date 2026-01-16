# Python Standards Plugin

A Claude Code plugin providing Python development best practices for testing, type checking, async patterns, code review, and NiceGUI development.

## Installation

Add to your Claude Code configuration:

```bash
claude --plugin-dir /path/to/python-standards
```

Or install as a plugin in your project's `.claude/plugins/` directory.

## Skills Included

### 1. Testing (`/testing`)

Comprehensive testing best practices following TDD methodology.

**Triggers:** test, tests, testing, TDD, pytest, add tests, write tests, unit test, integration test, mocking, patch.object

**Key Topics:**
- Invariant-based testing (test what SHOULD be true)
- Test-Driven Development workflow
- Mocking with `patch.object` (never string paths)
- Test data creation with Pydantic models
- E2E and user journey testing
- Concurrency testing patterns

### 2. Type Checking (`/type-checking`)

Patterns for pyright/basedpyright gradual type adoption.

**Triggers:** type check, pyright, basedpyright, mypy, type hints, type errors, type annotations, Any type, weak types

**Key Topics:**
- Pydantic + pyright patterns
- When to use `cast()` vs `# type: ignore`
- Expanding type coverage to new modules
- Avoiding weak types (Any, dict, list without parameters)

### 3. Async Patterns (`/async-patterns`)

Safe async/await patterns with fail-fast behavior.

**Triggers:** asyncio, async, await, gather, concurrent, parallel tasks, fail-fast, timeout, race condition

**Key Topics:**
- `safe_gather` vs `asyncio.gather`
- Fail-fast patterns for initialization
- Partial results with `return_exceptions=True`
- Timeout handling for cleanup operations

### 4. Code Review (`/code-review`)

PR-level code review focusing on structural issues.

**Triggers:** review code, review PR, review diff, code review, PR review, cross-file patterns

**Key Topics:**
- Egregious issues to flag (duplication, weak types, god functions)
- What NOT to flag (style minutia)
- Handling large diffs
- AI-generated code bloat patterns

### 5. NiceGUI Development (`/nicegui-development`)

NiceGUI styling, product thinking, and UI architecture.

**Triggers:** nicegui, quasar, tailwind, ui.row, ui.column, gap spacing, controller, dialog, modal

**Key Topics:**
- Gap spacing with inline styles (bug #2171 workaround)
- Height percentage issues
- Side-by-side layouts with `min-width: 0`
- Controller pattern for testable UI
- Product thinking for component design

## Directory Structure

```
python-standards/
├── .claude-plugin/
│   └── plugin.json
├── skills/
│   ├── testing/
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── mocking.md
│   │       ├── test-data.md
│   │       ├── e2e-testing.md
│   │       ├── intent-and-testability.md
│   │       ├── concurrency.md
│   │       └── fixtures.md
│   ├── type-checking/
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── patterns.md
│   │       └── expanding-coverage.md
│   ├── async-patterns/
│   │   └── SKILL.md
│   ├── code-review/
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── what-to-flag.md
│   │       └── code-bloat-patterns.md
│   └── nicegui-development/
│       ├── SKILL.md
│       └── references/
│           ├── nicegui-styling.md
│           ├── product-thinking.md
│           └── ui-architecture.md
└── README.md
```

## Usage

Skills are automatically triggered based on context. You can also invoke them directly:

```
/testing         # Get testing guidance
/type-checking   # Get type checking patterns
/async-patterns  # Get async/await patterns
/code-review     # Review code/PR
/nicegui-development  # Get NiceGUI patterns
```

## Core Principles

1. **Invariant-based testing** - Test what SHOULD be true, not what failed once
2. **Type safety** - Use specific types, avoid Any/dict/list without parameters
3. **Fail-fast async** - Cancel remaining tasks on first failure
4. **Cross-file review** - Look for patterns across the entire diff
5. **Component-first UI** - Same data should look the same everywhere

## Contributing

These skills were extracted from battle-tested patterns. To contribute:

1. Follow the TDD approach for skill creation (see `superpowers:writing-skills`)
2. Test with pressure scenarios before finalizing
3. Keep descriptions focused on "Use when..." triggers
4. Include concrete code examples
