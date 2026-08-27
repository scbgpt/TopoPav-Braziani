import 'package:flutter/material.dart';
import '../core/calculator_catalog.dart';
import '../core/topo_math.dart';

class CalculatorScreen extends StatefulWidget {
  final CalcDefinition definition;
  const CalculatorScreen({super.key, required this.definition});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late final List<TextEditingController> controllers;
  List<String> result = const [];
  String? error;

  @override
  void initState() {
    super.initState();
    controllers = List.generate(widget.definition.fields.length, (_) => TextEditingController());
  }

  @override
  void dispose() {
    for (final c in controllers) c.dispose();
    super.dispose();
  }

  void calculate() {
    try {
      final values = controllers.map((c) => TopoMath.parsePtBr(c.text)).toList();
      setState(() {
        result = widget.definition.runner(values);
        error = null;
      });
    } catch (e) {
      setState(() {
        result = const [];
        error = e.toString().replaceFirst('Invalid argument(s): ', '').replaceFirst('FormatException: ', '');
      });
    }
  }

  void clearAll() {
    for (final c in controllers) c.clear();
    setState(() { result = const []; error = null; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.definition.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(widget.definition.description, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 18),
          for (var i = 0; i < controllers.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(
                controller: controllers[i],
                keyboardType: widget.definition.fields[i].toLowerCase().contains('estaca')
                    ? TextInputType.text
                    : const TextInputType.numberWithOptions(decimal: true, signed: true),
                decoration: InputDecoration(labelText: widget.definition.fields[i], suffixText: widget.definition.units[i], border: const OutlineInputBorder()),
              ),
            ),
          Row(children: [
            Expanded(child: FilledButton.icon(onPressed: calculate, icon: const Icon(Icons.calculate), label: const Text('CALCULAR'))),
            const SizedBox(width: 10),
            IconButton.filledTonal(onPressed: clearAll, icon: const Icon(Icons.delete_outline), tooltip: 'Limpar'),
          ]),
          if (error != null) ...[
            const SizedBox(height: 16),
            Card(color: Theme.of(context).colorScheme.errorContainer, child: Padding(padding: const EdgeInsets.all(14), child: Text(error!))),
          ],
          if (result.isNotEmpty) ...[
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('RESULTADO', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const Divider(),
                  for (final r in result) Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: SelectableText(r, style: Theme.of(context).textTheme.titleMedium)),
                ]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
