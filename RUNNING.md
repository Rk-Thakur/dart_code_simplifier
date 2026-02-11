# How to Run the Dart Code Simplifier Project

This guide explains how to set up, test, and use the Dart Code Simplifier.

## 📋 Prerequisites

- **Dart SDK**: Version 3.0.0 or higher
- **Flutter** (optional): If you want to test Flutter-specific features

Check your Dart version:
```bash
dart --version
```

## 🚀 Quick Start

### 1. Get Dependencies

```bash
cd dart_code_simplifier
dart pub get
```

This installs all required packages including the `analyzer` package.

### 2. Run Tests

```bash
# Run all tests
dart test

# Run specific test file
dart test test/boolean_rules_test.dart

# Run with coverage
dart test --coverage=coverage
```

### 3. Run the Example

```bash
# Run the example code
dart run example/dart_code_simplifier_example.dart
```

This will demonstrate various simplification rules with output showing:
- Original code
- Simplified code
- Explanations
- Statistics

## 🛠️ Using the CLI Tool

### Install Globally (Recommended)

```bash
# Install as global command
dart pub global activate --source path .

# Or if published:
# dart pub global activate dart_code_simplifier
```

After installation, you can use `dart_code_simplifier` from anywhere:

```bash
dart_code_simplifier app.dart
```

### Run Directly (Without Global Install)

```bash
# Run directly using dart run
dart run bin/dart_code_simplifier.dart app.dart

# Or make it executable and run
chmod +x bin/dart_code_simplifier.dart
./bin/dart_code_simplifier.dart app.dart
```

### CLI Examples

```bash
# Basic usage - simplify a file
dart run bin/dart_code_simplifier.dart example.dart

# Specify simplification level
dart run bin/dart_code_simplifier.dart --level moderate example.dart

# Save to output file
dart run bin/dart_code_simplifier.dart -o simplified.dart example.dart

# Show diff
dart run bin/dart_code_simplifier.dart --diff example.dart

# Verbose mode with statistics
dart run bin/dart_code_simplifier.dart --verbose example.dart

# Quiet mode (minimal output)
dart run bin/dart_code_simplifier.dart --quiet example.dart

# Show version
dart run bin/dart_code_simplifier.dart --version

# Show help
dart run bin/dart_code_simplifier.dart --help
```

## 📚 Using as a Library

### 1. Add to Your Project

Add to your `pubspec.yaml`:

```yaml
dependencies:
  dart_code_simplifier:
    path: ../dart_code_simplifier  # If local
    # or
    # dart_code_simplifier: ^1.0.0  # If published
```

Then run:
```bash
dart pub get
```

### 2. Use in Your Code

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

  // Create simplifier
  final simplifier = DartCodeSimplifier(SimplificationLevel.safe);
  
  // Simplify code
  final result = simplifier.simplify(source);
  
  // Use results
  print('Simplified Code:');
  print(result.code);
  
  print('\nExplanations:');
  for (final explanation in result.explanations) {
    print('  • $explanation');
  }
  
  print('\nStatistics:');
  print(result.metrics);
}
```

## 🧪 Development Workflow

### Running Analysis

```bash
# Check for errors and warnings
dart analyze

# Fix formatting
dart format .
```

### Running Tests

```bash
# All tests
dart test

# Specific test file
dart test test/boolean_rules_test.dart

# Watch mode (reruns on changes)
dart test --watch

# With coverage
dart test --coverage=coverage
```

### Creating Test Files

Create a test file to try simplifications:

```dart
// test_file.dart
bool check(bool x) {
  if (x) {
    return true;
  } else {
    return false;
  }
}

int add(int a, int b) {
  return a + b;
}

void main() {
  print('Test file');
}
```

Then simplify it:
```bash
dart run bin/dart_code_simplifier.dart test_file.dart
```

## 📦 Project Structure

```
dart_code_simplifier/
├── bin/
│   └── dart_code_simplifier.dart    # CLI entry point
├── lib/
│   ├── dart_code_simplifier.dart    # Main library export
│   ├── engine/                       # Simplification engine
│   ├── rules/                        # 60+ simplification rules
│   └── utils/                        # Utilities (metrics, diff)
├── test/                             # Test files
├── example/                          # Example code
└── pubspec.yaml                      # Package configuration
```

## 🔍 Troubleshooting

### Issue: "Command not found: dart_code_simplifier"

**Solution**: Install globally or use `dart run`:
```bash
dart pub global activate --source path .
# OR
dart run bin/dart_code_simplifier.dart
```

### Issue: "Package not found"

**Solution**: Get dependencies:
```bash
dart pub get
```

### Issue: "Analysis errors"

**Solution**: Run analysis to see issues:
```bash
dart analyze
```

### Issue: "Tests failing"

**Solution**: Check Dart version and dependencies:
```bash
dart --version  # Should be >= 3.0.0
dart pub get
dart test
```

## 🎯 Common Use Cases

### 1. Simplify a Single File

```bash
dart run bin/dart_code_simplifier.dart my_file.dart
```

### 2. Simplify and Save to New File

```bash
dart run bin/dart_code_simplifier.dart -o simplified.dart my_file.dart
```

### 3. See What Would Change (Diff)

```bash
dart run bin/dart_code_simplifier.dart --diff my_file.dart
```

### 4. Use in Flutter Project

Add to your Flutter project's `pubspec.yaml`:
```yaml
dependencies:
  dart_code_simplifier:
    path: ../dart_code_simplifier
```

Then use in your Flutter code to simplify widget trees and Dart code.

### 5. Integrate in CI/CD

```yaml
# .github/workflows/simplify.yml
- name: Simplify code
  run: |
    dart pub global activate dart_code_simplifier
    dart_code_simplifier --level safe lib/
```

## 📊 Example Output

When you run the simplifier, you'll see:

```
--- Simplified Code ---
bool check(bool x) {
  return x;
}

--- Statistics ---
Lines: 7 → 3 (-4, 57.1%)
Characters: 89 → 35 (-54, 60.7%)
Rules Applied: 1
Processing Time: 12ms

Rules Used:
  • BooleanReturnRule: 1 time

--- Explanations (1) ---
  • Replaced if-else returning true/false with direct boolean return
```

## 🚀 Next Steps

1. **Try the example**: `dart run example/dart_code_simplifier_example.dart`
2. **Run tests**: `dart test`
3. **Simplify your code**: Create a test file and simplify it
4. **Explore rules**: Check `lib/rules/` to see all available rules
5. **Read documentation**: See `README.md` for detailed information

## 💡 Tips

- Start with `--level safe` for guaranteed behavior preservation
- Use `--verbose` to see detailed processing information
- Use `--diff` to review changes before applying
- Check statistics to see the impact of simplifications
- Run tests regularly to ensure everything works

Happy simplifying! 🎉

