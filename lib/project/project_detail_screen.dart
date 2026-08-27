import 'package:flutter/material.dart';
import '../core/road_project.dart';
import '../core/topo_math.dart';
import 'note_service_screen.dart';
import 'project_editor_screen.dart';
import 'stakeout_project_screen.dart';

class ProjectDetailScreen extends StatelessWidget {
  final RoadProject project;
  const ProjectDetailScreen({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final h = project.horizontal();
    final v = project.vertical();
    return Scaffold(
      appBar: AppBar(title: Text(project.name), actions: [
        IconButton(tooltip: 'Editar', icon: const Icon(Icons.edit), onPressed: () async {
          final changed = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => ProjectEditorScreen(project: project)));
          if (changed == true && context.mounted) Navigator.pop(context, true);
        }),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(project.name, style: Theme.of(context).textTheme.titleLarge),
          if (project.code.isNotEmpty) Text('Código: ${project.code}'),
          Text('Sistema: ${project.coordinateSystem}'),
          Text('Eixo: ${TopoMath.stationToKmPlus(h.startStation)} → ${TopoMath.stationToKmPlus(h.endStation)} (${TopoMath.formatPtBr(h.totalLength)} m)'),
          Text('Perfil: ${TopoMath.stationToKmPlus(v.startStation)} → ${TopoMath.stationToKmPlus(v.endStation)} (${TopoMath.formatPtBr(v.totalLength)} m)'),
          Text('Camadas: ${project.layers().length}'),
        ]))),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StakeoutProjectScreen(project: project))), icon: const Icon(Icons.gps_fixed), label: const Text('LOCAÇÃO AUTOMÁTICA E / N / Z')),
        const SizedBox(height: 10),
        FilledButton.tonalIcon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NoteServiceScreen(project: project))), icon: const Icon(Icons.description), label: const Text('GERAR NOTA DE SERVIÇO')),
        const SizedBox(height: 16),
        const Text('A Nota de Serviço usa o eixo horizontal, perfil vertical, superelevação e camadas deste projeto para calcular automaticamente as coordenadas de cada ponto.'),
      ]),
    );
  }
}
