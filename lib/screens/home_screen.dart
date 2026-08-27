import 'package:flutter/material.dart';
import '../core/calculator_catalog.dart';
import 'calculator_screen.dart';
import 'special_tools_screen.dart';
import '../project/projects_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = calculatorCatalog.where((c) {
      final q = query.trim().toLowerCase();
      return q.isEmpty || c.title.toLowerCase().contains(q) || c.category.toLowerCase().contains(q);
    }).toList();
    final categories = <String, List<CalcDefinition>>{};
    for (final c in filtered) {
      categories.putIfAbsent(c.category, () => []).add(c);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('TopoPav Braziani'),
        actions: [
          IconButton(
            tooltip: 'Ferramentas avançadas',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SpecialToolsScreen())),
            icon: const Icon(Icons.engineering),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('CAMPO • PAVIMENTAÇÃO • TOPOGRAFIA', style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Text('Cálculos topográficos offline para implantação e controle de obras viárias.', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 10),
                  const Text('Convenção padrão: azimute a partir do Norte no sentido horário; offset positivo à direita no sentido crescente do eixo. Confira sempre o sistema e o projeto antes da locação.'),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), labelText: 'Buscar cálculo', border: OutlineInputBorder()),
              onChanged: (v) => setState(() => query = v),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProjectsScreen())),
              icon: const Icon(Icons.assignment),
              label: const Text('PROJETOS • LOCAÇÃO • NOTA DE SERVIÇO'),
            ),
            const SizedBox(height: 10),
            FilledButton.tonalIcon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SpecialToolsScreen())),
              icon: const Icon(Icons.engineering),
              label: const Text('OUTRAS FERRAMENTAS DE OBRA'),
            ),
            const SizedBox(height: 18),
            for (final entry in categories.entries) ...[
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 6),
                child: Text(entry.key, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
              ),
              for (final calc in entry.value)
                Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.calculate_outlined)),
                    title: Text(calc.title),
                    subtitle: Text(calc.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CalculatorScreen(definition: calc))),
                  ),
                ),
            ],
            const SizedBox(height: 24),
            const Text('TopoPav v0.4 • cálculos são apoio técnico e não substituem projeto, especificação, norma aplicável ou conferência do responsável técnico.', textAlign: TextAlign.center),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
