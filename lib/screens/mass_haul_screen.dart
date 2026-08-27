import 'package:flutter/material.dart';
import '../core/topo_math.dart';

class MassHaulScreen extends StatefulWidget {
  const MassHaulScreen({super.key});
  @override
  State<MassHaulScreen> createState() => _MassHaulScreenState();
}

class _MassHaulScreenState extends State<MassHaulScreen> {
  final rows = TextEditingController(text: '0+000;12,0;0\n0+020;10,0;2,0\n0+040;4,0;8,0\n0+060;0;12,0');
  final factor = TextEditingController(text: '1,00');
  String out = '';

  @override
  void dispose() { rows.dispose(); factor.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Diagrama de massas — dados')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Cada linha: estaca;área de corte;área de aterro. O saldo é corte − aterro×fator. Esta ferramenta gera os volumes acumulados para conferência/tabulação.'),
      const SizedBox(height: 12),
      TextField(controller: rows, maxLines: 10, decoration: const InputDecoration(labelText: 'Estaca;Corte(m²);Aterro(m²)', border: OutlineInputBorder())),
      const SizedBox(height: 12),
      TextField(controller: factor, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Fator aplicado ao aterro', border: OutlineInputBorder())),
      const SizedBox(height: 12),
      FilledButton(onPressed: () {
        try {
          final st = <double>[], cut = <double>[], fill = <double>[];
          for (final line in rows.text.split('\n')) {
            if (line.trim().isEmpty) continue;
            final v = line.split(';');
            if (v.length != 3) throw const FormatException('Cada linha deve ter estaca;corte;aterro.');
            st.add(TopoMath.parsePtBr(v[0]));
            cut.add(TopoMath.parsePtBr(v[1]));
            fill.add(TopoMath.parsePtBr(v[2]));
          }
          final r = TopoMath.massHaul(stations: st, cutAreas: cut, fillAreas: fill, fillFactor: TopoMath.parsePtBr(factor.text));
          final b = StringBuffer('ESTACA | ΔV (m³) | ACUMULADO (m³)\n');
          for (final row in r) {
            b.writeln('${TopoMath.stationToKmPlus(row.station)} | ${TopoMath.formatPtBr(row.intervalVolume)} | ${TopoMath.formatPtBr(row.cumulativeVolume)}');
          }
          setState(() => out = b.toString());
        } catch (e) { setState(() => out = 'ERRO: $e'); }
      }, child: const Text('CALCULAR ACUMULADOS')),
      if (out.isNotEmpty) Card(child: Padding(padding: const EdgeInsets.all(16), child: SelectableText(out))),
    ]),
  );
}
