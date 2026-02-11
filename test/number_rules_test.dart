import 'package:test/test.dart';
import 'package:dart_code_simplifier/rules/number_rules.dart';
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
  group('MultiplyByOneRule', () {
    test('detects multiplication by 1', () {
      final source = 'int result = x * 1;';
      final unit = parseString(content: source).unit;
      final rule = MultiplyByOneRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });

  group('MultiplyByZeroRule', () {
    test('detects multiplication by 0', () {
      final source = 'int result = x * 0;';
      final unit = parseString(content: source).unit;
      final rule = MultiplyByZeroRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });

  group('AddZeroRule', () {
    test('detects addition of 0', () {
      final source = 'int result = x + 0;';
      final unit = parseString(content: source).unit;
      final rule = AddZeroRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });

  group('SubtractZeroRule', () {
    test('detects subtraction of 0', () {
      final source = 'int result = x - 0;';
      final unit = parseString(content: source).unit;
      final rule = SubtractZeroRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });

  group('DivideByOneRule', () {
    test('detects division by 1', () {
      final source = 'double result = x / 1;';
      final unit = parseString(content: source).unit;
      final rule = DivideByOneRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });
}

