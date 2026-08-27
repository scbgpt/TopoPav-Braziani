import 'dart:convert';
import 'models.dart';
import 'road_alignment.dart';
import 'topo_math.dart';

class PavementLayer {
  final String name;
  final double thickness;
  final double topDepth;
  final double bottomDepth;
  const PavementLayer({required this.name, required this.thickness, required this.topDepth, required this.bottomDepth});
}

class RoadProject {
  final String id;
  final String name;
  final String code;
  final String coordinateSystem;
  final double startStation;
  final double startE;
  final double startN;
  final double startAzimuthDeg;
  final String horizontalElements;
  final double verticalStartElevation;
  final String verticalElements;
  final String superelevationProfile;
  final String pavementLayers;
  final String notes;

  const RoadProject({
    required this.id,
    required this.name,
    required this.code,
    required this.coordinateSystem,
    required this.startStation,
    required this.startE,
    required this.startN,
    required this.startAzimuthDeg,
    required this.horizontalElements,
    required this.verticalStartElevation,
    required this.verticalElements,
    required this.superelevationProfile,
    required this.pavementLayers,
    required this.notes,
  });

  HorizontalAlignment horizontal() => HorizontalAlignment(
        startStation: startStation,
        startPoint: Point2D(startE, startN),
        startAzimuthDeg: startAzimuthDeg,
        elements: HorizontalAlignment.parseElements(horizontalElements),
      );

  VerticalProfile vertical() => VerticalProfile(
        startStation: startStation,
        startElevation: verticalStartElevation,
        elements: VerticalProfile.parseElements(verticalElements),
      );

  LinearStationProfile superelevation() => LinearStationProfile.parse(superelevationProfile);

  List<PavementLayer> layers() {
    final out = <PavementLayer>[];
    var depth = 0.0;
    for (var i = 0; i < pavementLayers.split('\n').length; i++) {
      final raw = pavementLayers.split('\n')[i].trim();
      if (raw.isEmpty || raw.startsWith('#')) continue;
      final v = raw.split(';');
      if (v.length < 2) throw FormatException('Camadas, linha ${i + 1}: use nome;espessura(m).');
      final name = v[0].trim();
      final t = TopoMath.parsePtBr(v[1]);
      if (name.isEmpty || t < 0) throw FormatException('Camadas, linha ${i + 1}: nome/espessura inválidos.');
      out.add(PavementLayer(name: name, thickness: t, topDepth: depth, bottomDepth: depth + t));
      depth += t;
    }
    return out;
  }

  double layerDepth(String layerName) {
    final key = layerName.trim().toLowerCase();
    if (key.isEmpty || key == 'greide' || key == 'eixo' || key == 'pista acabada') return 0;
    for (final l in layers()) {
      final n = l.name.toLowerCase();
      if (n == key || '${n} topo' == key || 'topo $n' == key) return l.topDepth;
      if ('${n} fundo' == key || 'fundo $n' == key || '${n} subtopo' == key) return l.bottomDepth;
    }
    throw ArgumentError('Camada "$layerName" não encontrada. Use GREIDE ou um nome cadastrado.');
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'code': code,
        'coordinateSystem': coordinateSystem,
        'startStation': startStation,
        'startE': startE,
        'startN': startN,
        'startAzimuthDeg': startAzimuthDeg,
        'horizontalElements': horizontalElements,
        'verticalStartElevation': verticalStartElevation,
        'verticalElements': verticalElements,
        'superelevationProfile': superelevationProfile,
        'pavementLayers': pavementLayers,
        'notes': notes,
      };

  String toJson() => jsonEncode(toMap());

  factory RoadProject.fromMap(Map<String, dynamic> m) => RoadProject(
        id: m['id'] as String,
        name: m['name'] as String? ?? 'Projeto',
        code: m['code'] as String? ?? '',
        coordinateSystem: m['coordinateSystem'] as String? ?? '',
        startStation: (m['startStation'] as num).toDouble(),
        startE: (m['startE'] as num).toDouble(),
        startN: (m['startN'] as num).toDouble(),
        startAzimuthDeg: (m['startAzimuthDeg'] as num).toDouble(),
        horizontalElements: m['horizontalElements'] as String? ?? '',
        verticalStartElevation: (m['verticalStartElevation'] as num).toDouble(),
        verticalElements: m['verticalElements'] as String? ?? '',
        superelevationProfile: m['superelevationProfile'] as String? ?? '',
        pavementLayers: m['pavementLayers'] as String? ?? '',
        notes: m['notes'] as String? ?? '',
      );

  factory RoadProject.fromJson(String s) => RoadProject.fromMap(jsonDecode(s) as Map<String, dynamic>);
}

class RoadStakeoutResult {
  final double station;
  final double offset;
  final String layer;
  final double layerDepth;
  final double centerElevation;
  final double crossSlopePercent;
  final Point2D point;
  final double elevation;
  final double azimuthDeg;
  final String horizontalElement;
  final String verticalElement;

  const RoadStakeoutResult({
    required this.station,
    required this.offset,
    required this.layer,
    required this.layerDepth,
    required this.centerElevation,
    required this.crossSlopePercent,
    required this.point,
    required this.elevation,
    required this.azimuthDeg,
    required this.horizontalElement,
    required this.verticalElement,
  });
}

class RoadProjectEngine {
  final RoadProject project;
  late final HorizontalAlignment horizontal = project.horizontal();
  late final VerticalProfile vertical = project.vertical();
  late final LinearStationProfile crossSlope = project.superelevation();

  RoadProjectEngine(this.project) {
    final diff = (horizontal.endStation - vertical.endStation).abs();
    if (diff > 0.05) {
      // Permitimos comprimentos diferentes, mas cada consulta ainda será validada por ambos.
    }
  }

  RoadStakeoutResult stakeout({required double station, required double offset, required String layer}) {
    final h = horizontal.at(station);
    final v = vertical.at(station);
    final slope = crossSlope.at(station);
    final depth = project.layerDepth(layer);
    final p = h.offsetPoint(offset);
    // Convenção: superelevação positiva eleva o lado direito (+offset).
    final z = v.elevation + offset * slope / 100 - depth;
    return RoadStakeoutResult(
      station: station,
      offset: offset,
      layer: layer.trim().isEmpty ? 'GREIDE' : layer.trim(),
      layerDepth: depth,
      centerElevation: v.elevation,
      crossSlopePercent: slope,
      point: p,
      elevation: z,
      azimuthDeg: h.azimuthDeg,
      horizontalElement: h.elementType,
      verticalElement: v.elementType,
    );
  }
}
