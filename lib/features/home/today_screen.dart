import 'package:flutter/material.dart';

import '../../core/data/session_store.dart';
import '../../core/models/municipal_models.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/municipal_widgets.dart';
import '../schedules/schedule_card.dart';
import '../schedules/schedule_detail_screen.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({
    super.key,
    required this.session,
    required this.onRefreshAll,
    required this.onShowSchedule,
    required this.onShowMap,
  });

  final SessionStore session;
  final VoidCallback onRefreshAll;
  final VoidCallback onShowSchedule;
  final VoidCallback onShowMap;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  List<ServiceSchedule> _schedules = [];
  MunicipalTrip? _activeTrip;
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
      final schedules = await widget.session.api.todaySchedules();
      final trip = await widget.session.api.currentTrip();
      if (!mounted) return;
      setState(() {
        _schedules = schedules;
        _activeTrip = trip;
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

  Future<void> _openSchedule(ServiceSchedule schedule) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ScheduleDetailScreen(
          session: widget.session,
          schedule: schedule,
          onChanged: widget.onRefreshAll,
        ),
      ),
    );
    if (mounted) {
      await _load();
      widget.onRefreshAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final driver = widget.session.driver;

    if (_loading) return const LoadingView();
    if (_error != null && _schedules.isEmpty && _activeTrip == null) {
      return ApiErrorView(message: _error!, onRetry: _load);
    }

    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(
            greetingFor(DateTime.now()),
            style: const TextStyle(
              color: AppColors.green,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            driver?.firstName ?? 'Conductor',
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 30,
              fontWeight: FontWeight.w900,
              letterSpacing: -1.2,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            longDate(DateTime.now()),
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 20),
          _ServiceStatusCard(
            scheduleCount: _schedules.length,
            activeTrip: _activeTrip,
            onShowMap: widget.onShowMap,
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEFED),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Text(
                _error!,
                style: const TextStyle(color: AppColors.red, fontSize: 12),
              ),
            ),
          ],
          const SizedBox(height: 25),
          SectionHeading(
            title: 'Tu servicio de hoy',
            action: _schedules.isEmpty ? null : 'Ver agenda',
            onAction: widget.onShowSchedule,
          ),
          const SizedBox(height: 11),
          if (_schedules.isEmpty)
            const _RestDayCard()
          else
            for (final schedule in _schedules) ...[
              ScheduleCard(
                schedule: schedule,
                onTap: () => _openSchedule(schedule),
              ),
              const SizedBox(height: 12),
            ],
          const SizedBox(height: 12),
          const _MunicipalReminder(),
        ],
      ),
    );
  }
}

class _ServiceStatusCard extends StatelessWidget {
  const _ServiceStatusCard({
    required this.scheduleCount,
    required this.activeTrip,
    required this.onShowMap,
  });

  final int scheduleCount;
  final MunicipalTrip? activeTrip;
  final VoidCallback onShowMap;

  @override
  Widget build(BuildContext context) {
    final active = activeTrip != null;

    return Container(
      height: 158,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.deepGreen, AppColors.green, AppColors.mint],
          begin: Alignment.centerLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -32,
            top: -63,
            child: Container(
              width: 194,
              height: 194,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 24,
            bottom: 20,
            child: Icon(
              active ? Icons.navigation_rounded : Icons.eco_rounded,
              size: 77,
              color: Colors.white.withValues(alpha: 0.17),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(19),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.lime,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      active ? 'RECORRIDO EN CURSO' : 'JORNADA MUNICIPAL',
                      style: const TextStyle(
                        color: AppColors.lime,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                Text(
                  active
                      ? activeTrip!.zone?.name ?? 'Servicio en ruta'
                      : scheduleCount == 0
                      ? 'Ciudad limpia,\nmisión cumplida.'
                      : scheduleCount == 1
                      ? 'Un servicio.\nUna gran ciudad.'
                      : '$scheduleCount servicios\nte esperan hoy.',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    height: 1.18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: onShowMap,
                  child: Row(
                    children: [
                      Text(
                        active ? 'Ver mi recorrido' : 'Operación de hoy',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.87),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                        size: 15,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RestDayCard extends StatelessWidget {
  const _RestDayCard();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(19),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: const Row(
      children: [
        Icon(Icons.event_available_rounded, color: AppColors.green, size: 26),
        SizedBox(width: 13),
        Expanded(
          child: Text(
            'No tienes servicios programados para hoy. Revisa tu agenda para ver los próximos turnos.',
            style: TextStyle(color: AppColors.muted, height: 1.45),
          ),
        ),
      ],
    ),
  );
}

class _MunicipalReminder extends StatelessWidget {
  const _MunicipalReminder();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF1E3),
      borderRadius: BorderRadius.circular(18),
    ),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.volunteer_activism_outlined, color: AppColors.deepGreen),
        SizedBox(width: 11),
        Expanded(
          child: Text(
            'Cada ruta suma. Gracias por cuidar los espacios de tu comunidad.',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 12,
              height: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
