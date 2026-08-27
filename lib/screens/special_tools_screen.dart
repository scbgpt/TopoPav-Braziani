import 'package:flutter/material.dart';
import 'cross_section_screen.dart';
import 'bowditch_screen.dart';
import 'station_offset_screen.dart';
import 'layers_screen.dart';
import 'slope_stake_screen.dart';
import 'polygon_area_screen.dart';
import 'mass_haul_screen.dart';
import '../project/projects_screen.dart';

class SpecialToolsScreen extends StatelessWidget {
  const SpecialToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tools = [
      ('Projetos, locação e Nota de Serviço', 'Eixo horizontal/vertical, camadas, E/N/Z e Nota de Serviço em PDF.', Icons.assignment, const ProjectsScreen()),
      ('Estaca + offset em eixo reto', 'Gera E/N a partir de dois pontos do eixo.', Icons.straighten, const StationOffsetScreen()),
      ('Seção: área de corte e aterro', 'Separa automaticamente corte e aterro inclusive onde há cruzamento.', Icons.landscape, const CrossSectionScreen()),
      ('Ajuste de poligonal — Bowditch', 'Compensa fechamento linear proporcionalmente aos comprimentos.', Icons.polyline, const BowditchScreen()),
      ('Cotas das camadas do pavimento', 'Calcula topo/subtopo de revestimento, base, sub-base etc.', Icons.layers, const LayersScreen()),
      ('Slope stake / encontro de talude', 'Procura interseção terreno × talude em uma seção.', Icons.change_history, const SlopeStakeScreen()),
      ('Área por coordenadas', 'Calcula área de polígono E/N e converte para hectares.', Icons.crop_square, const PolygonAreaScreen()),
      ('Diagrama de massas — acumulados', 'Gera volumes líquidos e acumulados por estaca.', Icons.show_chart, const MassHaulScreen()),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Ferramentas avançadas')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: tools.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final t = tools[i];
          return Card(child: ListTile(
            leading: CircleAvatar(child: Icon(t.$3)),
            title: Text(t.$1),
            subtitle: Text(t.$2),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => t.$4)),
          ));
        },
      ),
    );
  }
}
