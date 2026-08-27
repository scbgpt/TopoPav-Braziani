import 'models.dart';
import 'topo_math.dart';

typedef CalcRunner = List<String> Function(List<double> v);

class CalcDefinition {
  final String id;
  final String title;
  final String category;
  final String description;
  final List<String> fields;
  final List<String> units;
  final CalcRunner runner;
  const CalcDefinition({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.fields,
    required this.units,
    required this.runner,
  });
}

final calculatorCatalog = <CalcDefinition>[
  CalcDefinition(
    id: 'dms_to_deg',
    title: 'DMS para graus decimais',
    category: 'CONVERSÕES',
    description: 'Converte graus, minutos e segundos para graus decimais.',
    fields: ['Graus', 'Minutos', 'Segundos'],
    units: ['°', '\'', '"'],
    runner: (v) => ['Decimal = ${TopoMath.dmsToDeg(v[0], v[1], v[2]).toStringAsFixed(10)}°'],
  ),
  CalcDefinition(
    id: 'deg_to_dms',
    title: 'Graus decimais para DMS',
    category: 'CONVERSÕES',
    description: 'Converte graus decimais para graus, minutos e segundos.',
    fields: ['Graus decimais'],
    units: ['°'],
    runner: (v) => ['DMS = ${TopoMath.degToDms(v[0])}'],
  ),
  CalcDefinition(
    id: 'circular_arc_point',
    title: 'Coordenada em curva circular',
    category: 'EIXO',
    description: 'Calcula ponto pela coordenada do PC, azimute tangente, raio e arco. Sinal de arco: positivo=curva à direita; negativo=esquerda.',
    fields: ['E do PC', 'N do PC', 'Azimute tangente', 'Raio', 'Arco com sinal'],
    units: ['m', 'm', 'graus', 'm', 'm'],
    runner: (v) {
      final right = v[4] >= 0;
      final r = TopoMath.circularArcPoint(pc: Point2D(v[0], v[1]), tangentAzimuthDeg: v[2], radius: v[3], arcLength: v[4].abs(), rightTurn: right);
      return ['E = ${TopoMath.formatPtBr(r.point.e)} m', 'N = ${TopoMath.formatPtBr(r.point.n)} m', 'Az. tangente = ${r.tangentAzimuthDeg.toStringAsFixed(6)}°'];
    },
  ),
  CalcDefinition(
    id: 'line_intersection',
    title: 'Interseção de duas retas',
    category: 'COORDENADAS',
    description: 'Interseção das retas infinitas P1–P2 e P3–P4.',
    fields: ['E1','N1','E2','N2','E3','N3','E4','N4'],
    units: ['m','m','m','m','m','m','m','m'],
    runner: (v) {
      final p = TopoMath.lineIntersection(Point2D(v[0],v[1]),Point2D(v[2],v[3]),Point2D(v[4],v[5]),Point2D(v[6],v[7]));
      return p == null ? ['Retas paralelas ou coincidentes.'] : ['E = ${TopoMath.formatPtBr(p.e)} m','N = ${TopoMath.formatPtBr(p.n)} m'];
    },
  ),
  CalcDefinition(
    id: 'forward',
    title: 'Coordenadas por distância e azimute',
    category: 'COORDENADAS',
    description: 'Problema direto. Azimute contado do Norte, sentido horário.',
    fields: ['Este inicial', 'Norte inicial', 'Distância', 'Azimute'],
    units: ['m', 'm', 'm', 'graus'],
    runner: (v) {
      final r = TopoMath.forward(Point2D(v[0], v[1]), v[2], v[3]);
      return ['E = ${TopoMath.formatPtBr(r.point.e)} m', 'N = ${TopoMath.formatPtBr(r.point.n)} m'];
    },
  ),
  CalcDefinition(
    id: 'inverse',
    title: 'Distância e azimute entre pontos',
    category: 'COORDENADAS',
    description: 'Problema inverso entre duas coordenadas planas.',
    fields: ['E1', 'N1', 'E2', 'N2'],
    units: ['m', 'm', 'm', 'm'],
    runner: (v) {
      final r = TopoMath.inverse(Point2D(v[0], v[1]), Point2D(v[2], v[3]));
      return ['Distância = ${TopoMath.formatPtBr(r.distance)} m', 'Azimute = ${r.azimuthDeg.toStringAsFixed(6)}°', 'Rumo = ${r.quadrantBearing}'];
    },
  ),
  CalcDefinition(
    id: 'grade',
    title: 'Cota por greide',
    category: 'PAVIMENTAÇÃO',
    description: 'Interpola/extrapola a cota em greide constante.',
    fields: ['Estaca referência', 'Cota referência', 'Greide', 'Estaca desejada'],
    units: ['m', 'm', '%', 'm'],
    runner: (v) => ['Cota = ${TopoMath.formatPtBr(TopoMath.designGradeElevation(referenceStation: v[0], referenceElevation: v[1], gradePercent: v[2], station: v[3]))} m'],
  ),
  CalcDefinition(
    id: 'slope',
    title: 'Declividade',
    category: 'GEOMETRIA',
    description: 'Converte desnível e distância em %, graus e relação aproximada H:V.',
    fields: ['Desnível ΔZ', 'Distância horizontal'],
    units: ['m', 'm'],
    runner: (v) {
      final p = TopoMath.slopePercent(v[0], v[1]);
      final deg = TopoMath.slopeDegreesFromPercent(p);
      final hv = v[0].abs() < 1e-12 ? double.infinity : v[1].abs() / v[0].abs();
      return ['Declividade = ${p.toStringAsFixed(4)} %', 'Ângulo = ${deg.toStringAsFixed(6)}°', 'Relação ≈ ${hv.isInfinite ? 'horizontal' : '${hv.toStringAsFixed(3)}H:1V'}'];
    },
  ),
  CalcDefinition(
    id: 'curve',
    title: 'Curva horizontal circular simples',
    category: 'EIXO',
    description: 'Calcula elementos principais da curva a partir de R, Δ e estaca do PI.',
    fields: ['Raio R', 'Ângulo Δ', 'Estaca PI'],
    units: ['m', 'graus', 'm'],
    runner: (v) {
      final r = TopoMath.simpleCircularCurve(radius: v[0], deltaDeg: v[1], piStation: v[2]);
      return [
        'T = ${TopoMath.formatPtBr(r.tangent)} m',
        'L = ${TopoMath.formatPtBr(r.length)} m',
        'E = ${TopoMath.formatPtBr(r.external)} m',
        'M = ${TopoMath.formatPtBr(r.middleOrdinate)} m',
        'Corda longa = ${TopoMath.formatPtBr(r.longChord)} m',
        'PC = ${TopoMath.stationToKmPlus(r.pcStation)}',
        'PT = ${TopoMath.stationToKmPlus(r.ptStation)}',
      ];
    },
  ),
  CalcDefinition(
    id: 'clothoid',
    title: 'Clotoide de transição',
    category: 'EIXO',
    description: 'Coordenadas locais e deflexão de uma clotoide com A²=R·L.',
    fields: ['Comprimento L', 'Raio final R'],
    units: ['m', 'm'],
    runner: (v) {
      final p = TopoMath.clothoidLocal(length: v[0], radiusAtEnd: v[1]);
      final d = TopoMath.clothoidDeflectionDeg(length: v[0], radiusAtEnd: v[1]);
      return ['X local = ${TopoMath.formatPtBr(p.e, decimals: 4)} m', 'Y local = ${TopoMath.formatPtBr(p.n, decimals: 4)} m', 'Deflexão = ${d.toStringAsFixed(6)}°'];
    },
  ),
  CalcDefinition(
    id: 'vcurve',
    title: 'Curva vertical parabólica',
    category: 'EIXO',
    description: 'Cota e greide em qualquer ponto entre PVC e PVT.',
    fields: ['Estaca PVC', 'Cota PVC', 'Comprimento L', 'g1', 'g2', 'Estaca desejada'],
    units: ['m', 'm', 'm', '%', '%', 'm'],
    runner: (v) {
      final r = TopoMath.verticalParabola(pvcStation: v[0], pvcElevation: v[1], length: v[2], g1Percent: v[3], g2Percent: v[4], station: v[5]);
      final ext = TopoMath.verticalCurveExtremumStation(pvcStation: v[0], length: v[2], g1Percent: v[3], g2Percent: v[4]);
      return ['Cota = ${TopoMath.formatPtBr(r.elevation)} m', 'Greide local = ${r.grade.toStringAsFixed(5)} %', if (ext != null) 'Extremo = ${TopoMath.stationToKmPlus(ext)}'];
    },
  ),
  CalcDefinition(
    id: 'level',
    title: 'Nivelamento geométrico',
    category: 'ALTIMETRIA',
    description: 'Cota destino = RN + ré − vante.',
    fields: ['Cota RN', 'Leitura de ré', 'Leitura de vante'],
    units: ['m', 'm', 'm'],
    runner: (v) => ['Cota destino = ${TopoMath.formatPtBr(TopoMath.differentialLeveling(benchmarkElevation: v[0], backsight: v[1], foresight: v[2]))} m'],
  ),
  CalcDefinition(
    id: 'triglevel',
    title: 'Nivelamento trigonométrico',
    category: 'ALTIMETRIA',
    description: 'Usa distância inclinada e ângulo zenital.',
    fields: ['Cota estação', 'Distância inclinada', 'Ângulo zenital', 'Altura instrumento', 'Altura prisma'],
    units: ['m', 'm', 'graus', 'm', 'm'],
    runner: (v) => ['Cota alvo = ${TopoMath.formatPtBr(TopoMath.trigLeveling(stationElevation: v[0], slopeDistance: v[1], zenithAngleDeg: v[2], instrumentHeight: v[3], prismHeight: v[4]))} m'],
  ),
  CalcDefinition(
    id: 'volume',
    title: 'Volume por áreas médias',
    category: 'TERRAPLENAGEM',
    description: 'Volume entre duas seções pelo método das áreas médias.',
    fields: ['Área 1', 'Área 2', 'Distância'],
    units: ['m²', 'm²', 'm'],
    runner: (v) => ['Volume = ${TopoMath.formatPtBr(TopoMath.averageEndAreaVolume(v[0], v[1], v[2]))} m³'],
  ),
  CalcDefinition(
    id: 'prism',
    title: 'Volume prismoidal',
    category: 'TERRAPLENAGEM',
    description: 'Fórmula prismoidal com área intermediária.',
    fields: ['Área inicial', 'Área média', 'Área final', 'Distância'],
    units: ['m²', 'm²', 'm²', 'm'],
    runner: (v) => ['Volume = ${TopoMath.formatPtBr(TopoMath.prismoidalVolume(v[0], v[1], v[2], v[3]))} m³'],
  ),
  CalcDefinition(
    id: 'superelevation',
    title: 'Superelevação teórica',
    category: 'PAVIMENTAÇÃO',
    description: 'Relação e + f = V²/(127R). O limite normativo deve ser verificado no projeto.',
    fields: ['Velocidade', 'Raio', 'Atrito lateral f'],
    units: ['km/h', 'm', 'adim.'],
    runner: (v) {
      final e = TopoMath.superelevationTheoretical(speedKmh: v[0], radius: v[1], sideFriction: v[2]);
      return ['e teórica = ${(e * 100).toStringAsFixed(3)} %', 'ATENÇÃO: aplicar limites e critérios do projeto/norma.'];
    },
  ),
  CalcDefinition(
    id: 'stakeout3d',
    title: 'Resíduo de locação 3D',
    category: 'CONTROLE DE OBRA',
    description: 'Diferença projeto − medido em E, N, Z, horizontal e espacial.',
    fields: ['E projeto', 'N projeto', 'Z projeto', 'E medido', 'N medido', 'Z medido'],
    units: ['m', 'm', 'm', 'm', 'm', 'm'],
    runner: (v) {
      final r = TopoMath.stakeoutResidual(design: Point3D(v[0], v[1], v[2]), measured: Point3D(v[3], v[4], v[5]));
      return [
        'ΔE = ${TopoMath.formatPtBr(r['dE']!, decimals: 4)} m',
        'ΔN = ${TopoMath.formatPtBr(r['dN']!, decimals: 4)} m',
        'ΔZ = ${TopoMath.formatPtBr(r['dZ']!, decimals: 4)} m',
        'Erro H = ${TopoMath.formatPtBr(r['horizontal']!, decimals: 4)} m',
        'Erro 3D = ${TopoMath.formatPtBr(r['spatial']!, decimals: 4)} m',
      ];
    },
  ),
];
