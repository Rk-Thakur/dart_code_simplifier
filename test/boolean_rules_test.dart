import 'package:test/test.dart';
import 'package:dart_code_simplifier/rules/boolean_rules.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

bool checkRuleApplies(AstNode node, dynamic rule) {
  if (rule.canApply(node)) {
    return true;
  }
  for (final child in node.childEntities) {
    if (child is AstNode) {
      if (checkRuleApplies(child, rule)) {
        return true;
      }
    }
  }
  return false;
}

void main() {
  group('BooleanReturnRule', () {
    test('detects if-else returning true/false', () {
      final source = '''
bool check(bool x) {
  if (x) {
    return true;
  } else {
    return false;
  }
}
''';

      final unit = parseString(content: source).unit;
      final rule = BooleanReturnRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });

    test('detects if-else returning false/true', () {
      final source = '''
bool check(bool x) {
  if (x) {
    return false;
  } else {
    return true;
  }
}
''';

      final unit = parseString(content: source).unit;
      final rule = BooleanReturnRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });

  group('DoubleNegationRule', () {
    test('detects double negation', () {
      final source = 'bool x = !!value;';
      final unit = parseString(content: source).unit;
      final rule = DoubleNegationRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });

  group('ComparisonToTrueRule', () {
    test('detects comparison to true', () {
      final source = 'bool x = value == true;';
      final unit = parseString(content: source).unit;
      final rule = ComparisonToTrueRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });

  group('ComparisonToFalseRule', () {
    test('detects comparison to false', () {
      final source = 'bool x = value == false;';
      final unit = parseString(content: source).unit;
      final rule = ComparisonToFalseRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });

  group('TernaryBooleanRule', () {
    test('detects ternary boolean expression', () {
      final source = 'bool x = condition ? true : false;';
      final unit = parseString(content: source).unit;
      final rule = TernaryBooleanRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });
}

