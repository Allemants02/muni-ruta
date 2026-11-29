class CitizenProfile {
  const CitizenProfile({
    required this.id,
    required this.dni,
    required this.name,
    required this.surnames,
    required this.email,
    this.zone,
  });

  final int id;
  final String dni;
  final String name;
  final String surnames;
  final String email;
  final ServiceZone? zone;

  String get fullName => '$name $surnames'.trim();

  CitizenProfile copyWith({ServiceZone? zone}) => CitizenProfile(
    id: id,
    dni: dni,
    name: name,
    surnames: surnames,
    email: email,
    zone: zone ?? this.zone,
  );

  factory CitizenProfile.fromJson(Map<String, dynamic> json) {
    final rawZone = json['zone'];
    return CitizenProfile(
      id: _asInt(json['id']),
      dni: json['dni'] as String? ?? '',
      name: json['name'] as String? ?? '',
      surnames: json['surnames'] as String? ?? '',
      email: json['email'] as String? ?? '',
      zone: rawZone is Map<String, dynamic>
          ? ServiceZone.fromJson(rawZone)
          : null,
    );
  }
}

class Driver {
  const Driver({
    required this.id,
    required this.names,
    required this.lastNames,
    required this.email,
    this.phone,
    this.license,
    this.photoUrl,
    this.employeeType,
  });

  final int id;
  final String names;
  final String lastNames;
  final String email;
  final String? phone;
  final String? license;
  final String? photoUrl;
  final String? employeeType;

  String get fullName => '$names $lastNames'.trim();
  String get firstName => names.split(' ').first;

  factory Driver.fromJson(Map<String, dynamic> json) => Driver(
    id: _asInt(json['id']),
    names: json['names'] as String? ?? '',
    lastNames: json['last_names'] as String? ?? '',
    email: json['email'] as String? ?? '',
    phone: json['phone'] as String?,
    license: json['license'] as String?,
    photoUrl: json['photo_url'] as String?,
    employeeType: json['employee_type'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'names': names,
    'last_names': lastNames,
    'email': email,
    'phone': phone,
    'license': license,
    'photo_url': photoUrl,
    'employee_type': employeeType,
  };
}

class CrewMember {
  const CrewMember({
    required this.id,
    required this.name,
    this.status,
    this.time,
  });

  final int id;
  final String name;
  final String? status;
  final String? time;

  factory CrewMember.fromJson(Map<String, dynamic> json) => CrewMember(
    id: _asInt(json['id'] ?? json['employee_id']),
    name: json['name'] as String? ?? json['employee_name'] as String? ?? '',
    status: json['status'] as String?,
    time: json['time'] as String?,
  );
}

class ServiceZone {
  const ServiceZone({
    required this.id,
    required this.name,
    this.department = '',
    this.province = '',
    this.district = '',
    this.description = '',
    this.coordinates,
  });

  final int id;
  final String name;
  final String department;
  final String province;
  final String district;
  final String description;
  final Object? coordinates;

  String get locationLabel => [
    district,
    province,
    department,
  ].where((part) => part.isNotEmpty).join(', ');

  factory ServiceZone.fromJson(Map<String, dynamic> json) => ServiceZone(
    id: _asInt(json['id']),
    name: json['name'] as String? ?? 'Zona municipal',
    department: json['department'] as String? ?? '',
    province: json['province'] as String? ?? '',
    district: json['district'] as String? ?? '',
    description: json['description'] as String? ?? '',
    coordinates: json['coordinates'],
  );
}

class ServiceSchedule {
  const ServiceSchedule({
    required this.id,
    required this.date,
    required this.status,
    required this.shiftName,
    required this.zone,
    required this.vehicleCode,
    required this.vehicleName,
    required this.driverId,
    required this.driverName,
    required this.crew,
    required this.attendance,
    required this.trip,
    this.startsAt,
    this.endsAt,
    this.observations,
    this.driverLicense,
  });

  final int id;
  final DateTime date;
  final String status;
  final String shiftName;
  final String? startsAt;
  final String? endsAt;
  final ServiceZone zone;
  final String vehicleCode;
  final String vehicleName;
  final int driverId;
  final String driverName;
  final String? driverLicense;
  final List<CrewMember> crew;
  final List<CrewMember> attendance;
  final MunicipalTrip? trip;
  final String? observations;

  bool get isToday => _sameDay(date, DateTime.now());
  bool get attendanceComplete => assignedCrew.length == attendance.length;
  bool get hasTrip => trip != null;

  List<CrewMember> get assignedCrew {
    final driver = CrewMember(id: driverId, name: driverName);
    return [driver, ...crew];
  }

  String? attendanceFor(int employeeId) {
    for (final record in attendance) {
      if (record.id == employeeId) return record.status;
    }
    return null;
  }

  factory ServiceSchedule.fromJson(Map<String, dynamic> json) {
    final driver = _asMap(json['driver']);
    final shift = _asMap(json['shift']);
    final vehicle = _asMap(json['vehicle']);
    final crew = _asList(json['crew']).map(CrewMember.fromJson).toList();
    final attendance = _asList(
      json['attendance'],
    ).map(CrewMember.fromJson).toList();
    final rawTrip = json['trip'];

    return ServiceSchedule(
      id: _asInt(json['id']),
      date: _parseDate(json['date']),
      status: json['status'] as String? ?? 'Programado',
      shiftName: shift['name'] as String? ?? 'Turno asignado',
      startsAt: shift['starts_at'] as String?,
      endsAt: shift['ends_at'] as String?,
      zone: ServiceZone.fromJson(_asMap(json['service_zone'])),
      vehicleCode: vehicle['code'] as String? ?? '',
      vehicleName: vehicle['name'] as String? ?? 'Unidad municipal',
      driverId: _asInt(driver['id']),
      driverName: driver['name'] as String? ?? '',
      driverLicense: driver['license'] as String?,
      crew: crew,
      attendance: attendance,
      trip: rawTrip is Map<String, dynamic>
          ? MunicipalTrip.fromJson(rawTrip)
          : null,
      observations: json['observations'] as String?,
    );
  }
}

class TripPoint {
  const TripPoint({
    required this.latitude,
    required this.longitude,
    this.accuracyMeters,
    this.recordedAt,
  });

  final double latitude;
  final double longitude;
  final double? accuracyMeters;
  final DateTime? recordedAt;

  factory TripPoint.fromJson(Map<String, dynamic> json) => TripPoint(
    latitude: _asDouble(json['latitude']),
    longitude: _asDouble(json['longitude']),
    accuracyMeters: json['accuracy_meters'] == null
        ? null
        : _asDouble(json['accuracy_meters']),
    recordedAt: _parseDateTime(json['recorded_at']),
  );
}

class MunicipalTrip {
  const MunicipalTrip({
    required this.id,
    required this.status,
    required this.startedAt,
    this.finishedAt,
    this.scheduleId,
    this.serviceDate,
    this.shiftName,
    this.zone,
    this.vehicleCode,
    this.vehicleName,
    this.start,
    this.finish,
    this.locations = const [],
    this.locationCount = 0,
    this.averageRating,
    this.ratingCount = 0,
    this.myRating,
    this.myRatingComment,
    this.driverName,
    this.crewNames = const [],
  });

  final int id;
  final String status;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final int? scheduleId;
  final DateTime? serviceDate;
  final String? shiftName;
  final ServiceZone? zone;
  final String? vehicleCode;
  final String? vehicleName;
  final TripPoint? start;
  final TripPoint? finish;
  final List<TripPoint> locations;
  final int locationCount;
  final double? averageRating;
  final int ratingCount;
  final int? myRating;
  final String? myRatingComment;
  final String? driverName;
  final List<String> crewNames;

  bool get inProgress => status == 'in_progress';

  factory MunicipalTrip.fromJson(Map<String, dynamic> json) {
    final service = _asMap(json['service']);
    final vehicle = _asMap(service['vehicle']);
    final start = json['start'];
    final finish = json['finish'];
    final points = _asList(json['locations']).map(TripPoint.fromJson).toList();
    final driver = _asMap(json['driver']);
    final myRating = _asMap(json['my_rating']);

    return MunicipalTrip(
      id: _asInt(json['id']),
      status: json['status'] as String? ?? 'completed',
      startedAt: _parseDateTime(json['started_at']),
      finishedAt: _parseDateTime(json['finished_at']),
      scheduleId: service['schedule_id'] == null
          ? null
          : _asInt(service['schedule_id']),
      serviceDate: service['date'] == null ? null : _parseDate(service['date']),
      shiftName: service['shift'] as String?,
      zone: service['zone'] is Map<String, dynamic>
          ? ServiceZone.fromJson(_asMap(service['zone']))
          : null,
      vehicleCode: vehicle['code'] as String?,
      vehicleName: vehicle['name'] as String?,
      start: start is Map<String, dynamic> ? TripPoint.fromJson(start) : null,
      finish: finish is Map<String, dynamic>
          ? TripPoint.fromJson(finish)
          : null,
      locations: points,
      locationCount: _asInt(json['location_count'] ?? points.length),
      averageRating: json['average_rating'] == null
          ? null
          : _asDouble(json['average_rating']),
      ratingCount: _asInt(json['rating_count']),
      myRating: myRating['rating'] == null ? null : _asInt(myRating['rating']),
      myRatingComment: myRating['comment'] as String?,
      driverName: driver['name'] as String?,
      crewNames: _asList(json['crew'])
          .map((member) => member['name'] as String? ?? '')
          .where((name) => name.isNotEmpty)
          .toList(),
    );
  }
}

Map<String, dynamic> _asMap(Object? value) =>
    value is Map<String, dynamic> ? value : const {};

List<Map<String, dynamic>> _asList(Object? value) {
  if (value is! List) return const [];
  return value.whereType<Map<String, dynamic>>().toList();
}

int _asInt(Object? value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

double _asDouble(Object? value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

DateTime _parseDate(Object? value) {
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}

DateTime? _parseDateTime(Object? value) {
  if (value is String) return DateTime.tryParse(value);
  return null;
}

bool _sameDay(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;
