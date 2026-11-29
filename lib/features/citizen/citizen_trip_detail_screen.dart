import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../core/data/session_store.dart';
import '../../core/models/municipal_models.dart';
import '../../core/network/api_client.dart';
import '../../core/services/device_location.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/municipal_widgets.dart';
import '../map/trip_map_view.dart';
import 'citizen_colors.dart';

class CitizenTripDetailScreen extends StatefulWidget {
  const CitizenTripDetailScreen({
    super.key,
    required this.session,
    required this.trip,
  });

  final SessionStore session;
  final MunicipalTrip trip;

  @override
  State<CitizenTripDetailScreen> createState() =>
      _CitizenTripDetailScreenState();
}

class _CitizenTripDetailScreenState extends State<CitizenTripDetailScreen> {
  late MunicipalTrip _trip;
  Timer? _timer;
  Timer? _locationTimer;
  LatLng? _currentPosition;
  bool _refreshing = false;
  bool _locating = false;
  String? _error;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    _trip = widget.trip;
    if (_trip.inProgress) {
      _timer = Timer.periodic(const Duration(seconds: 15), (_) => _refresh());
      _refresh();
      _refreshCurrentPosition();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _locationTimer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    try {
      final trip = await widget.session.api.citizenTrip(_trip.id);
      if (!mounted) return;
      setState(() {
        _trip = trip;
        _error = null;
      });
      if (!trip.inProgress) {
        _timer?.cancel();
        _locationTimer?.cancel();
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      _refreshing = false;
    }
  }

  Future<void> _refreshCurrentPosition() async {
    if (_locating || !mounted) return;
    _locating = true;
    try {
      final position = await DeviceLocation.current();
      if (!mounted) return;
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _locationError = null;
      });
      _locationTimer ??= Timer.periodic(
        const Duration(seconds: 30),
        (_) => _refreshCurrentPosition(),
      );
    } on DeviceLocationException catch (error) {
      if (!mounted) return;
      setState(() => _locationError = error.message);
      _locationTimer?.cancel();
    } on TimeoutException {
      if (mounted) {
        setState(
          () => _locationError =
              'No se pudo actualizar tu ubicación; se seguirá mostrando el recorrido.',
        );
      }
    } finally {
      _locating = false;
    }
  }

  Future<void> _rateTrip() async {
    final result = await Navigator.of(context).push<(int, String)>(
      MaterialPageRoute(builder: (_) => _CitizenRatingScreen(trip: _trip)),
    );
    if (result == null) return;

    try {
      await widget.session.api.rateCitizenTrip(
        _trip.id,
        rating: result.$1,
        comment: result.$2.trim().isEmpty ? null : result.$2.trim(),
      );
      await _refresh();
      if (mounted) {
        showMunicipalMessage(context, 'Gracias por calificar el servicio.');
      }
    } on ApiException catch (error) {
      if (mounted) showMunicipalMessage(context, error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final trip = _trip;
    return Scaffold(
      backgroundColor: CitizenColors.background,
      appBar: AppBar(
        backgroundColor: CitizenColors.primary,
        foregroundColor: Colors.white,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        title: Text(
          trip.inProgress
              ? 'Seguimiento del recorrido'
              : 'Detalle del recorrido',
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar recorrido',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          TripMapView(
            key: ValueKey(
              '${trip.id}-${trip.locationCount}-'
              '${_currentPosition?.latitude}-${_currentPosition?.longitude}',
            ),
            trip: trip,
            zone: trip.zone,
            currentPosition: _currentPosition,
            height: MediaQuery.sizeOf(context).height * 0.43,
          ),
          if (trip.inProgress) ...[
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: [
                if (_currentPosition != null)
                  const _MapLegendItem(
                    icon: Icons.my_location_rounded,
                    color: CitizenColors.primary,
                    label: 'Tu ubicación',
                  ),
                const _MapLegendItem(
                  icon: Icons.local_shipping_rounded,
                  color: AppColors.green,
                  label: 'Camión recolector',
                ),
                const _MapLegendItem(
                  icon: Icons.route_rounded,
                  color: AppColors.green,
                  label: 'Recorrido',
                ),
              ],
            ),
          ],
          if (_locationError != null) ...[
            const SizedBox(height: 8),
            Text(
              'Tu ubicación no está disponible: $_locationError',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        trip.inProgress
                            ? Icons.radio_button_checked
                            : Icons.check_circle_rounded,
                        color: trip.inProgress
                            ? CitizenColors.primary
                            : Colors.green,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          trip.inProgress ? 'En curso' : 'Finalizado',
                          style: const TextStyle(
                            color: CitizenColors.dark,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        shortDate(
                          trip.serviceDate ?? trip.startedAt ?? DateTime.now(),
                        ),
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  if (trip.zone != null)
                    _TripInfoLine(
                      icon: Icons.location_on_outlined,
                      label: 'Zona',
                      value: trip.zone!.name,
                    ),
                  if (trip.inProgress)
                    _TripInfoLine(
                      icon: Icons.access_time_rounded,
                      label: 'Actualizado',
                      value: trip.locations.isEmpty
                          ? 'Esperando ubicación'
                          : shortTime(trip.locations.last.recordedAt),
                    ),
                  _TripInfoLine(
                    icon: Icons.schedule_rounded,
                    label: 'Turno',
                    value: trip.shiftName ?? 'No disponible',
                  ),
                  _TripInfoLine(
                    icon: Icons.local_shipping_outlined,
                    label: 'Vehículo',
                    value: '${trip.vehicleCode ?? ''} ${trip.vehicleName ?? ''}'
                        .trim(),
                  ),
                  if (trip.driverName != null)
                    _TripInfoLine(
                      icon: Icons.person_outline_rounded,
                      label: 'Conductor',
                      value: trip.driverName!,
                    ),
                  if (trip.crewNames.isNotEmpty)
                    _TripInfoLine(
                      icon: Icons.groups_outlined,
                      label: 'Ayudantes',
                      value: trip.crewNames.join(', '),
                    ),
                  _TripInfoLine(
                    icon: Icons.location_on_outlined,
                    label: 'Puntos del recorrido',
                    value: '${trip.locationCount}',
                  ),
                  _TripInfoLine(
                    icon: Icons.timer_outlined,
                    label: 'Inicio',
                    value: shortTime(trip.startedAt),
                  ),
                  _TripInfoLine(
                    icon: Icons.flag_outlined,
                    label: 'Fin',
                    value: shortTime(trip.finishedAt),
                  ),
                ],
              ),
            ),
          ),
          if (trip.inProgress) ...[
            const SizedBox(height: 8),
            const Text(
              'El mapa se actualiza automáticamente cada 15 segundos.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: const TextStyle(color: AppColors.red)),
          ],
          if (!trip.inProgress) ...[
            const SizedBox(height: 12),
            _RatingSummary(trip: trip),
            if (trip.myRating == null) ...[
              const SizedBox(height: 10),
              FilledButton(
                onPressed: _rateTrip,
                style: FilledButton.styleFrom(
                  backgroundColor: CitizenColors.primary,
                  minimumSize: const Size.fromHeight(48),
                ),
                child: const Text('Calificar servicio'),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _RatingSummary extends StatelessWidget {
  const _RatingSummary({required this.trip});

  final MunicipalTrip trip;

  @override
  Widget build(BuildContext context) {
    if (trip.myRating == null && trip.averageRating == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: CitizenColors.pale,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (trip.averageRating != null)
            Text(
              'Calificación: ${trip.averageRating!.toStringAsFixed(1)} / 5 (${trip.ratingCount})',
              style: const TextStyle(
                color: CitizenColors.dark,
                fontWeight: FontWeight.w800,
              ),
            ),
          if (trip.myRating != null) ...[
            const SizedBox(height: 5),
            Text('Tu calificación: ${trip.myRating} / 5'),
            if (trip.myRatingComment?.isNotEmpty == true)
              Text('Comentario: ${trip.myRatingComment}'),
          ],
        ],
      ),
    );
  }
}

class _TripInfoLine extends StatelessWidget {
  const _TripInfoLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Icon(icon, size: 18, color: CitizenColors.primary),
        const SizedBox(width: 9),
        SizedBox(
          width: 122,
          child: Text(
            '$label:',
            style: const TextStyle(color: AppColors.muted),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: CitizenColors.dark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

class _MapLegendItem extends StatelessWidget {
  const _MapLegendItem({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(fontSize: 12)),
    ],
  );
}

class _CitizenRatingScreen extends StatefulWidget {
  const _CitizenRatingScreen({required this.trip});

  final MunicipalTrip trip;

  @override
  State<_CitizenRatingScreen> createState() => _CitizenRatingScreenState();
}

class _CitizenRatingScreenState extends State<_CitizenRatingScreen> {
  final _comment = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    return Scaffold(
      backgroundColor: CitizenColors.background,
      appBar: AppBar(
        backgroundColor: CitizenColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Calificar servicio'),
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
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF2EAA63),
                    size: 46,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    '¡Recorrido finalizado!',
                    style: TextStyle(
                      color: CitizenColors.dark,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Text(
                    'Gracias por tu colaboración.',
                    style: TextStyle(color: AppColors.muted),
                  ),
                  const Divider(height: 24),
                  _TripInfoLine(
                    icon: Icons.calendar_month_rounded,
                    label: 'Fecha',
                    value: shortDate(
                      trip.serviceDate ?? trip.startedAt ?? DateTime.now(),
                    ),
                  ),
                  _TripInfoLine(
                    icon: Icons.schedule_rounded,
                    label: 'Turno',
                    value: trip.shiftName ?? 'No disponible',
                  ),
                  _TripInfoLine(
                    icon: Icons.local_shipping_outlined,
                    label: 'Vehículo',
                    value: '${trip.vehicleCode ?? ''} ${trip.vehicleName ?? ''}'
                        .trim(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            '¿Cómo calificas el servicio?',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: CitizenColors.dark,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              5,
              (index) => IconButton(
                onPressed: () => setState(() => _rating = index + 1),
                icon: Icon(
                  index < _rating ? Icons.star_rounded : Icons.star_outline,
                  color: const Color(0xFFF2B431),
                  size: 35,
                ),
              ),
            ),
          ),
          TextField(
            controller: _comment,
            maxLines: 3,
            maxLength: 1000,
            decoration: const InputDecoration(
              hintText: 'Escribe tu comentario (opcional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: () => Navigator.pop(context, (_rating, _comment.text)),
            style: FilledButton.styleFrom(
              backgroundColor: CitizenColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text('Enviar valoración'),
          ),
        ],
      ),
    );
  }
}
