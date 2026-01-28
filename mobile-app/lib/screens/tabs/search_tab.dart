import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/storage/token_storage.dart';
import '../../core/services/matching_service.dart';
import '../../core/services/joins_service.dart';

class SearchTab extends StatefulWidget {
  const SearchTab({super.key});

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final _campusCtrl = TextEditingController(text: "UDLA Park");
  final _sectorCtrl = TextEditingController(text: "Inca");

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  bool _loading = false;
  String? _error;
  List<dynamic> _results = [];

  @override
  void dispose() {
    _campusCtrl.dispose();
    _sectorCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  DateTime _buildLocalDateTime() {
    final date = _selectedDate ?? DateTime.now();
    final time = _selectedTime ?? TimeOfDay.now();
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _search() async {
    setState(() {
      _loading = true;
      _error = null;
      _results = [];
    });

    try {
      final token = await TokenStorage.getToken();
      if (token == null) throw Exception("No token. Inicia sesión otra vez.");

      final localDt = _buildLocalDateTime();
      final utcDt = localDt.toUtc(); // backend trabaja con UTC

      final data = await MatchingService.findMatches(
        token: token,
        origin: _campusCtrl.text.trim(),
        destination: _sectorCtrl.text.trim(),
        departureTimeUtc: utcDt,
        windowMinutes: 60,
      );

      if (!mounted) return;
      setState(() => _results = data);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _joinRide(int rideId) async {
    try {
      final token = await TokenStorage.getToken();
      if (token == null) throw Exception("No token. Inicia sesión otra vez.");

      await JoinsService.joinRide(token: token, rideId: rideId);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Te uniste a la ruta")),
      );

      // refresca resultados para que veas cambios si tu matching devuelve seats/status
      await _search();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateTxt = _selectedDate == null
        ? "Elegir día"
        : DateFormat("yyyy-MM-dd").format(_selectedDate!);
    final timeTxt = _selectedTime == null
        ? "Elegir hora"
        : _selectedTime!.format(context);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _campusCtrl,
            decoration: const InputDecoration(labelText: "Campus (origen)"),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _sectorCtrl,
            decoration: const InputDecoration(labelText: "Sector (destino)"),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _pickDate,
                  child: Text(dateTxt),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: _pickTime,
                  child: Text(timeTxt),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _search,
              child: Text(_loading ? "Buscando..." : "Buscar rutas"),
            ),
          ),

          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],

          const SizedBox(height: 12),
          Expanded(
            child: _results.isEmpty
                ? const Center(child: Text("Sin resultados"))
                : ListView.builder(
                    itemCount: _results.length,
                    itemBuilder: (_, i) {
                      final r = _results[i] as Map<String, dynamic>;
                      final rideId = (r["ride_id"] ?? r["id"] ?? 0) as int;

                      return Card(
                        child: ListTile(
                          title: Text("Ride #$rideId"),
                          subtitle: Text(
                            "Salida: ${r["departure_time"] ?? r["departure_time_utc"] ?? "-"}\n"
                            "Precio: ${r["price"] ?? "-"} | Status: ${r["status"] ?? "-"}",
                          ),
                          trailing: ElevatedButton(
                            onPressed: () => _joinRide(rideId),
                            child: const Text("Unirme"),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
