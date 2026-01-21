import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/services/rides_service.dart';
import '../../core/storage/token_storage.dart';

class CreateRideTab extends StatefulWidget {
  const CreateRideTab({super.key});

  @override
  State<CreateRideTab> createState() => _CreateRideTabState();
}

class _CreateRideTabState extends State<CreateRideTab> {
  final _campusCtrl = TextEditingController();
  final _sectorCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _seatsCtrl = TextEditingController(text: "4");

  DateTime? _selectedDateTime;
  bool _loading = false;
  String? _msg;

  String _toIsoZ(DateTime dt) {
    return dt.toUtc().toIso8601String().replaceFirst(RegExp(r'\.\d+Z$'), 'Z');
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      firstDate: now,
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

  Future<void> _createRide() async {
    setState(() {
      _loading = true;
      _msg = null;
    });

    try {
      final token = await TokenStorage.getToken();
      if (token == null) throw Exception("No token. Vuelve a iniciar sesión.");

      final campus = _campusCtrl.text.trim();
      final sector = _sectorCtrl.text.trim();
      final brand = _brandCtrl.text.trim();
      final plate = _plateCtrl.text.trim();
      final seats = int.tryParse(_seatsCtrl.text.trim()) ?? 0;

      if (campus.isEmpty || sector.isEmpty) throw Exception("Completa campus y sector.");
      if (_selectedDateTime == null) throw Exception("Selecciona fecha y hora.");
      if (brand.isEmpty) throw Exception("Ingresa marca del carro.");
      if (plate.isEmpty) throw Exception("Ingresa número de placa.");
      if (seats < 1) throw Exception("Asientos debe ser >= 1.");

      final isoZ = _toIsoZ(_selectedDateTime!);

      final res = await RidesService.createRide(
        token: token,
        campusFrom: campus,
        sectorTo: sector,
        departureTimeUtcIsoZ: isoZ,
        seatsTotal: seats,
        carBrand: brand,
        plate: plate,
      );

      setState(() {
        _msg = "✅ Ruta creada: ID ${res["id"]}";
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
    _brandCtrl.dispose();
    _plateCtrl.dispose();
    _seatsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dtText = _selectedDateTime == null
        ? "Elegir fecha y hora"
        : DateFormat("yyyy-MM-dd HH:mm").format(_selectedDateTime!);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: ListView(
        children: [
          TextField(
            controller: _campusCtrl,
            decoration: const InputDecoration(labelText: "Campus de salida"),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _sectorCtrl,
            decoration: const InputDecoration(labelText: "Sector de destino"),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _brandCtrl,
            decoration: const InputDecoration(labelText: "Marca del carro"),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _plateCtrl,
            decoration: const InputDecoration(labelText: "Número de placa"),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _seatsCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: "Asientos totales"),
          ),
          const SizedBox(height: 12),

          OutlinedButton(
            onPressed: _loading ? null : _pickDateTime,
            child: Text(dtText),
          ),

          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loading ? null : _createRide,
            child: Text(_loading ? "Creando..." : "Crear ruta"),
          ),

          const SizedBox(height: 16),
          if (_msg != null) Text(_msg!),
        ],
      ),
    );
  }
}
