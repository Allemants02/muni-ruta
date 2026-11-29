import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/data/session_store.dart';
import '../../core/models/municipal_models.dart';
import '../../core/network/api_client.dart';
import '../../core/services/device_location.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/municipal_widgets.dart';
import 'trip_map_view.dart';

class TripTrackingScreen extends StatefulWidget {
  const TripTrackingScreen({
    super.key,
    required this.session,
    required this.trip,
    required this.onChanged,
  });

  final SessionStore session;
  final MunicipalTrip trip;
  final VoidCallback onChanged;

  @override
  State<TripTrackingScreen> createState() => _TripTrackingScreenState();
}

class _TripTrackingScreenState extends State<TripTrackingScreen> {
  late MunicipalTrip _trip;
  Timer? _timer;
  bool _finishing = false;
  String? _locationStatus;
  DateTime? _lastRecorded;

  bool get _inProgress => _trip.inProgress;

  @override
  void initState() {
    super.initState();
    _trip = widget.trip;
    if (_inProgress) {
      _timer = Timer.periodic(
        const Duration(seconds: 30),
        (_) => _recordPosition(),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _recordPosition() async {
    if (!_inProgress || _finishing) return;
    try {
      final position = await DeviceLocation.current();
      await widget.session.api.recordLocation(
        _trip.id,
        latitude: position.latitude,
        longitude: position.longitude,
        accuracyMeters: position.accuracy,
      );
      if (!mounted) return;
      setState(() {
        _lastRecorded = DateTime.now();
        _locationStatus = null;
        _trip = MunicipalTrip(
          id: _trip.id,
          status: _trip.status,
          startedAt: _trip.startedAt,
          finishedAt: _trip.finishedAt,
          scheduleId: _trip.scheduleId,
          serviceDate: _trip.serviceDate,
          shiftName: _trip.shiftName,
          zone: _trip.zone,
          vehicleCode: _trip.vehicleCode,
          vehicleName: _trip.vehicleName,
          start: _trip.start,
          finish: _trip.finish,
          locations: [
            ..._trip.locations,
            TripPoint(
              latitude: position.latitude,
              longitude: position.longitude,
              accuracyMeters: position.accuracy,
              recordedAt: DateTime.now(),
            ),
          ],
          locationCount: _trip.locationCount + 1,
        );
      });
    } on DeviceLocationException catch (error) {
      if (mounted) setState(() => _locationStatus = error.message);
    } on ApiException catch (error) {
      if (mounted) setState(() => _locationStatus = error.message);
    }
  }

  Future<void> _finishTrip() async {
    setState(() => _finishing = true);
    try {
      final position = await DeviceLocation.current();
      final completed = await widget.session.api.finishTrip(
        _trip.id,
        latitude: position.latitude,
        longitude: position.longitude,
        accuracyMeters: position.accuracy,
      );
      if (!mounted) return;
      _timer?.cancel();
      setState(() {
        _trip = completed;
        _locationStatus = null;
      });
      widget.onChanged();
      showMunicipalMessage(context, 'Recorrido municipal finalizado.');
    } on DeviceLocationException catch (error) {
      if (mounted) showMunicipalMessage(context, error.message);
    } on ApiException catch (error) {
      if (mounted) showMunicipalMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _finishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _inProgress ? 'Recorrido en curso' : 'Detalle del recorrido',
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar mapa',
            onPressed: _inProgress ? _recordPosition : null,
            icon: const Icon(Icons.my_location_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 26),
        children: [
          TripMapView(
            trip: _trip,
            zone: _trip.zone,
            height: MediaQuery.sizeOf(context).height * 0.48,
          ),
          const SizedBox(height: 18),
          _TripStatusCard(trip: _trip),
          const SizedBox(height: 12),
          _TripInfoPanel(trip: _trip, lastRecorded: _lastRecorded),
          if (_locationStatus != null) ...[
            const SizedBox(height: 11),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEFED),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_off_outlined,
                    color: AppColors.red,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _locationStatus!,
                      style: const TextStyle(
                        color: AppColors.red,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_inProgress) ...[
            const SizedBox(height: 17),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.green,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mantén esta pantalla abierta durante el recorrido para enviar puntos GPS cada 30 segundos.',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 17),
            ElevatedButton(
              onPressed: _finishing ? null : _finishTrip,
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
              child: _finishing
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
                        Icon(Icons.flag_rounded, size: 19),
                        SizedBox(width: 9),
                        Text('Finalizar recorrido'),
                      ],
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TripStatusCard extends StatelessWidget {
  const _TripStatusCard({required this.trip});

  final MunicipalTrip trip;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: trip.inProgress
            ? [AppColors.deepGreen, AppColors.green]
            : [AppColors.ink, const Color(0xFF35515B)],
      ),
      borderRadius: BorderRadius.circular(21),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              trip.inProgress
                  ? Icons.radio_button_checked
                  : Icons.check_circle_rounded,
              color: AppColors.lime,
              size: 17,
            ),
            const SizedBox(width: 8),
            Text(
              trip.inProgress ? 'EN RECORRIDO' : 'SERVICIO FINALIZADO',
              style: const TextStyle(
                color: AppColors.lime,
                fontSize: 10,
                letterSpacing: 1,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          trip.zone?.name ?? 'Servicio municipal',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          trip.zone?.locationLabel ?? 'Servicio de recolección',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.77),
            fontSize: 12,
          ),
        ),
      ],
    ),
  );
}

class _TripInfoPanel extends StatelessWidget {
  const _TripInfoPanel({required this.trip, required this.lastRecorded});

  final MunicipalTrip trip;
  final DateTime? lastRecorded;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _TripInfoRow(
            icon: Icons.schedule_rounded,
            label: 'Inicio',
            value: shortTime(trip.startedAt),
          ),
          const Divider(height: 20),
          _TripInfoRow(
            icon: Icons.flag_outlined,
            label: 'Fin',
            value: shortTime(trip.finishedAt),
          ),
          const Divider(height: 20),
          _TripInfoRow(
            icon: Icons.location_on_outlined,
            label: 'Puntos GPS',
            value: '${trip.locationCount}',
          ),
          if (lastRecorded != null) ...[
            const Divider(height: 20),
            _TripInfoRow(
              icon: Icons.sync_rounded,
              label: 'Último envío',
              value: shortTime(lastRecorded),
            ),
          ],
          if (trip.vehicleCode?.isNotEmpty == true) ...[
            const Divider(height: 20),
            _TripInfoRow(
              icon: Icons.local_shipping_outlined,
              label: 'Unidad',
              value: '${trip.vehicleCode} · ${trip.vehicleName}',
            ),
          ],
        ],
      ),
    ),
  );
}

class _TripInfoRow extends StatelessWidget {
  const _TripInfoRow({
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
      Icon(icon, color: AppColors.green, size: 18),
      const SizedBox(width: 10),
      Text(label, style: const TextStyle(color: AppColors.muted)),
      const Spacer(),
      Text(
        value,
        style: const TextStyle(
          color: AppColors.ink,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}
