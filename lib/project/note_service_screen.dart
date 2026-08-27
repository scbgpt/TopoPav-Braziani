import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../core/road_project.dart';
import '../core/topo_math.dart';

class ServiceNoteRow {
  final String id;
  final String stationText;
  final double offset;
  final String layer;
  final String observation;
  final RoadStakeoutResult result;
  const ServiceNoteRow({required this.id, required this.stationText, required this.offset, required this.layer, required this.observation, required this.result});
}

class NoteServiceScreen extends StatefulWidget {
  final RoadProject project;
  const NoteServiceScreen({super.key, required this.project});
  @override
  State<NoteServiceScreen> createState() => _NoteServiceScreenState();
}

class _NoteServiceScreenState extends State<NoteServiceScreen> {
  final title = TextEditingController(text: 'NOTA DE SERVIÇO DE LOCAÇÃO TOPOGRÁFICA');
  final responsible = TextEditingController();
  final rowsText = TextEditingController(text: 'P01;0+000;0;GREIDE;Eixo\nP02;0+020;3,50;Base;Bordo direito\nP03;0+020;-3,50;Base;Bordo esquerdo');
  List<ServiceNoteRow> rows = [];
  String? error;

  @override
  void dispose() { title.dispose(); responsible.dispose(); rowsText.dispose(); super.dispose(); }

  void calculate() {
    try {
      final engine = RoadProjectEngine(widget.project);
      final out = <ServiceNoteRow>[];
      final lines = rowsText.text.split('\n');
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty || line.startsWith('#')) continue;
        final v = line.split(';');
        if (v.length < 4) throw FormatException('Linha ${i + 1}: use Ponto;Estaca;Offset;Camada;Observação.');
        final id = v[0].trim();
        final stationText = v[1].trim();
        final off = TopoMath.parsePtBr(v[2]);
        final layer = v[3].trim().isEmpty ? 'GREIDE' : v[3].trim();
        final obs = v.length > 4 ? v.sublist(4).join(';').trim() : '';
        if (id.isEmpty) throw FormatException('Linha ${i + 1}: ID do ponto vazio.');
        final r = engine.stakeout(station: TopoMath.parsePtBr(stationText), offset: off, layer: layer);
        out.add(ServiceNoteRow(id: id, stationText: TopoMath.stationToKmPlus(r.station), offset: off, layer: layer, observation: obs, result: r));
      }
      if (out.isEmpty) throw const FormatException('Inclua ao menos um ponto.');
      setState(() { rows = out; error = null; });
    } catch (e) {
      setState(() { rows = []; error = e.toString().replaceFirst('FormatException: ', '').replaceFirst('Invalid argument(s): ', ''); });
    }
  }

  String csv() {
    final b = StringBuffer('PONTO;ESTACA;OFFSET;CAMADA;E;N;Z;AZIMUTE;OBSERVACAO\n');
    for (final r in rows) {
      b.writeln('${r.id};${r.stationText};${TopoMath.formatPtBr(r.offset)};${r.layer};${TopoMath.formatPtBr(r.result.point.e, decimals: 3)};${TopoMath.formatPtBr(r.result.point.n, decimals: 3)};${TopoMath.formatPtBr(r.result.elevation, decimals: 3)};${r.result.azimuthDeg.toStringAsFixed(6).replaceAll('.', ',')};${r.observation.replaceAll(';', ',')}');
    }
    return b.toString();
  }

  Future<Uint8List> makePdf() async {
    if (rows.isEmpty) calculate();
    if (rows.isEmpty) throw StateError(error ?? 'Sem pontos válidos.');
    final doc = pw.Document();
    final now = DateTime.now();
    final date = '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(24),
      header: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          pw.Text('BRAZIANI TOPOGRAFIA', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 15)),
          pw.Text('TopoPav • $date'),
        ]),
        pw.SizedBox(height: 4),
        pw.Text(title.text.trim().isEmpty ? 'NOTA DE SERVIÇO' : title.text.trim(), style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 13)),
        pw.Text('Projeto: ${widget.project.name}  |  Código: ${widget.project.code}  |  Sistema: ${widget.project.coordinateSystem}'),
        if (responsible.text.trim().isNotEmpty) pw.Text('Responsável / equipe: ${responsible.text.trim()}'),
        pw.Divider(),
      ]),
      footer: (ctx) => pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text('Página ${ctx.pageNumber}/${ctx.pagesCount}', style: const pw.TextStyle(fontSize: 8))),
      build: (ctx) => [
        pw.TableHelper.fromTextArray(
          context: ctx,
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8),
          cellStyle: const pw.TextStyle(fontSize: 7.5),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
          cellAlignment: pw.Alignment.center,
          headers: const ['Ponto', 'Estaca', 'Offset (m)', 'Camada', 'E (m)', 'N (m)', 'Z (m)', 'Azimute', 'Observação'],
          data: rows.map((r) => [
            r.id,
            r.stationText,
            TopoMath.formatPtBr(r.offset, decimals: 2),
            r.layer,
            TopoMath.formatPtBr(r.result.point.e, decimals: 3),
            TopoMath.formatPtBr(r.result.point.n, decimals: 3),
            TopoMath.formatPtBr(r.result.elevation, decimals: 3),
            '${r.result.azimuthDeg.toStringAsFixed(6)}°',
            r.observation,
          ]).toList(),
        ),
        pw.SizedBox(height: 12),
        pw.Text('Convenções: azimute a partir do Norte, sentido horário; offset positivo à direita no sentido crescente do eixo; Z considera perfil vertical + superelevação transversal − profundidade acumulada da camada.', style: const pw.TextStyle(fontSize: 8)),
        pw.SizedBox(height: 4),
        pw.Text('Documento de apoio à locação. Conferir geometria, coordenadas, datum/projeção, unidades, greide, camadas e tolerâncias antes da execução em campo.', style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold)),
      ],
    ));
    return doc.save();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Gerar Nota de Serviço')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text(widget.project.name, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(controller: title, decoration: const InputDecoration(labelText: 'Título da nota', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: responsible, decoration: const InputDecoration(labelText: 'Responsável / equipe (opcional)', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          const Text('Pontos — uma linha por ponto: Ponto;Estaca;Offset;Camada;Observação'),
          const SizedBox(height: 6),
          TextField(controller: rowsText, maxLines: 10, decoration: const InputDecoration(border: OutlineInputBorder(), alignLabelWithHint: true)),
          const SizedBox(height: 10),
          FilledButton.icon(onPressed: calculate, icon: const Icon(Icons.table_rows), label: const Text('CALCULAR NOTA')),
          if (error != null) Card(color: Theme.of(context).colorScheme.errorContainer, child: Padding(padding: const EdgeInsets.all(12), child: Text(error!))),
          if (rows.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('${rows.length} pontos calculados', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            SingleChildScrollView(scrollDirection: Axis.horizontal, child: DataTable(columns: const [
              DataColumn(label: Text('Ponto')), DataColumn(label: Text('Estaca')), DataColumn(label: Text('Offset')), DataColumn(label: Text('E')), DataColumn(label: Text('N')), DataColumn(label: Text('Z')), DataColumn(label: Text('Camada')),
            ], rows: rows.map((r) => DataRow(cells: [
              DataCell(Text(r.id)), DataCell(Text(r.stationText)), DataCell(Text(TopoMath.formatPtBr(r.offset, decimals: 2))), DataCell(Text(TopoMath.formatPtBr(r.result.point.e, decimals: 3))), DataCell(Text(TopoMath.formatPtBr(r.result.point.n, decimals: 3))), DataCell(Text(TopoMath.formatPtBr(r.result.elevation, decimals: 3))), DataCell(Text(r.layer)),
            ])).toList())),
            const SizedBox(height: 10),
            FilledButton.icon(onPressed: () async {
              try {
                final bytes = await makePdf();
                await Printing.sharePdf(bytes: bytes, filename: 'Nota_Servico_TopoPav.pdf');
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao gerar PDF: $e')));
              }
            }, icon: const Icon(Icons.picture_as_pdf), label: const Text('GERAR / COMPARTILHAR PDF')),
            OutlinedButton.icon(onPressed: () async {
              await Clipboard.setData(ClipboardData(text: csv()));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CSV copiado para a área de transferência.')));
            }, icon: const Icon(Icons.copy_all), label: const Text('COPIAR TABELA CSV')),
          ],
          const SizedBox(height: 24),
        ]),
      );
}
