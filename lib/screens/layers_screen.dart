import 'package:flutter/material.dart';
import '../core/topo_math.dart';

class LayersScreen extends StatefulWidget{const LayersScreen({super.key});@override State<LayersScreen> createState()=>_LayersScreenState();}
class _LayersScreenState extends State<LayersScreen>{final z=TextEditingController(),t=TextEditingController(text:'0.05;0.15;0.20;0.20');String out='';@override void dispose(){z.dispose();t.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Camadas do pavimento')),body:ListView(padding:const EdgeInsets.all(16),children:[
 const Text('Informe a cota do greide acabado e as espessuras de cima para baixo, em metros.'),const SizedBox(height:12),TextField(controller:z,keyboardType:const TextInputType.numberWithOptions(decimal:true,signed:true),decoration:const InputDecoration(labelText:'Cota acabada',suffixText:'m',border:OutlineInputBorder())),const SizedBox(height:12),TextField(controller:t,maxLines:3,decoration:const InputDecoration(labelText:'Espessuras separadas por ;',border:OutlineInputBorder())),const SizedBox(height:12),
 FilledButton(onPressed:(){try{final ts=t.text.split(';').where((e)=>e.trim().isNotEmpty).map(TopoMath.parsePtBr).toList();final zs=TopoMath.pavementLayerElevations(finishedGradeElevation:TopoMath.parsePtBr(z.text),thicknesses:ts);final b=StringBuffer('Topo acabado: ${TopoMath.formatPtBr(zs[0])} m\n');for(var i=1;i<zs.length;i++)b.writeln('Fundo camada $i: ${TopoMath.formatPtBr(zs[i])} m');setState(()=>out=b.toString());}catch(e){setState(()=>out='ERRO: $e');}},child:const Text('CALCULAR COTAS')),
 if(out.isNotEmpty)Card(child:Padding(padding:const EdgeInsets.all(16),child:SelectableText(out)))
 ]));}
