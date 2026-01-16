# Common Pydantic + Pyright Patterns

## Field Defaults - Use Keyword Syntax

**Problem**: Pyright doesn't recognize positional defaults in `Field()`

Wrong:
```python
class MyModel(BaseModel):
    role: Role = Field(Role.MEMBER, description="...")
    status: bool = Field(False, description="...")
```

Correct:
```python
class MyModel(BaseModel):
    role: Role = Field(default=Role.MEMBER, description="...")
    status: bool = Field(default=False, description="...")
```

**Why**: Pyright requires the `default=` keyword to recognize the default value.

## Default Values with None - Use Optional

Wrong:
```python
def my_function(channel_id: str = None):  # Type error
    pass
```

Correct:
```python
def my_function(channel_id: Optional[str] = None):
    pass
```

## List Defaults - Match the Type Annotation

**Problem**: Type annotation says `List[Enum]` but default uses strings

Wrong:
```python
DEFAULT_TYPES = [MyEnum.VALUE1.value, MyEnum.VALUE2.value]  # Strings

class MyModel(BaseModel):
    types: List[MyEnum] = Field(DEFAULT_TYPES, ...)  # Type error!
```

Correct:
```python
DEFAULT_TYPES: List[MyEnum] = [MyEnum.VALUE1, MyEnum.VALUE2]

class MyModel(BaseModel):
    types: List[MyEnum] = Field(default=DEFAULT_TYPES, ...)
```

**Note**: If validators convert strings to enums, use `# type: ignore` to suppress the error.

## Function Attributes - Use type: ignore

**Problem**: Python function attributes aren't type-checkable

Don't refactor to module-level (changes semantics):
```python
_index = 0  # Module state - different behavior!

def my_function():
    global _index
    result = _index
    _index += 1
    return result
```

Keep function attributes:
```python
def my_function():
    if not hasattr(my_function, "_index"):
        my_function.__index = 0  # type: ignore[attr-defined]

    result = my_function.__index  # type: ignore[attr-defined]
    my_function.__index += 1  # type: ignore[attr-defined]
    return result
```

**Why**: Function attributes are legitimate. Module-level variables have different semantics.

## Complex Property Logic - Preserve with type: ignore

Don't simplify the logic:
```python
@property
def timestamp(self) -> datetime:
    # Don't remove the message check!
    if self.items:
        if self.items[0].message:  # Important check!
            return self.items[0].message.timestamp
    return None
```

Keep original logic:
```python
@property
def timestamp(self) -> Optional[datetime]:
    if self.items:
        if self.items[0].message:  # type: ignore[attr-defined]
            return self.items[0].message.timestamp  # type: ignore[attr-defined]
    return None
```

**Why**: Logic might defend against edge cases the type system doesn't understand.

## Optional[bool] Properties - Use bool()

Safe conversion:
```python
@property
def is_valid(self) -> bool:
    return bool(self.check1 and self.check2)  # None -> False
```

**Why**: `bool(None)` returns `False`, usually desired for boolean properties.

## Type Narrowing - Use Assertions

Narrow types with assertions:
```python
@property
def message_id(self) -> str:
    assert self.message is not None, "message must be set"
    assert self.message.message_id is not None, "message_id must be set"
    return self.message.message_id
```

**Why**: Assertions document assumptions and help the type checker.

## Decorator Return Types - Fix the Decorator

Wrong (covers up the issue):
```python
OPTIONS.values[OPT_SETTING] = value  # type: ignore[index]
```

Correct (fix root cause):
```python
# In decorator file:
from typing import Type, TypeVar

_T = TypeVar("_T")

def my_decorator(default=None, ...):
    def decorator(cls: Type[_T]) -> str:  # Declare return type
        return option_name  # Returns string, not class
    return decorator

# Now usage works:
OPTIONS.values[OPT_SETTING] = value  # No error!
```

**Why**: When decorators transform types, annotate the decorator's return type properly.

## Weak Types - Always Use Specific Types

Wrong:
```python
def process_data(items: list[Any]) -> dict:
    result: dict[str, Any] = {}
    return result

def create_workers() -> list[Any]:
    return [Worker1(), Worker2(), Worker3()]
```

Correct:
```python
from typing import Union

def process_data(items: list[DataItem]) -> dict[str, ProcessedResult]:
    result: dict[str, ProcessedResult] = {}
    return result

def create_workers() -> list[Union[Worker1, Worker2, Worker3]]:
    return [Worker1(), Worker2(), Worker3()]
```

**Weak patterns to avoid**:
- `list[Any]` -> `list[SpecificType]` or `list[Union[Type1, Type2]]`
- `dict` -> `dict[str, ValueType]`
- `dict[str, Any]` -> `dict[str, SpecificValueType]` or Pydantic model
- `Any` -> specific type or `Union`

## Class Attribute Type Hints Break hasattr()

**Problem**: Adding type hint with default creates actual attribute

After adding type hints (BROKEN):
```python
class CachedRetrieval:
    _instance: Optional["CachedRetrieval"] = None  # Creates attribute!

    @staticmethod
    def get_instance():
        if not hasattr(CachedRetrieval, "_instance"):  # Always True!
            CachedRetrieval._instance = CachedRetrieval()  # Never executed
        return CachedRetrieval._instance  # Returns None!
```

Correct (fix the check):
```python
class CachedRetrieval:
    _instance: Optional["CachedRetrieval"] = None

    @staticmethod
    def get_instance() -> "CachedRetrieval":
        if CachedRetrieval._instance is None:  # Check value
            CachedRetrieval._instance = CachedRetrieval()
        return CachedRetrieval._instance
```

**Why**: `attr: Type = None` creates an actual attribute with value `None`.

**Warning signs**:
- `hasattr()` checks on class attributes
- Singleton patterns using `hasattr()`
- Lazy initialization with `hasattr()`

**When adding type hints**: Search for `hasattr(ClassName,` and change to check `is None`.

## Verifying Changes with Git Diff

Always verify what changed:
```bash
git diff main
git diff main path/to/file.py
git diff main | grep "^-" | grep -v "^---"  # Lines removed
```

**Common mistakes to catch**:
- Deleting duplicate code that wasn't duplicate
- Removing code imported elsewhere
- Changing logic while "just adding types"
- Modifying test behavior

**Before removing "duplicates"**:
1. Check usage: `git grep "class MyClass"`
2. Check imports: `git grep "from .module import MyClass"`
3. Verify not re-exported for compatibility

## Prefer cast() Over type: ignore

**Problem**: Types compatible at runtime but type checker can't verify

**When this happens**:
- Protocol implementations
- Generic type variance
- Dynamic loading from config/plugins

Wrong:
```python
def get_score(result: BaseModel) -> float:
    return get_overall_score(result)  # type: ignore[arg-type]
```

Correct:
```python
from typing import cast

def get_score(result: BaseModel) -> float:
    return get_overall_score(cast(ResultProtocol, result))
```

**For collections**, cast once:
```python
# Repeated type ignores
selected = select_by_score(results)  # type: ignore[arg-type]
aggregated = aggregate_scores(results)  # type: ignore[arg-type]

# Single cast, reuse
typed_results = cast(list[ResultProtocol], results)
selected = select_by_score(typed_results)
aggregated = aggregate_scores(typed_results)
```

**Why cast is better**:
- Documents type relationship explicitly
- Visible and searchable
- Cleaner without noise comments
- IDE shows expected type

**Still use type: ignore for**:
- Function attributes
- External library quirks
- Legacy patterns where correct type doesn't exist
