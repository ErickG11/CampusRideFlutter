import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/storage/token_storage.dart';
import '../../core/services/rides_service.dart';

class CreateRideTab extends StatefulWidget {
  const CreateRideTab({super.key});

  @override
  State<CreateRideTab> createState() => _CreateRideTabState();
}

class _CreateRideTabState extends State<CreateRideTab> {
  final _campusCtrl = TextEditingController();
  final _sectorCtrl = TextEditingController();
  final _carBrandCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _seatsCtrl = TextEditingController(text: "4");

  DateTime? _date;
  TimeOfDay? _time;

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _campusCtrl.dispose();
    _sectorCtrl.dispose();
    _carBrandCtrl.dispose();
    _plateCtrl.dispose();
    _seatsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _time = picked);
  }

  DateTime _buildLocalDateTime() {
    final d = _date ?? DateTime.now();
    final t = _time ?? TimeOfDay.now();
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  Future<void> _createRide() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final token = await TokenStorage.getToken();
      if (token == null) throw Exception("No token. Inicia sesión otra vez.");

      final seats = int.tryParse(_seatsCtrl.text.trim()) ?? 1;

      final localDt = _buildLocalDateTime();
      final utcDt = localDt.toUtc();

      await RidesService.createRide(
        token: token,
        campusFrom: _campusCtrl.text.trim(),
        sectorTo: _sectorCtrl.text.trim(),
        departureTimeUtc: utcDt,
        carBrand: _carBrandCtrl.text.trim(),
        plate: _plateCtrl.text.trim(),
        seatsTotal: seats,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Ruta creada")),
      );

      _campusCtrl.clear();
      _sectorCtrl.clear();
      _carBrandCtrl.clear();
      _plateCtrl.clear();
      _seatsCtrl.text = "4";
      setState(() {
        _date = null;
        _time = null;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateTxt = _date == null ? "Elegir día" : DateFormat("yyyy-MM-dd").format(_date!);
    final timeTxt = _time == null ? "Elegir hora" : _time!.format(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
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

          Row(
            children: [
              Expanded(
                child: OutlinedButton(onPressed: _pickDate, child: Text(dateTxt)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(onPressed: _pickTime, child: Text(timeTxt)),
              ),
            ],
          ),

          const SizedBox(height: 12),
          TextField(
            controller: _carBrandCtrl,
            decoration: const InputDecoration(labelText: "Marca del carro"),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _plateCtrl,
            decoration: const InputDecoration(labelText: "Placa"),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _seatsCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: "Asientos totales"),
          ),

          const SizedBox(height: 16),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.red)),

          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _createRide,
              child: Text(_loading ? "Creando..." : "Crear ruta"),
            ),
          ),
        ],
      ),
    );
  }
}
