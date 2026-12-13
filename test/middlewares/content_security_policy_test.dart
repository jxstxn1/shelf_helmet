import 'package:shelf/shelf.dart';
import 'package:shelf_helmet/shelf_helmet.dart';
import 'package:test/test.dart';

import '../utils/test_utils.dart';

void main() {
  group('Extension Tests: ', () {
    group('Dashify: ', () {
      test('should dashify a string', () {
        expect('helloWorld'.dashify(), 'hello-world');
      });

      test('should dashify a string with multiple uppercase letters', () {
        expect('helloWorldAndMore'.dashify(), 'hello-world-and-more');
      });

      test('should do nothing if the string is already dashified', () {
        expect('hello-world'.dashify(), 'hello-world');
      });
    });

    group('isDirectiveValueInvalid: ', () {
      test('should return true if the string contains a semicolon', () {
        expect('hello;world'.isDirectiveValueInvalid(), true);
      });

      test('should return true if the string contains a comma', () {
        expect('hello,world'.isDirectiveValueInvalid(), true);
      });

      test(
          'should return false if the string contains neither a semicolon nor a comma',
          () {
        expect('hello world'.isDirectiveValueInvalid(), false);
      });
    });

    group('shouldBeQuoted: ', () {
      test('should return true for keywords that should be quoted', () {
        for (final keyword in [
          'none',
          'self',
          'strict-dynamic',
          'report-sample',
          'inline-speculation-rules',
          'unsafe-inline',
          'unsafe-eval',
          'unsafe-hashes',
          'wasm-unsafe-eval',
        ]) {
          expect(keyword.shouldBeQuoted(), true, reason: keyword);
        }
      });

      test('should return true for unquoted nonce and hash prefixes', () {
        for (final value in [
          'nonce-abc123',
          'sha256-abc123',
          'sha384-abc123',
          'sha512-abc123',
        ]) {
          expect(value.shouldBeQuoted(), true, reason: value);
        }
      });

      test('should return false for already quoted or valid host values', () {
        for (final value in [
          "'self'",
          "'none'",
          "'nonce-abc123'",
          "'sha256-abc123'",
          'https:',
          'example.com',
        ]) {
          expect(value.shouldBeQuoted(), false, reason: value);
        }
      });
    });

    group('isDirectiveNameInvalid: ', () {
      test('should return false if the string is a valid directive name', () {
        expect('hello-world'.isDirectiveNameInvalid(), false);
        expect('helloWorld'.isDirectiveNameInvalid(), false);
        expect('a'.isDirectiveNameInvalid(), false);
      });

      test('should return true if the string is an invalid directive name', () {
        expect(''.isDirectiveNameInvalid(), true);
        expect('helloWorld '.isDirectiveNameInvalid(), true);
        expect('-hello'.isDirectiveNameInvalid(), true);
        expect('hello-'.isDirectiveNameInvalid(), true);
        expect('Hello'.isDirectiveNameInvalid(), true);
        expect('1hello'.isDirectiveNameInvalid(), true);
      });
    });
  });

  group('ContentSecurityPolicyOptions: ', () {
    test(
        'Should create a ContentSecurityPolicyOptions Object by using the .useDefaults constructor',
        () {
      // ignore: prefer_const_constructors
      final options = ContentSecurityPolicyOptions.useDefaults();
      expect(options.useDefaults, true);
      expect(options.reportOnly, false);
      expect(options.directives, {});
      expect(options.dangerouslyDisableDefaultSrc, false);
    });
    test(
        'Should create a ContentSecurityPolicyOptions Object by using the .dangerouslyDisableDefaultSrc constructor',
        () {
      // ignore: prefer_const_constructors
      final options = ContentSecurityPolicyOptions
          .dangerouslyDisableDefaultSrc(); // ignore: prefer_const_constructors
      expect(options.useDefaults, true);
      expect(options.reportOnly, false);
      expect(options.directives, {});
      expect(options.dangerouslyDisableDefaultSrc, true);
    });
    test('getDefaultDirectives returns a deep copy', () {
      final first = ContentSecurityPolicyOptions.getDefaultDirectives;
      first['default-src']!.add('https://example.com');
      first['custom-src'] = ["'none'"];

      final second = ContentSecurityPolicyOptions.getDefaultDirectives;
      expect(second['default-src'], ["'self'"]);
      expect(second.containsKey('custom-src'), false);
    });
  });
  group('Middleware Test: ', () {
    test(
      "Should add the 'Content-Security-Policy' Header with default params",
      () async {
        final handler =
            const Pipeline().addMiddleware(contentSecurityPolicy()).addHandler(
                  (req) => syncHandler(
                    req,
                    headers: {'content-type': 'application/json'},
                  ),
                );

        final response = await makeRequest(
          handler,
          uri: clientUri,
          method: 'GET',
        );

        expect(response.statusCode, 200);
        expect(
          response.headers,
          containsPair(
            'content-security-policy',
            "default-src 'self';base-uri 'self';font-src 'self' https: data:;form-action 'self';frame-ancestors 'self';img-src 'self' data:;object-src 'none';script-src 'self';script-src-attr 'none';style-src 'self' https: 'unsafe-inline';upgrade-insecure-requests",
          ),
        );
      },
    );
    test(
      "Should add the 'Content-Security-Policy-Report-Only' Header with default params",
      () async {
        final handler = const Pipeline()
            .addMiddleware(
              contentSecurityPolicy(
                options: const ContentSecurityPolicyOptions.useDefaults(
                  reportOnly: true,
                ),
              ),
            )
            .addHandler(
              (req) => syncHandler(
                req,
                headers: {'content-type': 'application/json'},
              ),
            );

        final response = await makeRequest(
          handler,
          uri: clientUri,
          method: 'GET',
        );

        expect(response.statusCode, 200);
        expect(
          response.headers,
          containsPair(
            'content-security-policy-report-only',
            "default-src 'self';base-uri 'self';font-src 'self' https: data:;form-action 'self';frame-ancestors 'self';img-src 'self' data:;object-src 'none';script-src 'self';script-src-attr 'none';style-src 'self' https: 'unsafe-inline';upgrade-insecure-requests",
          ),
        );
      },
    );
  });
  test(
    "Should add the 'Content-Security-Policy-Report-Only' Header with dangerously Disable DefaultSrc",
    () async {
      final handler = const Pipeline()
          .addMiddleware(
            contentSecurityPolicy(
              options: const ContentSecurityPolicyOptions
                  .dangerouslyDisableDefaultSrc(),
            ),
          )
          .addHandler(
            (req) => syncHandler(
              req,
              headers: {'content-type': 'application/json'},
            ),
          );

      final response = await makeRequest(
        handler,
        uri: clientUri,
        method: 'GET',
      );

      expect(response.statusCode, 200);
      expect(
        response.headers,
        containsPair(
          'content-security-policy',
          "base-uri 'self';font-src 'self' https: data:;form-action 'self';frame-ancestors 'self';img-src 'self' data:;object-src 'none';script-src 'self';script-src-attr 'none';style-src 'self' https: 'unsafe-inline';upgrade-insecure-requests",
        ),
      );
    },
  );
  //! TODO:
  test(
    "Should add ''style-src':[]' Header with dangerously Disable DefaultSrc",
    () async {
      final handler = const Pipeline()
          .addMiddleware(
            contentSecurityPolicy(
              options: const ContentSecurityPolicyOptions.useDefaults(
                directives: {'style-src': null},
              ),
            ),
          )
          .addHandler(
            (req) => syncHandler(
              req,
              headers: {'content-type': 'application/json'},
            ),
          );

      final response = await makeRequest(
        handler,
        uri: clientUri,
        method: 'GET',
      );

      expect(response.statusCode, 200);
      expect(
        response.headers,
        containsPair(
          'content-security-policy',
          "default-src 'self';base-uri 'self';font-src 'self' https: data:;form-action 'self';frame-ancestors 'self';img-src 'self' data:;object-src 'none';script-src 'self';script-src-attr 'none';upgrade-insecure-requests",
        ),
      );
    },
  );
  test(
    "Should throw: 'Content-Security-Policy has no directives. Either set some or disable the header' if no directives are provided",
    () {
      expect(
        () => contentSecurityPolicy(
          options:
              const ContentSecurityPolicyOptions.dangerouslyDisableDefaultSrc(
            useDefaults: false,
          ),
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            'Content-Security-Policy has no directives. Either set some or disable the header',
          ),
        ),
      );
    },
  );
  test(
    "Should throw: 'Content-Security-Policy received an invalid directive value for default-src: hello;,' throw if a , or a ; is added",
    () {
      expect(
        () => contentSecurityPolicy(
          options:
              const ContentSecurityPolicyOptions.dangerouslyDisableDefaultSrc(
            useDefaults: false,
            directives: {
              'default-src': ["'hello;,'"],
            },
          ),
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            "Content-Security-Policy received an invalid directive value for default-src: 'hello;,'",
          ),
        ),
      );
    },
  );
  test(
    'Should throw when a directive value should be quoted',
    () {
      expect(
        () => contentSecurityPolicy(
          options: const ContentSecurityPolicyOptions.useDefaults(
            directives: {
              'default-src': ['self'],
            },
          ),
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            'Content-Security-Policy received an invalid directive value for "default-src". "self" should be quoted',
          ),
        ),
      );
      expect(
        () => contentSecurityPolicy(
          options: const ContentSecurityPolicyOptions.useDefaults(
            directives: {
              'script-src': ['nonce-abc123'],
            },
          ),
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            'Content-Security-Policy received an invalid directive value for "script-src". "nonce-abc123" should be quoted',
          ),
        ),
      );
    },
  );
  test(
    "Should throw: 'Content-Security-Policy needs a default-src but it was set to `null`. If you really want to disable it, set it to `ContentSecurityPolicyOptions.dangerouslyDisableDefaultSrc`.' throw if default src was set to null",
    () {
      expect(
        () => contentSecurityPolicy(
          options:
              const ContentSecurityPolicyOptions.dangerouslyDisableDefaultSrc(
            useDefaults: false,
            directives: {'default-src': null},
          ),
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            'Content-Security-Policy needs a default-src but it was set to `null`. If you really want to disable it, set it to `ContentSecurityPolicyOptions.dangerouslyDisableDefaultSrc`.',
          ),
        ),
      );
    },
  );
  test(
    "Should throw: 'Content-Security-Policy needs a default-src but none was provided. If you really want to disable it, set it to `contentSecurityPolicy.dangerouslyDisableDefaultSrc`. throw if no default-src was provided without setting dangerouslyDisableDefaultSrc to true",
    () {
      expect(
        () => contentSecurityPolicy(
          options: const ContentSecurityPolicyOptions(
            useDefaults: false,
            reportOnly: false,
            dangerouslyDisableDefaultSrc: false,
            directives: {
              'base-uri': ["'self'"],
            },
          ),
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            'Content-Security-Policy needs a default-src but none was provided. If you really want to disable it, set it to `contentSecurityPolicy.dangerouslyDisableDefaultSrc`.',
          ),
        ),
      );
    },
  );
  test(
    "Should throw: 'Content-Security-Policy received two directives with the same name: 'base-uri'' if a directive is set twice",
    () {
      expect(
        () => contentSecurityPolicy(
          options: const ContentSecurityPolicyOptions(
            useDefaults: false,
            reportOnly: false,
            dangerouslyDisableDefaultSrc: false,
            directives: {
              'base-uri': ["'self'"],
              'baseUri': ["'self'"],
            },
          ),
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            'Content-Security-Policy received two directives with the same name: base-uri',
          ),
        ),
      );
    },
  );
  test(
    "Should throw: 'Content-Security-Policy received an invalid directive name: base-uri '",
    () {
      expect(
        () => contentSecurityPolicy(
          options: const ContentSecurityPolicyOptions(
            useDefaults: false,
            reportOnly: false,
            dangerouslyDisableDefaultSrc: false,
            directives: {
              'base-uri ': ["'self'"],
            },
          ),
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            'Content-Security-Policy received an invalid directive name: base-uri ',
          ),
        ),
      );
    },
  );
}
