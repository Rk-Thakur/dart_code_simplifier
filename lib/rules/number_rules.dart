import '../engine/simplifier.dart';
import '../utils/source_edit.dart';
import 'simplification_rule.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';

/// Simplifies: x * 1 -> x
class MultiplyByOneRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! BinaryExpression) return false;
    final expr = node;
    if (expr.operator.type != TokenType.STAR) return false;
    return _isNumericLiteral(expr.rightOperand, 1) ||
        _isNumericLiteral(expr.leftOperand, 1);
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as BinaryExpression;
    if (_isNumericLiteral(expr.rightOperand, 1)) {
      return SourceEdit(node.offset, node.length, expr.leftOperand.toSource());
    } else {
      return SourceEdit(node.offset, node.length, expr.rightOperand.toSource());
    }
  }

  @override
  String explanation(AstNode node) {
    return 'Removed multiplication by 1';
  }

  bool _isNumericLiteral(AstNode node, num value) {
    if (node is IntegerLiteral) return node.value == value.toInt();
    if (node is DoubleLiteral) return node.value == value.toDouble();
    return false;
  }
}

/// Simplifies: x * 0 -> 0
class MultiplyByZeroRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! BinaryExpression) return false;
    final expr = node;
    if (expr.operator.type != TokenType.STAR) return false;
    return _isNumericLiteral(expr.rightOperand, 0) ||
        _isNumericLiteral(expr.leftOperand, 0);
  }

  @override
  SourceEdit apply(AstNode node) {
    return SourceEdit(node.offset, node.length, '0');
  }

  @override
  String explanation(AstNode node) {
    return 'Simplified multiplication by 0 to 0';
  }

  bool _isNumericLiteral(AstNode node, num value) {
    if (node is IntegerLiteral) return node.value == value.toInt();
    if (node is DoubleLiteral) return node.value == value.toDouble();
    return false;
  }
}

/// Simplifies: x + 0 -> x or 0 + x -> x
class AddZeroRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! BinaryExpression) return false;
    final expr = node;
    if (expr.operator.type != TokenType.PLUS) return false;
    return _isNumericLiteral(expr.rightOperand, 0) ||
        _isNumericLiteral(expr.leftOperand, 0);
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as BinaryExpression;
    if (_isNumericLiteral(expr.rightOperand, 0)) {
      return SourceEdit(node.offset, node.length, expr.leftOperand.toSource());
    } else {
      return SourceEdit(node.offset, node.length, expr.rightOperand.toSource());
    }
  }

  @override
  String explanation(AstNode node) {
    return 'Removed addition of 0';
  }

  bool _isNumericLiteral(AstNode node, num value) {
    if (node is IntegerLiteral) return node.value == value.toInt();
    if (node is DoubleLiteral) return node.value == value.toDouble();
    return false;
  }
}

/// Simplifies: x - 0 -> x
class SubtractZeroRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! BinaryExpression) return false;
    final expr = node;
    if (expr.operator.type != TokenType.MINUS) return false;
    return _isNumericLiteral(expr.rightOperand, 0);
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as BinaryExpression;
    return SourceEdit(node.offset, node.length, expr.leftOperand.toSource());
  }

  @override
  String explanation(AstNode node) {
    return 'Removed subtraction of 0';
  }

  bool _isNumericLiteral(AstNode node, num value) {
    if (node is IntegerLiteral) return node.value == value.toInt();
    if (node is DoubleLiteral) return node.value == value.toDouble();
    return false;
  }
}

/// Simplifies: x / 1 -> x
class DivideByOneRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! BinaryExpression) return false;
    final expr = node;
    if (expr.operator.type != TokenType.SLASH) return false;
    return _isNumericLiteral(expr.rightOperand, 1);
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as BinaryExpression;
    return SourceEdit(node.offset, node.length, expr.leftOperand.toSource());
  }

  @override
  String explanation(AstNode node) {
    return 'Removed division by 1';
  }

  bool _isNumericLiteral(AstNode node, num value) {
    if (node is IntegerLiteral) return node.value == value.toInt();
    if (node is DoubleLiteral) return node.value == value.toDouble();
    return false;
  }
}

/// Simplifies: x % 1 -> 0
class ModuloOneRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! BinaryExpression) return false;
    final expr = node;
    if (expr.operator.type != TokenType.PERCENT) return false;
    return _isNumericLiteral(expr.rightOperand, 1);
  }

  @override
  SourceEdit apply(AstNode node) {
    return SourceEdit(node.offset, node.length, '0');
  }

  @override
  String explanation(AstNode node) {
    return 'Simplified modulo by 1 to 0';
  }

  bool _isNumericLiteral(AstNode node, num value) {
    if (node is IntegerLiteral) return node.value == value.toInt();
    if (node is DoubleLiteral) return node.value == value.toDouble();
    return false;
  }
}

/// Simplifies: x == 0 -> x == 0 (but for nullable: x == null || x == 0 -> x == 0)
class CompareToZeroRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    // This is a placeholder for more complex pattern matching
    return false;
  }

  @override
  SourceEdit apply(AstNode node) {
    throw UnimplementedError();
  }

  @override
  String explanation(AstNode node) {
    return 'Simplified comparison to zero';
  }
}

