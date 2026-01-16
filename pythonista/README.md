# Pythonista Plugin

Python development best practices for Claude Code: testing, typing, async patterns, code review, debugging, pattern discovery, and NiceGUI development.

## Installation

```bash
# Claude Code
claude plugins add /path/to/pythonista

# Or add to your Claude settings
```

## Skills

| Skill | Trigger Keywords | Description |
|-------|------------------|-------------|
| **pythonista-testing** | test, pytest, TDD, mock, fixture | Testing best practices, mocking, fixtures, E2E |
| **pythonista-typing** | type, Pydantic, pyright, mypy | Type annotations, Pydantic models |
| **pythonista-async** | async, await, gather, concurrent | Async patterns, safe_gather, fail-fast |
| **pythonista-reviewing** | review, PR, diff, code quality | Code review, LLM tooling for full-diff review |
| **pythonista-debugging** | bug, error, fix, debug, traceback | Root cause analysis, avoiding workarounds |
| **pythonista-patterning** | pattern, reuse, DRY, refactor | Pattern discovery, code reuse |
| **pythonista-nicegui** | nicegui, quasar, tailwind, UI | NiceGUI styling, controllers, components |

## Commands

| Command | Usage | Description |
|---------|-------|-------------|
| `/review` | `/review` or `/review abc123` | Review code changes with optional LLM support |

## Agents

| Agent | Description |
|-------|-------------|
| `pythonista-reviewer` | Code review specialist for Python projects |

## Quick Reference

### Testing
```python
# ALWAYS use patch.object
@patch.object(MyClass, 'method_name')

# ALWAYS use Pydantic models for test data
def create_test_data() -> MyModel:
    return MyModel(field="value")

# NEVER mock the system under test
```

### Typing
```python
# NEVER use weak types
def process(data: Any) -> dict:  # BAD

# ALWAYS use specific types
def process(data: InputData) -> OutputData:  # GOOD

# Use Pydantic, not TypedDict or dataclass
```

### Async
```python
# Use safe_gather for fail-fast + timeout
results = await safe_gather(*tasks, timeout=30.0)

# Partial results
results = await safe_gather(*tasks, return_exceptions=True)
```

### Code Review
```bash
# Extract changes
./scripts/extract-changes.sh

# LLM review (requires: pip install llm)
./scripts/llm-review.sh -m gpt-4o
```

### NiceGUI
```python
# ALWAYS use inline style for gap (bug #2171)
with ui.row().style("gap: 0.75rem"):

# NEVER use Tailwind gap-* classes
```

## Directory Structure

```
pythonista/
├── .claude-plugin/
│   └── plugin.json
├── skills/
│   ├── pythonista-testing/
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── mocking.md
│   │       ├── test-data.md
│   │       ├── e2e-testing.md
│   │       ├── intent-and-testability.md
│   │       ├── concurrency.md
│   │       └── fixtures.md
│   ├── pythonista-typing/
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── pydantic-patterns.md
│   │       └── expanding-coverage.md
│   ├── pythonista-async/
│   │   ├── SKILL.md
│   │   └── references/
│   │       └── safe-gather.md
│   ├── pythonista-reviewing/
│   │   ├── SKILL.md
│   │   ├── references/
│   │   │   ├── what-to-flag.md
│   │   │   ├── code-bloat-patterns.md
│   │   │   └── llm-tooling.md
│   │   └── scripts/
│   │       ├── extract-changes.sh
│   │       ├── llm-review.sh
│   │       ├── llm-review-tests.sh
│   │       └── llm-review-types.sh
│   ├── pythonista-debugging/
│   │   └── SKILL.md
│   ├── pythonista-patterning/
│   │   └── SKILL.md
│   └── pythonista-nicegui/
│       ├── SKILL.md
│       └── references/
│           ├── nicegui-styling.md
│           ├── product-thinking.md
│           └── ui-architecture.md
├── agents/
│   └── pythonista-reviewer.md
├── commands/
│   └── review.md
└── README.md
```

## LLM Tooling Setup

For full-diff code review with large-context models:

```bash
# Install Simon Willison's llm tool
pip install llm

# Configure models
llm keys set openai          # For GPT-4
pip install llm-claude-3     # For Claude
llm keys set claude

# Run review
./skills/pythonista-reviewing/scripts/llm-review.sh -m gpt-4o
```

See `skills/pythonista-reviewing/references/llm-tooling.md` for full documentation.

## Related Skills Cross-Reference

All skills reference each other where relevant:
- Testing ↔ Debugging (TDD for bug fixes)
- Testing ↔ Typing (typed test data)
- Testing ↔ Async (async test patterns)
- Reviewing ↔ Typing (type issues to flag)
- Reviewing ↔ Patterning (duplication detection)
- NiceGUI ↔ Typing (Pydantic models for UI)
- NiceGUI ↔ Async (async UI patterns)
