# E2E and User Journey Testing

## ALWAYS call production code, NEVER manually construct state

**Manually constructing objects bypasses the exact code path where bugs live.**

### Bad Example: Sham Test

```python
# WRONG - SHAM TEST - bypasses production code
async def test_news_with_image_e2e():
    news_post = await generator.generate_news_post(...)

    # BYPASS: Manually construct what news_flow.py should create
    # If news_flow.py forgot to pass attachment, this test still passes!
    activity_event = FeedActivityEvent(
        community_handle="test",
        activity_type="ai_post",
        activity_id=FeedActivityEvent.generate_id(),
        timestamp=datetime.now(UTC),
        text=news_post.description,
        attachments=[news_post.attachment],  # WE added this, news_flow.py forgot!
    )

    await publisher.handle_event(activity_event)
    assert mock_getstream.called  # Test passes, Production broken
```

### Good Example: Real Test

```python
# CORRECT - REAL TEST - calls production code
async def test_news_with_image_e2e():
    # Call ACTUAL production code that creates the event
    await news_flow.create_news_post(flow_input)

    # Extract what was ACTUALLY published
    published_event = mock_kafka.publish_object.call_args.kwargs["output"]

    # If news_flow.py forgot attachment, this FAILS
    assert published_event.attachments is not None

    await publisher.handle_event(published_event)
```

## E2E Self-Check Questions

Before considering an E2E test complete:

- **"If I comment out the line that passes this parameter, does any test fail?"**
- **"Did I manually construct any object that production code should create?"**
- **"If production code forgot to pass a field, would my test catch it?"**
- **"Am I executing real library code flow, or mocking it?"**

If any answer is wrong, the test is a sham.

## Document E2E Tests

```python
@pytest.mark.asyncio
async def test_news_flow_to_getstream_e2e():
    """
    E2E test: news_flow.create_news_post() -> Kafka -> FeedActivitiesPublisher -> GetStream

    SUT: news_flow.create_news_post(), FeedActivitiesPublisher

    Library code executed (NOT mocked):
    - news_flow.create_news_post()
    - FeedActivityEvent construction
    - FeedActivitiesPublisher._handle_feed_activity_event()

    Mocked external systems:
    - LLM chains - expensive, non-deterministic
    - External search APIs
    - GetStream - external service
    """
```

## Parameter Journey Tests

**Trace the complete path of a parameter:**

```python
async def test_summarizer_model_flows_from_config_to_chain():
    """
    INVARIANT: summarizer_model in NewsFlowConfig reaches PostComposingChain.

    Journey: NewsFlowConfig -> gather_news_sources() -> NewsComposeFlowInput -> PostComposingChain
    """
    # User sets model (entry point)
    config = NewsFlowConfig(summarizer_model=DripModelChoice.GROK_4)

    # Call production code
    result = await generator.gather_news_sources(configuration=config)

    # Verify at intermediate checkpoint
    assert result.summarizer_model == DripModelChoice.GROK_4

    # Verify at final destination
    with patch.object(PostComposingChain, '__init__', return_value=None) as mock_init:
        await compose_news_post_flow.fn(result)
        mock_init.assert_called_with(model_override="openrouter-x-ai/grok-4")
```

## Start from USER's Entry Point

```python
# CORRECT - Start from user entry point
async def test_complete_news_generation_flow():
    # USER's entry point: configuration
    config = NewsFlowConfig(
        sources=["https://techcrunch.com"],
        summarizer_model=DripModelChoice.GPT_4,
    )

    # Flow from start to finish
    await news_orchestrator_flow.fn(config)

    # Verify end result
    published = mock_kafka.publish_object.call_args.kwargs["output"]
    assert published.activity_type == "ai_post"

# WRONG - Start from intermediate function
async def test_news_generation():
    # Not the user's entry point!
    flow_input = NewsComposeFlowInput(...)
    await compose_news_post_flow.fn(flow_input)
```

## Complete Data Flow Test

```python
async def test_video_moderation_result_flows_to_mongodb():
    """
    E2E: VideoModerator -> Kafka -> PersistenceSink -> MongoDB
    """
    moderator = VideoModerator(channel_id="test_channel")

    # Generate moderation result (start of flow)
    result = await moderator.check_content(frame_data)

    # Publish to Kafka
    await kafka_producer.publish_object(result, topic=MODERATION_TOPIC)

    # Process through sink
    sink = PersistenceSink(db_client=real_mongodb_client)
    await sink.consume_messages()

    # Verify in MongoDB (end of flow)
    from_db = await get_latest_moderation_result(channel_id="test_channel")
    assert from_db.user_id == result.user_id
    assert from_db.details.classification == result.details.classification
```
