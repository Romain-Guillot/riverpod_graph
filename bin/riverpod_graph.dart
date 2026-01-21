import 'dart:io';

import 'package:args/args.dart';
import 'package:riverpod_graph/riverpod_graph.dart';

void main(List<String> args) async {
  final parser = ArgParser()
    ..addFlag(
      'help',
      abbr: 'h',
      negatable: false,
      help: 'Show this help message.',
    )
    ..addFlag(
      'verbose',
      abbr: 'v',
      negatable: false,
      help: 'Enable verbose logging.',
    )
    ..addOption(
      'positions',
      abbr: 'p',
      help: 'Path to a JSON file with saved node positions.',
      valueHelp: 'file',
    )
    ..addOption(
      'output',
      abbr: 'o',
      help: 'Output file path for the generated HTML.',
      defaultsTo: 'riverpod_graph.html',
      valueHelp: 'file',
    );

  ArgResults results;
  try {
    results = parser.parse(args);
  } on FormatException catch (e) {
    print('Error: ${e.message}\n');
    print(parser.usage);
    exit(1);
  }

  if (results['help'] as bool) {
    print(parser.usage);
    exit(0);
  }

  final verbose = results['verbose'] as bool;
  final outputPath = results['output'] as String;

  // Parse positions file if provided
  String? positionsJson;
  final positionsPath = results['positions'] as String?;
  if (positionsPath != null) {
    final positionsFile = File(positionsPath);
    if (positionsFile.existsSync()) {
      positionsJson = positionsFile.readAsStringSync();
      if (verbose) {
        print('Loaded positions from $positionsPath');
      }
    } else {
      print('Error: Positions file "$positionsPath" does not exist.');
      exit(1);
    }
  }

  // Get target directory from remaining arguments
  final targetPath = results.rest.isNotEmpty ? results.rest.first : 'lib';
  final targetDir = Directory(targetPath);

  if (!targetDir.existsSync()) {
    print('Error: Directory "$targetPath" does not exist.');
    exit(1);
  }

  final analyzer = RiverpodGraphAnalyzer(verbose);
  await analyzer.analyzeDirectory(targetDir);

  final graph = analyzer.generateMermaid();
  final html = analyzer.generateHtml(graph, positionsJson: positionsJson);
  analyzer.saveHtml(html, outputPath);

  print('\n✅ Graph saved to file://${Directory.current.path}/$outputPath');
}
