import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/data/session_store.dart';
import '../../core/models/municipal_models.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/municipal_widgets.dart';
import '../map/trip_map_view.dart';
import 'citizen_colors.dart';
import 'citizen_schedule_detail_screen.dart';
import 'citizen_trip_detail_screen.dart';

class CitizenHomeScreen extends StatefulWidget {
  const CitizenHomeScreen({super.key, required this.session});

  final SessionStore session;

  @override
  State<CitizenHomeScreen> createState() => _CitizenHomeScreenState();
}

class _CitizenHomeScreenState extends State<CitizenHomeScreen> {
  List<ServiceSchedule> _schedules = [];
  MunicipalTrip? _activeTrip;
  late DateTime _selectedMonth;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final schedules = await widget.session.api.citizenSchedules(
        month: _selectedMonth,
      );
      final trips = await widget.session.api.citizenTrips();
      final activeSummary = trips.where((trip) => trip.inProgress).firstOrNull;
      final activeTrip = activeSummary == null
          ? null
          : await widget.session.api.citizenTrip(activeSummary.id);
      if (!mounted) return;
      setState(() {
        _schedules = schedules;
        _activeTrip = activeTrip;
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

  Future<void> _selectMonth() async {
    final now = DateTime.now();
    final months = List.generate(
      13,
      (index) => DateTime(now.year, now.month + index - 6),
    );
    final selected = await showModalBottomSheet<DateTime>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final month in months)
              ListTile(
                title: Text(DateFormat('MMMM yyyy', 'es').format(month)),
                trailing:
                    month.year == _selectedMonth.year &&
                        month.month == _selectedMonth.month
                    ? const Icon(
                        Icons.check_rounded,
                        color: CitizenColors.primary,
                      )
                    : null,
                onTap: () => Navigator.pop(context, month),
              ),
          ],
        ),
      ),
    );
    if (selected == null || !mounted) return;
    setState(() => _selectedMonth = selected);
    await _load();
  }

  Future<void> _openSchedule(ServiceSchedule schedule) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => CitizenScheduleDetailScreen(
          session: widget.session,
          schedule: schedule,
        ),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _openTrip(MunicipalTrip trip) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            CitizenTripDetailScreen(session: widget.session, trip: trip),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final citizen = widget.session.citizen;
    final firstName = citizen?.name.trim().split(' ').first ?? '';
    if (_loading) return const LoadingView(color: CitizenColors.primary);
    if (_error != null && _schedules.isEmpty && _activeTrip == null) {
      return ApiErrorView(
        message: _error!,
        onRetry: _load,
        iconBackgroundColor: CitizenColors.pale,
        iconColor: CitizenColors.primary,
      );
    }

    return RefreshIndicator(
      color: CitizenColors.primary,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        children: [
          Text(
            'Hola, ${firstName.isEmpty ? 'vecino' : firstName}',
            style: const TextStyle(
              color: CitizenColors.dark,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            citizen?.zone?.name ?? 'Selecciona tu zona de servicio',
            style: const TextStyle(color: AppColors.muted),
          ),
          if (_activeTrip != null) ...[
            const SizedBox(height: 18),
            TripMapView(
              key: ValueKey('${_activeTrip!.id}-${_activeTrip!.locationCount}'),
              trip: _activeTrip,
              zone: _activeTrip!.zone ?? citizen?.zone,
              height: 230,
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: () => _openTrip(_activeTrip!),
              style: FilledButton.styleFrom(
                backgroundColor: CitizenColors.primary,
              ),
              icon: const Icon(Icons.navigation_rounded),
              label: const Text('Ver recorrido en tiempo real'),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppColors.red)),
          ],
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Mis programaciones',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: CitizenColors.dark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _selectMonth,
                style: TextButton.styleFrom(
                  foregroundColor: CitizenColors.primary,
                ),
                icon: const Icon(Icons.calendar_month_rounded, size: 18),
                label: Text(
                  DateFormat('MMMM yyyy', 'es').format(_selectedMonth),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_schedules.isEmpty)
            const EmptyState(
              icon: Icons.event_available_rounded,
              title: 'No hay programaciones este mes',
              message:
                  'Las fechas y turnos de recolección de tu zona aparecerán aquí.',
              iconBackgroundColor: CitizenColors.pale,
              iconColor: CitizenColors.primary,
            )
          else
            for (final schedule in _schedules) ...[
              _CitizenScheduleCard(
                schedule: schedule,
                onTap: () => _openSchedule(schedule),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _CitizenScheduleCard extends StatelessWidget {
  const _CitizenScheduleCard({required this.schedule, required this.onTap});

  final ServiceSchedule schedule;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      onTap: onTap,
      leading: Container(
        width: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: CitizenColors.pale,
          borderRadius: BorderRadius.circular(12),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                schedule.date.day.toString().padLeft(2, '0'),
                style: const TextStyle(
                  color: CitizenColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                DateFormat('MMM', 'es').format(schedule.date).toUpperCase(),
                style: const TextStyle(
                  color: CitizenColors.dark,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              longDate(schedule.date),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: CitizenColors.dark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _CitizenStatusBadge(status: schedule.status),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(
          '${schedule.shiftName} (${schedule.startsAt ?? ''} - ${schedule.endsAt ?? ''})',
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: CitizenColors.primary,
      ),
    ),
  );
}

class _CitizenStatusBadge extends StatelessWidget {
  const _CitizenStatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFDDF4E5),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      status,
      style: const TextStyle(
        color: Color(0xFF24713C),
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
