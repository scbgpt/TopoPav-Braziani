import 'dart:math' as math;
import 'models.dart';
import 'topo_math.dart';

enum HorizontalElementType { tangent, circular, spiral }

class HorizontalElementSpec {
  final HorizontalElementType type;
  final double length;
  final double startRadius;
  final double endRadius;
  final bool rightTurn;

  const HorizontalElementSpec._({
    required this.type,
    required this.length,
    required this.startRadius,
    required this.endRadius,
    required this.rightTurn,
  });

  const HorizontalElementSpec.tangent(double length)
      : this._(
          type: HorizontalElementType.tangent,
          length: length,
          startRadius: double.infinity,
          endRadius: double.infinity,
          rightTurn: true,
        );

  const HorizontalElementSpec.circular({
    required double length,
    required double radius,
    required bool rightTurn,
  }) : this._(
          type: HorizontalElementType.circular,
          length: length,
          startRadius: radius,
          endRadius: radius,
          rightTurn: rightTurn,
        );

  const HorizontalElementSpec.spiral({
    required double length,
    required double startRadius,
    required double endRadius,
    required bool rightTurn,
  }) : this._(
          type: HorizontalElementType.spiral,
          length: length,
          startRadius: startRadius,
          endRadius: endRadius,
          rightTurn: rightTurn,
        );
}

class AlignmentState {
  final double station;
  final Point2D center;
  final double azimuthDeg;
  final int elementIndex;
  final String elementType;

  const AlignmentState({
    required this.station,
    required this.center,
    required this.azimuthDeg,
    required this.elementIndex,
    required this.elementType,
  });

  Point2D offsetPoint(double offset) {
    if (offset.abs() < 1e-12) return center;
    return TopoMath.forward(
      center,
      offset.abs(),
      azimuthDeg + (offset >= 0 ? 90 : -90),
    ).point;
  }
}

class HorizontalAlignment {
  final double startStation;
  final Point2D startPoint;
  final double startAzimuthDeg;
  final List<HorizontalElementSpec> elements;

  const HorizontalAlignment({
    required this.startStation,
    required this.startPoint,
    required this.startAzimuthDeg,
    required this.elements,
  });

  double get totalLength => elements.fold(0.0, (a, b) => a + b.length);
  double get endStation => startStation + totalLength;

  AlignmentState at(double station) {
    if (elements.isEmpty) {
      throw ArgumentError('O eixo não possui elementos horizontais.');
    }
    if (station < startStation - 1e-8 || station > endStation + 1e-8) {
      throw ArgumentError(
        'Estaca fora do eixo (${TopoMath.stationToKmPlus(startStation)} a ${TopoMath.stationToKmPlus(endStation)}).',
      );
    }

    var currentStation = startStation;
    var p = startPoint;
    var az = TopoMath.normalizeAzimuth(startAzimuthDeg);

    for (var i = 0; i < elements.length; i++) {
      final el = elements[i];
      final nextStation = currentStation + el.length;
      final isTarget = station <= nextStation + 1e-8;
      final distance = isTarget ? math.max(0.0, station - currentStation) : el.length;
      final state = _advance(p, az, el, distance);
      if (isTarget) {
        return AlignmentState(
          station: station,
          center: state.$1,
          azimuthDeg: state.$2,
          elementIndex: i + 1,
          elementType: _typeLabel(el.type),
        );
      }
      p = state.$1;
      az = state.$2;
      currentStation = nextStation;
    }

    return AlignmentState(
      station: endStation,
      center: p,
      azimuthDeg: az,
      elementIndex: elements.length,
      elementType: _typeLabel(elements.last.type),
    );
  }

  static String _typeLabel(HorizontalElementType type) => switch (type) {
        HorizontalElementType.tangent => 'Tangente',
        HorizontalElementType.circular => 'Circular',
        HorizontalElementType.spiral => 'Clotoide',
      };

  static (Point2D, double) _advance(
    Point2D start,
    double startAzimuthDeg,
    HorizontalElementSpec el,
    double distance,
  ) {
    final x = distance.clamp(0.0, el.length).toDouble();
    if (x <= 1e-12) return (start, TopoMath.normalizeAzimuth(startAzimuthDeg));

    if (el.type == HorizontalElementType.tangent) {
      final p = TopoMath.forward(start, x, startAzimuthDeg).point;
      return (p, TopoMath.normalizeAzimuth(startAzimuthDeg));
    }

    if (el.type == HorizontalElementType.circular) {
      final r = el.startRadius;
      if (!r.isFinite || r <= 0) throw ArgumentError('Raio circular inválido.');
      final result = TopoMath.circularArcPoint(
        pc: start,
        tangentAzimuthDeg: startAzimuthDeg,
        radius: r,
        arcLength: x,
        rightTurn: el.rightTurn,
      );
      return (result.point, result.tangentAzimuthDeg);
    }

    final sign = el.rightTurn ? 1.0 : -1.0;
    final k0 = _curvature(el.startRadius) * sign;
    final k1 = _curvature(el.endRadius) * sign;
    final l = el.length;

    double thetaRad(double s) {
      final a0 = TopoMath.degToRad(startAzimuthDeg);
      return a0 + k0 * s + (k1 - k0) * s * s / (2 * l);
    }

    var steps = math.max(80, (x / 0.20).ceil());
    if (steps.isOdd) steps++;
    final h = x / steps;
    double fE(double s) => math.sin(thetaRad(s));
    double fN(double s) => math.cos(thetaRad(s));
    var sumE = fE(0) + fE(x);
    var sumN = fN(0) + fN(x);
    for (var j = 1; j < steps; j++) {
      final w = j.isOdd ? 4.0 : 2.0;
      final s = j * h;
      sumE += w * fE(s);
      sumN += w * fN(s);
    }
    final dE = sumE * h / 3;
    final dN = sumN * h / 3;
    final p = Point2D(start.e + dE, start.n + dN);
    final az = TopoMath.normalizeAzimuth(TopoMath.radToDeg(thetaRad(x)));
    return (p, az);
  }

  static double _curvature(double radius) {
    if (!radius.isFinite || radius.abs() > 1e15 || radius == 0) return 0;
    if (radius < 0) throw ArgumentError('Raio deve ser positivo ou infinito/zero para tangente.');
    return 1 / radius;
  }

  static List<HorizontalElementSpec> parseElements(String text) {
    final out = <HorizontalElementSpec>[];
    final lines = text.split('\n');
    for (var i = 0; i < lines.length; i++) {
      final raw = lines[i].trim();
      if (raw.isEmpty || raw.startsWith('#')) continue;
      final v = raw.split(';').map((e) => e.trim()).toList();
      final kind = v.first.toUpperCase();
      try {
        if (kind == 'T') {
          if (v.length < 2) throw const FormatException('T;comprimento');
          final l = TopoMath.parsePtBr(v[1]);
          if (l <= 0) throw const FormatException('Comprimento deve ser positivo.');
          out.add(HorizontalElementSpec.tangent(l));
        } else if (kind == 'C') {
          if (v.length < 4) throw const FormatException('C;comprimento;raio;D/E');
          final l = TopoMath.parsePtBr(v[1]);
          final r = TopoMath.parsePtBr(v[2]);
          if (l <= 0 || r <= 0) throw const FormatException('Comprimento e raio devem ser positivos.');
          out.add(HorizontalElementSpec.circular(length: l, radius: r, rightTurn: _isRight(v[3])));
        } else if (kind == 'S') {
          if (v.length < 5) throw const FormatException('S;comprimento;raioInicial;raioFinal;D/E');
          final l = TopoMath.parsePtBr(v[1]);
          final r0 = _parseSpiralRadius(v[2]);
          final r1 = _parseSpiralRadius(v[3]);
          if (l <= 0) throw const FormatException('Comprimento deve ser positivo.');
          if (!r0.isFinite && !r1.isFinite) throw const FormatException('Clotoide precisa ter pelo menos um raio finito.');
          out.add(HorizontalElementSpec.spiral(length: l, startRadius: r0, endRadius: r1, rightTurn: _isRight(v[4])));
        } else {
          throw FormatException('Tipo "$kind" não reconhecido. Use T, C ou S.');
        }
      } catch (e) {
        throw FormatException('Linha ${i + 1}: $e');
      }
    }
    if (out.isEmpty) throw const FormatException('Informe pelo menos um elemento horizontal.');
    return out;
  }

  static double _parseSpiralRadius(String value) {
    final t = value.trim().toUpperCase();
    if (t == '0' || t == 'INF' || t == 'INFINITO' || t == '∞') return double.infinity;
    final r = TopoMath.parsePtBr(value);
    if (r <= 0) throw const FormatException('Raio deve ser positivo ou 0/INF para tangente.');
    return r;
  }

  static bool _isRight(String value) {
    final t = value.trim().toUpperCase();
    if (t == 'D' || t == 'R' || t == 'DIR' || t == 'DIREITA') return true;
    if (t == 'E' || t == 'L' || t == 'ESQ' || t == 'ESQUERDA') return false;
    throw const FormatException('Sentido deve ser D (direita) ou E (esquerda).');
  }
}

class VerticalElementSpec {
  final double length;
  final double g1Percent;
  final double g2Percent;
  final bool parabolic;
  const VerticalElementSpec.grade({required this.length, required double gradePercent})
      : g1Percent = gradePercent,
        g2Percent = gradePercent,
        parabolic = false;
  const VerticalElementSpec.curve({required this.length, required this.g1Percent, required this.g2Percent})
      : parabolic = true;
}

class VerticalState {
  final double elevation;
  final double gradePercent;
  final int elementIndex;
  final String elementType;
  const VerticalState(this.elevation, this.gradePercent, this.elementIndex, this.elementType);
}

class VerticalProfile {
  final double startStation;
  final double startElevation;
  final List<VerticalElementSpec> elements;
  const VerticalProfile({required this.startStation, required this.startElevation, required this.elements});

  double get totalLength => elements.fold(0.0, (a, b) => a + b.length);
  double get endStation => startStation + totalLength;

  VerticalState at(double station) {
    if (elements.isEmpty) throw ArgumentError('O perfil vertical não possui elementos.');
    if (station < startStation - 1e-8 || station > endStation + 1e-8) {
      throw ArgumentError('Estaca fora do perfil vertical.');
    }
    var st = startStation;
    var z = startElevation;
    for (var i = 0; i < elements.length; i++) {
      final el = elements[i];
      final next = st + el.length;
      if (station <= next + 1e-8) {
        final x = (station - st).clamp(0.0, el.length).toDouble();
        if (!el.parabolic) {
          return VerticalState(z + x * el.g1Percent / 100, el.g1Percent, i + 1, 'Rampa');
        }
        final r = TopoMath.verticalParabola(
          pvcStation: st,
          pvcElevation: z,
          length: el.length,
          g1Percent: el.g1Percent,
          g2Percent: el.g2Percent,
          station: st + x,
        );
        return VerticalState(r.elevation, r.grade, i + 1, 'Curva vertical');
      }
      if (el.parabolic) {
        final r = TopoMath.verticalParabola(
          pvcStation: st,
          pvcElevation: z,
          length: el.length,
          g1Percent: el.g1Percent,
          g2Percent: el.g2Percent,
          station: next,
        );
        z = r.elevation;
      } else {
        z += el.length * el.g1Percent / 100;
      }
      st = next;
    }
    return VerticalState(z, elements.last.g2Percent, elements.length, elements.last.parabolic ? 'Curva vertical' : 'Rampa');
  }

  static List<VerticalElementSpec> parseElements(String text) {
    final out = <VerticalElementSpec>[];
    final lines = text.split('\n');
    for (var i = 0; i < lines.length; i++) {
      final raw = lines[i].trim();
      if (raw.isEmpty || raw.startsWith('#')) continue;
      final v = raw.split(';').map((e) => e.trim()).toList();
      final kind = v.first.toUpperCase();
      try {
        if (kind == 'G' || kind == 'R') {
          if (v.length < 3) throw const FormatException('G;comprimento;greide%');
          final l = TopoMath.parsePtBr(v[1]);
          final g = TopoMath.parsePtBr(v[2]);
          if (l <= 0) throw const FormatException('Comprimento deve ser positivo.');
          out.add(VerticalElementSpec.grade(length: l, gradePercent: g));
        } else if (kind == 'V') {
          if (v.length < 4) throw const FormatException('V;comprimento;g1%;g2%');
          final l = TopoMath.parsePtBr(v[1]);
          final g1 = TopoMath.parsePtBr(v[2]);
          final g2 = TopoMath.parsePtBr(v[3]);
          if (l <= 0) throw const FormatException('Comprimento deve ser positivo.');
          out.add(VerticalElementSpec.curve(length: l, g1Percent: g1, g2Percent: g2));
        } else {
          throw FormatException('Tipo "$kind" não reconhecido. Use G ou V.');
        }
      } catch (e) {
        throw FormatException('Linha ${i + 1}: $e');
      }
    }
    if (out.isEmpty) throw const FormatException('Informe pelo menos um elemento vertical.');
    return out;
  }
}

class LinearStationProfile {
  final List<double> stations;
  final List<double> values;
  const LinearStationProfile(this.stations, this.values);

  double at(double station) {
    if (stations.isEmpty) return 0;
    if (station <= stations.first) return values.first;
    if (station >= stations.last) return values.last;
    for (var i = 0; i < stations.length - 1; i++) {
      if (station <= stations[i + 1]) {
        return TopoMath.interpolateLinear(station, stations[i], values[i], stations[i + 1], values[i + 1]);
      }
    }
    return values.last;
  }

  static LinearStationProfile parse(String text) {
    final rows = <(double, double)>[];
    for (final raw in text.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      final v = line.split(';');
      if (v.length < 2) throw const FormatException('Superelevação: use estaca;percentual.');
      rows.add((TopoMath.parsePtBr(v[0]), TopoMath.parsePtBr(v[1])));
    }
    if (rows.isEmpty) return const LinearStationProfile([], []);
    rows.sort((a, b) => a.$1.compareTo(b.$1));
    return LinearStationProfile(rows.map((e) => e.$1).toList(), rows.map((e) => e.$2).toList());
  }
}
