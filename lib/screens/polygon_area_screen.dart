import 'package:flutter/material.dart';
import '../core/models.dart';
import '../core/topo_math.dart';

class PolygonAreaScreen extends StatefulWidget {
  const PolygonAreaScreen({super.key});
  @override
  State<PolygonAreaScreen> createState() => _PolygonAreaScreenState();
}

class _PolygonAreaScreenState extends State<PolygonAreaScreen> {
  final points = TextEditingController(text: '500000;7200000\n500020;7200000\n500020;7200010\n500000;7200010');
  String out = '';

  @override
  void dispose() { points.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Área por coordenadas')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Uma coordenada por linha no formato E;N. O fechamento entre o último e o primeiro ponto é automático.'),
      const SizedBox(height: 12),
      TextField(controller: points, maxLines: 10, decoration: const InputDecoration(labelText: 'E;N', border: OutlineInputBorder())),
      const SizedBox(height: 12),
      FilledButton(onPressed: () {
        try {
          final p = <Point2D>[];
          for (final line in points.text.split('\n')) {
            if (line.trim().isEmpty) continue;
            final v = line.split(';');
            if (v.length != 2) throw const FormatException('Cada linha deve ser E;N.');
            p.add(Point2D(TopoMath.parsePtBr(v[0]), TopoMath.parsePtBr(v[1])));
          }
          final area = TopoMath.polygonArea(p);
          setState(() => out = 'Área = ${TopoMath.formatPtBr(area)} m²\nÁrea = ${TopoMath.formatPtBr(area / 10000, decimals: 4)} ha');
        } catch (e) { setState(() => out = 'ERRO: $e'); }
      }, child: const Text('CALCULAR ÁREA')),
      if (out.isNotEmpty) Card(child: Padding(padding: const EdgeInsets.all(16), child: SelectableText(out, style: Theme.of(context).textTheme.titleMedium))),
    ]),
  );
}
