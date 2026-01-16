#!/bin/bash
# Extract code changes for review in multiple modes
# Usage: extract-diff.sh [commit-or-path]
#
# Modes:
#   No argument     - PR mode: diff current branch vs main
#   Commit hash     - Commit mode: show changes from specific commit
#   Path pattern    - Path mode: fuzzy match files, show current state or diff
#
# Output:
#   /tmp/diff-src.txt      - Production code diff
#   /tmp/diff-tests.txt    - Test code diff
#   /tmp/review-mode.txt   - Metadata about the review
#   stdout                 - Summary of what was extracted

set -e

ARG="$1"
SRC_DIR="${SRC_DIR:-src}"
TESTS_DIR="${TESTS_DIR:-tests}"

# Detect main branch name
detect_main_branch() {
    git rev-parse --verify main >/dev/null 2>&1 && echo "main" && return
    git rev-parse --verify master >/dev/null 2>&1 && echo "master" && return
    echo "main"  # fallback
}

# Calculate diff metadata
calc_metadata() {
    local src_file="$1"
    local test_file="$2"
    local mode_file="$3"

    local src_size=$(wc -c < "$src_file" 2>/dev/null || echo "0")
    local test_size=$(wc -c < "$test_file" 2>/dev/null || echo "0")
    local total_size=$((src_size + test_size))
    local total_size_kb=$(echo "scale=2; $total_size / 1024" | bc 2>/dev/null || echo "0")

    local src_lines=$(wc -l < "$src_file" 2>/dev/null || echo "0")
    local test_lines=$(wc -l < "$test_file" 2>/dev/null || echo "0")

    # Count files in diff
    local src_files=$(grep -c '^diff --git\|^+++' "$src_file" 2>/dev/null || echo "0")
    local test_files=$(grep -c '^diff --git\|^+++' "$test_file" 2>/dev/null || echo "0")
    local total_files=$((src_files + test_files))

    echo "DIFF_SIZE_KB: $total_size_kb" >> "$mode_file"
    echo "DIFF_SIZE_BYTES: $total_size" >> "$mode_file"
    echo "FILE_COUNT: $total_files" >> "$mode_file"
    echo "SRC_LINES: $src_lines" >> "$mode_file"
    echo "TEST_LINES: $test_lines" >> "$mode_file"

    echo "Diff size: ${total_size_kb}KB across $total_files files"
    echo "Production: $src_lines lines, Tests: $test_lines lines"
}

if [ -z "$ARG" ]; then
    # ========== PR MODE: Branch vs Main ==========
    BASE_BRANCH=$(detect_main_branch)
    CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)

    echo "=== PR Review Mode ===" | tee /tmp/review-mode.txt
    echo "MODE: pr" >> /tmp/review-mode.txt
    echo "CURRENT_BRANCH: $CURRENT_BRANCH" >> /tmp/review-mode.txt
    echo "BASE_BRANCH: $BASE_BRANCH" >> /tmp/review-mode.txt
    echo "Comparing: $CURRENT_BRANCH vs $BASE_BRANCH"

    # Extract changes excluding lock files
    git diff "$BASE_BRANCH"...HEAD -- "$SRC_DIR/" ':!uv.lock' ':!*.lock' ':!package-lock.json' ':!yarn.lock' > /tmp/diff-src.txt 2>/dev/null || true
    git diff "$BASE_BRANCH"...HEAD -- "$TESTS_DIR/" ':!*.lock' > /tmp/diff-tests.txt 2>/dev/null || true

    calc_metadata /tmp/diff-src.txt /tmp/diff-tests.txt /tmp/review-mode.txt

elif git rev-parse --verify "$ARG" >/dev/null 2>&1; then
    # ========== COMMIT MODE: Specific Commit ==========
    echo "=== Commit Review Mode ===" | tee /tmp/review-mode.txt
    echo "MODE: commit" >> /tmp/review-mode.txt
    echo "COMMIT_HASH: $ARG" >> /tmp/review-mode.txt
    echo "COMMIT_TITLE: $(git log -1 --format=%s "$ARG" 2>/dev/null)" >> /tmp/review-mode.txt
    echo "COMMIT_DATE: $(git log -1 --format=%ci "$ARG" 2>/dev/null)" >> /tmp/review-mode.txt
    echo "COMMIT_AUTHOR: $(git log -1 --format='%an <%ae>' "$ARG" 2>/dev/null)" >> /tmp/review-mode.txt
    echo "Reviewing commit: $ARG"
    echo "  $(git log -1 --format=%s "$ARG" 2>/dev/null)"

    # Extract commit changes
    git show "$ARG" -- "$SRC_DIR/" ':!uv.lock' ':!*.lock' ':!package-lock.json' ':!yarn.lock' > /tmp/diff-src.txt 2>/dev/null || true
    git show "$ARG" -- "$TESTS_DIR/" ':!*.lock' > /tmp/diff-tests.txt 2>/dev/null || true

    calc_metadata /tmp/diff-src.txt /tmp/diff-tests.txt /tmp/review-mode.txt

else
    # ========== PATH MODE: Fuzzy Match ==========
    echo "=== Path Review Mode ===" | tee /tmp/review-mode.txt
    echo "MODE: path" >> /tmp/review-mode.txt
    echo "PATTERN: $ARG" >> /tmp/review-mode.txt
    echo "Searching for: $ARG"

    # Fuzzy matching: convert slashes to .* and handle - vs _
    SEARCH_PATTERN=$(echo "$ARG" | sed 's|/|.*|g' | sed 's|-|[_-]|g')
    echo "SEARCH_REGEX: $SEARCH_PATTERN" >> /tmp/review-mode.txt

    # Find matching source files
    SRC_FILES=""
    if [ -d "$SRC_DIR" ]; then
        SRC_FILES=$(find "$SRC_DIR" -type f -name "*.py" 2>/dev/null | grep -iE "$SEARCH_PATTERN" | grep -v __pycache__ | grep -v '\.pyc$' | head -50)
    fi

    # Find matching test files
    TEST_FILES=""
    if [ -d "$TESTS_DIR" ]; then
        TEST_FILES=$(find "$TESTS_DIR" -type f -name "*.py" 2>/dev/null | grep -iE "$SEARCH_PATTERN" | grep -v __pycache__ | grep -v '\.pyc$' | head -50)
    fi

    # Try to find related model files (common pattern in Python projects)
    MODEL_FILES=""
    if [ -n "$SRC_FILES" ]; then
        # Extract feature name from first match
        FEATURE=$(echo "$SRC_FILES" | head -1 | xargs -I{} dirname {} | xargs basename 2>/dev/null || true)
        if [ -n "$FEATURE" ]; then
            # Look for models directory
            MODEL_FILES=$(find "$SRC_DIR" -type f -path "*/models/*" -name "*.py" 2>/dev/null | grep -iE "$FEATURE" | head -10 || true)
        fi
    fi

    ALL_FILES=$(echo -e "$SRC_FILES\n$TEST_FILES\n$MODEL_FILES" | sort -u | grep -v "^$")

    if [ -z "$ALL_FILES" ]; then
        echo "ERROR: No files found matching '$ARG'" | tee /tmp/diff-src.txt
        echo "" > /tmp/diff-tests.txt
        echo "FILE_COUNT: 0" >> /tmp/review-mode.txt
        exit 1
    fi

    echo "" >> /tmp/review-mode.txt
    echo "=== MATCHED FILES ===" >> /tmp/review-mode.txt
    echo "$ALL_FILES" >> /tmp/review-mode.txt
    echo "Found $(echo "$ALL_FILES" | wc -l | tr -d ' ') matching files"

    # Extract content for each file
    > /tmp/diff-src.txt
    > /tmp/diff-tests.txt

    for file in $ALL_FILES; do
        echo "  - $file"

        # Check for uncommitted changes
        if git diff HEAD --quiet -- "$file" 2>/dev/null; then
            # No uncommitted changes - show full file content with header
            echo "=== FILE: $file ===" >> /tmp/diff-src.txt.tmp
            if git show HEAD:"$file" 2>/dev/null; then
                git show HEAD:"$file"
            else
                cat "$file" 2>/dev/null || true
            fi
        else
            # Show uncommitted changes as diff
            echo "=== DIFF: $file ===" >> /tmp/diff-src.txt.tmp
            git diff HEAD -- "$file" 2>/dev/null
        fi | if echo "$file" | grep -q "^$TESTS_DIR/\|/tests/\|_test\.py$\|test_"; then
            cat >> /tmp/diff-tests.txt
        else
            cat >> /tmp/diff-src.txt
        fi
    done

    calc_metadata /tmp/diff-src.txt /tmp/diff-tests.txt /tmp/review-mode.txt
fi

echo ""
echo "Output files:"
echo "  /tmp/diff-src.txt    - Production code"
echo "  /tmp/diff-tests.txt  - Test code"
echo "  /tmp/review-mode.txt - Review metadata"
