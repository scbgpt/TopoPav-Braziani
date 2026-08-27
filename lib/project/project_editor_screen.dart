import 'package:flutter/material.dart';
import '../core/road_alignment.dart';
import '../core/road_project.dart';
import '../core/topo_math.dart';
import 'project_store.dart';

class ProjectEditorScreen extends StatefulWidget {
  final RoadProject? project;
  const ProjectEditorScreen({super.key, this.project});

  @override
  State<ProjectEditorScreen> createState() => _ProjectEditorScreenState();
}

class _ProjectEditorScreenState extends State<ProjectEditorScreen> {
  late final List<TextEditingController> c;
  String? error;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.project;
    c = [
      TextEditingController(text: p?.name ?? 'Obra rodoviária'),
      TextEditingController(text: p?.code ?? ''),
      TextEditingController(text: p?.coordinateSystem ?? 'SIRGAS2000 / UTM'),
      TextEditingController(text: p == null ? '0+000' : TopoMath.stationToKmPlus(p.startStation)),
      TextEditingController(text: p?.startE.toString().replaceAll('.', ',') ?? '500000,000'),
      TextEditingController(text: p?.startN.toString().replaceAll('.', ',') ?? '7200000,000'),
      TextEditingController(text: p?.startAzimuthDeg.toString().replaceAll('.', ',') ?? '0,000000'),
      TextEditingController(text: p?.horizontalElements ?? 'T;100\nS;60;0;300;D\nC;157,08;300;D\nS;60;300;0;D\nT;200'),
      TextEditingController(text: p?.verticalStartElevation.toString().replaceAll('.', ',') ?? '100,000'),
      TextEditingController(text: p?.verticalElements ?? 'G;100;2,0\nV;80;2,0;-1,0\nG;397,08;-1,0'),
      TextEditingController(text: p?.superelevationProfile ?? '0+000;0\n0+100;0\n0+160;2\n0+300;2\n0+377,08;0\n0+577,08;0'),
      TextEditingController(text: p?.pavementLayers ?? 'Revestimento;0,05\nBase;0,15\nSub-base;0,20'),
      TextEditingController(text: p?.notes ?? ''),
    ];
  }

  @override
  void dispose() {
    for (final x in c) x.dispose();
    super.dispose();
  }

  Future<void> save() async {
    setState(() { saving = true; error = null; });
    try {
      final project = RoadProject(
        id: widget.project?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: c[0].text.trim(),
        code: c[1].text.trim(),
        coordinateSystem: c[2].text.trim(),
        startStation: TopoMath.parsePtBr(c[3].text),
        startE: TopoMath.parsePtBr(c[4].text),
        startN: TopoMath.parsePtBr(c[5].text),
        startAzimuthDeg: TopoMath.parsePtBr(c[6].text),
        horizontalElements: c[7].text,
        verticalStartElevation: TopoMath.parsePtBr(c[8].text),
        verticalElements: c[9].text,
        superelevationProfile: c[10].text,
        pavementLayers: c[11].text,
        notes: c[12].text,
      );
      if (project.name.isEmpty) throw const FormatException('Informe o nome do projeto.');
      final h = project.horizontal();
      final v = project.vertical();
      project.superelevation();
      project.layers();
      // Validação de início/fim para pegar inconsistências de sintaxe antes de salvar.
      h.at(h.startStation);
      h.at(h.endStation);
      v.at(v.startStation);
      v.at(v.endStation);
      await ProjectStore().upsert(project);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      setState(() => error = e.toString().replaceFirst('FormatException: ', '').replaceFirst('Invalid argument(s): ', ''));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget field(int i, String label, {String? helper, int maxLines = 1, bool numeric = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c[i],
          maxLines: maxLines,
          keyboardType: numeric ? const TextInputType.numberWithOptions(decimal: true, signed: true) : TextInputType.text,
          decoration: InputDecoration(labelText: label, helperText: helper, border: const OutlineInputBorder(), alignLabelWithHint: maxLines > 1),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.project == null ? 'Novo projeto rodoviário' : 'Editar projeto')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          field(0, 'Nome do projeto'),
          field(1, 'Código / contrato'),
          field(2, 'Sistema de coordenadas'),
          const Divider(),
          Text('EIXO HORIZONTAL', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          field(3, 'Estaca inicial', helper: 'Ex.: 12+340,00'),
          field(4, 'E inicial', numeric: true),
          field(5, 'N inicial', numeric: true),
          field(6, 'Azimute inicial (graus)', numeric: true),
          field(7, 'Elementos horizontais', maxLines: 7, helper: 'T;L  |  C;L;R;D/E  |  S;L;Rinicial;Rfinal;D/E. Use 0 para raio infinito na clotoide.'),
          const Divider(),
          Text('PERFIL VERTICAL', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          field(8, 'Cota do eixo na estaca inicial', numeric: true),
          field(9, 'Elementos verticais', maxLines: 6, helper: 'G;L;greide%  |  V;L;g1%;g2%'),
          const Divider(),
          Text('SUPERELEVAÇÃO / DECLIVIDADE TRANSVERSAL', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const Text('Convenção: valor positivo eleva o lado direito (+offset). Interpolação linear entre linhas.'),
          const SizedBox(height: 8),
          field(10, 'Estaca;percentual', maxLines: 6),
          const Divider(),
          Text('CAMADAS DO PAVIMENTO', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          field(11, 'Nome;espessura (m)', maxLines: 5, helper: 'A profundidade é acumulada a partir do greide acabado.'),
          field(12, 'Observações do projeto', maxLines: 3),
          if (error != null) Card(color: Theme.of(context).colorScheme.errorContainer, child: Padding(padding: const EdgeInsets.all(12), child: Text(error!))),
          const SizedBox(height: 8),
          FilledButton.icon(onPressed: saving ? null : save, icon: const Icon(Icons.save), label: Text(saving ? 'SALVANDO...' : 'VALIDAR E SALVAR PROJETO')),
          const SizedBox(height: 24),
        ]),
      );
}
