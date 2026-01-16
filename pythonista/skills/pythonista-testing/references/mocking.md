# Mocking Strategy

## ALWAYS use patch.object, NEVER patch with string paths

```python
# CORRECT - refactor-safe
@patch.object(MyClass, 'method_name')
def test_with_mock(mock_method): ...

# WRONG - breaks silently on refactor
@patch('module.path.MyClass.method_name')
def test_with_mock(mock_method): ...
```

**Why**: `patch.object` is explicit, refactor-safe, and catches errors at test definition time.

## ALWAYS mock dependencies, NEVER mock the SUT

**System Under Test (SUT) = the code you're testing. Mock its dependencies, not the SUT itself.**

```python
# CORRECT - Mock dependencies, test orchestration logic
generator = NewsPostGenerator()
generator._queries_chain = AsyncMock()      # Dependency - mock it
generator._search_engine = AsyncMock()       # Dependency - mock it
await generator.generate_news_post(...)      # SUT - actually runs

# WRONG - Mocking the SUT tests nothing
generator = AsyncMock(spec=NewsPostGenerator)  # Tests nothing!
```

### When mocking IS correct

Testing that coordinator handles failure correctly:

```python
# CORRECT - Testing coordinator logic
coordinator = WorkflowCoordinator()
coordinator.step1 = AsyncMock(return_value=success)
coordinator.step2 = AsyncMock(side_effect=ValueError("failed"))
coordinator.step3 = AsyncMock()

await coordinator.execute()

# Verify COORDINATOR LOGIC: skipped step 3 after step 2 failed
coordinator.step3.assert_not_called()
```

### Self-check

"If I mock this, what behavior am I still testing?"
- Answer is "mock call counts" -> you're testing nothing
- Answer is "coordination/orchestration logic" -> mocking is correct

## NEVER mock infrastructure - create testable wrappers

```python
# WRONG - Patching logger tests implementation, not behavior
@patch("loguru.logger.warning")
def test_staleness_logging(mock_warning):
    convert_to_video_moderation_state(result)
    assert mock_warning.called  # So what?

# CORRECT - Testable wrapper in production code
def log_participant_staleness_warning(user_id: str, age_seconds: float) -> None:
    logger.warning(f"Participant result became stale: {user_id}", extra={...})

# CORRECT - Test the wrapper
@patch.object(conversion_module, "log_participant_staleness_warning")
def test_staleness_logging(mock_log):
    convert_to_video_moderation_state(result)
    assert mock_log.call_args.kwargs["user_id"] == "test_user_456"
```

**When to create wrappers**:
- Logging calls (logger.info, logger.warning)
- Database connections
- Metrics/observability
- Audit events

## ALWAYS use explicit .args and .kwargs

```python
# CORRECT - Clear and explicit
flow_input = call_args.args[0]
delay = call_args.kwargs["delay"]

# WRONG - Cryptic
flow_input = call_args[0][0]
delay = call_args[1]["delay"]
```

## Examples

### Good: Mock dependencies

```python
@patch.object(SearchEngine, 'search', new_callable=AsyncMock)
async def test_generator_uses_search_results(mock_search):
    mock_search.return_value = ["result1", "result2"]

    generator = NewsPostGenerator()
    post = await generator.generate_news_post(...)

    # Test that generator USED the search results
    assert "result1" in post.content or "result2" in post.content
```

### Good: Mock external services

```python
@patch.object(GetStreamClient, 'add_activity', new_callable=AsyncMock)
async def test_publisher_sends_to_getstream(mock_add_activity):
    publisher = FeedActivitiesPublisher()
    await publisher.handle_event(test_event)

    # Verify publisher sent correct data
    assert mock_add_activity.called
    activity = mock_add_activity.call_args.args[0]
    assert activity['actor'] == test_event.user_id
```

### Good: Test wrapper functions

```python
# Production code
def report_moderation_action(action: str, channel_id: str, severity: str) -> None:
    logger.info(f"Moderation action: {action}", extra={...})
    statsd.increment(f"moderation.{action}.{severity}")

# Test code
@patch.object(moderator_module, "report_moderation_action")
def test_moderator_reports_kick_action(mock_report):
    moderator.handle_inappropriate_content(...)

    mock_report.assert_called_once_with(
        action="kick_user",
        channel_id="channel_123",
        severity="high",
    )
```
