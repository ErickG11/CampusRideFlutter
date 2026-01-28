import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/storage/token_storage.dart';
import '../../core/services/rides_service.dart';
import '../../core/services/seats_service.dart';

class DriverHomeTab extends StatefulWidget {
  const DriverHomeTab({super.key});

  @override
  State<DriverHomeTab> createState() => _DriverHomeTabState();
}

class _DriverHomeTabState extends State<DriverHomeTab> {
  bool _loading = false;
  String? _error;
  bool _requested = false;

  List<Map<String, dynamic>> _rides = [];
  final Map<int, int> _availableByRide = {}; // rideId -> seats_left

  // Colores “futuristas”
  static const _bg = Color(0xFF070A12);
  static const _panel = Color(0xFF0B1020);
  static const _panel2 = Color(0xFF151A2E);
  static const _neon = Color(0xFF00E5FF);
  static const _purple = Color(0xFF7C4DFF);

  String _formatUtc(dynamic raw) {
    try {
      final s = (raw ?? "").toString();
      final dt = DateTime.tryParse(s);
      if (dt == null) return s;
      return DateFormat("dd/MM/yyyy  HH:mm").format(dt.toLocal());
    } catch (_) {
      return (raw ?? "").toString();
    }
  }

  Future<void> _load() async {
    setState(() {
      _requested = true;
      _loading = true;
      _error = null;
      _rides = [];
      _availableByRide.clear();
    });

    try {
      final token = await TokenStorage.getToken();
      if (token == null) throw Exception("No token. Inicia sesión otra vez.");

      final ridesDynamic = await RidesService.getMyRides(token: token);
      final rides = ridesDynamic.map((e) => Map<String, dynamic>.from(e)).toList();

      // Pedimos seats en paralelo
      await Future.wait(rides.map((r) async {
        final rideId = (r["id"] ?? 0) as int;
        final available = await SeatsService.getAvailableSeats(
          token: token,
          rideId: rideId,
        );
        _availableByRide[rideId] = available;
      }));

      if (!mounted) return;
      setState(() => _rides = rides);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _glassHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_panel2, _panel],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            blurRadius: 22,
            offset: const Offset(0, 10),
            color: Colors.black.withOpacity(0.40),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [_neon.withOpacity(0.35), _purple.withOpacity(0.35)],
              ),
              border: Border.all(color: _neon.withOpacity(0.25)),
            ),
            child: const Icon(Icons.directions_car, color: Colors.white),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Mis rutas",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Desliza para refrescar • Estado en tiempo real",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: "Actualizar",
          ),
        ],
      ),
    );
  }

  Widget _primaryActions() {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_neon.withOpacity(0.22), _purple.withOpacity(0.18)],
              ),
              border: Border.all(color: _neon.withOpacity(0.22)),
            ),
            child: ElevatedButton.icon(
              onPressed: _loading ? null : _load,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              icon: const Icon(Icons.visibility, color: Colors.white),
              label: const Text(
                "Ver mis rutas",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white.withOpacity(0.06),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: IconButton(
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.sync, color: Colors.white),
            tooltip: "Actualizar",
          ),
        ),
      ],
    );
  }

  Widget _statusBanner() {
    if (_loading) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.white.withOpacity(0.06),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 10),
            Text(
              "Cargando rutas y asientos…",
              style: TextStyle(color: Colors.white.withOpacity(0.85)),
            ),
          ],
        ),
      );
    }

    if (_requested && _error != null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.red.withOpacity(0.12),
          border: Border.all(color: Colors.redAccent.withOpacity(0.25)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _error!,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        ),
      );
    }

    if (!_requested) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.white.withOpacity(0.05),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline, color: Colors.white70),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                "Presiona “Ver mis rutas” o desliza hacia abajo para refrescar.",
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      );
    }

    if (_requested && _error == null && _rides.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.white.withOpacity(0.05),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: const Row(
          children: [
            Icon(Icons.inbox_outlined, color: Colors.white70),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                "No tienes rutas creadas aún.",
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _rideCard(Map<String, dynamic> r) {
    final rideId = (r["id"] ?? 0) as int;
    final available = _availableByRide[rideId] ?? 0;

    final campus = (r["campus_from"] ?? "").toString();
    final sector = (r["sector_to"] ?? "").toString();
    final time = _formatUtc(r["departure_time_utc"]);
    final status = (r["status"] ?? "OPEN").toString();

    final ok = available > 0 && status.toUpperCase() == "OPEN";
    final badgeColor = ok ? _neon : Colors.redAccent;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_panel2, _panel],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            blurRadius: 18,
            offset: const Offset(0, 8),
            color: Colors.black.withOpacity(0.35),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icono izquierdo
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.white.withOpacity(0.06),
                border: Border.all(color: Colors.white.withOpacity(0.10)),
              ),
              child: Icon(
                ok ? Icons.route : Icons.lock_outline,
                color: ok ? _neon : Colors.white70,
              ),
            ),
            const SizedBox(width: 12),

            // Texto principal
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "$campus → $sector",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Hora: $time",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.80),
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "ID: $rideId • Estado: $status",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.55),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            // Badge seats
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: badgeColor.withOpacity(0.12),
                    border: Border.all(color: badgeColor.withOpacity(0.25)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.event_seat, size: 16, color: badgeColor),
                      const SizedBox(width: 6),
                      Text(
                        "$available",
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: badgeColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Disponibles",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.55),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _glassHeader(),
              const SizedBox(height: 12),
              _primaryActions(),
              const SizedBox(height: 12),
              _statusBanner(),
              const SizedBox(height: 14),

              if (_requested && !_loading && _error == null && _rides.isNotEmpty)
                Text(
                  "Rutas encontradas: ${_rides.length}",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.70),
                    fontSize: 12,
                  ),
                ),

              const SizedBox(height: 10),

              ..._rides.map(_rideCard),

              const SizedBox(height: 90),
            ],
          ),
        ),
      ),
    );
  }
}
