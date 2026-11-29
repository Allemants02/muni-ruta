import 'package:flutter/material.dart';

import '../../core/data/session_store.dart';
import '../../core/models/municipal_models.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/municipal_widgets.dart';
import '../schedules/schedule_detail_screen.dart';
import 'trip_map_view.dart';
import 'trip_tracking_screen.dart';

class CurrentTripScreen extends StatefulWidget {
  const CurrentTripScreen({
    super.key,
    required this.session,
    required this.onChanged,
  });

  final SessionStore session;
  final VoidCallback onChanged;

  @override
  State<CurrentTripScreen> createState() => _CurrentTripScreenState();
}

class _CurrentTripScreenState extends State<CurrentTripScreen> {
  MunicipalTrip? _trip;
  List<ServiceSchedule> _todaySchedules = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final trip = await widget.session.api.currentTrip();
      final schedules = await widget.session.api.todaySchedules();
      if (!mounted) return;
      setState(() {
        _trip = trip;
        _todaySchedules = schedules;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    }
  }

  Future<void> _openTracking() async {
    final trip = _trip;
    if (trip == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => TripTrackingScreen(
          session: widget.session,
          trip: trip,
          onChanged: widget.onChanged,
        ),
      ),
    );
    if (mounted) {
      await _load();
      widget.onChanged();
    }
  }

  Future<void> _openSchedule(ServiceSchedule schedule) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ScheduleDetailScreen(
          session: widget.session,
          schedule: schedule,
          onChanged: widget.onChanged,
        ),
      ),
    );
    if (mounted) {
      await _load();
      widget.onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const LoadingView();
    if (_error != null && _trip == null && _todaySchedules.isEmpty) {
      return ApiErrorView(message: _error!, onRetry: _load);
    }

    final zone = _trip?.zone ?? _todaySchedules.firstOrNull?.zone;
    final active = _trip?.inProgress == true;

    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 15, 20, 26),
        children: [
          Text(
            active ? 'Tu recorrido en vivo' : 'Mapa del servicio',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            active
                ? 'Sigue tu ruta y registra cada tramo.'
                : 'Zonas de servicio y trazado de tus recorridos.',
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 17),
          TripMapView(trip: _trip, zone: zone, height: 360),
          const SizedBox(height: 15),
          if (active) ...[
            _ActiveTripCard(trip: _trip!, onContinue: _openTracking),
          ] else if (_trip != null) ...[
            _CompletedTripCard(trip: _trip!),
          ] else if (_todaySchedules.isNotEmpty) ...[
            SectionHeading(title: 'Servicios de hoy'),
            const SizedBox(height: 10),
            for (final schedule in _todaySchedules)
              Padding(
                padding: const EdgeInsets.only(bottom: 11),
                child: _MapScheduleCard(
                  schedule: schedule,
                  onTap: () => _openSchedule(schedule),
                ),
              ),
          ] else
            const _NoRouteNotice(),
        ],
      ),
    );
  }
}

class _ActiveTripCard extends StatelessWidget {
  const _ActiveTripCard({required this.trip, required this.onContinue});

  final MunicipalTrip trip;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: const Color(0xFFE7F3CC),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.radio_button_checked, color: AppColors.green, size: 17),
            SizedBox(width: 8),
            Text(
              'RECORRIDO EN CURSO',
              style: TextStyle(
                color: AppColors.deepGreen,
                fontSize: 11,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Text(
          trip.zone?.name ?? 'Servicio municipal',
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '${trip.locationCount} posiciones GPS · Inicio ${shortTime(trip.startedAt)}',
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 14),
        ElevatedButton.icon(
          onPressed: onContinue,
          icon: const Icon(Icons.navigation_rounded, size: 18),
          label: const Text('Continuar recorrido'),
        ),
      ],
    ),
  );
}

class _CompletedTripCard extends StatelessWidget {
  const _CompletedTripCard({required this.trip});

  final MunicipalTrip trip;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(17),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: AppColors.green),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              '${trip.zone?.name ?? 'Servicio'} · ${trip.locationCount} puntos registrados',
              style: const TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _MapScheduleCard extends StatelessWidget {
  const _MapScheduleCard({required this.schedule, required this.onTap});

  final ServiceSchedule schedule;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      onTap: onTap,
      leading: const CircleAvatar(
        backgroundColor: AppColors.lime,
        child: Icon(Icons.recycling_rounded, color: AppColors.deepGreen),
      ),
      title: Text(
        schedule.zone.name,
        style: const TextStyle(
          color: AppColors.ink,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        '${schedule.shiftName} · ${schedule.vehicleCode}',
        style: const TextStyle(color: AppColors.muted),
      ),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
    ),
  );
}

class _NoRouteNotice extends StatelessWidget {
  const _NoRouteNotice();

  @override
  Widget build(BuildContext context) => const EmptyState(
    icon: Icons.map_outlined,
    title: 'Sin recorridos por ahora',
    message:
        'Cuando inicies un servicio municipal, aquí verás la ruta y sus puntos GPS.',
  );
}
