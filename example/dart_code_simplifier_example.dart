import 'package:dart_code_simplifier/dart_code_simplifier.dart';

void main() {
  // Example 1: Simplify boolean return pattern
  final source1 = '''
bool check(bool x) {
  if (x) {
    return true;
  } else {
    return false;
  }
}
''';

  final simplifier = DartCodeSimplifier(SimplificationLevel.safe);
  final result1 = simplifier.simplify(source1);

  print('=== Example 1: Boolean Return Simplification ===');
  print('Original:');
  print(source1);
  print('\nSimplified:');
  print(result1.code);
  print('\nExplanations:');
  for (final explanation in result1.explanations) {
    print('  • $explanation');
  }
  print('\nStatistics:');
  print(result1.metrics);

  // Example 2: Simplify arrow function
  final source2 = '''
int add(int a, int b) {
  return a + b;
}
''';

  final result2 = simplifier.simplify(source2);

  print('\n\n=== Example 2: Arrow Function Simplification ===');
  print('Original:');
  print(source2);
  print('\nSimplified:');
  print(result2.code);
  print('\nExplanations:');
  for (final explanation in result2.explanations) {
    print('  • $explanation');
  }
  print('\nStatistics:');
  print(result2.metrics);

  // Example 3: Simplify double negation
  final source3 = '''
bool isValid = !!value;
''';

  final result3 = simplifier.simplify(source3);

  print('\n\n=== Example 3: Double Negation Simplification ===');
  print('Original:');
  print(source3);
  print('\nSimplified:');
  print(result3.code);
  print('\nExplanations:');
  for (final explanation in result3.explanations) {
    print('  • $explanation');
  }
  print('\nStatistics:');
  print(result3.metrics);

  // Example 4: Simplify comparison to true
  final source4 = '''
bool result = condition == true;
''';

  final result4 = simplifier.simplify(source4);

  print('\n\n=== Example 4: Comparison to True Simplification ===');
  print('Original:');
  print(source4);
  print('\nSimplified:');
  print(result4.code);
  print('\nExplanations:');
  for (final explanation in result4.explanations) {
    print('  • $explanation');
  }
  print('\nStatistics:');
  print(result4.metrics);
}
