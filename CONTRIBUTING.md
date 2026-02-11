# Contributing to Dart Code Simplifier

Thank you for your interest in contributing! This document provides guidelines and instructions for contributing.

## How to Contribute

### Reporting Bugs

1. Check if the bug has already been reported in [Issues](https://github.com/yourusername/dart_code_simplifier/issues)
2. If not, create a new issue with:
   - Clear description of the bug
   - Steps to reproduce
   - Expected vs actual behavior
   - Code example (if applicable)
   - Environment details (Dart version, OS, etc.)

### Suggesting Features

1. Check if the feature has been requested
2. Create an issue describing:
   - The feature and its use case
   - Why it would be useful
   - Potential implementation approach (optional)

### Contributing Code

1. **Fork the repository**
2. **Create a branch**: `git checkout -b feature/your-feature-name`
3. **Make your changes**
4. **Add tests** for new features
5. **Run tests**: `dart test`
6. **Run analysis**: `dart analyze`
7. **Commit changes**: Use clear, descriptive commit messages
8. **Push to your fork**: `git push origin feature/your-feature-name`
9. **Create a Pull Request**

## Development Setup

```bash
# Clone your fork
git clone https://github.com/YOUR_USERNAME/dart_code_simplifier.git
cd dart_code_simplifier

# Get dependencies
dart pub get

# Run tests
dart test

# Run analysis
dart analyze
```

## Code Style

- Follow Dart style guidelines
- Use `dart format` to format code
- Follow existing code patterns
- Add comments for complex logic
- Write self-documenting code

## Adding New Rules

1. Create a new rule class implementing `SimplificationRule`
2. Place it in the appropriate file in `lib/rules/`
3. Add it to `RuleRegistry.all` in `lib/rules/rules_registry.dart`
4. Write tests in `test/`
5. Update documentation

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

## Writing Tests

- Write tests for all new rules
- Test both positive and negative cases
- Test edge cases
- Aim for high coverage

## Documentation

- Update README.md for user-facing changes
- Update CHANGELOG.md for new features
- Add code comments for complex logic
- Update examples if needed

## Pull Request Process

1. Ensure all tests pass
2. Ensure `dart analyze` passes
3. Update documentation
4. Write clear PR description
5. Reference related issues
6. Request review

## Code Review

- Be respectful and constructive
- Focus on code, not the person
- Suggest improvements clearly
- Approve when satisfied

## Questions?

Feel free to open an issue for questions or discussions!

