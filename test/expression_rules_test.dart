import 'package:test/test.dart';
import 'package:dart_code_simplifier/rules/expression_rules.dart';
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
  group('AndTrueRule', () {
    test('detects x && true pattern', () {
      final source = 'bool result = condition && true;';
      final unit = parseString(content: source).unit;
      final rule = AndTrueRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });

  group('AndFalseRule', () {
    test('detects x && false pattern', () {
      final source = 'bool result = condition && false;';
      final unit = parseString(content: source).unit;
      final rule = AndFalseRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });

  group('OrTrueRule', () {
    test('detects x || true pattern', () {
      final source = 'bool result = condition || true;';
      final unit = parseString(content: source).unit;
      final rule = OrTrueRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });

  group('OrFalseRule', () {
    test('detects x || false pattern', () {
      final source = 'bool result = condition || false;';
      final unit = parseString(content: source).unit;
      final rule = OrFalseRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });

  group('TernarySameValueRule', () {
    test('detects ternary with same value', () {
      final source = 'var x = condition ? value : value;';
      final unit = parseString(content: source).unit;
      final rule = TernarySameValueRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });

  group('CompareToSelfRule', () {
    test('detects comparison to self', () {
      final source = 'bool result = x == x;';
      final unit = parseString(content: source).unit;
      final rule = CompareToSelfRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });
}

