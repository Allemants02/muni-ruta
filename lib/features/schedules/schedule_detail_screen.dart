import 'package:flutter/material.dart';

import '../../core/data/session_store.dart';
import '../../core/models/municipal_models.dart';
import '../../core/network/api_client.dart';
import '../../core/services/device_location.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/municipal_widgets.dart';
import '../map/trip_tracking_screen.dart';

class ScheduleDetailScreen extends StatefulWidget {
  const ScheduleDetailScreen({
    super.key,
    required this.session,
    required this.schedule,
    required this.onChanged,
  });

  final SessionStore session;
  final ServiceSchedule schedule;
  final VoidCallback onChanged;

  @override
  State<ScheduleDetailScreen> createState() => _ScheduleDetailScreenState();
}

class _ScheduleDetailScreenState extends State<ScheduleDetailScreen> {
  late Future<ServiceSchedule> _schedule;
  final Map<int, String> _attendance = {};
  bool _savingAttendance = false;
  bool _startingTrip = false;

  @override
  void initState() {
    super.initState();
    _schedule = _loadSchedule();
  }

  Future<ServiceSchedule> _loadSchedule() async {
    final schedule = await widget.session.api.schedule(widget.schedule.id);
    for (final record in schedule.attendance) {
      _attendance[record.id] = record.status ?? '';
    }
    return schedule;
  }

  Future<void> _reload() async {
    setState(() => _schedule = _loadSchedule());
    await _schedule;
  }

  Future<void> _saveAttendance(ServiceSchedule schedule) async {
    final missing = schedule.assignedCrew.any(
      (member) => !_attendance.containsKey(member.id),
    );
    if (missing) {
      showMunicipalMessage(
        context,
        'Marca presente o ausente para cada integrante de la cuadrilla.',
      );
      return;
    }
    final everyonePresent = schedule.assignedCrew.every(
      (member) => _attendance[member.id] == 'Presente',
    );
    if (!everyonePresent) {
      showMunicipalMessage(
        context,
        'Solo puedes guardar la asistencia si todos están presentes.',
      );
      return;
    }

    setState(() => _savingAttendance = true);
    try {
      await widget.session.api.recordAttendance(
        schedule.id,
        schedule.assignedCrew
            .map(
              (member) => <String, Object?>{
                'employee_id': member.id,
                'status': _attendance[member.id]!,
              },
            )
            .toList(),
      );
      if (!mounted) return;
      showMunicipalMessage(context, 'Asistencia de la cuadrilla registrada.');
      widget.onChanged();
      await _reload();
    } on ApiException catch (error) {
      if (mounted) showMunicipalMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _savingAttendance = false);
    }
  }

  Future<void> _startTrip(ServiceSchedule schedule) async {
    setState(() => _startingTrip = true);
    try {
      final position = await DeviceLocation.current();
      final trip = await widget.session.api.startTrip(
        schedule.id,
        latitude: position.latitude,
        longitude: position.longitude,
        accuracyMeters: position.accuracy,
      );
      widget.onChanged();
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => TripTrackingScreen(
            session: widget.session,
            trip: trip,
            onChanged: widget.onChanged,
          ),
        ),
      );
      if (mounted) await _reload();
    } on ApiException catch (error) {
      if (mounted) showMunicipalMessage(context, error.message);
    } on DeviceLocationException catch (error) {
      if (mounted) showMunicipalMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _startingTrip = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de servicio')),
      body: FutureBuilder<ServiceSchedule>(
        future: _schedule,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            return ApiErrorView(
              message: error is ApiException
                  ? error.message
                  : 'No se pudo cargar el detalle de la programación.',
              onRetry: () => setState(() => _schedule = _loadSchedule()),
            );
          }

          final schedule = snapshot.data!;
          final allAttendanceRecorded = schedule.attendanceComplete;
          final everyonePresent = schedule.assignedCrew.every(
            (member) =>
                (_attendance[member.id] ?? schedule.attendanceFor(member.id)) ==
                'Presente',
          );
          final driverPresent =
              schedule.attendanceFor(schedule.driverId) == 'Presente';
          final canRecordAttendance =
              schedule.isToday && !allAttendanceRecorded && !schedule.hasTrip;
          final canStartTrip =
              schedule.isToday &&
              allAttendanceRecorded &&
              everyonePresent &&
              !schedule.hasTrip &&
              schedule.status == 'Programado';

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              _ScheduleHero(schedule: schedule),
              const SizedBox(height: 16),
              _ServiceFacts(schedule: schedule),
              if (schedule.observations?.isNotEmpty == true) ...[
                const SizedBox(height: 15),
                _NotesCard(text: schedule.observations!),
              ],
              const SizedBox(height: 24),
              SectionHeading(
                title: 'Cuadrilla',
                action: '${schedule.assignedCrew.length} personas',
              ),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    for (
                      var index = 0;
                      index < schedule.assignedCrew.length;
                      index++
                    ) ...[
                      _CrewAttendanceRow(
                        member: schedule.assignedCrew[index],
                        isDriver:
                            schedule.assignedCrew[index].id ==
                            schedule.driverId,
                        selected:
                            _attendance[schedule.assignedCrew[index].id] ??
                            schedule.attendanceFor(
                              schedule.assignedCrew[index].id,
                            ),
                        enabled: canRecordAttendance && !_savingAttendance,
                        onChanged: (value) => setState(
                          () => _attendance[schedule.assignedCrew[index].id] =
                              value,
                        ),
                      ),
                      if (index < schedule.assignedCrew.length - 1)
                        const Divider(indent: 18, endIndent: 18),
                    ],
                  ],
                ),
              ),
              if (canRecordAttendance) ...[
                const SizedBox(height: 13),
                ElevatedButton(
                  onPressed: _savingAttendance || !everyonePresent
                      ? null
                      : () => _saveAttendance(schedule),
                  child: _savingAttendance
                      ? const SizedBox(
                          height: 21,
                          width: 21,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.fact_check_outlined, size: 19),
                            SizedBox(width: 9),
                            Text('Guardar asistencia'),
                          ],
                        ),
                ),
                if (!everyonePresent) ...[
                  const SizedBox(height: 10),
                  InfoChip(
                    icon: Icons.warning_amber_rounded,
                    label: _attendance.values.contains('Ausente')
                        ? 'Solo puedes guardar si toda la cuadrilla está presente.'
                        : 'Marca a todos como presentes para guardar.',
                    background: const Color(0xFFFFEFED),
                    foreground: AppColors.red,
                  ),
                ],
              ] else if (allAttendanceRecorded) ...[
                const SizedBox(height: 12),
                InfoChip(
                  icon: Icons.verified_rounded,
                  label: everyonePresent
                      ? 'Asistencia de cuadrilla confirmada'
                      : 'Todos deben estar presentes para iniciar el recorrido',
                  background: everyonePresent
                      ? AppColors.lime
                      : const Color(0xFFFFEFED),
                  foreground: everyonePresent
                      ? AppColors.deepGreen
                      : AppColors.red,
                ),
              ],
              if (canStartTrip) ...[
                const SizedBox(height: 22),
                _StartTripCard(
                  loading: _startingTrip,
                  onPressed: () => _startTrip(schedule),
                ),
              ] else if (schedule.hasTrip) ...[
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.route_rounded, color: AppColors.green),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            schedule.trip!.inProgress
                                ? 'El recorrido municipal está en curso.'
                                : 'El recorrido de este servicio ya finalizó.',
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else if (allAttendanceRecorded && !driverPresent) ...[
                const SizedBox(height: 14),
                const Text(
                  'No se puede iniciar el recorrido porque el conductor figura ausente.',
                  style: TextStyle(color: AppColors.red, height: 1.4),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ScheduleHero extends StatelessWidget {
  const _ScheduleHero({required this.schedule});

  final ServiceSchedule schedule;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(21),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.deepGreen, AppColors.green],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.eco_rounded, color: AppColors.lime, size: 17),
            const SizedBox(width: 7),
            const Text(
              'SERVICIO MUNICIPAL',
              style: TextStyle(
                color: AppColors.lime,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.25,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                schedule.status,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 19),
        Text(
          schedule.zone.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.8,
          ),
        ),
        if (schedule.zone.locationLabel.isNotEmpty) ...[
          const SizedBox(height: 5),
          Text(
            schedule.zone.locationLabel,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.76),
              fontSize: 13,
            ),
          ),
        ],
        const SizedBox(height: 18),
        Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              color: AppColors.lime,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(
              longDate(schedule.date),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _ServiceFacts extends StatelessWidget {
  const _ServiceFacts({required this.schedule});

  final ServiceSchedule schedule;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(17),
      child: Column(
        children: [
          _FactRow(
            icon: Icons.schedule_rounded,
            label: 'Turno',
            value:
                '${schedule.shiftName} · ${apiTime(schedule.startsAt)}–${apiTime(schedule.endsAt)}',
          ),
          const Divider(height: 22),
          _FactRow(
            icon: Icons.local_shipping_outlined,
            label: 'Unidad',
            value: '${schedule.vehicleCode} · ${schedule.vehicleName}'.trim(),
          ),
          const Divider(height: 22),
          _FactRow(
            icon: Icons.badge_outlined,
            label: 'Conductor',
            value: schedule.driverName,
          ),
        ],
      ),
    ),
  );
}

class _FactRow extends StatelessWidget {
  const _FactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 19, color: AppColors.green),
      const SizedBox(width: 12),
      SizedBox(
        width: 77,
        child: Text(
          label,
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
      ),
      Expanded(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

class _NotesCard extends StatelessWidget {
  const _NotesCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.sticky_note_2_outlined, color: AppColors.amber),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.ink, height: 1.45),
            ),
          ),
        ],
      ),
    ),
  );
}

class _CrewAttendanceRow extends StatelessWidget {
  const _CrewAttendanceRow({
    required this.member,
    required this.isDriver,
    required this.selected,
    required this.enabled,
    required this.onChanged,
  });

  final CrewMember member;
  final bool isDriver;
  final String? selected;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
    child: Column(
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: AppColors.lime,
              child: Icon(
                isDriver ? Icons.drive_eta_rounded : Icons.person_outline,
                size: 19,
                color: AppColors.deepGreen,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.name,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    isDriver ? 'Conductor' : 'Personal de apoyo',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (!enabled)
              _AttendanceLabel(status: selected ?? member.status)
            else
              Wrap(
                spacing: 4,
                children: [
                  _AttendanceChoice(
                    label: 'Presente',
                    selected: selected == 'Presente',
                    color: AppColors.green,
                    onTap: () => onChanged('Presente'),
                  ),
                  _AttendanceChoice(
                    label: 'Ausente',
                    selected: selected == 'Ausente',
                    color: AppColors.red,
                    onTap: () => onChanged('Ausente'),
                  ),
                ],
              ),
          ],
        ),
      ],
    ),
  );
}

class _AttendanceChoice extends StatelessWidget {
  const _AttendanceChoice({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(9),
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: selected ? color.withValues(alpha: 0.12) : AppColors.paper,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: selected ? color.withValues(alpha: 0.3) : AppColors.line,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? color : AppColors.muted,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _AttendanceLabel extends StatelessWidget {
  const _AttendanceLabel({required this.status});

  final String? status;

  @override
  Widget build(BuildContext context) {
    final present = status == 'Presente';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: present ? AppColors.lime : const Color(0xFFFFEFED),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        status ?? 'Sin registro',
        style: TextStyle(
          color: present ? AppColors.deepGreen : AppColors.red,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _StartTripCard extends StatelessWidget {
  const _StartTripCard({required this.loading, required this.onPressed});

  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: const Color(0xFFE7F3CC),
      borderRadius: BorderRadius.circular(21),
      border: Border.all(color: const Color(0xFFD8E9BB)),
    ),
    child: Column(
      children: [
        const Row(
          children: [
            Icon(Icons.location_on_outlined, color: AppColors.deepGreen),
            SizedBox(width: 9),
            Expanded(
              child: Text(
                'Todo listo para salir',
                style: TextStyle(
                  color: AppColors.deepGreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Text(
            'Registraremos la ubicación de inicio y trazaremos el recorrido de tu servicio.',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: loading ? null : onPressed,
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.deepGreen),
          child: loading
              ? const SizedBox(
                  width: 21,
                  height: 21,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.navigation_rounded, size: 19),
                    SizedBox(width: 8),
                    Text('Iniciar recorrido'),
                  ],
                ),
        ),
      ],
    ),
  );
}
