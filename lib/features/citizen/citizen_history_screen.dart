import 'package:flutter/material.dart';

import '../../core/data/session_store.dart';
import '../../core/models/municipal_models.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/municipal_widgets.dart';
import 'citizen_colors.dart';
import 'citizen_trip_detail_screen.dart';

class CitizenHistoryScreen extends StatefulWidget {
  const CitizenHistoryScreen({super.key, required this.session});

  final SessionStore session;

  @override
  State<CitizenHistoryScreen> createState() => _CitizenHistoryScreenState();
}

class _CitizenHistoryScreenState extends State<CitizenHistoryScreen> {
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
      final trips = (await widget.session.api.citizenTrips())
          .where((trip) => !trip.inProgress)
          .toList();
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
      final trip = await widget.session.api.citizenTrip(summary.id);
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) =>
              CitizenTripDetailScreen(session: widget.session, trip: trip),
        ),
      );
      if (mounted) await _load();
    } on ApiException catch (error) {
      if (mounted) showMunicipalMessage(context, error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const LoadingView(color: CitizenColors.primary);
    if (_error != null && _trips.isEmpty) {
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
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            'Historial de recorridos',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: CitizenColors.dark,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Servicios realizados en tu zona.',
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 15),
          if (_trips.isEmpty)
            const EmptyState(
              icon: Icons.route_outlined,
              title: 'Aún no hay recorridos',
              message:
                  'Cuando se complete un servicio en tu zona, aparecerá aquí.',
              iconBackgroundColor: CitizenColors.pale,
              iconColor: CitizenColors.primary,
            )
          else
            for (final trip in _trips) ...[
              _CitizenTripCard(trip: trip, onTap: () => _openTrip(trip)),
              const SizedBox(height: 10),
            ],
          if (_error != null)
            Text(_error!, style: const TextStyle(color: AppColors.red)),
        ],
      ),
    );
  }
}

class _CitizenTripCard extends StatelessWidget {
  const _CitizenTripCard({required this.trip, required this.onTap});

  final MunicipalTrip trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      onTap: onTap,
      leading: const CircleAvatar(
        backgroundColor: CitizenColors.pale,
        foregroundColor: CitizenColors.primary,
        child: Icon(Icons.route_rounded),
      ),
      title: Text(
        trip.zone?.name ?? 'Servicio municipal',
        style: const TextStyle(
          color: CitizenColors.dark,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              shortDate(trip.serviceDate ?? trip.startedAt ?? DateTime.now()),
            ),
            Text(
              '${trip.shiftName ?? 'Turno'} · ${trip.vehicleName ?? 'Vehículo municipal'}',
            ),
            if (trip.averageRating != null)
              Text(
                '★ ${trip.averageRating!.toStringAsFixed(1)} (${trip.ratingCount})',
                style: const TextStyle(color: CitizenColors.primary),
              ),
          ],
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            trip.inProgress
                ? Icons.radio_button_checked
                : Icons.check_circle_rounded,
            color: trip.inProgress ? CitizenColors.primary : Colors.green,
            size: 18,
          ),
          const SizedBox(height: 3),
          Text(
            trip.inProgress ? 'En curso' : 'Finalizado',
            style: const TextStyle(fontSize: 10),
          ),
        ],
      ),
    ),
  );
}
