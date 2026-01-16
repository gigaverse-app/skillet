---
description: Review code changes - PR branch vs main (default), commit hash, or path pattern. Uses llm CLI for fast whole-PR review.
allowed-tools: Bash, Read, Write, AskUserQuestion
argument-hint: [commit-or-path]
---

# Code Review: {{ arg1 | default: "PR branch vs main" }}

## Step 1: Extract Changes

Run the diff extraction script:

```bash
# Find the pythonista scripts directory
SCRIPT_DIR=$(find . -path "*pythonista/scripts/extract-diff.sh" -type f 2>/dev/null | head -1 | xargs dirname)
if [ -z "$SCRIPT_DIR" ]; then
    echo "ERROR: Cannot find pythonista scripts. Make sure the plugin is installed."
    exit 1
fi
bash "$SCRIPT_DIR/extract-diff.sh" "{{ arg1 }}"
```

## Step 2: Review with LLM (if llm tool available)

```bash
if command -v llm &> /dev/null; then
    SCRIPT_DIR=$(find . -path "*pythonista/scripts/review-with-llm.sh" -type f 2>/dev/null | head -1 | xargs dirname)
    bash "$SCRIPT_DIR/review-with-llm.sh"
else
    echo "NOTE: llm tool not installed. Install with: pip install llm"
    echo "Proceeding with manual review..."
fi
```

## Your Task

Based on the extracted code changes:

1. **Start with Review Context** - Read and parse /tmp/review-mode.txt:
   - If PR review: "Reviewing PR: [current_branch] vs [base_branch]"
   - If commit review: "Reviewing commit: [hash] - [title]"
   - If path review: "Reviewing paths: [pattern]"
   - Include: "Diff size: [X] KB across [N] files"

2. **Review the Diff** - Read /tmp/diff-src.txt and /tmp/diff-tests.txt

3. **Identify Issues by Severity**:
   - 🔴 **Egregious**: God functions, massive duplication, security issues, missing types
   - 🟡 **Moderate**: Weak types, missing tests, minor duplication
   - ✅ **Good**: Highlight positive patterns worth preserving

4. **Prioritize by Impact**:
   - God functions (100+ lines) > Code duplication > Weak types
   - Security issues always first
   - Test gaps if tests are included

5. **PRESENT FINDINGS**:
   - Output complete review with all sections
   - Include file:line references where possible
   - Add "Suggested Actions" section with numbered fixes

6. **ASK FOR APPROVAL** (Human-in-the-loop):
   - Use AskUserQuestion: "Which actions should I proceed with?"
   - DO NOT create TODOs or execute fixes until user approves
   - User may reject, modify, or approve selectively

## Review Checklist

Focus on these egregious issues (see `/pythonista-reviewing` for details):

- [ ] **Code duplication** - Same logic in 2+ places?
- [ ] **God functions** - Functions over 100 lines?
- [ ] **Weak types** - Any, object, raw dict/list?
- [ ] **Type-deficient patterns** - hasattr/getattr?
- [ ] **Meaningless tests** - Tests that just verify assignment?
- [ ] **Missing error handling** - Unhandled exceptions?
- [ ] **Security issues** - Injection, hardcoded secrets?

## Critical Reminders

**NEVER assume review findings are correct.** The LLM review may suggest changes that are:
- Unnecessary
- Wrong for the codebase
- Over-engineered

Always get explicit user approval before taking action.
