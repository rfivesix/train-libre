import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/services/ai_service.dart';

class _InMemorySecureStorage extends FlutterSecureStorage {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _values[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _values.remove(key);
      return;
    }
    _values[key] = value;
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _values.remove(key);
  }
}

http.Response _geminiMealOkResponse() {
  return http.Response(
    jsonEncode({
      'candidates': [
        {
          'content': {
            'parts': [
              {
                'text': jsonEncode({
                  'mealContext': {
                    'dishType': 'Apfel',
                    'expectedKcalRange': [50, 80],
                    'expectedMacroProfile': {
                      'proteinPercent': [0, 5],
                      'carbsPercent': [90, 100],
                      'fatPercent': [0, 5],
                    },
                    'cookingMethod': 'raw',
                    'contextNotes': '',
                  },
                  'items': [
                    {
                      'name': 'Apfel',
                      'catalogSearchTerm': null,
                      'packagedProductEvidence': null,
                      'servedGrams': 120,
                      'estimatedGrams': 120,
                      'isFluid': false,
                      'confidence': 0.95,
                      'stateHint': 'raw',
                      'searchTerms': ['Apfel'],
                      'matchedBarcode': null,
                    },
                  ],
                }),
              },
            ],
          },
        },
      ],
      'usageMetadata': {'promptTokenCount': 100, 'totalTokenCount': 150},
    }),
    200,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Provider defaults and capabilities', () {
    test('Gemini defaults to gemini-flash-latest', () {
      final meta = AiService.instance.getProviderMetadata(AiProvider.gemini);
      expect(meta.defaultModel, 'gemini-flash-latest');
      expect(meta.emergencyFallbackModels.first, 'gemini-flash-latest');
      expect(meta.supportsVision, isTrue);
    });

    test('DeepSeek defaults to deepseek-chat and marks vision unsupported', () {
      final meta = AiService.instance.getProviderMetadata(AiProvider.deepseek);
      expect(meta.defaultModel, 'deepseek-chat');
      expect(meta.emergencyFallbackModels, ['deepseek-chat', 'deepseek-reasoner']);
      expect(meta.supportsVision, isFalse);
    });
  });

  group('Gemini reliability and error classification', () {
    test('retries transient 503 responses and sends API key via header + thinkingBudget 0 for flash-latest', () async {
      var calls = 0;
      Uri? capturedUri;
      Map<String, String>? capturedHeaders;
      Map<String, dynamic>? capturedBody;

      final service = AiService.forTesting(
        secureStorage: _InMemorySecureStorage(),
        retryDelay: (_) async {},
        httpPost: (uri, {headers, body}) async {
          calls++;
          capturedUri = uri;
          capturedHeaders = headers;
          capturedBody = jsonDecode(body as String) as Map<String, dynamic>;
          if (calls < 3) {
            return http.Response(
              jsonEncode({
                'error': {'message': 'The model is overloaded. Please try again later.'},
              }),
              503,
            );
          }
          return _geminiMealOkResponse();
        },
      );
      await service.setSelectedProvider(AiProvider.gemini);
      await service.setApiKey(AiProvider.gemini, 'AIza-secret');
      await service.setSelectedModel(AiProvider.gemini, 'gemini-flash-latest');

      final result = await service.analyzeText('120g Apfel');
      expect(result.items.single.name, 'Apfel');
      expect(calls, 3);
      expect(capturedUri.toString(), isNot(contains('AIza-secret')));
      expect(capturedHeaders?['x-goog-api-key'], 'AIza-secret');
      final genConfig =
          capturedBody?['generationConfig'] as Map<String, dynamic>;
      expect(genConfig['thinkingConfig'], {'thinkingBudget': 0});
    });

    test('caps thinkingBudget to 1024 on gemini-2.5-pro', () async {
      Map<String, dynamic>? capturedBody;
      final service = AiService.forTesting(
        secureStorage: _InMemorySecureStorage(),
        retryDelay: (_) async {},
        httpPost: (uri, {headers, body}) async {
          capturedBody = jsonDecode(body as String) as Map<String, dynamic>;
          return _geminiMealOkResponse();
        },
      );
      await service.setSelectedProvider(AiProvider.gemini);
      await service.setApiKey(AiProvider.gemini, 'AIza-secret');
      await service.setSelectedModel(AiProvider.gemini, 'gemini-2.5-pro');

      await service.analyzeText('120g Apfel');
      final genConfig =
          capturedBody?['generationConfig'] as Map<String, dynamic>;
      expect(genConfig['thinkingConfig'], {'thinkingBudget': 1024});
    });

    test('throws AiServerOverloadedException after exhausting 503 retries', () async {
      var calls = 0;
      final service = AiService.forTesting(
        secureStorage: _InMemorySecureStorage(),
        retryDelay: (_) async {},
        httpPost: (uri, {headers, body}) async {
          calls++;
          return http.Response(
            jsonEncode({'error': {'message': 'Overloaded'}}),
            503,
          );
        },
      );
      await service.setSelectedProvider(AiProvider.gemini);
      await service.setApiKey(AiProvider.gemini, 'AIza-secret');

      await expectLater(
        () => service.analyzeText('120g Apfel'),
        throwsA(
          isA<AiServerOverloadedException>().having(
            aiServiceErrorCode,
            'error_code',
            'server_overloaded',
          ),
        ),
      );
      expect(calls, 3);
    });

    test('maps Gemini HTTP 400 API_KEY_INVALID to AiAuthException', () async {
      final service = AiService.forTesting(
        secureStorage: _InMemorySecureStorage(),
        retryDelay: (_) async {},
        httpPost: (uri, {headers, body}) async => http.Response(
          jsonEncode({
            'error': {
              'code': 400,
              'message': 'API key not valid. Please pass a valid API key.',
              'status': 'INVALID_ARGUMENT',
            },
          }),
          400,
        ),
      );
      await service.setSelectedProvider(AiProvider.gemini);
      await service.setApiKey(AiProvider.gemini, 'bad-key');

      await expectLater(
        () => service.analyzeText('120g Apfel'),
        throwsA(
          isA<AiAuthException>().having(
            aiServiceErrorCode,
            'error_code',
            'auth',
          ),
        ),
      );
    });

    test('falls back without responseJsonSchema when Gemini rejects additionalProperties', () async {
      final sentConfigs = <Map<String, dynamic>>[];
      final service = AiService.forTesting(
        secureStorage: _InMemorySecureStorage(),
        retryDelay: (_) async {},
        httpPost: (uri, {headers, body}) async {
          final payload = jsonDecode(body as String) as Map<String, dynamic>;
          final genConfig =
              payload['generationConfig'] as Map<String, dynamic>;
          sentConfigs.add(Map<String, dynamic>.from(genConfig));
          if (genConfig.containsKey('responseJsonSchema')) {
            return http.Response(
              jsonEncode({
                'error': {
                  'message':
                      'Invalid JSON payload received. Unknown name "additionalProperties"',
                },
              }),
              400,
            );
          }
          return _geminiMealOkResponse();
        },
      );
      await service.setSelectedProvider(AiProvider.gemini);
      await service.setApiKey(AiProvider.gemini, 'AIza-secret');
      await service.setSelectedModel(AiProvider.gemini, 'gemini-2.5-flash');

      final result = await service.analyzeText('120g Apfel');
      expect(result.items.single.name, 'Apfel');
      expect(sentConfigs.length, 2);
      expect(sentConfigs.first.containsKey('responseJsonSchema'), isTrue);
      expect(sentConfigs.last.containsKey('responseJsonSchema'), isFalse);
    });
  });

  group('OpenAI and DeepSeek error classification', () {
    test('maps OpenAI TimeoutException to AiTimeoutException instead of network', () async {
      final service = AiService.forTesting(
        secureStorage: _InMemorySecureStorage(),
        retryDelay: (_) async {},
        httpPost: (uri, {headers, body}) =>
            Future<http.Response>.delayed(const Duration(seconds: 5), () {
              return http.Response('{}', 200);
            }),
      );
      await service.setSelectedProvider(AiProvider.openai);
      await service.setApiKey(AiProvider.openai, 'sk-test');
      await service.setAiTimeoutSeconds(1);

      await expectLater(
        () => service.analyzeText('120g Apfel'),
        throwsA(
          isA<AiTimeoutException>().having(
            aiServiceErrorCode,
            'error_code',
            'timeout',
          ),
        ),
      );
    });

    test('rejects DeepSeek image analysis with AiUnsupportedFeatureException before HTTP call', () async {
      var httpCalls = 0;
      final tempFile = File(
        '${Directory.systemTemp.path}/deepseek_test_meal_${DateTime.now().microsecondsSinceEpoch}.jpg',
      );
      await tempFile.writeAsBytes(const [0xFF, 0xD8, 0xFF, 0xD9]);
      addTearDown(() async {
        if (await tempFile.exists()) await tempFile.delete();
      });

      final service = AiService.forTesting(
        secureStorage: _InMemorySecureStorage(),
        retryDelay: (_) async {},
        httpPost: (uri, {headers, body}) async {
          httpCalls++;
          return http.Response('{}', 200);
        },
      );
      await service.setSelectedProvider(AiProvider.deepseek);
      await service.setApiKey(AiProvider.deepseek, 'sk-deepseek');

      await expectLater(
        () => service.analyzeImages([tempFile]),
        throwsA(
          isA<AiUnsupportedFeatureException>().having(
            aiServiceErrorCode,
            'error_code',
            'unsupported',
          ),
        ),
      );
      expect(httpCalls, 0);
    });
  });
}
