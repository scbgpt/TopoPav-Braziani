import 'dart:math' as math;
import 'models.dart';

class TopoMath {
  static const double _eps = 1e-12;

  static double degToRad(double deg) => deg * math.pi / 180.0;
  static double radToDeg(double rad) => rad * 180.0 / math.pi;

  static double normalizeAzimuth(double deg) {
    var v = deg % 360.0;
    if (v < 0) v += 360.0;
    return v;
  }

  static double _parseNumericPtBr(String value) {
    final s = value.trim().replaceAll(' ', '');
    if (s.isEmpty) throw const FormatException('Valor vazio.');
    // Aceita 1.234,56 / 1234,56 / 1234.56. Quando há ponto e vírgula,
    // considera ponto como milhar e vírgula como decimal.
    if (s.contains(',') && s.contains('.')) {
      return double.parse(s.replaceAll('.', '').replaceAll(',', '.'));
    }
    return double.parse(s.replaceAll(',', '.'));
  }

  static double parsePtBr(String value) {
    final s = value.trim().toLowerCase().replaceAll('km', '').replaceAll(' ', '');
    if (s.contains('+')) {
      final p = s.split('+');
      if (p.length != 2) throw const FormatException('Use km+metros, ex.: 12+345,67');
      return _parseNumericPtBr(p[0]) * 1000.0 + _parseNumericPtBr(p[1]);
    }
    return _parseNumericPtBr(s);
  }

  static String formatPtBr(double v, {int decimals = 3}) {
    if (!v.isFinite) return v.toString();
    final negative = v < 0;
    final raw = v.abs().toStringAsFixed(decimals);
    final parts = raw.split('.');
    final chars = parts[0].split('').reversed.toList();
    final grouped = <String>[];
    for (var i = 0; i < chars.length; i++) {
      if (i > 0 && i % 3 == 0) grouped.add('.');
      grouped.add(chars[i]);
    }
    final integer = '${negative ? '-' : ''}${grouped.reversed.join()}';
    return decimals == 0 ? integer : '$integer,${parts[1]}';
  }

  static double stationFromKmPlus(String text) => parsePtBr(text);

  static String stationToKmPlus(double station, {int decimals = 2}) {
    if (station < 0) return '-${stationToKmPlus(-station, decimals: decimals)}';
    final km = station ~/ 1000;
    final m = station - km * 1000;
    final meters = m.toStringAsFixed(decimals).padLeft(4 + decimals, '0').replaceAll('.', ',');
    return '$km+$meters';
  }

  static DirectResult forward(Point2D start, double distance, double azimuthDeg) {
    if (distance < 0) throw ArgumentError('Distância não pode ser negativa.');
    final a = degToRad(normalizeAzimuth(azimuthDeg));
    final dE = distance * math.sin(a);
    final dN = distance * math.cos(a);
    return DirectResult(Point2D(start.e + dE, start.n + dN), normalizeAzimuth(azimuthDeg), distance);
  }

  static InverseResult inverse(Point2D a, Point2D b) {
    final dE = b.e - a.e;
    final dN = b.n - a.n;
    final dist = math.sqrt(dE * dE + dN * dN);
    if (dist < _eps) return const InverseResult(0, 0, 'Pontos coincidentes');
    final az = normalizeAzimuth(radToDeg(math.atan2(dE, dN)));
    return InverseResult(dist, az, azimuthToQuadrantBearing(az));
  }

  static String azimuthToQuadrantBearing(double azimuthDeg) {
    final a = normalizeAzimuth(azimuthDeg);
    if (a <= 90) return 'N ${a.toStringAsFixed(6)}° E';
    if (a <= 180) return 'S ${(180 - a).toStringAsFixed(6)}° E';
    if (a <= 270) return 'S ${(a - 180).toStringAsFixed(6)}° W';
    return 'N ${(360 - a).toStringAsFixed(6)}° W';
  }

  static String degToDms(double degrees, {int secDecimals = 2}) {
    final sign = degrees < 0 ? '-' : '';
    final v = degrees.abs();
    final d = v.floor();
    final minFloat = (v - d) * 60;
    final m = minFloat.floor();
    final s = (minFloat - m) * 60;
    return '$sign$d° ${m.toString().padLeft(2, '0')}\' ${s.toStringAsFixed(secDecimals).padLeft(3 + secDecimals, '0')}"';
  }

  static double dmsToDeg(double d, double m, double s) {
    if (m.abs() >= 60 || s.abs() >= 60) throw ArgumentError('Minutos e segundos devem ser menores que 60.');
    final sign = d < 0 ? -1.0 : 1.0;
    return sign * (d.abs() + m.abs() / 60 + s.abs() / 3600);
  }

  static double slopePercent(double deltaZ, double horizontalDistance) {
    if (horizontalDistance.abs() < _eps) throw ArgumentError('Distância horizontal deve ser maior que zero.');
    return 100 * deltaZ / horizontalDistance;
  }

  static double slopeDegreesFromPercent(double percent) => radToDeg(math.atan(percent / 100));
  static double slopePercentFromDegrees(double degrees) => 100 * math.tan(degToRad(degrees));

  static CircularCurveResult simpleCircularCurve({
    required double radius,
    required double deltaDeg,
    required double piStation,
  }) {
    if (radius <= 0) throw ArgumentError('Raio deve ser maior que zero.');
    final delta = degToRad(deltaDeg.abs());
    if (delta <= 0 || delta >= math.pi) throw ArgumentError('Ângulo central deve estar entre 0° e 180°.');
    final t = radius * math.tan(delta / 2);
    final l = radius * delta;
    final e = radius * (1 / math.cos(delta / 2) - 1);
    final m = radius * (1 - math.cos(delta / 2));
    final c = 2 * radius * math.sin(delta / 2);
    final pc = piStation - t;
    final pt = pc + l;
    return CircularCurveResult(
      tangent: t,
      length: l,
      external: e,
      middleOrdinate: m,
      longChord: c,
      pcStation: pc,
      ptStation: pt,
    );
  }

  /// Coordenadas locais de uma clotoide iniciando no eixo X local.
  /// A convenção é x tangente, y para o lado da curva. Integração Simpson.
  static Point2D clothoidLocal({required double length, required double radiusAtEnd, int steps = 400}) {
    if (length <= 0 || radiusAtEnd <= 0) throw ArgumentError('Comprimento e raio devem ser positivos.');
    if (steps < 20) steps = 20;
    if (steps.isOdd) steps++;
    final a2 = radiusAtEnd * length; // A² = R L
    double fX(double s) => math.cos(s * s / (2 * a2));
    double fY(double s) => math.sin(s * s / (2 * a2));
    final h = length / steps;
    var sx = fX(0) + fX(length);
    var sy = fY(0) + fY(length);
    for (var i = 1; i < steps; i++) {
      final k = i.isOdd ? 4.0 : 2.0;
      final s = i * h;
      sx += k * fX(s);
      sy += k * fY(s);
    }
    return Point2D(sx * h / 3, sy * h / 3);
  }

  static double clothoidDeflectionDeg({required double length, required double radiusAtEnd}) {
    if (length <= 0 || radiusAtEnd <= 0) throw ArgumentError('Comprimento e raio devem ser positivos.');
    return radToDeg(length / (2 * radiusAtEnd));
  }

  /// Ponto global em curva circular a partir do PC e do comprimento de arco.
  /// rightTurn=true para curva à direita; false para esquerda.
  static StationOffsetResult circularArcPoint({
    required Point2D pc,
    required double tangentAzimuthDeg,
    required double radius,
    required double arcLength,
    required bool rightTurn,
  }) {
    if (radius <= 0) throw ArgumentError('Raio deve ser positivo.');
    if (arcLength < 0) throw ArgumentError('Comprimento de arco não pode ser negativo.');
    final phiDeg = radToDeg(arcLength / radius);
    final centerAz = tangentAzimuthDeg + (rightTurn ? 90 : -90);
    final center = forward(pc, radius, centerAz).point;
    final radialAtPc = tangentAzimuthDeg + (rightTurn ? -90 : 90);
    final radialAtPoint = radialAtPc + (rightTurn ? phiDeg : -phiDeg);
    final point = forward(center, radius, radialAtPoint).point;
    final tangent = normalizeAzimuth(tangentAzimuthDeg + (rightTurn ? phiDeg : -phiDeg));
    return StationOffsetResult(point, tangent);
  }

  static VerticalCurveResult verticalParabola({
    required double pvcStation,
    required double pvcElevation,
    required double length,
    required double g1Percent,
    required double g2Percent,
    required double station,
  }) {
    if (length <= 0) throw ArgumentError('Comprimento da curva vertical deve ser positivo.');
    final x = station - pvcStation;
    if (x < -_eps || x > length + _eps) throw ArgumentError('Estaca fora da curva vertical.');
    final g1 = g1Percent / 100;
    final g2 = g2Percent / 100;
    final a = g2 - g1;
    final z = pvcElevation + g1 * x + a * x * x / (2 * length);
    final grade = g1 + a * x / length;
    return VerticalCurveResult(z, grade * 100);
  }

  static double? verticalCurveExtremumStation({
    required double pvcStation,
    required double length,
    required double g1Percent,
    required double g2Percent,
  }) {
    final g1 = g1Percent / 100;
    final g2 = g2Percent / 100;
    final a = g2 - g1;
    if (a.abs() < _eps) return null;
    final x = -g1 * length / a;
    if (x < 0 || x > length) return null;
    return pvcStation + x;
  }

  static double differentialLeveling({required double benchmarkElevation, required double backsight, required double foresight}) {
    return benchmarkElevation + backsight - foresight;
  }

  static double trigLeveling({
    required double stationElevation,
    required double slopeDistance,
    required double zenithAngleDeg,
    required double instrumentHeight,
    required double prismHeight,
  }) {
    final z = degToRad(zenithAngleDeg);
    final vertical = slopeDistance * math.cos(z);
    return stationElevation + instrumentHeight + vertical - prismHeight;
  }

  /// Área entre uma polilinha de diferenças verticais e a linha zero.
  /// x = offsets, y = terreno - projeto. y>0 => corte, y<0 => aterro.
  static AreaCutFill cutFillArea(List<double> x, List<double> difference) {
    if (x.length != difference.length || x.length < 2) throw ArgumentError('Offsets e diferenças devem ter mesmo tamanho (>=2).');
    var cut = 0.0;
    var fill = 0.0;
    for (var i = 0; i < x.length - 1; i++) {
      final dx = x[i + 1] - x[i];
      if (dx <= 0) throw ArgumentError('Offsets devem estar estritamente crescentes.');
      final y1 = difference[i];
      final y2 = difference[i + 1];
      if (y1 == 0 && y2 == 0) continue;
      if (y1 * y2 >= 0) {
        final area = (y1.abs() + y2.abs()) * dx / 2;
        if ((y1 + y2) >= 0) {
          cut += area;
        } else {
          fill += area;
        }
      } else {
        final zeroDx = dx * y1.abs() / (y1.abs() + y2.abs());
        final a1 = y1.abs() * zeroDx / 2;
        final a2 = y2.abs() * (dx - zeroDx) / 2;
        if (y1 > 0) {
          cut += a1;
          fill += a2;
        } else {
          fill += a1;
          cut += a2;
        }
      }
    }
    return AreaCutFill(cut, fill);
  }

  static double averageEndAreaVolume(double area1, double area2, double length) {
    if (length < 0) throw ArgumentError('Comprimento não pode ser negativo.');
    return (area1 + area2) * length / 2;
  }

  static double prismoidalVolume(double area1, double midArea, double area2, double length) {
    if (length < 0) throw ArgumentError('Comprimento não pode ser negativo.');
    return length * (area1 + 4 * midArea + area2) / 6;
  }

  static List<MassHaulRow> massHaul({
    required List<double> stations,
    required List<double> cutAreas,
    required List<double> fillAreas,
    double fillFactor = 1.0,
  }) {
    if (stations.length != cutAreas.length || stations.length != fillAreas.length || stations.length < 2) {
      throw ArgumentError('Listas devem possuir o mesmo tamanho (>=2).');
    }
    final rows = <MassHaulRow>[MassHaulRow(stations.first, 0, 0)];
    var cumulative = 0.0;
    for (var i = 0; i < stations.length - 1; i++) {
      final l = stations[i + 1] - stations[i];
      if (l <= 0) throw ArgumentError('Estacas devem ser crescentes.');
      final cut = averageEndAreaVolume(cutAreas[i], cutAreas[i + 1], l);
      final fill = averageEndAreaVolume(fillAreas[i], fillAreas[i + 1], l) * fillFactor;
      final net = cut - fill;
      cumulative += net;
      rows.add(MassHaulRow(stations[i + 1], net, cumulative));
    }
    return rows;
  }

  static double polygonArea(List<Point2D> p) {
    if (p.length < 3) throw ArgumentError('Polígono precisa de pelo menos 3 pontos.');
    var sum = 0.0;
    for (var i = 0; i < p.length; i++) {
      final j = (i + 1) % p.length;
      sum += p[i].e * p[j].n - p[j].e * p[i].n;
    }
    return sum.abs() / 2;
  }

  static BowditchResult bowditch({
    required Point2D start,
    required Point2D knownEnd,
    required List<TraverseLeg> legs,
  }) {
    if (legs.isEmpty) throw ArgumentError('Informe ao menos uma perna da poligonal.');
    final raw = <Point2D>[start];
    var current = start;
    var perimeter = 0.0;
    for (final leg in legs) {
      if (leg.distance <= 0) throw ArgumentError('Distâncias devem ser positivas.');
      current = forward(current, leg.distance, leg.azimuthDeg).point;
      perimeter += leg.distance;
      raw.add(current);
    }
    final closureE = knownEnd.e - raw.last.e;
    final closureN = knownEnd.n - raw.last.n;
    final linear = math.sqrt(closureE * closureE + closureN * closureN);
    final result = <TraverseAdjustedPoint>[];
    var accumulated = 0.0;
    result.add(TraverseAdjustedPoint(index: 0, raw: start, adjusted: start, correctionE: 0, correctionN: 0));
    for (var i = 0; i < legs.length; i++) {
      accumulated += legs[i].distance;
      final factor = accumulated / perimeter;
      final cE = closureE * factor;
      final cN = closureN * factor;
      result.add(TraverseAdjustedPoint(
        index: i + 1,
        raw: raw[i + 1],
        adjusted: Point2D(raw[i + 1].e + cE, raw[i + 1].n + cN),
        correctionE: cE,
        correctionN: cN,
      ));
    }
    return BowditchResult(
      points: result,
      closureE: closureE,
      closureN: closureN,
      linearClosure: linear,
      perimeter: perimeter,
      relativePrecision: linear < _eps ? double.infinity : perimeter / linear,
    );
  }

  static Point2D stationOffsetOnLine({
    required Point2D start,
    required Point2D end,
    required double stationFromStart,
    required double offset,
  }) {
    final inv = inverse(start, end);
    if (stationFromStart < 0 || stationFromStart > inv.distance) {
      throw ArgumentError('Estaca deve estar dentro do segmento.');
    }
    final center = forward(start, stationFromStart, inv.azimuthDeg).point;
    // Offset positivo = direita olhando no sentido crescente do eixo.
    return forward(center, offset.abs(), inv.azimuthDeg + (offset >= 0 ? 90 : -90)).point;
  }

  static double interpolateLinear(double x, double x1, double y1, double x2, double y2) {
    if ((x2 - x1).abs() < _eps) throw ArgumentError('x1 e x2 não podem ser iguais.');
    return y1 + (x - x1) * (y2 - y1) / (x2 - x1);
  }

  static double designGradeElevation({
    required double referenceStation,
    required double referenceElevation,
    required double gradePercent,
    required double station,
  }) => referenceElevation + (station - referenceStation) * gradePercent / 100;

  static List<double> pavementLayerElevations({
    required double finishedGradeElevation,
    required List<double> thicknesses,
  }) {
    final result = <double>[finishedGradeElevation];
    var z = finishedGradeElevation;
    for (final t in thicknesses) {
      if (t < 0) throw ArgumentError('Espessuras devem ser não negativas.');
      z -= t;
      result.add(z);
    }
    return result;
  }

  static double superelevationTheoretical({
    required double speedKmh,
    required double radius,
    double sideFriction = 0.0,
  }) {
    if (radius <= 0) throw ArgumentError('Raio deve ser positivo.');
    // Relação clássica em unidades métricas: e + f = V²/(127R)
    return math.max(0.0, speedKmh * speedKmh / (127 * radius) - sideFriction);
  }

  static Point2D? lineIntersection(Point2D p1, Point2D p2, Point2D p3, Point2D p4) {
    final x1 = p1.e, y1 = p1.n, x2 = p2.e, y2 = p2.n;
    final x3 = p3.e, y3 = p3.n, x4 = p4.e, y4 = p4.n;
    final den = (x1 - x2) * (y3 - y4) - (y1 - y2) * (x3 - x4);
    if (den.abs() < _eps) return null;
    final det12 = x1 * y2 - y1 * x2;
    final det34 = x3 * y4 - y3 * x4;
    final x = (det12 * (x3 - x4) - (x1 - x2) * det34) / den;
    final y = (det12 * (y3 - y4) - (y1 - y2) * det34) / den;
    return Point2D(x, y);
  }

  static Map<String, double> stakeoutResidual({
    required Point3D design,
    required Point3D measured,
  }) {
    final dE = design.e - measured.e;
    final dN = design.n - measured.n;
    final dZ = design.z - measured.z;
    return {
      'dE': dE,
      'dN': dN,
      'dZ': dZ,
      'horizontal': math.sqrt(dE * dE + dN * dN),
      'spatial': math.sqrt(dE * dE + dN * dN + dZ * dZ),
    };
  }

  /// Encontra a interseção entre terreno (offset,z) e talude de projeto.
  /// Talude: z = hingeZ + |offset-hingeOffset| * slopeVerticalPerHorizontal * sign,
  /// onde sign=-1 para talude descendente e +1 para ascendente.
  static SlopeStakeResult slopeStake({
    required List<double> terrainOffsets,
    required List<double> terrainElevations,
    required double hingeOffset,
    required double hingeElevation,
    required double slopeHtoV,
    required bool descendingAwayFromCenter,
  }) {
    if (terrainOffsets.length != terrainElevations.length || terrainOffsets.length < 2) {
      throw ArgumentError('Terreno precisa de ao menos dois pontos.');
    }
    if (slopeHtoV <= 0) throw ArgumentError('Relação H:V deve ser positiva.');
    double designZ(double o) {
      final dz = (o - hingeOffset).abs() / slopeHtoV;
      return hingeElevation + (descendingAwayFromCenter ? -dz : dz);
    }

    for (var i = 0; i < terrainOffsets.length - 1; i++) {
      final o1 = terrainOffsets[i], o2 = terrainOffsets[i + 1];
      final z1 = terrainElevations[i], z2 = terrainElevations[i + 1];
      if (o2 <= o1) throw ArgumentError('Offsets do terreno devem ser crescentes.');
      final f1 = z1 - designZ(o1);
      final f2 = z2 - designZ(o2);
      if (f1 == 0) {
        return SlopeStakeResult(point: Point2D(o1, z1), offset: o1, terrainElevation: z1, designElevation: z1, found: true);
      }
      if (f1 * f2 <= 0) {
        // bisseção sobre interpolação linear do terreno.
        var lo = o1, hi = o2;
        for (var k = 0; k < 80; k++) {
          final mid = (lo + hi) / 2;
          final zt = interpolateLinear(mid, o1, z1, o2, z2);
          final fm = zt - designZ(mid);
          if (fm.abs() < 1e-9) {
            lo = hi = mid;
            break;
          }
          final flo = interpolateLinear(lo, o1, z1, o2, z2) - designZ(lo);
          if (flo * fm <= 0) {
            hi = mid;
          } else {
            lo = mid;
          }
        }
        final o = (lo + hi) / 2;
        final zt = interpolateLinear(o, o1, z1, o2, z2);
        return SlopeStakeResult(point: Point2D(o, zt), offset: o, terrainElevation: zt, designElevation: designZ(o), found: true);
      }
    }
    return SlopeStakeResult(
      point: Point2D(double.nan, double.nan),
      offset: double.nan,
      terrainElevation: double.nan,
      designElevation: double.nan,
      found: false,
    );
  }
}
