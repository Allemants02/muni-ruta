import 'package:flutter/material.dart';

import '../../core/data/session_store.dart';
import '../../core/models/municipal_models.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/municipal_widgets.dart';
import '../map/trip_tracking_screen.dart';

class TripHistoryScreen extends StatefulWidget {
  const TripHistoryScreen({super.key, required this.session});

  final SessionStore session;

  @override
  State<TripHistoryScreen> createState() => _TripHistoryScreenState();
}

class _TripHistoryScreenState extends State<TripHistoryScreen> {
  List<MunicipalTrip> _trips = [];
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
      final trips = await widget.session.api.trips();
      if (!mounted) return;
      setState(() {
        _trips = trips;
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

  Future<void> _openTrip(MunicipalTrip summary) async {
    try {
      final trip = await widget.session.api.trip(summary.id);
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => TripTrackingScreen(
            session: widget.session,
            trip: trip,
            onChanged: _load,
          ),
        ),
      );
      if (mounted) await _load();
    } on ApiException catch (error) {
      if (mounted) showMunicipalMessage(context, error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const LoadingView();
    if (_error != null && _trips.isEmpty) {
      return ApiErrorView(message: _error!, onRetry: _load);
    }
    if (_trips.isEmpty) {
      return const EmptyState(
        icon: Icons.route_outlined,
        title: 'Aún no hay recorridos',
        message:
            'Al finalizar tu primer servicio, aquí podrás revisar su trazo y registro GPS.',
      );
    }

    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 15, 20, 26),
        children: [
          Text(
            'Historial',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Recorridos realizados por tu unidad.',
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          for (final trip in _trips) ...[
            _TripHistoryCard(trip: trip, onTap: () => _openTrip(trip)),
            const SizedBox(height: 11),
          ],
        ],
      ),
    );
  }
}

class _TripHistoryCard extends StatelessWidget {
  const _TripHistoryCard({required this.trip, required this.onTap});

  final MunicipalTrip trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: AppColors.lime,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.route_rounded,
                    color: AppColors.deepGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.zone?.name ?? 'Servicio municipal',
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        trip.serviceDate == null
                            ? shortDate(trip.startedAt ?? DateTime.now())
                            : shortDate(trip.serviceDate!),
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 15,
                  color: AppColors.muted,
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 13),
              child: Divider(height: 1),
            ),
            Row(
              children: [
                _HistoryMetric(
                  icon: Icons.schedule_rounded,
                  label:
                      '${shortTime(trip.startedAt)} – ${shortTime(trip.finishedAt)}',
                ),
                const SizedBox(width: 8),
                _HistoryMetric(
                  icon: Icons.location_on_outlined,
                  label: '${trip.locationCount} puntos',
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: trip.inProgress ? AppColors.lime : AppColors.paper,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    trip.inProgress ? 'En curso' : 'Finalizado',
                    style: TextStyle(
                      color: trip.inProgress
                          ? AppColors.deepGreen
                          : AppColors.muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _HistoryMetric extends StatelessWidget {
  const _HistoryMetric({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 14, color: AppColors.green),
      const SizedBox(width: 5),
      Text(
        label,
        style: const TextStyle(
          color: AppColors.muted,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}
