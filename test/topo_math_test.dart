import 'package:flutter_test/flutter_test.dart';
import 'package:topopav_braziani/core/models.dart';
import 'package:topopav_braziani/core/topo_math.dart';

void main() {
  group('Coordenadas', () {
    test('direto norte', () {
      final r = TopoMath.forward(const Point2D(500, 1000), 100, 0);
      expect(r.point.e, closeTo(500, 1e-9));
      expect(r.point.n, closeTo(1100, 1e-9));
    });
    test('direto leste', () {
      final r = TopoMath.forward(const Point2D(0, 0), 100, 90);
      expect(r.point.e, closeTo(100, 1e-9));
      expect(r.point.n, closeTo(0, 1e-9));
    });
    test('inverso quadrante NE', () {
      final r = TopoMath.inverse(const Point2D(0,0), const Point2D(100,100));
      expect(r.distance, closeTo(141.421356, 1e-6));
      expect(r.azimuthDeg, closeTo(45, 1e-9));
    });
  });

  group('Estacas e greide', () {
    test('km+metros', () => expect(TopoMath.stationFromKmPlus('12+345,67'), closeTo(12345.67, 1e-9)));
    test('greide 2%', () => expect(TopoMath.designGradeElevation(referenceStation: 1000, referenceElevation: 500, gradePercent: 2, station: 1100), closeTo(502, 1e-12)));
  });

  test('curva circular 90 graus R100', () {
    final r = TopoMath.simpleCircularCurve(radius: 100, deltaDeg: 90, piStation: 1000);
    expect(r.tangent, closeTo(100, 1e-9));
    expect(r.length, closeTo(157.0796327, 1e-7));
    expect(r.pcStation, closeTo(900, 1e-9));
    expect(r.ptStation, closeTo(1057.0796327, 1e-7));
  });

  test('curva vertical nas extremidades', () {
    final a = TopoMath.verticalParabola(pvcStation: 0,pvcElevation: 100,length: 100,g1Percent: 2,g2Percent: -2,station: 0);
    final b = TopoMath.verticalParabola(pvcStation: 0,pvcElevation: 100,length: 100,g1Percent: 2,g2Percent: -2,station: 100);
    expect(a.elevation, closeTo(100, 1e-12));
    expect(b.elevation, closeTo(100, 1e-12));
    expect(TopoMath.verticalCurveExtremumStation(pvcStation: 0,length: 100,g1Percent: 2,g2Percent: -2), closeTo(50, 1e-12));
  });

  test('área corte/aterro cruza zero', () {
    final r = TopoMath.cutFillArea([0, 10], [1, -1]);
    expect(r.cut, closeTo(2.5, 1e-12));
    expect(r.fill, closeTo(2.5, 1e-12));
  });

  test('áreas médias', () => expect(TopoMath.averageEndAreaVolume(10,20,10), closeTo(150, 1e-12)));
  test('prismoidal', () => expect(TopoMath.prismoidalVolume(10,15,20,10), closeTo(150, 1e-12)));

  test('bowditch fecha na coordenada conhecida', () {
    final r = TopoMath.bowditch(start: const Point2D(0,0), knownEnd: const Point2D(0,0), legs: const [TraverseLeg(100,0),TraverseLeg(100,90),TraverseLeg(100,180),TraverseLeg(99,270)]);
    expect(r.points.last.adjusted.e, closeTo(0,1e-9));
    expect(r.points.last.adjusted.n, closeTo(0,1e-9));
    expect(r.linearClosure, closeTo(1,1e-9));
  });

  test('offset positivo direita', () {
    final p=TopoMath.stationOffsetOnLine(start: const Point2D(0,0),end: const Point2D(0,100),stationFromStart:50,offset:10);
    expect(p.e, closeTo(10,1e-9));
    expect(p.n, closeTo(50,1e-9));
  });

  test('camadas', () {
    final z=TopoMath.pavementLayerElevations(finishedGradeElevation:100,thicknesses:[0.05,0.15,0.20]);
    expect(z[0], closeTo(100,1e-12));
    expect(z[1], closeTo(99.95,1e-12));
    expect(z[2], closeTo(99.8,1e-12));
    expect(z[3], closeTo(99.6,1e-12));
  });

  test('clotoide tende ao comprimento em x para pequena deflexão', () {
    final p=TopoMath.clothoidLocal(length: 10,radiusAtEnd:1000);
    expect(p.e, closeTo(10, 0.01));
    expect(p.n, greaterThan(0));
  });

  test('resíduo 3d', () {
    final r=TopoMath.stakeoutResidual(design: const Point3D(1,2,3),measured: const Point3D(0,0,0));
    expect(r['horizontal'],closeTo(2.2360679,1e-7));
    expect(r['spatial'],closeTo(3.7416574,1e-7));
  });
  test('formatação pt-BR negativa curta', () {
    expect(TopoMath.formatPtBr(-123.45, decimals: 2), '-123,45');
  });

  test('estaca formatada', () {
    expect(TopoMath.stationToKmPlus(12345.67), '12+345,67');
    expect(TopoMath.parsePtBr('12+345,67'), closeTo(12345.67, 1e-9));
  });

  test('ponto em curva circular direita', () {
    final r=TopoMath.circularArcPoint(pc: const Point2D(0,0),tangentAzimuthDeg:0,radius:100,arcLength:100*3.141592653589793/2,rightTurn:true);
    expect(r.point.e,closeTo(100,1e-8));
    expect(r.point.n,closeTo(100,1e-8));
    expect(r.tangentAzimuthDeg,closeTo(90,1e-8));
  });

  test('interseção de retas', () {
    final p=TopoMath.lineIntersection(const Point2D(0,0),const Point2D(10,10),const Point2D(0,10),const Point2D(10,0));
    expect(p, isNotNull);
    expect(p!.e, closeTo(5,1e-12));
    expect(p.n, closeTo(5,1e-12));
  });

  test('polígono quadrado', () {
    expect(TopoMath.polygonArea(const [Point2D(0,0),Point2D(10,0),Point2D(10,10),Point2D(0,10)]), closeTo(100,1e-12));
  });

  test('diagrama de massas simples', () {
    final r=TopoMath.massHaul(stations:[0,10,20],cutAreas:[10,10,0],fillAreas:[0,0,10]);
    expect(r[1].cumulativeVolume,closeTo(100,1e-12));
    expect(r[2].cumulativeVolume,closeTo(100,1e-12));
  });

}

// Testes v0.4 — eixo rodoviário e locação integrada.
