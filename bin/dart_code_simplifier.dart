import 'dart:io';
import 'package:dart_code_simplifier/dart_code_simplifier.dart';

void main(List<String> args) {
  if (args.isEmpty || args.contains('--help') || args.contains('-h')) {
    _printUsage();
    exit(0);
  }

  if (args.contains('--version') || args.contains('-v')) {
    print('dart_code_simplifier version 1.0.0');
    exit(0);
  }

  SimplificationLevel level = SimplificationLevel.safe;
  String? outputFile;
  bool quiet = false;
  bool verbose = false;
  bool showDiff = false;
  bool showStats = true;

  // Parse arguments
  for (int i = 0; i < args.length; i++) {
    final arg = args[i];
    if (arg == '--level' || arg == '-l') {
      if (i + 1 < args.length) {
        final levelStr = args[++i].toLowerCase();
        level = _parseLevel(levelStr);
      }
    } else if (arg == '--output' || arg == '-o') {
      if (i + 1 < args.length) {
        outputFile = args[++i];
      }
    } else if (arg == '--quiet' || arg == '-q') {
      quiet = true;
      showStats = false;
    } else if (arg == '--verbose' || arg == '-V') {
      verbose = true;
    } else if (arg == '--diff' || arg == '-d') {
      showDiff = true;
    } else if (arg == '--no-stats') {
      showStats = false;
    }
  }

  // Get input file (last non-flag argument)
  final filePath = args.lastWhere(
    (arg) => !arg.startsWith('--') && !arg.startsWith('-'),
    orElse: () => '',
  );

  if (filePath.isEmpty) {
    print('Error: No input file specified');
    _printUsage();
    exit(1);
  }

  final file = File(filePath);
  if (!file.existsSync()) {
    print('Error: File not found: $filePath');
    exit(1);
  }

  try {
    if (verbose && !quiet) {
      print('Reading file: $filePath');
      print('Using simplification level: ${level.name}');
    }

    final source = file.readAsStringSync();
    final simplifier = DartCodeSimplifier(level);
    
    if (verbose && !quiet) {
      print('Simplifying code...');
    }
    
    final result = simplifier.simplify(source);

    if (showDiff && !quiet) {
      _printDiff(source, result.code, result.explanations);
    }

    if (outputFile != null) {
      File(outputFile).writeAsStringSync(result.code);
      if (!quiet) {
        print('✓ Simplified code written to: $outputFile');
      }
    } else {
      if (!quiet && !showDiff) {
        print('--- Simplified Code ---');
      }
      if (!showDiff) {
        print(result.code);
      }
    }

    if (showStats && !quiet) {
      _printStatistics(result);
    }

    if (!quiet && result.explanations.isNotEmpty) {
      if (verbose) {
        print('\n--- Detailed Explanations (${result.explanations.length}) ---');
        for (int i = 0; i < result.explanations.length; i++) {
          print('  ${i + 1}. ${result.explanations[i]}');
        }
      } else {
        print('\n--- Explanations (${result.explanations.length}) ---');
        for (final e in result.explanations) {
          print('  • $e');
        }
      }
    } else if (!quiet && result.explanations.isEmpty && !showDiff) {
      print('\n✓ No simplifications applied.');
    }
  } catch (e, stackTrace) {
    print('Error: $e');
    if (verbose) {
      print('\nStack trace:');
      print(stackTrace);
    }
    exit(1);
  }
}

SimplificationLevel _parseLevel(String level) {
  switch (level) {
    case 'safe':
      return SimplificationLevel.safe;
    case 'moderate':
      return SimplificationLevel.moderate;
    case 'aggressive':
      return SimplificationLevel.aggressive;
    default:
      print('Warning: Unknown level "$level", using "safe"');
      return SimplificationLevel.safe;
  }
}

void _printUsage() {
  print('''
Dart Code Simplifier - AST-based code refactoring tool

Usage: dart_code_simplifier [options] <file.dart>

Options:
  -l, --level <level>    Simplification level: safe, moderate, aggressive (default: safe)
  -o, --output <file>    Write output to file instead of stdout
  -q, --quiet           Suppress explanations and status messages
  -V, --verbose         Show detailed output and progress
  -d, --diff            Show diff between original and simplified code
  -v, --version         Show version information
  --no-stats           Suppress statistics output
  -h, --help            Show this help message

Examples:
  dart_code_simplifier app.dart
  dart_code_simplifier -l moderate -o simplified.dart app.dart
  dart_code_simplifier --level aggressive --verbose app.dart
  dart_code_simplifier --diff app.dart
  dart_code_simplifier --version
''');
}

void _printStatistics(SimplificationResult result) {
  final metrics = result.metrics;
  print('\n--- Statistics ---');
  print('Lines: ${metrics.linesBefore} → ${metrics.linesAfter} '
      '(${metrics.linesReduced > 0 ? '-' : '+'}${metrics.linesReduced.abs()}, '
      '${metrics.linesReductionPercent.toStringAsFixed(1)}%)');
  print('Characters: ${metrics.charactersBefore} → ${metrics.charactersAfter} '
      '(${metrics.charactersReduced > 0 ? '-' : '+'}${metrics.charactersReduced.abs()}, '
      '${metrics.charactersReductionPercent.toStringAsFixed(1)}%)');
  print('Rules Applied: ${metrics.rulesApplied}');
  print('Processing Time: ${metrics.processingTime.inMilliseconds}ms');
  
  if (metrics.rulesUsed.isNotEmpty) {
    print('\nRules Used:');
    metrics.rulesUsed.forEach((rule, count) {
      print('  • $rule: $count time${count > 1 ? 's' : ''}');
    });
  }
}

void _printDiff(String original, String simplified, List<String> explanations) {
  print('--- Diff ---');
  final originalLines = original.split('\n');
  final simplifiedLines = simplified.split('\n');
  
  int maxLines = originalLines.length > simplifiedLines.length 
      ? originalLines.length 
      : simplifiedLines.length;
  
  for (int i = 0; i < maxLines; i++) {
    final orig = i < originalLines.length ? originalLines[i] : '';
    final simp = i < simplifiedLines.length ? simplifiedLines[i] : '';
    
    if (orig != simp) {
      print('@@ Line ${i + 1} @@');
      if (orig.isNotEmpty) {
        print('- $orig');
      }
      if (simp.isNotEmpty) {
        print('+ $simp');
      }
      if (i < explanations.length) {
        print('  ${explanations[i]}');
      }
      print('');
    }
  }
}

