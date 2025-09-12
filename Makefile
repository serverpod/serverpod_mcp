inspector:
	npx @modelcontextprotocol/inspector dart run

run:
	dart run

install:
	rm -rf .dart_tool/
	dart pub global activate -s path .