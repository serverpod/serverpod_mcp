import 'dart:io' as io;

import 'package:config/config.dart';
import 'package:dart_mcp/stdio.dart';
import 'package:serverpod_mcp/serverpod_mcp.dart';
import 'package:starguide_client/starguide_client.dart';

final client = Client('http://localhost:8080/');
// final client = Client('https://starguide.api.serverpod.space/');

void main(List<String> arguments) async {
  final parser = ConfigParser();
  parser.addOption(
    'gemini-api-key',
    abbr: 'g',
    help: 'The Gemini API key',
    envName: 'SERVERPOD_MCP_GEMINI_API_KEY',
  );

  final argResults = parser.parse(arguments);

  final instructions = await client.mcp.mcpInstructions();
  print(instructions);
  ServerpodMcp(
    stdioChannel(input: io.stdin, output: io.stdout),
    client: client,
    geminiApiKey: argResults['gemini-api-key'] as String?,
    instructions: instructions,
  );
}
