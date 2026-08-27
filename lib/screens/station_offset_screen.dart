import 'package:flutter/material.dart';
import '../core/models.dart';
import '../core/topo_math.dart';

class StationOffsetScreen extends StatefulWidget {
  const StationOffsetScreen({super.key});
  @override State<StationOffsetScreen> createState() => _StationOffsetScreenState();
}

class _StationOffsetScreenState extends State<StationOffsetScreen> {
  final cs = List.generate(6, (_) => TextEditingController());
  String out = '';
  @override void dispose(){ for(final c in cs)c.dispose(); super.dispose(); }
  @override Widget build(BuildContext context){
    const labels=['E início','N início','E fim','N fim','Distância desde início','Offset (+ direita / − esquerda)'];
    return Scaffold(appBar:AppBar(title:const Text('Estaca + offset')),body:ListView(padding:const EdgeInsets.all(16),children:[
      const Text('Eixo reto definido por dois pontos. Offset positivo fica à direita olhando no sentido início → fim.'),const SizedBox(height:16),
      for(var i=0;i<6;i++) Padding(padding:const EdgeInsets.only(bottom:10),child:TextField(controller:cs[i],keyboardType:const TextInputType.numberWithOptions(decimal:true,signed:true),decoration:InputDecoration(labelText:labels[i],suffixText:'m',border:const OutlineInputBorder()))),
      FilledButton(onPressed:(){try{final v=cs.map((e)=>TopoMath.parsePtBr(e.text)).toList();final p=TopoMath.stationOffsetOnLine(start:Point2D(v[0],v[1]),end:Point2D(v[2],v[3]),stationFromStart:v[4],offset:v[5]);setState(()=>out='E = ${TopoMath.formatPtBr(p.e)} m\nN = ${TopoMath.formatPtBr(p.n)} m');}catch(e){setState(()=>out='ERRO: $e');}},child:const Text('CALCULAR')),
      if(out.isNotEmpty) Card(child:Padding(padding:const EdgeInsets.all(16),child:SelectableText(out,style:Theme.of(context).textTheme.titleMedium)))
    ]));
  }
}
