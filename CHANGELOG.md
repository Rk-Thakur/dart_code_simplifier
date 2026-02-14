## 1.0.1

### Documentation Improvements

- Added comprehensive dartdoc comments to public API elements
- Added library-level documentation to main export file
- Added documentation to core classes: `SimplificationRule`, `DartCodeSimplifier`, `SimplifierVisitor`
- Added documentation to utility classes: `SourceEdit`, `SimplificationMetrics`
- Added documentation to rule classes: `BooleanReturnRule` and other rule implementations
- Enabled `public_member_api_docs` lint rule to enforce documentation standards
- Improved pub.dev documentation score to meet 20%+ threshold

## 1.0.0

Initial release of Dart Code Simplifier.

### Features

- **60+ Simplification Rules** across 10 categories:
  - Boolean logic (5 rules)
  - Control flow (4 rules)
  - Collections (4 rules)
  - Null safety (3 rules)
  - Functions (5 rules)
  - Flutter widgets (5 rules)
  - String operations (4 rules)
  - Number/math optimizations (7 rules)
  - Loop optimizations (5 rules)
  - Expression simplifications (9 rules)
  - Variable declarations (5 rules)
  - Type conversions (6 rules)

- **AST-based Refactoring Engine** - Safely transforms code using the Dart analyzer package
- **Behavior-Preserving Transformations** - All simplifications maintain original logic
- **Three Safety Levels** - Safe, moderate, and aggressive simplification modes
- **Human-Readable Explanations** - Each transformation includes a description
- **CLI Tool** - Command-line interface for quick code simplification
- **Comprehensive Documentation** - Full README with examples and usage guide

### Example Simplifications

- `if (x) { return true; } else { return false; }` → `return x;`
- `int add(int a, int b) { return a + b; }` → `int add(int a, int b) => a + b;`
- `x == true` → `x`
- `!!x` → `x`
- `x * 1` → `x`
- `str.length == 0` → `str.isEmpty`
- `Set.from(list)` → `{...list}`

### Breaking Changes

None. This is the initial release.
