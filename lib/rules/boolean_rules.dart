import '../engine/simplifier.dart';
import '../utils/source_edit.dart';
import 'simplification_rule.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';

/// Simplifies: if (x) { return true; } else { return false; } -> return x;
class BooleanReturnRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! IfStatement) return false;
    final ifStmt = node;
    
    // Check then statement
    Statement? thenStmt;
    if (ifStmt.thenStatement is Block) {
      final block = ifStmt.thenStatement as Block;
      if (block.statements.length != 1) return false;
      thenStmt = block.statements.first;
    } else {
      thenStmt = ifStmt.thenStatement;
    }
    
    if (thenStmt is! ReturnStatement) return false;
    final thenReturn = thenStmt;
    if (thenReturn.expression is! BooleanLiteral) return false;
    final thenValue = (thenReturn.expression as BooleanLiteral).value;
    
    // Check else statement
    if (ifStmt.elseStatement == null) return false;
    Statement? elseStmt;
    if (ifStmt.elseStatement is Block) {
      final block = ifStmt.elseStatement as Block;
      if (block.statements.length != 1) return false;
      elseStmt = block.statements.first;
    } else {
      elseStmt = ifStmt.elseStatement;
    }
    
    if (elseStmt is! ReturnStatement) return false;
    final elseReturn = elseStmt;
    if (elseReturn.expression is! BooleanLiteral) return false;
    final elseValue = (elseReturn.expression as BooleanLiteral).value;
    
    // Must return true in one branch and false in the other
    return (thenValue == true && elseValue == false) ||
        (thenValue == false && elseValue == true);
  }

  @override
  SourceEdit apply(AstNode node) {
    final ifStmt = node as IfStatement;
    
    // Extract condition from source code
    final source = ifStmt.toSource();
    final openParen = source.indexOf('(');
    final closeParen = source.indexOf(')', openParen);
    if (openParen == -1 || closeParen == -1) {
      throw StateError('Cannot extract condition from if statement');
    }
    final condition = source.substring(openParen + 1, closeParen).trim();
    
    // Determine if we need to negate
    Statement? thenStmt;
    if (ifStmt.thenStatement is Block) {
      final block = ifStmt.thenStatement as Block;
      thenStmt = block.statements.first;
    } else {
      thenStmt = ifStmt.thenStatement;
    }
    
    final thenReturn = thenStmt as ReturnStatement;
    final thenValue = (thenReturn.expression as BooleanLiteral).value;
    final negate = thenValue == false;
    
    return SourceEdit(
      node.offset,
      node.length,
      'return ${negate ? '!($condition)' : condition};',
    );
  }

  @override
  String explanation(AstNode node) {
    return 'Replaced if-else returning true/false with direct boolean return';
  }
}

/// Simplifies: !!x -> x
class DoubleNegationRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! PrefixExpression) return false;
    final expr = node;
    if (expr.operator.type != TokenType.BANG) return false;
    final operand = expr.operand;
    return operand is PrefixExpression &&
        operand.operator.type == TokenType.BANG;
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as PrefixExpression;
    final inner = (expr.operand as PrefixExpression).operand.toSource();
    return SourceEdit(node.offset, node.length, inner);
  }

  @override
  String explanation(AstNode node) {
    return 'Removed double negation (!!x -> x)';
  }
}

/// Simplifies: x == true -> x
class ComparisonToTrueRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! BinaryExpression) return false;
    final expr = node;
    return (expr.operator.type == TokenType.EQ_EQ ||
            expr.operator.type == TokenType.BANG_EQ) &&
        _isBooleanLiteral(expr.rightOperand, true);
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as BinaryExpression;
    final left = expr.leftOperand.toSource();
    final isNotEqual = expr.operator.type == TokenType.BANG_EQ;
    return SourceEdit(
      node.offset,
      node.length,
      isNotEqual ? '!$left' : left,
    );
  }

  @override
  String explanation(AstNode node) {
    return 'Simplified comparison to true literal';
  }

  bool _isBooleanLiteral(AstNode node, bool value) {
    if (node is! BooleanLiteral) return false;
    return node.value == value;
  }
}

/// Simplifies: x == false -> !x
class ComparisonToFalseRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! BinaryExpression) return false;
    final expr = node;
    return (expr.operator.type == TokenType.EQ_EQ ||
            expr.operator.type == TokenType.BANG_EQ) &&
        _isBooleanLiteral(expr.rightOperand, false);
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as BinaryExpression;
    final left = expr.leftOperand.toSource();
    final isNotEqual = expr.operator.type == TokenType.BANG_EQ;
    return SourceEdit(
      node.offset,
      node.length,
      isNotEqual ? left : '!$left',
    );
  }

  @override
  String explanation(AstNode node) {
    return 'Simplified comparison to false literal';
  }

  bool _isBooleanLiteral(AstNode node, bool value) {
    if (node is! BooleanLiteral) return false;
    return node.value == value;
  }
}

/// Simplifies: condition ? true : false -> condition
class TernaryBooleanRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! ConditionalExpression) return false;
    final expr = node;
    return _isBooleanLiteral(expr.thenExpression, true) &&
        _isBooleanLiteral(expr.elseExpression, false);
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as ConditionalExpression;
    final condition = expr.condition.toSource();
    return SourceEdit(node.offset, node.length, condition);
  }

  @override
  String explanation(AstNode node) {
    return 'Simplified ternary boolean expression (condition ? true : false -> condition)';
  }

  bool _isBooleanLiteral(AstNode node, bool value) {
    if (node is! BooleanLiteral) return false;
    return node.value == value;
  }
}
