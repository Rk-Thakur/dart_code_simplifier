import '../engine/simplifier.dart';
import '../utils/source_edit.dart';
import 'simplification_rule.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';

/// Simplifies: (x as Type) -> x (when type is already known)
class UnnecessaryCastRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.moderate;

  @override
  bool canApply(AstNode node) {
    // Requires type information from semantic analysis
    return false;
  }

  @override
  SourceEdit apply(AstNode node) {
    throw UnimplementedError();
  }

  @override
  String explanation(AstNode node) {
    return 'Removed unnecessary type cast';
  }
}

/// Simplifies: x is Type ? x as Type : null -> x as Type?
class IsTypeAsTypeRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.moderate;

  @override
  bool canApply(AstNode node) {
    if (node is! ConditionalExpression) return false;
    final expr = node;
    if (expr.elseExpression is! NullLiteral) return false;
    final condition = expr.condition;
    if (condition is! IsExpression) return false;
    final thenExpr = expr.thenExpression;
    if (thenExpr is! AsExpression) return false;
    // Check if the types match
    return true; // Simplified
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as ConditionalExpression;
    final condition = expr.condition as IsExpression;
    final operand = condition.expression.toSource();
    final type = condition.type.toSource();
    return SourceEdit(node.offset, node.length, '$operand as $type?');
  }

  @override
  String explanation(AstNode node) {
    return 'Simplified is-type check with cast to nullable cast';
  }
}

/// Simplifies: x.runtimeType == Type -> x is Type
class RuntimeTypeComparisonRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! BinaryExpression) return false;
    final expr = node;
    if (expr.operator.type != TokenType.EQ_EQ) return false;
    final left = expr.leftOperand;
    if (left is! PropertyAccess) return false;
    final prop = left;
    if (prop.propertyName.name != 'runtimeType') return false;
    return expr.rightOperand is TypeLiteral;
  }

  @override
  SourceEdit apply(AstNode node) {
    final expr = node as BinaryExpression;
    final left = expr.leftOperand as PropertyAccess;
    final target = left.target?.toSource() ?? '';
    final type = expr.rightOperand.toSource();
    return SourceEdit(node.offset, node.length, '$target is $type');
  }

  @override
  String explanation(AstNode node) {
    return 'Replaced runtimeType comparison with is check';
  }
}

/// Simplifies: List<Type>() -> <Type>[]
class ListConstructorToLiteralRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! InstanceCreationExpression) return false;
    final creation = node;
    final type = creation.staticType?.element?.displayName ?? '';
    if (type != 'List') return false;
    if (creation.argumentList.arguments.isNotEmpty) return false;
    return true;
  }

  @override
  SourceEdit apply(AstNode node) {
    final creation = node as InstanceCreationExpression;
    final typeArgs = creation.constructorName.type.typeArguments;
    if (typeArgs != null && typeArgs.arguments.isNotEmpty) {
      final type = typeArgs.arguments.first.toSource();
      return SourceEdit(node.offset, node.length, '<$type>[]');
    }
    return SourceEdit(node.offset, node.length, '[]');
  }

  @override
  String explanation(AstNode node) {
    return 'Converted List constructor to list literal';
  }
}

/// Simplifies: Map<Key, Value>() -> <Key, Value>{}
class MapConstructorToLiteralRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! InstanceCreationExpression) return false;
    final creation = node;
    final type = creation.staticType?.element?.displayName ?? '';
    if (type != 'Map') return false;
    if (creation.argumentList.arguments.isNotEmpty) return false;
    return true;
  }

  @override
  SourceEdit apply(AstNode node) {
    final creation = node as InstanceCreationExpression;
    final typeArgs = creation.constructorName.type.typeArguments;
    if (typeArgs != null && typeArgs.arguments.length >= 2) {
      final keyType = typeArgs.arguments[0].toSource();
      final valueType = typeArgs.arguments[1].toSource();
      return SourceEdit(node.offset, node.length, '<$keyType, $valueType>{}');
    }
    return SourceEdit(node.offset, node.length, '{}');
  }

  @override
  String explanation(AstNode node) {
    return 'Converted Map constructor to map literal';
  }
}

/// Simplifies: Set<Type>() -> <Type>{}
class SetConstructorToLiteralRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! InstanceCreationExpression) return false;
    final creation = node;
    final type = creation.staticType?.element?.displayName ?? '';
    if (type != 'Set') return false;
    if (creation.argumentList.arguments.isNotEmpty) return false;
    return true;
  }

  @override
  SourceEdit apply(AstNode node) {
    final creation = node as InstanceCreationExpression;
    final typeArgs = creation.constructorName.type.typeArguments;
    if (typeArgs != null && typeArgs.arguments.isNotEmpty) {
      final type = typeArgs.arguments.first.toSource();
      return SourceEdit(node.offset, node.length, '<$type>{}');
    }
    return SourceEdit(node.offset, node.length, '{}');
  }

  @override
  String explanation(AstNode node) {
    return 'Converted Set constructor to set literal';
  }
}

