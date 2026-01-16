# Intent Documentation and Testability

## Core Principles

1. **Document intent at the SOURCE** where data is created, not just where it's consumed
2. **Use function design to enforce invariants** - exclude parameters that shouldn't be modified
3. **Extract pure functions** from infrastructure-heavy methods to enable testing without mocks
4. **Test behavior** (inputs -> outputs), never implementation details
5. **Never write sham tests** - tests that mock constructors test the mock, not production code

## Document Intent at the SOURCE

**ALWAYS document the "why" where data is created or transformed.**

```python
# WRONG - Documentation only at consumer
def normalize_screenshare_user_id(value: str) -> str:
    """Normalize screenshare user IDs."""  # WHY? What's preserved?
    if value.endswith("_screenshare"):
        return "screenshare_participant"
    return value

# CORRECT - Documentation at source AND consumer
# livekit_transcript_agent.py (SOURCE)
# When a user shares their screen, LiveKit creates a separate audio track.
# We append "_screenshare" to distinguish this track.
# Real identity is preserved in gv_user_id for analytics/auditing.
user_id, user_name = apply_screenshare_suffix(user_id, user_name, is_screenshare)
```

## Use Function Design to Enforce Invariants

**Make invalid states impossible through function signatures.**

```python
# WRONG - Function accepts gv_user_id, requires discipline
def apply_suffix(user_id, user_name, gv_user_id, is_screenshare):
    if is_screenshare:
        user_id = f"{user_id}_screenshare"
        # gv_user_id must NOT be modified... but nothing prevents it
    return user_id, user_name, gv_user_id

# CORRECT - Function cannot modify gv_user_id
def apply_suffix(user_id, user_name, is_screenshare) -> tuple[str, str]:
    """
    IMPORTANT: gv_user_id is intentionally excluded - caller must pass it
    through unchanged to preserve identity for analytics/auditing.
    """
    if is_screenshare:
        return f"{user_id}_screenshare", f"{user_name}_screenshare"
    return user_id, user_name
```

The design enforces the invariant - no test needed.

## Extract Pure Functions for Testability

**Extract business logic from infrastructure into pure functions.**

```python
# WRONG - Logic embedded in infrastructure method
class TranscriptLivekitAgent:
    async def handle_transcript(self, ...):
        user_id = self._processed_participant.identity
        # Logic buried - untestable without mocking everything
        if self._processed_publication.source == rtc.TrackSource.SOURCE_SCREENSHARE_AUDIO:
            user_name = f"{user_name}_screenshare"
            user_id = f"{user_id}_screenshare"

# CORRECT - Extract pure function
def apply_screenshare_suffix(user_id: str, user_name: str, is_screenshare: bool) -> tuple[str, str]:
    """Pure function - easily testable."""
    if is_screenshare:
        return f"{user_id}_screenshare", f"{user_name}_screenshare"
    return user_id, user_name

class TranscriptLivekitAgent:
    async def handle_transcript(self, ...):
        is_screenshare = self._processed_publication.source == rtc.TrackSource.SOURCE_SCREENSHARE_AUDIO
        user_id, user_name = apply_screenshare_suffix(user_id, user_name, is_screenshare)
```

## Test Behavior, Not Implementation

```python
# WRONG - Testing function signature (implementation detail)
def test_gv_user_id_not_in_signature():
    sig = inspect.signature(apply_screenshare_suffix)
    assert "gv_user_id" not in sig.parameters

# CORRECT - Test behavior with parametrized inputs/outputs
@pytest.mark.parametrize("user_id,user_name,is_screenshare,expected_id,expected_name", [
    ("alice", "alice", True, "alice_screenshare", "alice_screenshare"),
    ("alice", "alice", False, "alice", "alice"),
])
def test_screenshare_suffix_behavior(user_id, user_name, is_screenshare, expected_id, expected_name):
    result_id, result_name = apply_screenshare_suffix(user_id, user_name, is_screenshare)
    assert result_id == expected_id
    assert result_name == expected_name
```

## Avoid Sham Tests

**Tests that mock constructors and manually set state test the mock, not production code.**

```python
# WRONG - Sham test
@patch.object(TranscriptLivekitAgent, "__init__", return_value=None)
def test_screenshare_identity_preserved(mock_init):
    agent = TranscriptLivekitAgent()
    # Manually setting state that production code should create
    agent._processed_publication = MagicMock()
    agent._processed_publication.source = rtc.TrackSource.SOURCE_SCREENSHARE_AUDIO
    # This tests our mock setup, not production code!

# CORRECT - Test the extracted pure function directly
def test_screenshare_suffix_applied():
    user_id, user_name = apply_screenshare_suffix("alice", "alice", is_screenshare=True)
    assert user_id == "alice_screenshare"
```

## Summary Checklist

Before completing a feature:

- [ ] Is the design intent documented at the SOURCE?
- [ ] Are invariants enforced by function design (excluded parameters)?
- [ ] Is business logic extracted into pure functions?
- [ ] Do tests verify behavior, not implementation details?
- [ ] Are there any sham tests that mock constructors?
