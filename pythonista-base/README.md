# Pythonista

Python best practices for professional development: patterns, testing, typing, debugging, code review, and NiceGUI development.

## Installation

```bash
# Quick iteration (development)
claude --plugin-dir ./pythonista

# Or add to marketplace
/plugin marketplace add /path/to/pythonista
/plugin install pythonista
```

## Skills

| Skill | Triggers | Purpose |
|-------|----------|---------|
| `/pythonista-patterning` | pattern, reuse, duplicate, refactor | Pattern discovery and architecture trust |
| `/pythonista-debugging` | bug, error, fix, debug, workaround | Root cause fixing, avoiding workarounds |
| `/pythonista-testing` | test, pytest, TDD, mock, fixture | Testing best practices with pytest |
| `/pythonista-typing` | type, Pydantic, BaseModel, annotation | Type annotations and Pydantic patterns |
| `/pythonista-reviewing` | review, PR, diff, code review | Code review for structural issues |
| `/pythonista-nicegui` | nicegui, quasar, tailwind, ui.row, gap | NiceGUI styling, components, architecture |

## Commands

| Command | Purpose |
|---------|---------|
| `/review [arg]` | Run LLM-powered code review on PR, commit, or path |

## Agents

| Agent | Purpose |
|-------|---------|
| `pythonista-reviewer` | Thorough code review identifying egregious issues |

## Scripts

The plugin includes scripts for LLM-powered code review using [Simon Willison's llm tool](https://llm.datasette.io/):

| Script | Purpose |
|--------|---------|
| `scripts/extract-diff.sh` | Extract diffs in PR, commit, or path mode |
| `scripts/review-with-llm.sh` | Run code review with large-context LLMs |

**Setup:**
```bash
pip install llm && llm keys set anthropic
```

**Usage:**
```bash
./scripts/extract-diff.sh && ./scripts/review-with-llm.sh
./scripts/review-with-llm.sh -m opus  # Use different model
```

See `scripts/README.md` for full documentation.

## Core Principles

### Pattern Discovery
- Search for existing patterns before writing new code
- Follow established patterns exactly
- Extract simple helpers, ask before creating infrastructure

### Trust the Architecture
- Don't duplicate validation from lower layers
- Let APIs handle their responsibilities
- Service layer delegates, doesn't second-guess

### Root Cause Fixing
- Never work around problems with wrappers
- No `__getattr__` magic, no adapter classes
- Simple, explicit code over complex workarounds

### Pydantic First
- Always use Pydantic models for structured data
- TypedDict and dataclasses are prohibited without authorization
- External system data must go through Pydantic validation

### Type Safety
- Modern Python syntax (lowercase `list`, `dict`, `tuple`)
- Never use `Any` when structure is known
- Complex return types need named models
- `hasattr`/`getattr` indicate type deficiency

### Testing
- Invariant-based tests, not bug-affirming tests
- Mock dependencies, not the system under test
- Use `patch.object`, never `patch` with string paths
- E2E tests call production code, not manual state construction

### NiceGUI Development
- Never use Tailwind `gap-*` classes (use inline styles)
- Never use `height: 100%` inside `max-height` container
- Use `min-width: 0` on flex children with charts
- Extract business logic from UI handlers into controllers

## Quick Reference

### Type Annotations
```python
# CORRECT
def process(items: list[str]) -> dict[str, int]: ...

# WRONG
from typing import List, Dict
def process(items: List[str]) -> Dict[str, int]: ...
```

### Pydantic Models
```python
# CORRECT
class User(BaseModel):
    name: str
    email: str

# WRONG - raw dict
def get_user() -> dict[str, Any]:
    return {"name": "Bob", "email": "bob@example.com"}
```

### Mocking
```python
# CORRECT
@patch.object(MyClass, 'method')
def test_something(mock_method): ...

# WRONG
@patch('module.path.MyClass.method')
def test_something(mock_method): ...
```

### Testing
```python
# CORRECT - Invariant test
def test_email_must_be_valid():
    """INVARIANT: Email must contain @"""
    with pytest.raises(ValidationError):
        User(name="Bob", email="invalid")

# WRONG - Bug-affirming test
def test_bug_123():
    assert user.email is not None  # Just proves bug existed
```

## Directory Structure

```
pythonista/
├── .claude-plugin/
│   └── plugin.json
├── skills/
│   ├── pythonista-patterning/
│   │   └── SKILL.md
│   ├── pythonista-debugging/
│   │   └── SKILL.md
│   ├── pythonista-testing/
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── mocking.md
│   │       ├── test-data.md
│   │       ├── e2e-testing.md
│   │       └── testability.md
│   ├── pythonista-typing/
│   │   ├── SKILL.md
│   │   └── references/
│   │       └── pydantic-patterns.md
│   ├── pythonista-reviewing/
│   │   ├── SKILL.md
│   │   └── references/
│   │       └── what-to-flag.md
│   └── pythonista-nicegui/
│       ├── SKILL.md
│       └── references/
│           ├── nicegui-styling.md
│           ├── product-thinking.md
│           └── ui-architecture.md
├── commands/
│   └── review.md
├── agents/
│   └── pythonista-reviewer.md
├── scripts/
│   ├── README.md
│   ├── extract-diff.sh
│   └── review-with-llm.sh
└── README.md
```

## License

MIT
