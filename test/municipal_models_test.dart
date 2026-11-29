import 'package:flutter_test/flutter_test.dart';
import 'package:rsu_movil/core/models/municipal_models.dart';

void main() {
  test('perfil ciudadano restaura la zona y muestra el nombre completo', () {
    final citizen = CitizenProfile.fromJson({
      'id': 5,
      'dni': '12345678',
      'name': 'Rosa',
      'surnames': 'Pérez Soto',
      'email': 'rosa@example.test',
      'zone': {
        'id': 7,
        'name': 'Zona Centro',
        'district': 'Centro',
        'description': 'Comprende los sectores A y B.',
        'coordinates': [
          {'latitude': -12.04, 'longitude': -77.05},
        ],
      },
    });

    expect(citizen.fullName, 'Rosa Pérez Soto');
    expect(citizen.zone?.name, 'Zona Centro');
    expect(citizen.zone?.description, 'Comprende los sectores A y B.');
    expect(citizen.copyWith().zone?.id, 7);
  });

  test('programación convierte cuadrilla, asistencia y zona municipal', () {
    final schedule = ServiceSchedule.fromJson({
      'id': 42,
      'date': '2026-11-06',
      'status': 'Programado',
      'shift': {'id': 1, 'name': 'Turno mañana', 'starts_at': '06:00:00'},
      'service_zone': {
        'id': 7,
        'name': 'Zona Centro',
        'district': 'José Leonardo Ortiz',
        'description': 'Comprende los sectores A, B y C.',
        'coordinates': [
          {'latitude': -6.75, 'longitude': -79.84},
          {'latitude': -6.76, 'longitude': -79.83},
          {'latitude': -6.77, 'longitude': -79.85},
        ],
      },
      'vehicle': {'id': 3, 'code': 'MUNI-001', 'name': 'Recolector'},
      'driver': {'id': 9, 'name': 'Ana Pérez', 'license': 'A12345678'},
      'crew': [
        {'id': 12, 'name': 'Luis Díaz'},
      ],
      'attendance': [
        {'employee_id': 9, 'status': 'Presente', 'time': '06:05:00'},
        {'employee_id': 12, 'status': 'Ausente', 'time': '06:05:00'},
      ],
      'trip': null,
    });

    expect(schedule.id, 42);
    expect(schedule.driverName, 'Ana Pérez');
    expect(schedule.assignedCrew, hasLength(2));
    expect(schedule.attendanceComplete, isTrue);
    expect(schedule.attendanceFor(12), 'Ausente');
    expect(schedule.zone.coordinates, isA<List<dynamic>>());
    expect(schedule.zone.locationLabel, 'José Leonardo Ortiz');
    expect(schedule.zone.description, 'Comprende los sectores A, B y C.');
    expect(schedule.hasTrip, isFalse);
  });

  test('detalle de recorrido lee ubicación GPS y estado del servicio', () {
    final trip = MunicipalTrip.fromJson({
      'id': 8,
      'status': 'completed',
      'started_at': '2026-11-06T11:00:00.000000Z',
      'finished_at': '2026-11-06T12:00:00.000000Z',
      'service': {
        'schedule_id': 42,
        'date': '2026-11-06',
        'shift': 'Turno mañana',
        'zone': {'id': 7, 'name': 'Zona Centro'},
        'vehicle': {'code': 'MUNI-001', 'name': 'Recolector'},
      },
      'start': {'latitude': -6.75, 'longitude': -79.84},
      'finish': {'latitude': -6.76, 'longitude': -79.83},
      'locations': [
        {
          'latitude': -6.75,
          'longitude': -79.84,
          'accuracy_meters': 7,
          'recorded_at': '2026-11-06T11:00:00.000000Z',
        },
      ],
      'location_count': 1,
      'average_rating': 4.5,
      'rating_count': 2,
      'my_rating': {'rating': 5, 'comment': 'Buen servicio'},
      'driver': {'name': 'Juan Pérez'},
      'crew': [
        {'name': 'Carlos López'},
      ],
    });

    expect(trip.inProgress, isFalse);
    expect(trip.zone?.name, 'Zona Centro');
    expect(trip.locations, hasLength(1));
    expect(trip.locations.single.latitude, -6.75);
    expect(trip.locationCount, 1);
    expect(trip.start?.longitude, -79.84);
    expect(trip.averageRating, 4.5);
    expect(trip.ratingCount, 2);
    expect(trip.myRating, 5);
    expect(trip.myRatingComment, 'Buen servicio');
    expect(trip.driverName, 'Juan Pérez');
    expect(trip.crewNames, ['Carlos López']);
  });
}
