import 'package:flutter/material.dart';
import '../core/road_project.dart';
import '../core/topo_math.dart';

class StakeoutProjectScreen extends StatefulWidget {
  final RoadProject project;
  const StakeoutProjectScreen({super.key, required this.project});
  @override
  State<StakeoutProjectScreen> createState() => _StakeoutProjectScreenState();
}

class _StakeoutProjectScreenState extends State<StakeoutProjectScreen> {
  final station = TextEditingController();
  final offset = TextEditingController(text: '0');
  String layer = 'GREIDE';
  String out = '';

  @override
  void initState() {
    super.initState();
    station.text = TopoMath.stationToKmPlus(widget.project.startStation);
  }

  @override
  void dispose() { station.dispose(); offset.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final layers = ['GREIDE', ...widget.project.layers().map((e) => e.name)];
    return Scaffold(
      appBar: AppBar(title: const Text('Locação automática E/N/Z')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(widget.project.name, style: Theme.of(context).textTheme.titleLarge),
        Text(widget.project.coordinateSystem),
        const SizedBox(height: 14),
        TextField(controller: station, decoration: const InputDecoration(labelText: 'Estaca', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: offset, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), decoration: const InputDecoration(labelText: 'Offset (+ direita / − esquerda)', suffixText: 'm', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(value: layer, items: layers.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => layer = v ?? 'GREIDE'), decoration: const InputDecoration(labelText: 'Camada (topo)', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: () {
          try {
            final r = RoadProjectEngine(widget.project).stakeout(station: TopoMath.parsePtBr(station.text), offset: TopoMath.parsePtBr(offset.text), layer: layer);
            setState(() => out = [
              'Estaca = ${TopoMath.stationToKmPlus(r.station)}',
              'Offset = ${TopoMath.formatPtBr(r.offset)} m',
              'E = ${TopoMath.formatPtBr(r.point.e, decimals: 3)} m',
              'N = ${TopoMath.formatPtBr(r.point.n, decimals: 3)} m',
              'Z = ${TopoMath.formatPtBr(r.elevation, decimals: 3)} m',
              'Azimute eixo = ${r.azimuthDeg.toStringAsFixed(6)}°',
              'Cota eixo = ${TopoMath.formatPtBr(r.centerElevation, decimals: 3)} m',
              'Superelevação = ${r.crossSlopePercent.toStringAsFixed(4)} %',
              'Camada = ${r.layer} (prof. ${TopoMath.formatPtBr(r.layerDepth, decimals: 3)} m)',
              'Horizontal: ${r.horizontalElement} | Vertical: ${r.verticalElement}',
            ].join('\n'));
          } catch (e) { setState(() => out = 'ERRO: $e'); }
        }, icon: const Icon(Icons.gps_fixed), label: const Text('CALCULAR PONTO DE LOCAÇÃO')),
        if (out.isNotEmpty) Card(child: Padding(padding: const EdgeInsets.all(16), child: SelectableText(out, style: Theme.of(context).textTheme.titleMedium))),
        const SizedBox(height: 12),
        const Text('Use o resultado somente após conferir sistema de coordenadas, sentido do eixo, sinais de offset, geometria horizontal/vertical e convenção de superelevação do projeto.'),
      ]),
    );
  }
}
