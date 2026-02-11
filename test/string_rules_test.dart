import 'package:test/test.dart';
import 'package:dart_code_simplifier/rules/string_rules.dart';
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
  group('StringConcatenationRule', () {
    test('detects string concatenation', () {
      final source = "var x = 'a' + 'b';";
      final unit = parseString(content: source).unit;
      final rule = StringConcatenationRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });

  group('StringLengthZeroRule', () {
    test('detects length == 0 pattern', () {
      final source = "bool isEmpty = str.length == 0;";
      final unit = parseString(content: source).unit;
      final rule = StringLengthZeroRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });

  group('StringIsEmptyRule', () {
    test('detects isEmpty == true pattern', () {
      final source = "bool result = str.isEmpty == true;";
      final unit = parseString(content: source).unit;
      final rule = StringIsEmptyRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });

  group('StringIsNotEmptyRule', () {
    test('detects isNotEmpty == true pattern', () {
      final source = "bool result = str.isNotEmpty == true;";
      final unit = parseString(content: source).unit;
      final rule = StringIsNotEmptyRule();
      final applied = checkRuleApplies(unit, rule);

      expect(applied, isTrue);
    });
  });
}

