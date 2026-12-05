import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('vercel.json configures security headers and SPA rewrite', () {
    final file = File('vercel.json');
    expect(file.existsSync(), isTrue);

    final config = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final headersList = config['headers'] as List<dynamic>;
    expect(headersList, isNotEmpty);

    final rootRule = headersList.first as Map<String, dynamic>;
    expect(rootRule['source'], '/(.*)');

    final headers = <String, String>{};
    for (final entry in rootRule['headers'] as List<dynamic>) {
      final map = entry as Map<String, dynamic>;
      headers[map['key'] as String] = map['value'] as String;
    }

    expect(headers['X-Content-Type-Options'], 'nosniff');
    expect(headers['Referrer-Policy'], 'strict-origin-when-cross-origin');
    expect(headers['X-Frame-Options'], 'DENY');

    final csp =
        headers['Content-Security-Policy-Report-Only'] ??
        headers['Content-Security-Policy'];
    expect(csp, isNotNull);
    expect(csp, contains("frame-ancestors 'none'"));
    expect(csp, contains("default-src 'self'"));
    expect(csp, contains('https://tgpdexoitemmpruepgyt.supabase.co'));

    final rewrites = config['rewrites'] as List<dynamic>;
    expect(rewrites, isNotEmpty);
    final spaRewrite = rewrites.first as Map<String, dynamic>;
    expect(spaRewrite['source'], '/(.*)');
    expect(spaRewrite['destination'], '/index.html');
  });
}
