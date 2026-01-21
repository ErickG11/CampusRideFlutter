import 'package:flutter/material.dart';
import '../../core/storage/token_storage.dart';
import 'matching_api.dart';

class MatchingPage extends StatefulWidget {
  const MatchingPage({super.key});

  @override
  State<MatchingPage> createState() => _MatchingPageState();
}

class _MatchingPageState extends State<MatchingPage> {
  final _api = MatchingApi();

  final _originCtrl = TextEditingController(text: "UDLA Park");
  final _destCtrl = TextEditingController(text: "Inca");
  final _windowCtrl = TextEditingController(text: "60");

  bool _loading = false;
  String? _error;
  List<dynamic> _results = [];

  @override
  void dispose() {
    _originCtrl.dispose();
    _destCtrl.dispose();
    _windowCtrl.dispose();
    super.dispose();
  }

  String _nowIso() {
    // ISO sin timezone raro, matching lo convierte
    return DateTime.now().toUtc().toIso8601String();
  }

  Future<void> _search() async {
    setState(() {
      _loading = true;
      _error = null;
      _results = [];
    });

    try {
      final token = await TokenStorage.getToken();
      if (token == null || token.isEmpty) {
        throw Exception("No hay token. Haz login otra vez.");
      }

      final res = await _api.findMatches(
        token: token,
        origin: _originCtrl.text.trim(),
        destination: _destCtrl.text.trim(),
        departureTimeIso: _nowIso(),
        windowMinutes: int.tryParse(_windowCtrl.text.trim()) ?? 60,
      );

      setState(() => _results = res);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Matching")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _originCtrl,
              decoration: const InputDecoration(labelText: "Origin (campus)"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _destCtrl,
              decoration: const InputDecoration(labelText: "Destination (sector)"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _windowCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Window minutes"),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _search,
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text("Buscar matches"),
            ),
            const SizedBox(height: 16),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            Expanded(
              child: _results.isEmpty
                  ? const Center(child: Text("Sin resultados"))
                  : ListView.builder(
                      itemCount: _results.length,
                      itemBuilder: (_, i) {
                        final r = _results[i];
                        return Card(
                          child: ListTile(
                            title: Text("Ride: ${r["ride_id"] ?? r["id"] ?? "?"}"),
                            subtitle: Text(
                              "Driver: ${r["driver_id"] ?? "?"}\n"
                              "Time: ${r["departure_time"] ?? r["departure_time_utc"] ?? "?"}\n"
                              "Price: ${r["price"] ?? "?"}",
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
