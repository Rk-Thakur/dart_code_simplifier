# Dart Code Simplifier

An intelligent Dart and Flutter code simplifier that automatically refactors source code to be more readable, concise, and idiomatic using AST-based transformations.

## Features

✅ **AST-based Refactoring Engine** - Parses Dart code, analyzes AST, and applies simplification rules safely  
✅ **60+ Built-in Rules** - Modular system supporting boolean logic, control flow, collections, null safety, functions, Flutter widgets, strings, numbers, loops, expressions, variables, and types  
✅ **Behavior-Preserving** - All transformations maintain original logic  
✅ **Flutter-Specific** - Optimizes widget trees, adds const where possible, simplifies nested layouts  
✅ **Explanations** - Each simplification includes a human-readable explanation  
✅ **Safety Levels** - Choose from safe, moderate, or aggressive simplification levels  
✅ **CLI Tool** - Quickly simplify files from the terminal  

## Installation

### For Development/Testing

```bash
# Clone or download the project
cd dart_code_simplifier

# Get dependencies
dart pub get

# Run tests
dart test

# Run example
dart run example/dart_code_simplifier_example.dart
```

### As a Package Dependency

Add this to your `pubspec.yaml`:

```yaml
dependencies:
  dart_code_simplifier: ^1.0.0
```

Then:
```bash
dart pub get
```

### Install CLI Globally

```bash
# From local path
dart pub global activate --source path /path/to/dart_code_simplifier

# Or when published
dart pub global activate dart_code_simplifier
```

**See [RUNNING.md](RUNNING.md) for detailed instructions.**

## Usage

### As a Library

```dart
import 'package:dart_code_simplifier/dart_code_simplifier.dart';

void main() {
  final source = '''
    bool check(bool x) {
      if (x) {
        return true;
      } else {
        return false;
      }
    }
  ''';

  final simplifier = DartCodeSimplifier(SimplificationLevel.safe);
  final result = simplifier.simplify(source);

  print(result.code);
  // Output: bool check(bool x) { return x; }

  for (final explanation in result.explanations) {
    print(explanation);
    // Output: Replaced if-else returning true/false with direct boolean return
  }
}
```

### CLI Tool

```bash
# Basic usage
dart_code_simplifier app.dart

# Specify simplification level
dart_code_simplifier --level moderate app.dart

# Save to file
dart_code_simplifier -o simplified.dart app.dart

# Quiet mode (no explanations)
dart_code_simplifier --quiet app.dart
```

#### CLI Options

- `-l, --level <level>` - Simplification level: `safe`, `moderate`, or `aggressive` (default: `safe`)
- `-o, --output <file>` - Write output to file instead of stdout
- `-q, --quiet` - Suppress explanations and status messages
- `-h, --help` - Show help message

## Simplification Rules

### Boolean Logic

- **BooleanReturnRule**: `if (x) { return true; } else { return false; }` → `return x;`
- **DoubleNegationRule**: `!!x` → `x`
- **ComparisonToTrueRule**: `x == true` → `x`
- **ComparisonToFalseRule**: `x == false` → `!x`
- **TernaryBooleanRule**: `condition ? true : false` → `condition`

### Control Flow

- **RemoveEmptyElseRule**: `if (x) { ... } else { }` → `if (x) { ... }`
- **MergeNestedIfRule**: `if (x) { if (y) { ... } }` → `if (x && y) { ... }`
- **InlineVariableRule**: `var x = value; return x;` → `return value;`

### Collections

- **SetConversionRule**: `Set.from(list)` → `{...list}`

### Null Safety

- **NullAwareCallRule**: `x != null ? x.method() : null` → `x?.method()`
- **NullCoalescingAssignRule**: `x = x ?? value` → `x ??= value`

### Functions

- **ArrowFunctionRule**: `int add(int a, int b) { return a + b; }` → `int add(int a, int b) => a + b;`
- **SimplifyLambdaRule**: `(x) { return x * 2; }` → `(x) => x * 2`

### Flutter Widgets

- **AddConstRule**: `Text('Hello')` → `const Text('Hello')`
- **SizedBoxSimplifyRule**: `SizedBox(width: 0, height: 0)` → `const SizedBox.shrink()`

## Simplification Levels

### Safe (Default)
Guaranteed no behavioral change. Only applies transformations that are mathematically equivalent.

**Examples:**
- Boolean simplifications
- Double negation removal
- Const keyword addition

### Moderate
Likely safe, minor structural changes. May improve readability or performance.

**Examples:**
- Merging nested if statements
- Inlining simple variables
- Collection optimizations

### Aggressive
May require developer review. More significant structural changes.

**Examples:**
- Widget extraction suggestions
- Unused parameter removal
- Complex refactorings

## Examples

### Boolean Simplification

**Before:**
```dart
bool isValid(String? value) {
  if (value != null) {
    return true;
  } else {
    return false;
  }
}
```

**After:**
```dart
bool isValid(String? value) {
  return value != null;
}
```

### Arrow Function

**Before:**
```dart
int multiply(int a, int b) {
  return a * b;
}
```

**After:**
```dart
int multiply(int a, int b) => a * b;
```

### Flutter Widget

**Before:**
```dart
Widget build(BuildContext context) {
  return Text('Hello World');
}
```

**After:**
```dart
Widget build(BuildContext context) {
  return const Text('Hello World');
}
```

### Null Safety

**Before:**
```dart
String? getName() {
  return user != null ? user.name : null;
}
```

**After:**
```dart
String? getName() {
  return user?.name;
}
```

## Architecture

```
+--------------------+
|   User Code Input  |
+--------------------+
          |
          v
+--------------------+
|   AST Parser       |  <-- analyzer package
+--------------------+
          |
          v
+--------------------+
| Simplification Engine |
|  (Rule-Based)        |
+--------------------+
          |
          v
+--------------------+
| Simplified Code     |
| + Explanations      |
+--------------------+
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

### Adding New Rules

1. Create a new class implementing `SimplificationRule`
2. Implement `canApply()`, `apply()`, and `explanation()` methods
3. Add your rule to `RuleRegistry.all`
4. Write tests for your rule

Example:

```dart
class MyNewRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    // Check if rule applies
  }

  @override
  SourceEdit apply(AstNode node) {
    // Return the transformation
  }

  @override
  String explanation(AstNode node) {
    return 'Description of the change';
  }
}
```

## Testing

Run tests with:

```bash
dart test
```

## License

See [LICENSE](LICENSE) file for details.

## Roadmap

- [ ] Machine Learning/LLM integration for intelligent suggestions
- [ ] IDE plugins (VS Code, Android Studio)
- [ ] Real-time Flutter integration
- [ ] Quality metrics (cyclomatic complexity, LOC reduction)
- [ ] Multi-language support

## Support

For issues, questions, or contributions, please open an issue on GitHub.
