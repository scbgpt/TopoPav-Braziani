import 'dart:math' as math;

class Point2D {
  final double e;
  final double n;
  const Point2D(this.e, this.n);

  Point2D operator +(Point2D other) => Point2D(e + other.e, n + other.n);
  Point2D operator -(Point2D other) => Point2D(e - other.e, n - other.n);
  Point2D scale(double k) => Point2D(e * k, n * k);
  double get norm => math.sqrt(e * e + n * n);

  @override
  String toString() => 'E=${e.toStringAsFixed(3)}  N=${n.toStringAsFixed(3)}';
}

class Point3D extends Point2D {
  final double z;
  const Point3D(super.e, super.n, this.z);

  @override
  String toString() => '${super.toString()}  Z=${z.toStringAsFixed(3)}';
}

class DirectResult {
  final Point2D point;
  final double azimuthDeg;
  final double distance;
  const DirectResult(this.point, this.azimuthDeg, this.distance);
}

class InverseResult {
  final double distance;
  final double azimuthDeg;
  final String quadrantBearing;
  const InverseResult(this.distance, this.azimuthDeg, this.quadrantBearing);
}

class CircularCurveResult {
  final double tangent;
  final double length;
  final double external;
  final double middleOrdinate;
  final double longChord;
  final double pcStation;
  final double ptStation;
  const CircularCurveResult({
    required this.tangent,
    required this.length,
    required this.external,
    required this.middleOrdinate,
    required this.longChord,
    required this.pcStation,
    required this.ptStation,
  });
}

class VerticalCurveResult {
  final double elevation;
  final double grade;
  const VerticalCurveResult(this.elevation, this.grade);
}

class AreaCutFill {
  final double cut;
  final double fill;
  const AreaCutFill(this.cut, this.fill);
}

class TraverseLeg {
  final double distance;
  final double azimuthDeg;
  const TraverseLeg(this.distance, this.azimuthDeg);
}

class TraverseAdjustedPoint {
  final int index;
  final Point2D raw;
  final Point2D adjusted;
  final double correctionE;
  final double correctionN;
  const TraverseAdjustedPoint({
    required this.index,
    required this.raw,
    required this.adjusted,
    required this.correctionE,
    required this.correctionN,
  });
}

class BowditchResult {
  final List<TraverseAdjustedPoint> points;
  final double closureE;
  final double closureN;
  final double linearClosure;
  final double perimeter;
  final double relativePrecision;
  const BowditchResult({
    required this.points,
    required this.closureE,
    required this.closureN,
    required this.linearClosure,
    required this.perimeter,
    required this.relativePrecision,
  });
}

class StationOffsetResult {
  final Point2D point;
  final double tangentAzimuthDeg;
  const StationOffsetResult(this.point, this.tangentAzimuthDeg);
}

class SlopeStakeResult {
  final Point2D point;
  final double offset;
  final double terrainElevation;
  final double designElevation;
  final bool found;
  const SlopeStakeResult({
    required this.point,
    required this.offset,
    required this.terrainElevation,
    required this.designElevation,
    required this.found,
  });
}

class MassHaulRow {
  final double station;
  final double intervalVolume;
  final double cumulativeVolume;
  const MassHaulRow(this.station, this.intervalVolume, this.cumulativeVolume);
}
