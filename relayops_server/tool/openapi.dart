// Writes web/docs/openapi.json, the description of the API that Swagger,
// Postman and our own page at /docs read. Run it after changing an endpoint or
// a model:
//
//   dart run tool/openapi.dart
//
// It reads what Serverpod generated and the models, so there is nothing to
// keep up to date by hand. A test fails when the file is old.
import 'dart:convert';
import 'dart:io';

const openApiFile = 'web/docs/openapi.json';

void main() {
  File(openApiFile).writeAsStringSync(buildOpenApi());
  stdout.writeln('Wrote $openApiFile');
}

/// The document as text. Run from the server package.
String buildOpenApi() {
  final client = File(
    '../relayops_client/lib/src/protocol/client.dart',
  ).readAsStringSync().replaceAll('\r\n', '\n');
  final models = _readModels(Directory('lib/src/models'));
  final open = _withoutLogin(Directory('lib/src'));

  final paths = <String, Object>{};
  final tags = <Object>[];
  final streams = <Object>[];
  final used = <String>{'RelayException'};

  for (final endpoint in _readEndpoints(client)) {
    tags.add({
      'name': endpoint.name,
      'description': _endpointText[endpoint.name] ?? endpoint.text,
    });
    for (final method in endpoint.methods) {
      final path = '/${endpoint.name}/${method.name}';
      final parameters = <String, Object>{
        for (final p in method.parameters) p.name: _schema(p.type, used),
      };
      final required = [
        for (final p in method.parameters)
          if (!p.type.endsWith('?')) p.name,
      ];
      final body = {
        'type': 'object',
        if (required.isNotEmpty) 'required': required,
        'properties': parameters,
      };
      if (method.isStream) {
        streams.add({
          'name': path,
          'description': method.text,
          'parameters': body,
          'event': _schema(method.returns, used),
        });
        continue;
      }
      final login = !open.contains(endpoint.name);
      paths[path] = {
        'post': {
          'tags': [endpoint.name],
          'operationId': '${endpoint.name}_${method.name}',
          'summary': _firstSentence(method.text),
          'description': method.text,
          if (!login) 'security': <Object>[],
          'requestBody': {
            'required': true,
            'content': {
              'application/json': {'schema': body},
            },
          },
          'responses': {
            '200': {
              'description': method.returns == 'void'
                  ? 'Done. There is nothing to return.'
                  : method.returns.endsWith('?')
                  ? 'The result, or null.'
                  : 'The result.',
              if (method.returns != 'void')
                'content': {
                  'application/json': {'schema': _schema(method.returns, used)},
                },
            },
            '400': {r'$ref': '#/components/responses/Refused'},
            if (login) '401': {r'$ref': '#/components/responses/SignedOut'},
          },
        },
      };
    }
  }

  // Models that others mention are needed too.
  final schemas = <String, Object>{};
  while (used.any((name) => !schemas.containsKey(name))) {
    final name = used.firstWhere((name) => !schemas.containsKey(name));
    final model = models[name] ?? (throw StateError('Unknown type $name'));
    schemas[name] = _modelSchema(model, used);
  }

  final document = {
    'openapi': '3.0.3',
    'info': {
      'title': 'RelayOps API',
      'version': '1.0.0',
      'description': _intro,
    },
    'servers': [
      {
        'url': 'https://relayops.api.serverpod.space',
        'description': 'Serverpod Cloud',
      },
      {'url': 'http://localhost:8080', 'description': 'Local development'},
    ],
    'security': [
      {'login': <Object>[]},
    ],
    'tags': tags,
    'paths': paths,
    'components': {
      'securitySchemes': {
        'login': {
          'type': 'http',
          'scheme': 'bearer',
          'bearerFormat': 'JWT',
          'description': 'The `token` returned by `/emailIdp/login`.',
        },
      },
      'responses': {
        'Refused': {
          'description':
              'A wrong or missing parameter (plain text), or a rule of the app '
              'that says no, with a message that is safe to show.',
          'content': {
            'application/json': {
              'schema': {
                'type': 'object',
                'properties': {
                  'className': {
                    'type': 'string',
                    'description': 'Which kind of error it is.',
                    'example': 'RelayException',
                  },
                  'data': {r'$ref': '#/components/schemas/RelayException'},
                },
              },
            },
          },
        },
        'SignedOut': {
          'description': 'No valid token was sent. The answer has no text.',
        },
      },
      'schemas': {
        for (final name in schemas.keys.toList()..sort()) name: schemas[name],
      },
    },
    // OpenAPI has no way to describe a live connection.
    'x-streams': streams,
  };
  return '${const JsonEncoder.withIndent('  ').convert(document)}\n';
}

const _intro =
    'Report a problem, have it assigned to the right responder, and follow it '
    'until the work is verified.\n\n'
    'Every method is a `POST` to `/endpoint/method` with its parameters as a '
    'JSON object. Optional parameters can be left out, and fields without a '
    'value are left out of the answers.\n\n'
    'Sign in with `/emailIdp/login` and send the `token` as '
    '`Authorization: Bearer <token>`. What a caller sees and may do depends on '
    'their role in the workspace: admin, responder or reporter.';

/// Serverpod's own endpoints explain themselves to Dart developers.
const _endpointText = {
  'emailIdp': 'Signing in with email, new accounts and forgotten passwords.',
  'jwtRefresh': 'A new token when the old one has expired.',
};

const _methodText = {
  'hasAccount': 'Whether the caller signs in with an email and password.',
};

class _Endpoint {
  _Endpoint(this.name, this.text, this.methods);
  final String name;
  final String text;
  final List<_Method> methods;
}

class _Method {
  _Method(this.name, this.text, this.returns, this.parameters, this.isStream);
  final String name;
  final String text;
  final String returns;
  final List<_Field> parameters;
  final bool isStream;
}

class _Field {
  _Field(this.name, this.type, [this.text = '']);
  final String name;
  final String type;
  final String text;
}

class _Model {
  _Model(this.text);
  String text;
  final fields = <_Field>[];
  final values = <String>[];
}

/// Reads the client Serverpod generates: it has every method with its
/// description, parameters and result.
List<_Endpoint> _readEndpoints(String client) {
  // Generated code prefixes types from other files, as in `_iu7lm516.Incident`.
  final source = client.replaceAll(RegExp(r'\b_i[a-z0-9]{2,8}\.'), '');
  final classes = RegExp(
    r'((?:^///[^\n]*\n)*)^class (Endpoint\w+) extends [\s\S]*?^}',
    multiLine: true,
  );
  final methods = RegExp(
    r'((?:^  ///[^\n]*\n)*)(?:^  @override\n)?'
    r'^  (Future|Stream)<([^;{]*?)>\s+(\w+)\(([^)]*)\)\s*=>',
    multiLine: true,
  );
  return [
    for (final found in classes.allMatches(source))
      _Endpoint(
        RegExp(r"get name => '(\w+)'").firstMatch(found[0]!)![1]!,
        _text(found[1]!),
        [
          for (final m in methods.allMatches(found[0]!))
            _Method(
              m[4]!,
              _methodText[m[4]!] ?? _text(m[1]!),
              m[3]!,
              [
                for (final part in m[5]!.split(','))
                  if (part.replaceAll(RegExp(r'[{}]|required '), '').trim()
                      case final field when field.isNotEmpty)
                    _Field(
                      field.substring(field.lastIndexOf(' ') + 1),
                      field.substring(0, field.lastIndexOf(' ')),
                    ),
              ],
              m[2] == 'Stream',
            ),
        ],
      ),
  ];
}

/// The endpoints anyone may call. The others say `requireLogin => true`.
Set<String> _withoutLogin(Directory source) {
  final open = <String>{};
  for (final file in source.listSync(recursive: true).whereType<File>()) {
    if (!file.path.endsWith('_endpoint.dart')) continue;
    final text = file.readAsStringSync();
    final name = RegExp(r'class (\w+)Endpoint extends').firstMatch(text)?[1];
    if (name == null || text.contains('get requireLogin => true')) continue;
    open.add(name[0].toLowerCase() + name.substring(1));
  }
  return open;
}

/// Reads the `.spy.yaml` models, and adds the one type from Serverpod's
/// sign-in that our methods return.
Map<String, _Model> _readModels(Directory folder) {
  final models = <String, _Model>{
    'AuthSuccess': _Model('A signed-in session.')
      ..fields.addAll([
        _Field('authStrategy', 'String'),
        _Field('token', 'String', 'Send it as `Authorization: Bearer`.'),
        _Field('tokenExpiresAt', 'DateTime?'),
        _Field(
          'refreshToken',
          'String?',
          'Gets a new token from `/jwtRefresh/refreshAccessToken`.',
        ),
        _Field('authUserId', 'UuidValue'),
        _Field('scopeNames', 'List<String>'),
      ]),
  };
  for (final file in folder.listSync().whereType<File>()) {
    var notes = <String>[];
    var section = '';
    _Model? model;
    for (final line in file.readAsLinesSync()) {
      final text = line.trim();
      if (text.startsWith('###')) {
        notes.add(text.substring(3).trim());
        continue;
      }
      if (!line.startsWith(' ') && text.endsWith(':')) {
        section = text;
      } else if (RegExp(r'^(class|enum|exception): (\w+)').firstMatch(line)
          case final found?) {
        model = models[found[2]!] = _Model(_clean(notes.join(' ')));
      } else if (text.startsWith('table:')) {
        model!.fields.add(_Field('id', 'int?'));
      } else if (section == 'fields:' && line.startsWith('  ')) {
        final found = RegExp(r'^  (\w+): ([\w<>?]+)').firstMatch(line)!;
        if (!line.contains('serverOnly')) {
          model!.fields.add(
            _Field(found[1]!, found[2]!, _clean(notes.join(' '))),
          );
        }
      } else if (section == 'values:' && text.startsWith('- ')) {
        model!.values.add(text.substring(2));
      }
      notes = [];
    }
  }
  return models;
}

Map<String, Object> _modelSchema(_Model model, Set<String> used) {
  if (model.values.isNotEmpty) {
    return {
      'type': 'string',
      if (model.text.isNotEmpty) 'description': model.text,
      'enum': model.values,
    };
  }
  return {
    'type': 'object',
    if (model.text.isNotEmpty) 'description': model.text,
    'required': [
      for (final field in model.fields)
        if (!field.type.endsWith('?')) field.name,
    ],
    'properties': {
      for (final field in model.fields)
        field.name: _described(_schema(field.type, used), field.text),
    },
  };
}

/// A reference may not have a description next to it, only around it.
Map<String, Object> _described(Map<String, Object> schema, String text) =>
    text.isEmpty
    ? schema
    : schema.containsKey(r'$ref')
    ? {
        'allOf': [schema],
        'description': text,
      }
    : {...schema, 'description': text};

Map<String, Object> _schema(String type, Set<String> used) {
  final name = type.replaceAll('?', '');
  if (name.startsWith('List<')) {
    return {
      'type': 'array',
      'items': _schema(name.substring(5, name.length - 1), used),
    };
  }
  switch (name) {
    case 'String':
      return {'type': 'string'};
    case 'int':
      return {'type': 'integer', 'format': 'int64'};
    case 'double':
      return {'type': 'number', 'format': 'double'};
    case 'bool':
      return {'type': 'boolean'};
    case 'DateTime':
      return {'type': 'string', 'format': 'date-time'};
    case 'UuidValue':
      return {'type': 'string', 'format': 'uuid'};
    case 'ByteData':
      return {
        'type': 'string',
        'description': "The bytes, as `decode('<base64>', 'base64')`.",
      };
  }
  used.add(name);
  return {r'$ref': '#/components/schemas/$name'};
}

/// A Dart comment as Markdown.
String _text(String comment) => _clean(
  comment
      .split('\n')
      .map((line) => line.trim().replaceFirst(RegExp('^/// ?'), ''))
      .where((line) => !line.startsWith('{@'))
      .join('\n')
      .trim(),
);

/// `[name]` links to code in Dart, and shows as `name` here.
String _clean(String text) => text.replaceAllMapped(
  RegExp(r'\[([\w.]+)\]'),
  (found) => '`${found[1]}`',
);

String _firstSentence(String text) {
  final line = text.split('\n\n').first.replaceAll('\n', ' ');
  final end = line.indexOf('. ');
  return (end < 0 ? line : line.substring(0, end)).replaceFirst(
    RegExp(r'\.$'),
    '',
  );
}
