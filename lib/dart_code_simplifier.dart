/// Main library entry point for the Dart Code Simplifier.
///
/// This library exposes the core AST-based simplification engine, all
/// built-in simplification rules, and supporting utilities such as
/// source edits, metrics, and diff helpers.
library;

export 'engine/simplifier.dart';
export 'rules/boolean_rules.dart';
export 'rules/control_flow_rules.dart';
export 'rules/collection_rules.dart';
export 'rules/null_safety_rules.dart';
export 'rules/function_rules.dart';
export 'rules/flutter_widget_rules.dart';
export 'rules/string_rules.dart';
export 'rules/number_rules.dart';
export 'rules/loop_rules.dart';
export 'rules/expression_rules.dart';
export 'rules/variable_rules.dart';
export 'rules/type_rules.dart';
export 'rules/rules_registry.dart';
export 'rules/simplification_rule.dart';
export 'utils/source_edit.dart';
export 'utils/metrics.dart';
export 'utils/diff.dart';
