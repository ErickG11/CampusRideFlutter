import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/services/rides_service.dart';
import '../../core/storage/token_storage.dart';

class SearchTab extends StatefulWidget {
  const SearchTab({super.key});

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final _campusCtrl = TextEditingController();
  final _sectorCtrl = TextEditingController();

  DateTime? _selectedDateTime;

  // window_minutes = tolerancia
  int _tolerance = 60;

  bool _loading = false;
  String? _msg;
  List<dynamic> _results = [];

  String _toIsoZ(DateTime dt) {
    return dt.toUtc().toIso8601String().replaceFirst(RegExp(r'\.\d+Z$'), 'Z');
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
      initialDate: now,
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (time == null) return;

    setState(() {
      _selectedDateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _search() async {
    setState(() {
      _loading = true;
      _msg = null;
      _results = [];
    });

    try {
      final token = await TokenStorage.getToken();
      if (token == null) throw Exception("No token. Vuelve a iniciar sesión.");

      final campus = _campusCtrl.text.trim();
      final sector = _sectorCtrl.text.trim();

      if (campus.isEmpty || sector.isEmpty) throw Exception("Completa campus y sector.");
      if (_selectedDateTime == null) throw Exception("Selecciona día y hora.");

      final isoZ = _toIsoZ(_selectedDateTime!);

      final list = await RidesService.searchRides(
        token: token,
        campusFrom: campus,
        sectorTo: sector,
        targetTimeUtcIsoZ: isoZ,
        windowMinutes: _tolerance,
      );

      setState(() {
        _results = list;
        _msg = list.isEmpty ? "Sin resultados" : "✅ ${list.length} rutas encontradas";
      });
    } catch (e) {
      setState(() => _msg = "❌ $e");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _campusCtrl.dispose();
    _sectorCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dtText = _selectedDateTime == null
        ? "Elegir día y hora"
        : DateFormat("yyyy-MM-dd HH:mm").format(_selectedDateTime!);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: ListView(
        children: [
          TextField(
            controller: _campusCtrl,
            decoration: const InputDecoration(labelText: "Campus de origen"),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _sectorCtrl,
            decoration: const InputDecoration(labelText: "Sector de destino"),
          ),
          const SizedBox(height: 12),

          OutlinedButton(
            onPressed: _loading ? null : _pickDateTime,
            child: Text(dtText),
          ),

          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            value: _tolerance,
            decoration: const InputDecoration(
              labelText: "Tolerancia (minutos)",
              helperText: "Ej: 60 = busca +/- 60 min alrededor de la hora",
            ),
            items: const [
              DropdownMenuItem(value: 15, child: Text("15")),
              DropdownMenuItem(value: 30, child: Text("30")),
              DropdownMenuItem(value: 60, child: Text("60")),
              DropdownMenuItem(value: 90, child: Text("90")),
              DropdownMenuItem(value: 120, child: Text("120")),
            ],
            onChanged: (v) => setState(() => _tolerance = v ?? 60),
          ),

          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loading ? null : _search,
            child: Text(_loading ? "Buscando..." : "Buscar rutas"),
          ),

          const SizedBox(height: 16),
          if (_msg != null) Text(_msg!),

          const SizedBox(height: 12),
          ..._results.map((r) {
            final campus = r["campus_from"] ?? "";
            final sector = r["sector_to"] ?? "";
            final time = r["departure_time_utc"] ?? "";
            final brand = r["car_brand"] ?? "-";
            final plate = r["plate"] ?? "-";
            final seats = r["seats_total"]?.toString() ?? "-";
            final status = r["status"] ?? "-";

            return Card(
              child: ListTile(
                title: Text("$campus → $sector"),
                subtitle: Text("Hora: $time\nCarro: $brand | Placa: $plate | Asientos: $seats\nEstado: $status"),
              ),
            );
          }),
        ],
      ),
    );
  }
}
