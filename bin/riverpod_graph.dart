import 'dart:io';

import 'package:riverpod_graph/riverpod_graph.dart';

void main(List<String> args) async {
  final printLogs = args.any((arg) => arg == "--verbose");

  // Parse --positions argument
  String? positionsJson;
  final positionsIndex = args.indexOf('--positions');
  if (positionsIndex != -1 && positionsIndex + 1 < args.length) {
    final positionsFile = File(args[positionsIndex + 1]);
    if (positionsFile.existsSync()) {
      positionsJson = positionsFile.readAsStringSync();
      if (printLogs) {
        print('Loaded positions from ${positionsFile.path}');
      }
    } else {
      print('Positions file ${positionsFile.path} does not exist.');
      exit(1);
    }
  }

  // Get target directory (last argument that isn't a flag or flag value)
  final nonFlagArgs = <String>[];
  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    if (arg == '--verbose') continue;
    if (arg == '--positions') {
      i++; // Skip the next argument (the file path)
      continue;
    }
    nonFlagArgs.add(arg);
  }
  final targetDir = nonFlagArgs.isNotEmpty ? Directory(nonFlagArgs.last) : Directory('lib');

  if (!targetDir.existsSync()) {
    print('Directory ${targetDir.path} does not exist.');
    exit(1);
  }

  final analyzer = RiverpodGraphAnalyzer(printLogs);
  await analyzer.analyzeDirectory(targetDir);

  final mermaid = analyzer.generateMermaid();

  final html = analyzer.generateHtml(mermaid, positionsJson: positionsJson);
  analyzer.saveHtml(html, 'riverpod_graph.html');

  print('\n✅ Graph saved to file://${Directory.current.path}/riverpod_graph.html');
}
