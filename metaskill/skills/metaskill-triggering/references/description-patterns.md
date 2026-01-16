# Skill Description Patterns

Good and bad examples of skill descriptions for triggering.

## The Formula

```
<What it does> + <Specific actions> + <When to use it> + <Trigger keywords>
```

## Excellent Descriptions

### Testing Skill

```yaml
description: Write and review tests following TDD and best practices. ALWAYS use this skill BEFORE writing or modifying any test code. Triggers on "test", "tests", "testing", "TDD", "test-driven", "pytest", "add tests", "write tests", "test this", "unit test", "integration test", "test coverage", "bug fix", "fix bug", "verify", "edge case", or when about to create/edit files in tests/ directory.
```

**Why it works:**
- Clear purpose: "Write and review tests"
- Timing: "BEFORE writing or modifying"
- Many keyword variants: test, tests, testing, TDD
- User phrases: "add tests", "write tests", "test this"
- Action recognition: "about to create/edit files in tests/"

### Code Review Skill

```yaml
description: Review code for issues, patterns, and improvements. Use when reviewing PRs, checking code quality, doing code review, or when user mentions "review", "code review", "PR review", "check this code", "review changes", "review diff", "look at this PR".
```

**Why it works:**
- Clear purpose: "Review code for issues"
- Multiple use cases: PRs, quality, changes
- Exact user phrases: "check this code", "look at this PR"
- Keyword variants: review, code review, PR review

### Figma Integration Skill

```yaml
description: Extract design tokens and specs from Figma. Use when implementing designs, getting Figma metadata, or when user mentions "figma", "design tokens", "get_metadata", "design system", "node IDs", "design specs", "implement design".
```

**Why it works:**
- Specific domain: Figma
- Action verbs: Extract, implementing, getting
- Technical terms: design tokens, node IDs
- User phrases: "implement design"

## Poor Descriptions (Anti-Patterns)

### Too Vague

```yaml
# ❌ BAD
description: Helps with tests.

# Problems:
# - No action verbs
# - Only one keyword form
# - No "when to use"
# - No user phrases
```

### Too Formal

```yaml
# ❌ BAD
description: Facilitates the implementation of automated unit test suites utilizing pytest framework methodologies.

# Problems:
# - No casual phrases users say
# - Overly formal language
# - Missing keyword variants (test, tests, testing)
```

### Missing Variants

```yaml
# ❌ BAD
description: Write tests for code.

# Problems:
# - Missing: "testing", "test", "TDD"
# - Missing: "pytest", "unit test"
# - Missing user phrases: "add tests", "test this"
```

### No "When to Use"

```yaml
# ❌ BAD
description: Testing skill for pytest.

# Problems:
# - Doesn't say WHEN to invoke
# - Claude won't know to use it proactively
```

### Action Without Context

```yaml
# ❌ BAD
description: pytest runner.

# Problems:
# - Only mentions tool, not purpose
# - No triggers for "write tests", "TDD"
# - Won't trigger when user wants to CREATE tests
```

## Transformation Examples

### Example 1: Testing

```yaml
# ❌ Before
description: Testing utility.

# ✅ After
description: Write and review tests following TDD and best practices. ALWAYS use this skill BEFORE writing or modifying any test code. Triggers on "test", "tests", "testing", "TDD", "test-driven", "pytest", "add tests", "write tests", "test this", "unit test", "integration test", "test coverage", "bug fix", "fix bug", "verify", "edge case", or when about to create/edit files in tests/ directory.
```

### Example 2: Code Review

```yaml
# ❌ Before
description: Reviews code.

# ✅ After
description: Review code for issues, security problems, and improvements. Use when reviewing PRs, checking code quality, doing code review, or when user mentions "review", "code review", "PR review", "check this", "look at this", "review changes", "full diff", "cross-file patterns".
```

### Example 3: Documentation

```yaml
# ❌ Before
description: Documentation helper.

# ✅ After
description: Write and update documentation following project conventions. Use when creating docs, updating README, writing docstrings, or when user mentions "docs", "documentation", "readme", "docstring", "document this", "add docs", "write docs", "jsdoc", "pydoc".
```

## Keyword Brainstorming Template

When writing a description, brainstorm:

1. **Core nouns:** test, code, docs, config
2. **Variants:** test/tests/testing, doc/docs/documentation
3. **Verbs:** write, create, add, fix, review, update, generate
4. **User phrases:** "test this", "add tests", "write docs"
5. **Technical terms:** pytest, jest, eslint, prettier
6. **Casual language:** "TDD this", "check this", "look at"
7. **File patterns:** "tests/ directory", ".md files"
8. **Timing:** "BEFORE writing", "AFTER creating"

Combine into:
```yaml
description: <verb> <noun> <purpose>. Use when <timing/condition>. Triggers on "<keyword1>", "<keyword2>", "<phrase1>", "<phrase2>", or when <action pattern>.
```

## Character Budget

~1024 characters maximum. Prioritize:

1. **Essential keywords** (highest value)
2. **User phrases** (high value)
3. **"Use when" clause** (high value)
4. **Keyword variants** (medium value)
5. **Explanatory prose** (lowest value - cut first)

```yaml
# ❌ Wasting budget on prose
description: This skill is designed to help developers write better tests by following test-driven development practices and ensuring comprehensive coverage.

# ✅ Budget on keywords
description: Write tests with TDD. Triggers on "test", "tests", "testing", "TDD", "pytest", "add tests", "write tests", "test this", "coverage", "unit test".
```
