import '../engine/simplifier.dart';
import '../utils/source_edit.dart';
import 'simplification_rule.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';

/// Simplifies: 'a' + 'b' -> 'ab'
class StringConcatenationRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! BinaryExpression) return false;
    final expr = node;
    return expr.operator.type == TokenType.PLUS &&
        expr.leftOperand is StringLiteral &&
        expr.rightOperand is StringLiteral;
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as BinaryExpression;
    final left = (expr.leftOperand as StringLiteral).stringValue ?? '';
    final right = (expr.rightOperand as StringLiteral).stringValue ?? '';
    // Preserve the quote style from the first string
    final firstQuote = (expr.leftOperand as StringLiteral).toSource()[0];
    final combined = '$firstQuote$left$right$firstQuote';
    return SourceEdit(node.offset, node.length, combined);
  }

  @override
  String explanation(AstNode node) {
    return 'Concatenated adjacent string literals';
  }
}

/// Simplifies: str.isEmpty == true -> str.isEmpty
class StringIsEmptyRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! BinaryExpression) return false;
    final expr = node;
    if (expr.operator.type != TokenType.EQ_EQ) return false;
    if (expr.rightOperand is! BooleanLiteral) return false;
    final right = expr.rightOperand as BooleanLiteral;
    if (!right.value) return false;

    final left = expr.leftOperand;
    // Support both PropertyAccess (obj.property) and PrefixedIdentifier (obj.property)
    if (left is PropertyAccess) {
      return left.propertyName.name == 'isEmpty';
    }
    if (left is PrefixedIdentifier) {
      return left.identifier.name == 'isEmpty';
    }
    return false;
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as BinaryExpression;
    final left = expr.leftOperand.toSource();
    return SourceEdit(node.offset, node.length, left);
  }

  @override
  String explanation(AstNode node) {
    return 'Removed redundant comparison to true for isEmpty';
  }
}

/// Simplifies: str.length == 0 -> str.isEmpty
class StringLengthZeroRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! BinaryExpression) return false;
    final expr = node;
    if (expr.operator.type != TokenType.EQ_EQ) return false;
    if (expr.rightOperand is! IntegerLiteral) return false;
    final right = expr.rightOperand as IntegerLiteral;
    if (right.value != 0) return false;

    final left = expr.leftOperand;
    if (left is PropertyAccess) {
      return left.propertyName.name == 'length';
    }
    if (left is PrefixedIdentifier) {
      return left.identifier.name == 'length';
    }
    return false;
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as BinaryExpression;
    final left = expr.leftOperand;
    String target;
    if (left is PropertyAccess) {
      target = left.target?.toSource() ?? '';
    } else if (left is PrefixedIdentifier) {
      target = left.prefix.toSource();
    } else {
      target = expr.leftOperand.toSource();
    }
    return SourceEdit(node.offset, node.length, '$target.isEmpty');
  }

  @override
  String explanation(AstNode node) {
    return 'Replaced length == 0 with isEmpty';
  }
}

/// Simplifies: str.isNotEmpty == true -> str.isNotEmpty
class StringIsNotEmptyRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! BinaryExpression) return false;
    final expr = node;
    if (expr.operator.type != TokenType.EQ_EQ) return false;
    if (expr.rightOperand is! BooleanLiteral) return false;
    final right = expr.rightOperand as BooleanLiteral;
    if (!right.value) return false;

    final left = expr.leftOperand;
    if (left is PropertyAccess) {
      return left.propertyName.name == 'isNotEmpty';
    }
    if (left is PrefixedIdentifier) {
      return left.identifier.name == 'isNotEmpty';
    }
    return false;
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as BinaryExpression;
    final left = expr.leftOperand.toSource();
    return SourceEdit(node.offset, node.length, left);
  }

  @override
  String explanation(AstNode node) {
    return 'Removed redundant comparison to true for isNotEmpty';
  }
}

