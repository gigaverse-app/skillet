# Pythonista Code Review Scripts

Scripts for extracting and reviewing code changes using the `llm` CLI tool.

## Why These Scripts?

1. **Large Context Reviews**: Review entire PR diffs in one go using models with bigger context windows (100K+)
2. **Multi-Model Insights**: Different models catch different issues - use Claude, GPT-4, Gemini, etc.
3. **Fast High-Level Reviews**: Complement Claude Code's detailed file-by-file review with fast whole-PR reviews

## Prerequisites: Simon Willison's llm Tool

Install the [llm CLI tool](https://llm.datasette.io/):

```bash
# Install llm
pip install llm
# or
pipx install llm

# Configure API keys for your preferred providers
llm keys set anthropic    # For Claude models (sonnet, opus, haiku)
llm keys set openai       # For GPT-4, GPT-4-turbo
llm keys set gemini       # For Gemini models

# Verify installation
llm --version
llm models   # List available models
```

### Recommended Models for Code Review

| Model | Strengths | Context |
|-------|-----------|---------|
| `sonnet` | Best balance of speed/quality | 200K |
| `opus` | Deepest analysis | 200K |
| `gpt-4-turbo` | Good at architecture issues | 128K |
| `gemini-1.5-pro` | Huge context, good at patterns | 1M |

## Scripts

### extract-diff.sh

Extracts code changes for review in multiple modes:

```bash
# PR Mode: Compare current branch vs main
./extract-diff.sh

# Commit Mode: Review a specific commit
./extract-diff.sh abc123

# Path Mode: Fuzzy match files by pattern
./extract-diff.sh service/user
./extract-diff.sh auth
```

**Output files:**
- `/tmp/diff-src.txt` - Production code changes
- `/tmp/diff-tests.txt` - Test code changes
- `/tmp/review-mode.txt` - Review metadata

**Environment variables:**
- `SRC_DIR` - Source directory (default: `src`)
- `TESTS_DIR` - Tests directory (default: `tests`)

### review-with-llm.sh

Runs LLM-based code review on extracted changes:

```bash
# Basic review with Claude Sonnet
./extract-diff.sh && ./review-with-llm.sh

# Use a different model
./review-with-llm.sh -m gpt-4-turbo
./review-with-llm.sh -m opus

# Include project-specific guidelines
./review-with-llm.sh -g ./docs/guidelines/

# Use custom review prompt
./review-with-llm.sh -p ./my-review-prompt.txt
```

**Options:**
- `-m MODEL` - LLM model to use (default: sonnet)
- `-g DIR` - Directory with guideline .md files to include
- `-p FILE` - Custom prompt file for review instructions

## Workflow Examples

### Quick PR Review

```bash
# Extract and review current branch vs main
cd my-project
./extract-diff.sh && ./review-with-llm.sh
```

### Review with Multiple Models

```bash
# Get different perspectives
./extract-diff.sh
./review-with-llm.sh -m sonnet > review-claude.txt
./review-with-llm.sh -m gpt-4-turbo > review-gpt.txt

# Compare findings
diff review-claude.txt review-gpt.txt
```

### Review Specific Feature

```bash
# Review all auth-related files
./extract-diff.sh auth
./review-with-llm.sh -m opus
```

### Include Project Guidelines

```bash
# Create a guidelines directory with your coding standards
mkdir -p docs/review-guidelines
echo "# Type Hints\nAlways use lowercase list, dict..." > docs/review-guidelines/typing.md
echo "# Testing\nUse pytest, mock with patch.object..." > docs/review-guidelines/testing.md

# Review with guidelines
./extract-diff.sh && ./review-with-llm.sh -g docs/review-guidelines/
```

## Integration with Claude Code

These scripts complement Claude Code's code review:

1. **Fast Whole-PR Review**: Run `./extract-diff.sh && ./review-with-llm.sh` for a quick high-level review
2. **Use Findings as Hints**: Tell Claude to investigate specific issues found by the LLM review
3. **Multi-Model Validation**: Cross-check important changes with multiple models

Example Claude Code workflow:
```
User: Review my PR
Claude: Let me first get a high-level view with the llm tool...
        [runs extract-diff.sh && review-with-llm.sh]
        The llm review found these potential issues:
        1. Missing null check in user_service.py:45
        2. Test coverage gap for error handling
        Let me investigate these in detail...
```

## Troubleshooting

### "llm command not found"
Install the llm tool: `pip install llm`

### "No API key found"
Set your API key: `llm keys set anthropic` (or openai, gemini)

### "No code changes to review"
Run `extract-diff.sh` first, or check that your branch has changes vs main.

### Review is too large
For very large diffs, the script may hit context limits. Options:
- Use a model with larger context (gemini-1.5-pro has 1M tokens)
- Review specific paths: `./extract-diff.sh path/to/feature`
- Split the review into production and tests separately
