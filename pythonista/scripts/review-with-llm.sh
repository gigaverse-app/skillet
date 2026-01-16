#!/bin/bash
# Run LLM-based code review on extracted changes
# Usage: review-with-llm.sh [-m model] [-g guidelines_dir] [-p prompt_file]
#
# Prerequisites:
#   pip install llm
#   llm keys set anthropic  # or other provider
#
# Options:
#   -m MODEL          LLM model to use (default: sonnet)
#   -g GUIDELINES     Directory containing guideline .md files
#   -p PROMPT         Custom prompt file for code review
#   -h                Show this help
#
# The script reads from files created by extract-diff.sh:
#   /tmp/diff-src.txt      - Production code changes
#   /tmp/diff-tests.txt    - Test code changes
#   /tmp/review-mode.txt   - Review context/metadata

set -e

MODEL="sonnet"
GUIDELINES_DIR=""
PROMPT_FILE=""

# Default code review prompt
DEFAULT_PROMPT="You are an expert code reviewer. Review the following code changes and identify:

1. **Critical Issues**: Bugs, security vulnerabilities, data loss risks
2. **Design Problems**: Architecture issues, wrong abstractions, missing patterns
3. **Code Quality**: Readability, maintainability, naming issues
4. **Testing Gaps**: Missing tests, inadequate coverage, test anti-patterns

Focus on EGREGIOUS issues that MUST be fixed before merge.
Skip minor style nitpicks unless they indicate deeper problems.

For each issue found, provide:
- Severity: CRITICAL / HIGH / MEDIUM
- Location: File and approximate line
- Problem: What's wrong
- Fix: How to fix it

If code looks good, say so briefly."

usage() {
    head -20 "$0" | grep "^#" | cut -c3-
    exit 0
}

while getopts "m:g:p:h" opt; do
    case $opt in
        m) MODEL="$OPTARG" ;;
        g) GUIDELINES_DIR="$OPTARG" ;;
        p) PROMPT_FILE="$OPTARG" ;;
        h) usage ;;
        *) usage ;;
    esac
done

# Check if llm is installed
if ! command -v llm &> /dev/null; then
    echo "ERROR: 'llm' command not found."
    echo ""
    echo "Install Simon Willison's llm tool:"
    echo "  pip install llm"
    echo "  # or"
    echo "  pipx install llm"
    echo ""
    echo "Then configure a model provider:"
    echo "  llm keys set anthropic    # for Claude models"
    echo "  llm keys set openai       # for GPT models"
    echo ""
    echo "See: https://llm.datasette.io/"
    exit 1
fi

# Check if we have any changes to review
if [ ! -s /tmp/diff-src.txt ] && [ ! -s /tmp/diff-tests.txt ]; then
    echo "No code changes to review."
    echo "Run extract-diff.sh first to extract changes."
    exit 0
fi

# Build the prompt
build_prompt() {
    # Start with review prompt
    if [ -n "$PROMPT_FILE" ] && [ -f "$PROMPT_FILE" ]; then
        echo "=== REVIEW INSTRUCTIONS ==="
        cat "$PROMPT_FILE"
    else
        echo "=== REVIEW INSTRUCTIONS ==="
        echo "$DEFAULT_PROMPT"
    fi

    # Add project guidelines if provided
    if [ -n "$GUIDELINES_DIR" ] && [ -d "$GUIDELINES_DIR" ]; then
        echo -e "\n=== PROJECT GUIDELINES ==="
        for f in "$GUIDELINES_DIR"/*.md; do
            if [ -f "$f" ]; then
                echo -e "\n--- $(basename "$f") ---"
                cat "$f"
            fi
        done
    fi

    # Add review context
    if [ -f /tmp/review-mode.txt ]; then
        echo -e "\n=== CODE REVIEW CONTEXT ==="
        cat /tmp/review-mode.txt
    fi

    # Add production code
    if [ -s /tmp/diff-src.txt ]; then
        echo -e "\n=== PRODUCTION CODE ==="
        cat /tmp/diff-src.txt
    fi

    # Add test code
    if [ -s /tmp/diff-tests.txt ]; then
        echo -e "\n=== TEST CODE ==="
        cat /tmp/diff-tests.txt
    fi
}

# Show what we're doing
echo "=== LLM Code Review ==="
echo "Model: $MODEL"
if [ -n "$GUIDELINES_DIR" ]; then
    echo "Guidelines: $GUIDELINES_DIR"
fi
if [ -f /tmp/review-mode.txt ]; then
    grep -E "^MODE:|^CURRENT_BRANCH:|^COMMIT_HASH:|^PATTERN:" /tmp/review-mode.txt 2>/dev/null || true
fi

# Calculate input size
INPUT_SIZE=$(build_prompt | wc -c)
INPUT_SIZE_KB=$(echo "scale=1; $INPUT_SIZE / 1024" | bc 2>/dev/null || echo "$((INPUT_SIZE / 1024))")
echo "Input size: ${INPUT_SIZE_KB}KB"
echo ""

# Run the review
build_prompt | llm -m "$MODEL"
