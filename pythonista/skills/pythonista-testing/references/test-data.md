# Test Data Creation

## ALWAYS use Pydantic models, NEVER dicts

```python
# CORRECT - validation, type safety
def create_test_result(channel_id: str) -> VideoModerationResult:
    return VideoModerationResult(
        channel_id=channel_id,
        user_id="test_user",
        timestamp=datetime.now(UTC),
        details=VideoModerationDetails(
            is_appropriate=True,
            classification="SAFE"
        )
    )

# WRONG - no validation, won't catch schema changes
def create_test_data():
    return {"channel_id": "test", "user_id": "user123"}

# WRONG - JSON strings are even worse
def create_test_data_worse():
    return json.loads('{"channel_id": "test"}')
```

**Why use model classes**:
- Type safety - catches field name typos
- Validation - catches invalid values
- Schema evolution - breaks when fields change
- Self-documenting - clear what fields are required

## NEVER use naked literals - extract constants

```python
# CORRECT - relationships are explicit
from gv.ai.common.models import MODERATION_DURATION_ESTIMATE

DEFAULT_RECHECK_INTERVAL = 60
STALE_AGE = DEFAULT_RECHECK_INTERVAL + MODERATION_DURATION_ESTIMATE.total_seconds() + 10

def test_staleness_detection():
    timestamp = datetime.now(UTC) - timedelta(seconds=STALE_AGE)
    result = create_test_result(timestamp=timestamp)
    assert is_stale(result)

# WRONG - where do these numbers come from?
def test_staleness_detection():
    timestamp = datetime.now(UTC) - timedelta(seconds=120)
    result = create_test_result(timestamp=timestamp)
    assert is_stale(result)  # Why 120? What's the relationship?
```

## ALWAYS assert invariants early, NEVER filter None

```python
# CORRECT - fails fast on bad test data
for p in participants:
    assert p.user_id is not None, f"Test participant must have user_id: {p}"

user_ids = [p.user_id for p in participants]

# WRONG - silently skips bad data, hides bugs
user_ids = [p.user_id for p in participants if p.user_id is not None]
```

## ALWAYS use TypedDict for fixtures returning dicts

```python
from typing import TypedDict

# CORRECT - type-safe dictionary
class FlowTaskMocks(TypedDict):
    retrieve_recaps: AsyncMock
    schedule: AsyncMock

@pytest.fixture
def mock_flow_tasks() -> FlowTaskMocks:
    with patch.object(module, "_retrieve_recaps", new_callable=AsyncMock) as mock_retrieve:
        with patch.object(module, "_schedule", new_callable=AsyncMock) as mock_schedule:
            yield {
                "retrieve_recaps": mock_retrieve,
                "schedule": mock_schedule,
            }

def test_flow(mock_flow_tasks: FlowTaskMocks):
    mocks["retreive_recaps"]  # Type error! Catches typo
```

## Factory Functions with Defaults

```python
def create_test_moderation_result(
    channel_id: str = "test_channel_123",
    user_id: str = "test_user_456",
    is_appropriate: bool = True,
    classification: str = "SAFE",
) -> VideoModerationResult:
    """Create test VideoModerationResult with sensible defaults."""
    return VideoModerationResult(
        channel_id=channel_id,
        user_id=user_id,
        timestamp=datetime.now(UTC),
        details=VideoModerationDetails(
            is_appropriate=is_appropriate,
            classification=classification,
            severity="low" if is_appropriate else "high",
        )
    )
```

## Constants for Test Timing

```python
# At top of test file
DEFAULT_TIMEOUT = 5.0
RETRY_INTERVAL = 1.0
MAX_RETRIES = 3
STALE_THRESHOLD = DEFAULT_TIMEOUT * 2

def test_operation_timeout():
    with pytest.raises(TimeoutError):
        await operation_with_timeout(timeout=DEFAULT_TIMEOUT)

def test_staleness_detection():
    age = STALE_THRESHOLD + 1  # Just over threshold
    assert is_stale(age)
```

## Check conftest.py for Existing Fixtures

Before creating new fixtures:

```bash
grep -r "def make_test" tests/conftest.py
grep -r "@pytest.fixture" tests/conftest.py
ls tests/test_<service_name>/
```
