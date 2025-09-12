# Serverpod MCP Server

A Model Context Protocol (MCP) server that brings Serverpod documentation and guides into any MCP-compatible client. It exposes searchable docs as resources and provides tools for Q&A and guide retrieval.

## Installation
Install CLI tool by running:

```bash
dart pub global activate serverpod_mcp
```

Add the MCP server to your favorite editor. This is the config for Cursor:

```json
{
  "mcpServers": {
    "dart": {
      "command": "dart",
      "args": [
        "mcp-server"
      ]
    },
    "serverpod": {
      "command": "serverpod_mcp",
      "args": [
        "--gemini-api-key",
        "YOUR_GEMINI_API_KEY"
      ],
      "rootDetection": {
        "strategy": "workspace"
      }
    }
  }
}
```

You will need to specify your Gemini API key for the MCP server to be able to answer natural language questions. It uses few calls to the lower tier Gemini models, so it's very inexpensive (free tier should be fine). You can get your free API key [here](https://aistudio.google.com/app/apikey).

If preferred, it's also possible to specify your Gemini key through the `SERVERPOD_MCP_GEMINI_API_KEY` environment variable.

## What it provides
- Serverpod guides and docs are exposed as MCP resources, fetched from a Serverpod's Starguide backend.
- Ask natural language questions about Serverpod; answers are generated using Gemini based on docs and answered discussions.

## Requirements
- **Dart**: SDK ^3.8.1
- **Gemini API key**: Required only for `ask-docs`

