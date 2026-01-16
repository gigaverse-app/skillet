# Expanding Type Coverage

## CRITICAL RULE

**The job is NOT done until tests are also under type checking, WITHOUT ERRORS.**

When adding a module to type checking, you MUST also add its directly connected test files AND fix all type errors in both the module and its tests. This is NON-NEGOTIABLE.

## Why Include Tests

1. Tests are type-checked alongside the code they test
2. Type errors in test code are caught early
3. The module's public API is validated by type-checked tests
4. The entire module (source + tests) is fully type-safe

## DO NOT Consider a Module "Done" If

- Tests are not included in type checking config
- Tests have type errors (even if source passes)
- You're deferring test fixes "for later"

## Workflow: Add Module to Type Checking

### 1. Identify the Module and Its Tests

Find tests that directly import from the module:
```bash
find tests -name "*.py" -exec grep -l "from myapp.module.path" {} \;
```

Focus on:
- Tests in `tests/test_<module_name>/` for common modules
- API-level tests that directly test the module's functionality

### 2. Add Both Module and Tests to Config

For pyrightconfig.json:
```json
{
  "include": [
    "src/myapp/my_module",
    "tests/test_my_module/"
  ]
}
```

For pyproject.toml with pyright:
```toml
[tool.pyright]
include = ["src/myapp/my_module", "tests/test_my_module/"]
```

### 3. Run Type Checking and Fix Errors

```bash
pyright src/myapp/my_module tests/test_my_module/
# or
basedpyright src/myapp/my_module tests/test_my_module/
```

### 4. Fix Errors Following Guidelines

- Hunt down root causes (don't use `# type: ignore` as first resort)
- Fix decorator return types, add proper annotations
- Only use `# type: ignore` for legitimate cases (see SKILL.md)

### 5. Run Tests to Verify No Behavior Changes

```bash
pytest tests/test_my_module/ -v
```

### 6. Create PR with Descriptive Commit Messages

## If Tests Have Many Pre-Existing Errors

You have two options:

1. **Fix the errors** - Preferred if errors are straightforward (missing annotations, wrong types)
2. **Defer adding tests** - If fixing requires significant refactoring, add tests in follow-up PR after cleaning them up

Choose option 1 when possible. Option 2 should be rare and explicitly documented in the PR.

## Validation Checklist

Before submitting PR:
- [ ] Module added to type checking config include list
- [ ] Tests added to type checking config include list
- [ ] Type checker passes with 0 errors on both module and tests
- [ ] pytest passes on tests
- [ ] No behavior changes (`git diff main` reviewed)
- [ ] PR description explains what module was added and why
