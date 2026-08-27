import 'package:flutter_test/flutter_test.dart';
import 'package:topopav_braziani/core/road_alignment.dart';
import 'package:topopav_braziani/core/models.dart';
import 'package:topopav_braziani/core/road_project.dart';

void main() {
  test('eixo sequencial tangente + circular direita', () {
    final h = HorizontalAlignment(
      startStation: 0,
      startPoint: const Point2D(0, 0),
      startAzimuthDeg: 0,
      elements: HorizontalAlignment.parseElements('T;100\nC;157,079632679;100;D'),
    );
    final a = h.at(100);
    expect(a.center.e, closeTo(0, 1e-7));
    expect(a.center.n, closeTo(100, 1e-7));
    final b = h.at(100 + 157.079632679);
    expect(b.center.e, closeTo(100, 1e-6));
    expect(b.center.n, closeTo(200, 1e-6));
    expect(b.azimuthDeg, closeTo(90, 1e-6));
  });

  test('perfil vertical rampa 2%', () {
    final v = VerticalProfile(startStation: 0, startElevation: 100, elements: VerticalProfile.parseElements('G;100;2'));
    expect(v.at(50).elevation, closeTo(101, 1e-10));
    expect(v.at(100).elevation, closeTo(102, 1e-10));
  });

  test('locação integrada com offset e camada', () {
    const p = RoadProject(
      id: '1', name: 'Teste', code: '', coordinateSystem: 'UTM',
      startStation: 0, startE: 500000, startN: 7200000, startAzimuthDeg: 0,
      horizontalElements: 'T;100', verticalStartElevation: 100, verticalElements: 'G;100;2',
      superelevationProfile: '0;2\n100;2', pavementLayers: 'Revestimento;0,05\nBase;0,15', notes: '',
    );
    final r = RoadProjectEngine(p).stakeout(station: 50, offset: 10, layer: 'Base');
    expect(r.point.e, closeTo(500010, 1e-8));
    expect(r.point.n, closeTo(7200050, 1e-8));
    // eixo = 101.00; transversal +0.20; topo Base após revestimento = -0.05
    expect(r.elevation, closeTo(101.15, 1e-10));
  });

  test('clotoide altera azimute continuamente', () {
    final h = HorizontalAlignment(startStation: 0, startPoint: const Point2D(0,0), startAzimuthDeg: 0, elements: HorizontalAlignment.parseElements('S;60;0;300;D'));
    final end = h.at(60);
    expect(end.azimuthDeg, closeTo(5.729577951, 1e-6));
    expect(end.center.n, greaterThan(59));
    expect(end.center.e, greaterThan(0));
  });
}
