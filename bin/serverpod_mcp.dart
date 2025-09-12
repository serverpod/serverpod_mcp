import 'dart:io' as io;

import 'package:config/config.dart';
import 'package:dart_mcp/stdio.dart';
import 'package:serverpod_mcp/serverpod_mcp.dart';
import 'package:starguide_client/starguide_client.dart';

// final client = Client('http://localhost:8080/');
final client = Client('https://starguide.api.serverpod.space/');

void main(List<String> arguments) async {
  final parser = ConfigParser();
  parser.addOption(
    'gemini-api-key',
    help: 'Your Gemini API key',
    envName: 'SERVERPOD_MCP_GEMINI_API_KEY',
  );
  parser.addFlag('help', abbr: 'h', help: 'Show this help message');

  final ConfigResults argResults;
  try {
    argResults = parser.parse(arguments);
  } on FormatException catch (e) {
    print('${e.message}\n');
    _printHelp(parser);
    return;
  }

  if (argResults['help'] == true) {
    print('Usage: serverpod_mcp [options]');
    print(parser.usage);
    return;
  }

  final String instructions;
  try {
    instructions = await client.mcp.mcpInstructions();
  } catch (e) {
    print('Failed to connect to Starguide: $e');
    return;
  }
  ServerpodMcp(
    stdioChannel(input: io.stdin, output: io.stdout),
    client: client,
    geminiApiKey: argResults['gemini-api-key'] as String?,
    instructions: instructions,
  );
}

void _printHelp(ConfigParser parser) {
  print('Usage: serverpod_mcp [options]');
  print(parser.usage);
}
