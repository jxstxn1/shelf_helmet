import 'package:shelf/shelf.dart';
import 'package:shelf_helmet/shelf_helmet.dart';
import 'package:test/test.dart';

import '../utils/test_utils.dart';

void main() {
  test(
      "Should add the 'Strict-Transport-Security:max-age=31536000; includeSubDomains' Header",
      () async {
    final handler =
        const Pipeline().addMiddleware(strictTransportSecurity()).addHandler(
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
        'strict-transport-security',
        'max-age=31536000; includeSubDomains',
      ),
    );
    expect(response.headers, containsPair('content-type', 'application/json'));
  });

  test(
      "Should add the 'Strict-Transport-Security:max-age=15552000; includeSubDomains' Header",
      () async {
    final handler = const Pipeline()
        .addMiddleware(
          strictTransportSecurity(
            options: const StrictTransportSecurityOptions(
              maxAge: Duration(
                days: 180,
              ),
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
        'strict-transport-security',
        'max-age=15552000; includeSubDomains',
      ),
    );
    expect(response.headers, containsPair('content-type', 'application/json'));
  });

  test("Should add the 'Strict-Transport-Security:max-age=31536000' Header",
      () async {
    final handler = const Pipeline()
        .addMiddleware(
          strictTransportSecurity(
            options: const StrictTransportSecurityOptions(
              includeSubDomains: false,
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
      containsPair('strict-transport-security', 'max-age=31536000'),
    );
    expect(response.headers, containsPair('content-type', 'application/json'));
  });
  test(
      "Should add the 'Strict-Transport-Security:max-age=31536000; includeSubDomains; preload' Header",
      () async {
    final handler = const Pipeline()
        .addMiddleware(
          strictTransportSecurity(
            options: const StrictTransportSecurityOptions(preload: true),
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
        'strict-transport-security',
        'max-age=31536000; includeSubDomains; preload',
      ),
    );
    expect(response.headers, containsPair('content-type', 'application/json'));
  });

  test(
      "Should add the 'Strict-Transport-Security:max-age=0; includeSubDomains' Header",
      () async {
    final handler = const Pipeline()
        .addMiddleware(
          strictTransportSecurity(
            options: const StrictTransportSecurityOptions(
              maxAge: Duration.zero,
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
        'strict-transport-security',
        'max-age=0; includeSubDomains',
      ),
    );
  });

  test('Should allow maxAge up to 36500 days (~100 years)', () async {
    final handler = const Pipeline()
        .addMiddleware(
          strictTransportSecurity(
            options: const StrictTransportSecurityOptions(
              maxAge: StrictTransportSecurityOptions.maxMaxAge,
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
        'strict-transport-security',
        'max-age=3153600000; includeSubDomains',
      ),
    );
  });

  test('Should throw when maxAge is negative', () {
    expect(
      () => strictTransportSecurity(
        options: const StrictTransportSecurityOptions(
          maxAge: Duration(seconds: -1),
        ),
      ),
      throwsA(
        isA<ArgumentError>().having(
          (e) => e.message,
          'message',
          'Strict-Transport-Security: -1 is not a valid value for maxAge. Choose a duration between 0 and 3153600000 seconds.',
        ),
      ),
    );
  });

  test('Should throw when maxAge exceeds 36500 days', () {
    expect(
      () => strictTransportSecurity(
        options: const StrictTransportSecurityOptions(
          maxAge: Duration(days: 36500, seconds: 1),
        ),
      ),
      throwsA(
        isA<ArgumentError>().having(
          (e) => e.message,
          'message',
          'Strict-Transport-Security: 3153600001 is not a valid value for maxAge. Choose a duration between 0 and 3153600000 seconds.',
        ),
      ),
    );
  });
}
