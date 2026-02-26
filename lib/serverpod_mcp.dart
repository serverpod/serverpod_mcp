import 'dart:async';
import 'dart:convert';

import 'package:dart_mcp/server.dart';
import 'package:starguide_client/starguide_client.dart';

base class ServerpodMcp extends MCPServer
    with ResourcesSupport, ToolsSupport, LoggingSupport {
  final Client client;
  final String? geminiApiKey;
  late final List<MarkdownResourceInfo> _resources;

  ServerpodMcp(
    super.channel, {
    required this.client,
    required this.geminiApiKey,
    required String instructions,
  }) : super.fromStreamChannel(
         implementation: Implementation(name: 'Serverpod', version: '0.1.0'),
         instructions: instructions,
       ) {
    _resources = <MarkdownResourceInfo>[];
    _loadResources();
    registerTool(askDocsTool, _askDocs);
    registerTool(listGuidesTool, _listGuides);
    registerTool(getGuideTool, _getGuide);
  }

  Future<void> _loadResources() async {
    final resources = await client.mcp.getAllResources();
    for (final resourceInfo in resources) {
      _resources.add(resourceInfo);
      addResource(Resource(uri: resourceInfo.uri, name: resourceInfo.name), (
        request,
      ) {
        log(LoggingLevel.info, 'Loading resource: ${resourceInfo.name}');
        return ReadResourceResult(
          contents: [
            TextResourceContents(text: resourceInfo.text, uri: request.uri),
          ],
        );
      });
    }
  }

  /// A tool that concatenates a list of strings.
  final askDocsTool = Tool(
    name: 'ask-docs',
    description:
        'Ask any question about Serverpod. The answer will be based on the '
        'Serverpod documentation and answered GitHub discussions.',
    inputSchema: Schema.object(
      properties: {
        'question': Schema.string(
          description: 'The question to ask about Serverpod',
        ),
      },
      required: ['question'],
    ),
  );

  /// The implementation of the `concat` tool.
  Future<CallToolResult> _askDocs(CallToolRequest request) async {
    log(LoggingLevel.info, 'Asking question: ${request.arguments}');

    if (geminiApiKey == null) {
      return CallToolResult(
        content: [
          TextContent(
            text:
                'Please inform the user that the Gemini API key is not set so '
                'this tool cannot be used.',
          ),
        ],
      );
    }
    final question = request.arguments!['question'] as String;
    final String response;
    try {
      response = await client.mcp.ask(question, geminiApiKey!);
    } on GenerativeAiException catch (e) {
      return CallToolResult(
        content: [
          TextContent(
            text:
                'Please inform the user that there was an error with the '
                'ask-docs service. This may be caused by an invalid Gemini '
                'API key, a deprecated embedding model, or a temporary issue '
                'with the Serverpod AI backend: ${e.message}',
          ),
        ],
      );
    } catch (e) {
      log(LoggingLevel.error, 'Unexpected error in ask-docs: $e');
      return CallToolResult(
        content: [
          TextContent(
            text:
                'Please inform the user that the ask-docs service is '
                'currently unavailable. This may be a temporary issue with '
                'the Serverpod AI backend.',
          ),
        ],
      );
    }
    return CallToolResult(content: [TextContent(text: response)]);
  }

  /// Lists all guides/resources with their URI, name, and description.
  final listGuidesTool = Tool(
    name: 'list-guides',
    description:
        'List all Serverpod guides with their URI, name, and description.',
    inputSchema: Schema.object(properties: const {}, required: const []),
  );

  Future<CallToolResult> _listGuides(CallToolRequest request) async {
    final list = [
      for (final r in _resources)
        {'uri': r.uri, 'name': r.name, 'description': r.description},
    ];
    return CallToolResult(content: [TextContent(text: jsonEncode(list))]);
  }

  /// Retrieves a specific guide/resource by its URI and returns its text.
  final getGuideTool = Tool(
    name: 'get-guide',
    description: 'Retrieve a Serverpod guide by its URI.',
    inputSchema: Schema.object(
      properties: {
        'uri': Schema.string(description: 'The URI of the resource to fetch'),
      },
      required: ['uri'],
    ),
  );

  Future<CallToolResult> _getGuide(CallToolRequest request) async {
    final uri = request.arguments?['uri'] as String?;
    if (uri == null || uri.isEmpty) {
      return CallToolResult(
        content: [TextContent(text: 'Missing required argument: uri')],
      );
    }
    MarkdownResourceInfo? found;
    for (final r in _resources) {
      if (r.uri == uri) {
        found = r;
        break;
      }
    }
    if (found == null) {
      return CallToolResult(
        content: [TextContent(text: 'Resource not found: $uri')],
      );
    }
    return CallToolResult(content: [TextContent(text: found.text)]);
  }
}

// Removed custom _GuideResource in favor of MarkdownResourceInfo from starguide_client
