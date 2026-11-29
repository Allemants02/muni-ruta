import 'package:flutter/material.dart';

import '../../core/data/session_store.dart';
import '../../core/models/municipal_models.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/municipal_widgets.dart';
import 'schedule_card.dart';
import 'schedule_detail_screen.dart';

class ScheduleListScreen extends StatefulWidget {
  const ScheduleListScreen({
    super.key,
    required this.session,
    required this.onChanged,
  });

  final SessionStore session;
  final VoidCallback onChanged;

  @override
  State<ScheduleListScreen> createState() => _ScheduleListScreenState();
}

class _ScheduleListScreenState extends State<ScheduleListScreen> {
  List<ServiceSchedule> _schedules = [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _page = 1;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool append = false}) async {
    if (append) {
      if (_loadingMore || !_hasMore) return;
      setState(() {
        _loadingMore = true;
        _error = null;
      });
    } else {
      setState(() {
        _loading = true;
        _error = null;
        _page = 1;
        _hasMore = true;
      });
    }

    final requestedPage = append ? _page + 1 : 1;
    try {
      final result = await widget.session.api.schedules(page: requestedPage);
      if (!mounted) return;
      setState(() {
        if (append) {
          _schedules = [..._schedules, ...result];
        } else {
          _schedules = result;
        }
        _page = requestedPage;
        _hasMore = result.length == 20;
        _loading = false;
        _loadingMore = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
        _loadingMore = false;
      });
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
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const LoadingView();
    if (_error != null && _schedules.isEmpty) {
      return ApiErrorView(message: _error!, onRetry: _load);
    }
    if (_schedules.isEmpty) {
      return const EmptyState(
        icon: Icons.event_available_rounded,
        title: 'Tu agenda está tranquila',
        message: 'Cuando recibas una programación municipal, aparecerá aquí.',
      );
    }

    final today = _schedules.where((item) => item.isToday).toList();
    final upcoming = _schedules.where((item) => !item.isToday).toList();

    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 15, 20, 26),
        children: [
          Text(
            'Agenda',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tus servicios y turnos asignados.',
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 22),
          if (today.isNotEmpty) ...[
            SectionHeading(title: 'HOY · ${longDate(DateTime.now())}'),
            const SizedBox(height: 11),
            for (final schedule in today) ...[
              ScheduleCard(
                schedule: schedule,
                onTap: () => _openSchedule(schedule),
              ),
              const SizedBox(height: 11),
            ],
          ],
          if (upcoming.isNotEmpty) ...[
            const SizedBox(height: 10),
            SectionHeading(title: 'PRÓXIMOS SERVICIOS'),
            const SizedBox(height: 11),
            for (final schedule in upcoming) ...[
              _DatedSchedule(
                date: shortDate(schedule.date),
                child: ScheduleCard(
                  schedule: schedule,
                  onTap: () => _openSchedule(schedule),
                ),
              ),
              const SizedBox(height: 13),
            ],
          ],
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: const TextStyle(color: AppColors.red, fontSize: 12),
            ),
          ],
          if (_hasMore)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: OutlinedButton(
                onPressed: _loadingMore ? null : () => _load(append: true),
                child: _loadingMore
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Cargar más programaciones'),
              ),
            ),
        ],
      ),
    );
  }
}

class _DatedSchedule extends StatelessWidget {
  const _DatedSchedule({required this.date, required this.child});

  final String date;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 2, bottom: 8),
        child: Text(
          date,
          style: const TextStyle(
            color: AppColors.green,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      child,
    ],
  );
}
