import '../engine/simplifier.dart';
import '../utils/source_edit.dart';
import 'simplification_rule.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';

/// Simplifies: Text('Hello') -> const Text('Hello')
class AddConstRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! InstanceCreationExpression) return false;
    final creation = node;
    
    // Check if already has const
    if (creation.keyword?.keyword == Keyword.CONST) return false;
    
    // Check if it's a widget constructor (heuristic: starts with capital)
    final type = creation.staticType;
    if (type == null) return false;
    
    final typeName = type.element?.displayName ?? '';
    if (typeName.isEmpty || !_isUpperCase(typeName[0])) return false;
    
    // Check if all arguments are compile-time constants
    return _hasOnlyConstArguments(creation);
  }

  @override
  SourceEdit apply(AstNode node) {
    final creation = node as InstanceCreationExpression;
    final type = creation.constructorName.type.toSource();
    final args = creation.argumentList.toSource();
    
    return SourceEdit(
      node.offset,
      node.length,
      'const $type$args',
    );
  }

  @override
  String explanation(AstNode node) {
    return 'Added const keyword to widget constructor';
  }

  bool _isUpperCase(String char) {
    return char.toUpperCase() == char && char.toLowerCase() != char;
  }

  bool _hasOnlyConstArguments(InstanceCreationExpression expr) {
    // Simplified check - in real implementation, would use semantic analysis
    // For now, check if arguments are literals
    for (final arg in expr.argumentList.arguments) {
      if (arg is! NamedExpression && arg is! SimpleIdentifier) {
        if (!(arg is Literal || arg is ListLiteral)) {
          return false;
        }
      }
    }
    return true;
  }
}

/// Suggests extracting large widget trees (placeholder - complex transformation)
class ExtractWidgetRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.aggressive;

  @override
  bool canApply(AstNode node) {
    // Complex pattern - would analyze widget tree depth and complexity
    return false;
  }

  @override
  SourceEdit apply(AstNode node) {
    throw UnimplementedError();
  }

  @override
  String explanation(AstNode node) {
    return 'Extracted widget to separate method/class';
  }
}

/// Simplifies: Padding(padding: EdgeInsets.all(8), child: ...) -> Padding(padding: const EdgeInsets.all(8), child: ...)
class PaddingShortcutRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! InstanceCreationExpression) return false;
    final creation = node;
    final typeName = creation.staticType?.element?.displayName ?? '';
    if (typeName != 'Padding') return false;
    
    // Check if padding argument exists and is not const
    for (final arg in creation.argumentList.arguments) {
      if (arg is NamedExpression && arg.name.label.name == 'padding') {
        final expr = arg.expression;
        if (expr is InstanceCreationExpression) {
          return expr.keyword?.keyword != Keyword.CONST;
        }
      }
    }
    return false;
  }

  @override
  SourceEdit apply(AstNode node) {
    // This would require more complex source manipulation
    // Placeholder implementation
    throw UnimplementedError();
  }

  @override
  String explanation(AstNode node) {
    return 'Added const to EdgeInsets in Padding widget';
  }
}

/// Simplifies: SizedBox(width: 0, height: 0) -> SizedBox.shrink()
class SizedBoxSimplifyRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.safe;

  @override
  bool canApply(AstNode node) {
    if (node is! InstanceCreationExpression) return false;
    final creation = node;
    final typeName = creation.staticType?.element?.displayName ?? '';
    if (typeName != 'SizedBox') return false;
    
    double? width, height;
    for (final arg in creation.argumentList.arguments) {
      if (arg is NamedExpression) {
        if (arg.name.label.name == 'width') {
          final expr = arg.expression;
          if (expr is DoubleLiteral) width = expr.value;
          if (expr is IntegerLiteral) width = expr.value?.toDouble() ?? 0.0;
        } else if (arg.name.label.name == 'height') {
          final expr = arg.expression;
          if (expr is DoubleLiteral) height = expr.value;
          if (expr is IntegerLiteral) height = expr.value?.toDouble() ?? 0.0;
        }
      }
    }
    
    return (width == 0 || width == null) && (height == 0 || height == null);
  }

  @override
  SourceEdit apply(AstNode node) {
    final creation = node as InstanceCreationExpression;
    // Check if there's a child
    bool hasChild = false;
    for (final arg in creation.argumentList.arguments) {
      if (arg is NamedExpression && arg.name.label.name == 'child') {
        hasChild = true;
        break;
      }
    }
    
    if (hasChild) {
      // Can't use shrink() if there's a child
      return SourceEdit(node.offset, node.length, node.toSource());
    }
    
    return SourceEdit(node.offset, node.length, 'const SizedBox.shrink()');
  }

  @override
  String explanation(AstNode node) {
    return 'Simplified SizedBox(width: 0, height: 0) to SizedBox.shrink()';
  }
}

/// Simplifies Container with only decoration -> DecoratedBox
class ContainerDecorationRule implements SimplificationRule {
  @override
  SimplificationLevel get level => SimplificationLevel.moderate;

  @override
  bool canApply(AstNode node) {
    if (node is! InstanceCreationExpression) return false;
    final creation = node;
    final typeName = creation.staticType?.element?.displayName ?? '';
    if (typeName != 'Container') return false;
    
    // Check if Container only has decoration (no other properties)
    bool hasDecoration = false;
    bool hasOtherProps = false;
    
    for (final arg in creation.argumentList.arguments) {
      if (arg is NamedExpression) {
        final name = arg.name.label.name;
        if (name == 'decoration') {
          hasDecoration = true;
        } else if (name != 'child' && name != 'constraints') {
          hasOtherProps = true;
        }
      }
    }
    
    return hasDecoration && !hasOtherProps;
  }

  @override
  SourceEdit apply(AstNode node) {
    // Complex transformation - would convert Container to DecoratedBox
    // Placeholder for now
    throw UnimplementedError();
  }

  @override
  String explanation(AstNode node) {
    return 'Converted Container with only decoration to DecoratedBox';
  }
}

