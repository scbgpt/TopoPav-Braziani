import 'package:flutter/material.dart';
import '../core/topo_math.dart';

class CrossSectionScreen extends StatefulWidget { const CrossSectionScreen({super.key}); @override State<CrossSectionScreen> createState()=>_CrossSectionScreenState(); }
class _CrossSectionScreenState extends State<CrossSectionScreen>{
  final offsets=TextEditingController(text:'-6;-3;0;3;6');
  final diffs=TextEditingController(text:'0,30;0,10;-0,20;-0,10;0,25');
  String out='';
  List<double> parseList(String s)=>s.split(RegExp(r'[;\n]+')).where((e)=>e.trim().isNotEmpty).map(TopoMath.parsePtBr).toList();
  @override void dispose(){offsets.dispose();diffs.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Área de corte e aterro')),body:ListView(padding:const EdgeInsets.all(16),children:[
    const Text('Informe listas na mesma ordem. Diferença = terreno − projeto: positiva é corte; negativa é aterro.'),const SizedBox(height:12),
    TextField(controller:offsets,maxLines:3,decoration:const InputDecoration(labelText:'Offsets crescentes (m)',border:OutlineInputBorder())),const SizedBox(height:12),
    TextField(controller:diffs,maxLines:3,decoration:const InputDecoration(labelText:'Diferenças verticais terreno − projeto (m)',border:OutlineInputBorder())),const SizedBox(height:12),
    FilledButton(onPressed:(){try{final r=TopoMath.cutFillArea(parseList(offsets.text),parseList(diffs.text));setState(()=>out='CORTE = ${TopoMath.formatPtBr(r.cut)} m²\nATERRO = ${TopoMath.formatPtBr(r.fill)} m²');}catch(e){setState(()=>out='ERRO: $e');}},child:const Text('CALCULAR ÁREAS')),
    if(out.isNotEmpty) Card(child:Padding(padding:const EdgeInsets.all(16),child:SelectableText(out,style:Theme.of(context).textTheme.titleMedium)))
  ]));
}
