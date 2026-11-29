import 'package:flutter_map/flutter_map.dart';

class MunicipalMapCrs extends Epsg3857 {
  const MunicipalMapCrs();

  @override
  bool get replicatesWorldLongitude => false;
}
