import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/map/municipal_map_crs.dart';
import '../../core/models/municipal_models.dart';
import '../../core/theme/app_theme.dart';

class TripMapView extends StatelessWidget {
  const TripMapView({
    super.key,
    required this.trip,
    this.zone,
    this.currentPosition,
    this.height = 330,
  });

  final MunicipalTrip? trip;
  final ServiceZone? zone;
  final LatLng? currentPosition;
  final double height;

  @override
  Widget build(BuildContext context) {
    final track =
        trip?.locations
            .map((point) => LatLng(point.latitude, point.longitude))
            .toList() ??
        <LatLng>[];
    final polygonPoints = _zoneCoordinates(zone?.coordinates);
    final start = trip?.start == null
        ? null
        : LatLng(trip!.start!.latitude, trip!.start!.longitude);
    final finish = trip?.finish == null
        ? null
        : LatLng(trip!.finish!.latitude, trip!.finish!.longitude);
    final center = _center(track, start, currentPosition, polygonPoints);
    final bounds = [
      ...track,
      ?start,
      ?finish,
      ?currentPosition,
      ...polygonPoints,
    ];
    final cameraFit = bounds.length > 1
        ? CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(bounds),
            padding: const EdgeInsets.all(44),
            maxZoom: 16,
          )
        : null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(23),
      child: SizedBox(
        height: height,
        child: FlutterMap(
          options: MapOptions(
            crs: const MunicipalMapCrs(),
            initialCenter: center,
            initialZoom: 14.5,
            initialCameraFit: cameraFit,
            minZoom: 3,
            maxZoom: 18,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'pe.gob.municipalidad.rsu_movil',
            ),
            if (polygonPoints.length >= 3)
              PolygonLayer(
                drawInSingleWorld: true,
                polygons: <Polygon<Object>>[
                  Polygon<Object>(
                    points: polygonPoints,
                    color: AppColors.mint.withValues(alpha: 0.18),
                    borderColor: AppColors.green,
                    borderStrokeWidth: 2,
                  ),
                ],
              ),
            if (track.length > 1)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: track,
                    strokeWidth: 5,
                    color: AppColors.green,
                    borderStrokeWidth: 2,
                    borderColor: Colors.white,
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                if (start != null)
                  Marker(
                    point: start,
                    width: 38,
                    height: 38,
                    child: const _MapPin(
                      icon: Icons.flag_rounded,
                      color: AppColors.deepGreen,
                    ),
                  ),
                if (finish != null)
                  Marker(
                    point: finish,
                    width: 38,
                    height: 38,
                    child: const _MapPin(
                      icon: Icons.check_rounded,
                      color: AppColors.amber,
                    ),
                  ),
                if (track.isNotEmpty && trip?.inProgress == true)
                  Marker(
                    point: track.last,
                    width: 42,
                    height: 42,
                    child: const _MapPin(
                      icon: Icons.local_shipping_rounded,
                      color: AppColors.green,
                      large: true,
                    ),
                  ),
                if (currentPosition case final position?)
                  Marker(
                    point: position,
                    width: 26,
                    height: 26,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.blue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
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
    );
  }

  List<LatLng> _zoneCoordinates(Object? raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map((point) {
          final latitude = point['latitude'];
          final longitude = point['longitude'];
          if (latitude is! num || longitude is! num) return null;
          return LatLng(latitude.toDouble(), longitude.toDouble());
        })
        .whereType<LatLng>()
        .toList();
  }

  LatLng _center(
    List<LatLng> track,
    LatLng? start,
    LatLng? currentPosition,
    List<LatLng> polygon,
  ) {
    if (track.isNotEmpty) return track.last;
    if (start != null) return start;
    if (currentPosition != null) return currentPosition;
    if (polygon.isNotEmpty) {
      final latitude =
          polygon.map((point) => point.latitude).reduce((a, b) => a + b) /
          polygon.length;
      final longitude =
          polygon.map((point) => point.longitude).reduce((a, b) => a + b) /
          polygon.length;
      return LatLng(latitude, longitude);
    }
    return const LatLng(-6.776, -79.844);
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({required this.icon, required this.color, this.large = false});

  final IconData icon;
  final Color color;
  final bool large;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 9,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Icon(icon, size: large ? 20 : 17, color: Colors.white),
  );
}
