import 'package:flutter/material.dart';

import '../../core/data/session_store.dart';
import '../../core/models/municipal_models.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../map/trip_map_view.dart';
import 'citizen_colors.dart';
import 'citizen_trip_detail_screen.dart';

class CitizenScheduleDetailScreen extends StatefulWidget {
  const CitizenScheduleDetailScreen({
    super.key,
    required this.session,
    required this.schedule,
  });

  final SessionStore session;
  final ServiceSchedule schedule;

  @override
  State<CitizenScheduleDetailScreen> createState() =>
      _CitizenScheduleDetailScreenState();
}

class _CitizenScheduleDetailScreenState
    extends State<CitizenScheduleDetailScreen> {
  late ServiceSchedule _schedule;
  String? _error;

  @override
  void initState() {
    super.initState();
    _schedule = widget.schedule;
  }

  Future<void> _openTrip() async {
    final summary = _schedule.trip;
    if (summary == null) return;
    try {
      final trip = await widget.session.api.citizenTrip(summary.id);
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) =>
              CitizenTripDetailScreen(session: widget.session, trip: trip),
        ),
      );
      if (mounted) {
        final refreshed = await widget.session.api.citizenSchedule(
          _schedule.id,
        );
        if (mounted) setState(() => _schedule = refreshed);
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final schedule = _schedule;
    return Scaffold(
      backgroundColor: CitizenColors.background,
      appBar: AppBar(
        backgroundColor: CitizenColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Detalle de programación'),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_rounded,
                        color: CitizenColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          longDate(schedule.date),
                          style: const TextStyle(
                            color: CitizenColors.dark,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      _ScheduleStatus(status: schedule.status),
                    ],
                  ),
                  const Divider(height: 25),
                  _ScheduleInfo(
                    icon: Icons.location_on_outlined,
                    label: 'Zona',
                    value: schedule.zone.name,
                  ),
                  _ScheduleInfo(
                    icon: Icons.local_shipping_outlined,
                    label: 'Vehículo',
                    value: '${schedule.vehicleName} (${schedule.vehicleCode})',
                  ),
                  _ScheduleInfo(
                    icon: Icons.person_outline_rounded,
                    label: 'Conductor',
                    value: schedule.driverName,
                  ),
                  _ScheduleInfo(
                    icon: Icons.groups_outlined,
                    label: 'Ayudantes',
                    value: schedule.crew.isEmpty
                        ? 'Sin ayudantes asignados'
                        : schedule.crew.map((member) => member.name).join(', '),
                  ),
                  _ScheduleInfo(
                    icon: Icons.schedule_rounded,
                    label: 'Turno',
                    value:
                        '${schedule.shiftName} (${schedule.startsAt ?? '--:--'} - ${schedule.endsAt ?? '--:--'})',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Mapa de la zona',
            style: TextStyle(
              color: CitizenColors.dark,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          TripMapView(trip: schedule.trip, zone: schedule.zone, height: 290),
          if (schedule.trip != null) ...[
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _openTrip,
              style: FilledButton.styleFrom(
                backgroundColor: CitizenColors.primary,
                minimumSize: const Size.fromHeight(48),
              ),
              icon: const Icon(Icons.map_outlined),
              label: const Text('Ver recorrido en mapa'),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppColors.red)),
          ],
        ],
      ),
    );
  }
}

class _ScheduleStatus extends StatelessWidget {
  const _ScheduleStatus({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: const Color(0xFFDDF4E5),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      status,
      style: const TextStyle(
        color: Color(0xFF24713C),
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _ScheduleInfo extends StatelessWidget {
  const _ScheduleInfo({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: CitizenColors.primary),
        const SizedBox(width: 10),
        SizedBox(
          width: 88,
          child: Text(
            '$label:',
            style: const TextStyle(
              color: CitizenColors.dark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(child: Text(value)),
      ],
    ),
  );
}
