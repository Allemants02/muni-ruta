import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/map/municipal_map_crs.dart';
import '../../core/models/municipal_models.dart';
import '../../core/network/api_client.dart';
import '../../core/services/device_location.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/municipal_widgets.dart';
import 'citizen_colors.dart';

class CitizenZonePickerScreen extends StatefulWidget {
  const CitizenZonePickerScreen({
    super.key,
    required this.api,
    this.initialZone,
  });

  final MunicipalApi api;
  final ServiceZone? initialZone;

  @override
  State<CitizenZonePickerScreen> createState() =>
      _CitizenZonePickerScreenState();
}

class _CitizenZonePickerScreenState extends State<CitizenZonePickerScreen> {
  List<ServiceZone> _zones = [];
  ServiceZone? _selected;
  LatLng? _devicePosition;
  bool _loading = true;
  bool _locating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadZones();
  }

  Future<void> _loadZones() async {
    try {
      final zones = await widget.api.citizenZones();
      if (!mounted) return;
      setState(() {
        _zones = zones;
        _selected = zones
            .where((zone) => zone.id == widget.initialZone?.id)
            .firstOrNull;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _loading = false;
        });
      }
    }
  }

  Future<void> _findCurrentZone() async {
    setState(() {
      _locating = true;
      _error = null;
    });
    try {
      final position = await DeviceLocation.current();
      final zone = await widget.api.locateCitizenZone(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      if (!mounted) return;
      setState(() {
        _selected = _zones.where((item) => item.id == zone.id).firstOrNull;
        _devicePosition = LatLng(position.latitude, position.longitude);
      });
      if (_selected == null) {
        setState(() => _error = 'La zona detectada ya no está disponible.');
      }
    } on DeviceLocationException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  List<LatLng> _coordinates(ServiceZone? zone) {
    final raw = zone?.coordinates;
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .where((point) => point['latitude'] is num && point['longitude'] is num)
        .map(
          (point) => LatLng(
            (point['latitude'] as num).toDouble(),
            (point['longitude'] as num).toDouble(),
          ),
        )
        .toList();
  }

  LatLng _center(List<LatLng> points) {
    if (_devicePosition != null) return _devicePosition!;
    if (points.isEmpty) return const LatLng(-6.776, -79.844);
    return LatLng(
      points.map((point) => point.latitude).reduce((a, b) => a + b) /
          points.length,
      points.map((point) => point.longitude).reduce((a, b) => a + b) /
          points.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final points = _coordinates(_selected);
    return Scaffold(
      backgroundColor: CitizenColors.background,
      appBar: AppBar(
        backgroundColor: CitizenColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Selecciona tu zona'),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: _loading
          ? const LoadingView(color: CitizenColors.primary)
          : Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: FlutterMap(
                      options: MapOptions(
                        crs: const MunicipalMapCrs(),
                        initialCenter: _center(points),
                        initialZoom: points.isEmpty ? 12 : 14,
                        initialCameraFit: points.length > 1
                            ? CameraFit.bounds(
                                bounds: LatLngBounds.fromPoints(points),
                                padding: const EdgeInsets.all(28),
                                maxZoom: 15,
                              )
                            : null,
                      ),
                      key: ValueKey(
                        '${_selected?.id}-${_devicePosition?.latitude}-${_devicePosition?.longitude}',
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName:
                              'pe.gob.municipalidad.rsu_movil',
                        ),
                        if (points.length >= 3)
                          PolygonLayer(
                            drawInSingleWorld: true,
                            polygons: [
                              Polygon(
                                points: points,
                                color: CitizenColors.primary.withValues(
                                  alpha: 0.18,
                                ),
                                borderColor: CitizenColors.primary,
                                borderStrokeWidth: 3,
                              ),
                            ],
                          ),
                        if (_devicePosition case final position?)
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: position,
                                width: 24,
                                height: 24,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: CitizenColors.primary,
                                      width: 4,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        RichAttributionWidget(
                          alignment: AttributionAlignment.bottomLeft,
                          attributions: [
                            TextSourceAttribution(
                              'OpenStreetMap contributors',
                              onTap: () {},
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(22),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _locating ? null : _findCurrentZone,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: CitizenColors.primary,
                          side: BorderSide(
                            color: CitizenColors.primary.withValues(alpha: 0.4),
                          ),
                        ),
                        icon: _locating
                            ? const SizedBox(
                                width: 17,
                                height: 17,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.my_location_rounded),
                        label: const Text('Encontrar mi ubicación'),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<ServiceZone>(
                        initialValue: _selected,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Zona municipal',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        items: _zones
                            .map(
                              (zone) => DropdownMenuItem(
                                value: zone,
                                child: Text(zone.name),
                              ),
                            )
                            .toList(),
                        onChanged: (zone) => setState(() => _selected = zone),
                      ),
                      if (_selected != null) ...[
                        const SizedBox(height: 8),
                        if (_selected!.description.isNotEmpty)
                          Text(
                            _selected!.description,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: CitizenColors.dark,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        if (_selected!.locationLabel.isNotEmpty)
                          const SizedBox(height: 4),
                        Text(
                          _selected!.locationLabel,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.red),
                        ),
                      ],
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _selected == null
                            ? null
                            : () => Navigator.pop(context, _selected),
                        style: FilledButton.styleFrom(
                          backgroundColor: CitizenColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Seleccionar esta zona'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
