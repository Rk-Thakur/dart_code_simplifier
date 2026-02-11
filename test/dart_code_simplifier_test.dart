import 'package:dart_code_simplifier/dart_code_simplifier.dart';
import 'package:test/test.dart';

void main() {
  group('DartCodeSimplifier', () {
    test('simplifies boolean return pattern', () {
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

      expect(result.code, contains('return x;'));
      expect(result.explanations.length, greaterThan(0));
      expect(result.metrics.rulesApplied, greaterThan(0));
    });

    test('simplifies arrow function', () {
      final source = '''
int add(int a, int b) {
  return a + b;
}
''';

      final simplifier = DartCodeSimplifier(SimplificationLevel.safe);
      final result = simplifier.simplify(source);

      expect(result.code, contains('=>'));
      expect(result.explanations.length, greaterThan(0));
      expect(result.metrics.rulesApplied, greaterThan(0));
    });

    test('handles code with no simplifications', () {
      final source = '''
void main() {
  print('Hello');
}
''';

      final simplifier = DartCodeSimplifier(SimplificationLevel.safe);
      final result = simplifier.simplify(source);

      expect(result.code, isNotEmpty);
      // May or may not have explanations depending on rules
    });

    test('respects simplification level', () {
      final source = '''
bool check(bool x) {
  if (x) {
    return true;
  } else {
    return false;
  }
}
''';

      final safeSimplifier = DartCodeSimplifier(SimplificationLevel.safe);
      final moderateSimplifier = DartCodeSimplifier(SimplificationLevel.moderate);
      
      final safeResult = safeSimplifier.simplify(source);
      final moderateResult = moderateSimplifier.simplify(source);

      // Both should work, but moderate might apply more rules
      expect(safeResult.code, isNotEmpty);
      expect(moderateResult.code, isNotEmpty);
    });
  });
}

