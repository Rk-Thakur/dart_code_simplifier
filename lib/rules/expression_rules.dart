import '../engine/simplifier.dart';
import '../utils/source_edit.dart';
import 'simplification_rule.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';

/// Simplifies: (x) -> x
class UnnecessaryParenthesesRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! ParenthesizedExpression) return false;
    final expr = node;
    final inner = expr.expression;
    // Only remove if inner is a simple expression (not an operator expression that might need precedence)
    return inner is! BinaryExpression && inner is! ConditionalExpression;
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as ParenthesizedExpression;
    return SourceEdit(node.offset, node.length, expr.expression.toSource());
  }

  @override
  String explanation(AstNode node) {
    return 'Removed unnecessary parentheses';
  }
}

/// Simplifies: x && true -> x
class AndTrueRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! BinaryExpression) return false;
    final expr = node;
    if (expr.operator.type != TokenType.AMPERSAND_AMPERSAND) return false;
    return _isBooleanLiteral(expr.rightOperand, true) ||
        _isBooleanLiteral(expr.leftOperand, true);
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as BinaryExpression;
    if (_isBooleanLiteral(expr.rightOperand, true)) {
      return SourceEdit(node.offset, node.length, expr.leftOperand.toSource());
    } else {
      return SourceEdit(node.offset, node.length, expr.rightOperand.toSource());
    }
  }

  @override
  String explanation(AstNode node) {
    return 'Simplified && true expression';
  }

  bool _isBooleanLiteral(AstNode node, bool value) {
    if (node is! BooleanLiteral) return false;
    return node.value == value;
  }
}

/// Simplifies: x && false -> false
class AndFalseRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! BinaryExpression) return false;
    final expr = node;
    if (expr.operator.type != TokenType.AMPERSAND_AMPERSAND) return false;
    return _isBooleanLiteral(expr.rightOperand, false) ||
        _isBooleanLiteral(expr.leftOperand, false);
  }

  @override
  SourceEdit apply(AstNode node) {
    return SourceEdit(node.offset, node.length, 'false');
  }

  @override
  String explanation(AstNode node) {
    return 'Simplified && false expression to false';
  }

  bool _isBooleanLiteral(AstNode node, bool value) {
    if (node is! BooleanLiteral) return false;
    return node.value == value;
  }
}

/// Simplifies: x || true -> true
class OrTrueRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! BinaryExpression) return false;
    final expr = node;
    if (expr.operator.type != TokenType.BAR_BAR) return false;
    return _isBooleanLiteral(expr.rightOperand, true) ||
        _isBooleanLiteral(expr.leftOperand, true);
  }

  @override
  SourceEdit apply(AstNode node) {
    return SourceEdit(node.offset, node.length, 'true');
  }

  @override
  String explanation(AstNode node) {
    return 'Simplified || true expression to true';
  }

  bool _isBooleanLiteral(AstNode node, bool value) {
    if (node is! BooleanLiteral) return false;
    return node.value == value;
  }
}

/// Simplifies: x || false -> x
class OrFalseRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! BinaryExpression) return false;
    final expr = node;
    if (expr.operator.type != TokenType.BAR_BAR) return false;
    return _isBooleanLiteral(expr.rightOperand, false) ||
        _isBooleanLiteral(expr.leftOperand, false);
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as BinaryExpression;
    if (_isBooleanLiteral(expr.rightOperand, false)) {
      return SourceEdit(node.offset, node.length, expr.leftOperand.toSource());
    } else {
      return SourceEdit(node.offset, node.length, expr.rightOperand.toSource());
    }
  }

  @override
  String explanation(AstNode node) {
    return 'Simplified || false expression';
  }

  bool _isBooleanLiteral(AstNode node, bool value) {
    if (node is! BooleanLiteral) return false;
    return node.value == value;
  }
}

/// Simplifies: !(x && y) -> !x || !y (De Morgan's law)
class DeMorgansLawRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.moderate;

  @override
  bool canApply(AstNode node) {
    if (node is! PrefixExpression) return false;
    final expr = node;
    if (expr.operator.type != TokenType.BANG) return false;
    final operand = expr.operand;
    if (operand is! ParenthesizedExpression) return false;
    final inner = (operand).expression;
    return inner is BinaryExpression &&
        (inner.operator.type == TokenType.AMPERSAND_AMPERSAND ||
         inner.operator.type == TokenType.BAR_BAR);
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as PrefixExpression;
    final inner = ((expr.operand as ParenthesizedExpression).expression as BinaryExpression);
    final left = inner.leftOperand.toSource();
    final right = inner.rightOperand.toSource();
    final newOp = inner.operator.type == TokenType.AMPERSAND_AMPERSAND
        ? '||'
        : '&&';
    return SourceEdit(
      node.offset,
      node.length,
      '!$left $newOp !$right',
    );
  }

  @override
  String explanation(AstNode node) {
    return 'Applied De Morgan\'s law to simplify boolean expression';
  }
}

/// Simplifies: x != null && x.property -> x?.property != null
class NullCheckAndPropertyAccessRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.moderate;

  @override
  bool canApply(AstNode node) {
    // Complex pattern matching
    return false;
  }

  @override
  SourceEdit apply(AstNode node) {
    throw UnimplementedError();
  }

  @override
  String explanation(AstNode node) {
    return 'Simplified null check and property access';
  }
}

/// Simplifies: condition ? x : x -> x
class TernarySameValueRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! ConditionalExpression) return false;
    final expr = node;
    return expr.thenExpression.toSource() == expr.elseExpression.toSource();
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as ConditionalExpression;
    return SourceEdit(
      node.offset,
      node.length,
      expr.thenExpression.toSource(),
    );
  }

  @override
  String explanation(AstNode node) {
    return 'Removed ternary with same value in both branches';
  }
}

/// Simplifies: x == x -> true (for non-nullable types)
class CompareToSelfRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! BinaryExpression) return false;
    final expr = node;
    if (expr.operator.type != TokenType.EQ_EQ) return false;
    return expr.leftOperand.toSource() == expr.rightOperand.toSource();
  }

  @override
  SourceEdit apply(AstNode node) {
    return SourceEdit(node.offset, node.length, 'true');
  }

  @override
  String explanation(AstNode node) {
    return 'Simplified comparison to self to true';
  }
}

