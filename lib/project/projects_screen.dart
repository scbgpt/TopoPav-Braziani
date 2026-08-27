import 'package:flutter/material.dart';
import '../core/road_project.dart';
import 'project_detail_screen.dart';
import 'project_editor_screen.dart';
import 'project_store.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});
  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  List<RoadProject> projects = [];
  bool loading = true;

  @override
  void initState() { super.initState(); reload(); }

  Future<void> reload() async {
    final list = await ProjectStore().load();
    if (mounted) setState(() { projects = list; loading = false; });
  }

  Future<void> create() async {
    final changed = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const ProjectEditorScreen()));
    if (changed == true) await reload();
  }

  Future<void> remove(RoadProject p) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(title: const Text('Excluir projeto?'), content: Text('Excluir "${p.name}" do armazenamento local deste aparelho?'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Excluir'))])) ?? false;
    if (!ok) return;
    await ProjectStore().delete(p.id);
    await reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Projetos rodoviários')),
        floatingActionButton: FloatingActionButton.extended(onPressed: create, icon: const Icon(Icons.add), label: const Text('NOVO PROJETO')),
        body: loading ? const Center(child: CircularProgressIndicator()) : projects.isEmpty
            ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.folder_open, size: 64), const SizedBox(height: 12), Text('Nenhum projeto salvo.', style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 8), const Text('Crie um projeto para cadastrar eixo, perfil, superelevação, camadas e gerar notas de serviço.'), const SizedBox(height: 16), FilledButton.icon(onPressed: create, icon: const Icon(Icons.add), label: const Text('CRIAR PRIMEIRO PROJETO'))])))
            : ListView.separated(padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), itemCount: projects.length, separatorBuilder: (_, __) => const SizedBox(height: 8), itemBuilder: (context, i) {
                final p = projects[i];
                return Card(child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.route)),
                  title: Text(p.name),
                  subtitle: Text('${p.code.isEmpty ? 'Sem código' : p.code}\n${p.coordinateSystem}'),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(onSelected: (v) { if (v == 'delete') remove(p); }, itemBuilder: (_) => const [PopupMenuItem(value: 'delete', child: Text('Excluir'))]),
                  onTap: () async {
                    final changed = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => ProjectDetailScreen(project: p)));
                    if (changed == true) await reload();
                  },
                ));
              }),
      );
}
