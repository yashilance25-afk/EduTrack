import 'package:material_ui/material_ui.dart';
import '../../data/services/api_service.dart';

/// Test-only screen that talks to test_server/server.js (NOT Firestore).
class ApiLabScreen extends StatefulWidget {
  const ApiLabScreen({super.key});
  @override
  State<ApiLabScreen> createState() => _ApiLabScreenState();
}

class _ApiLabScreenState extends State<ApiLabScreen> {
  final _api = ApiService();
  String _out = 'Start the test server (see README), then tap a button.';
  bool _busy = false;

  Future<void> _run(Future<ApiResult> Function() call) async {
    if (_busy) return;
    setState(() { _busy = true; _out = 'Requesting...'; });
    try {
      final r = await call();
      _out = 'HTTP ${r.statusCode}: ${r.message}';
    } on ApiException catch (e) {
      _out = 'Error ${e.statusCode ?? '-'}: ${e.message}';
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('API test lab')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            FilledButton(onPressed: () => _run(() => _api.get('/health')), child: const Text('GET /health  (200)')),
            const SizedBox(height: 8),
            FilledButton(onPressed: () => _run(() => _api.post('/items', data: {})), child: const Text('POST /items invalid  (400)')),
            const SizedBox(height: 8),
            FilledButton(onPressed: () => _run(() => _api.get('/fail')), child: const Text('GET /fail  (500)')),
            const SizedBox(height: 8),
            FilledButton(
                onPressed: () => _run(() => _api.post('/continue',
                    data: {'title': 'x'}, headers: {'Expect': '100-continue'})),
                child: const Text('POST /continue  (100 then 200)')),
            const SizedBox(height: 24),
            Text(_out, style: Theme.of(context).textTheme.titleMedium),
          ]),
        ),
      );
}
