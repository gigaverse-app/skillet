---
name: review
description: Review code changes - PR branch vs main (default), commit hash, or path pattern. Uses llm CLI for fast whole-PR review.
allowed-tools: Bash, Read, Write, AskUserQuestion
argument-hint: [commit-or-path]
---

# Code Review: {{ arg1 | default: "PR branch vs main" }}

## Step 1: Extract Changes

The review scripts are in the `pythonista-reviewing` skill. Run from your project root:

```bash
# The scripts expect to be run from the skill directory or with the full path
# You may need to adjust the path based on your plugin installation

# Option 1: If scripts are in PATH or you know the location
./extract-changes.sh "{{ arg1 }}"

# Option 2: Run extraction manually
git diff main...HEAD -- . ':!uv.lock' ':!poetry.lock' > /tmp/diff-src.txt
git diff main...HEAD -- tests/ ':!*.lock' > /tmp/diff-tests.txt
echo "MODE: pr" > /tmp/review-mode.txt
```

## Step 2: Review with LLM (if available)

```bash
# If llm tool is installed
if command -v llm &> /dev/null; then
    ./llm-review.sh -m gpt-4o
else
    echo "NOTE: llm tool not installed. Install with: pip install llm"
    echo "Proceeding with manual review..."
fi
```

## Your Task

Based on the extracted code changes:

1. **Start with Review Context** - Read /tmp/review-mode.txt:
   - If PR review: "Reviewing PR: [current_branch] vs [base_branch]"
   - If commit review: "Reviewing commit: [hash] - [title]"
   - If path review: "Reviewing paths: [pattern]"

2. **Review the Diff** - Read /tmp/diff-src.txt and /tmp/diff-tests.txt

3. **Identify Issues by Severity**:
   - 🔴 **Egregious**: God functions, massive duplication, security issues
   - 🟡 **Moderate**: Weak types, missing tests, minor duplication
   - ✅ **Good**: Highlight positive patterns

4. **PRESENT FINDINGS**:
   - Output complete review with all sections
   - Include file:line references
   - Add "Suggested Actions" section with numbered fixes

5. **ASK FOR APPROVAL** (Human-in-the-loop):
   - Use AskUserQuestion: "Which actions should I proceed with?"
   - DO NOT execute fixes until user approves

## Review Checklist

See `/pythonista-reviewing` for detailed guidelines:

- [ ] **Code duplication** - Same logic in 2+ places?
- [ ] **God functions** - Functions over 100 lines?
- [ ] **Weak types** - Any, object, raw dict/list?
- [ ] **Type-deficient patterns** - hasattr/getattr?
- [ ] **Meaningless tests** - Tests that just verify assignment?
- [ ] **Security issues** - Injection, hardcoded secrets?

## Critical Reminders

**NEVER assume review findings are correct.** Always get explicit user approval before taking action.
