import 'package:flutter/material.dart';
import '../core/models.dart';
import '../core/topo_math.dart';

class BowditchScreen extends StatefulWidget { const BowditchScreen({super.key}); @override State<BowditchScreen> createState()=>_BowditchScreenState(); }
class _BowditchScreenState extends State<BowditchScreen>{
 final se=TextEditingController(),sn=TextEditingController(),ee=TextEditingController(),en=TextEditingController(),legs=TextEditingController(text:'100;0\n100;90\n100;180\n99.98;270'); String out='';
 @override void dispose(){for(final c in [se,sn,ee,en,legs])c.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Bowditch')),body:ListView(padding:const EdgeInsets.all(16),children:[
 const Text('Cada linha das pernas: distância;azimute. Informe início e coordenada conhecida do fechamento.'),const SizedBox(height:10),
 Wrap(spacing:8,runSpacing:8,children:[for(final p in [('E inicial',se),('N inicial',sn),('E final conhecida',ee),('N final conhecida',en)]) SizedBox(width:MediaQuery.sizeOf(context).width>650?280:double.infinity,child:TextField(controller:p.$2,keyboardType:const TextInputType.numberWithOptions(decimal:true,signed:true),decoration:InputDecoration(labelText:p.$1,border:const OutlineInputBorder()))) ]),const SizedBox(height:12),
 TextField(controller:legs,maxLines:7,decoration:const InputDecoration(labelText:'Pernas: distância;azimute',border:OutlineInputBorder())),const SizedBox(height:12),
 FilledButton(onPressed:(){try{final ls=<TraverseLeg>[];for(final line in legs.text.split('\n')){if(line.trim().isEmpty)continue;final p=line.split(';');if(p.length!=2)throw const FormatException('Use distância;azimute em cada linha.');ls.add(TraverseLeg(TopoMath.parsePtBr(p[0]),TopoMath.parsePtBr(p[1])));}final r=TopoMath.bowditch(start:Point2D(TopoMath.parsePtBr(se.text),TopoMath.parsePtBr(sn.text)),knownEnd:Point2D(TopoMath.parsePtBr(ee.text),TopoMath.parsePtBr(en.text)),legs:ls);final b=StringBuffer();b.writeln('Fechamento E: ${TopoMath.formatPtBr(r.closureE,decimals:4)} m');b.writeln('Fechamento N: ${TopoMath.formatPtBr(r.closureN,decimals:4)} m');b.writeln('Erro linear: ${TopoMath.formatPtBr(r.linearClosure,decimals:4)} m');b.writeln('Precisão relativa: ${r.relativePrecision.isInfinite?'sem erro':'1:${r.relativePrecision.toStringAsFixed(0)}'}');b.writeln();for(final p in r.points){b.writeln('P${p.index}: ${p.adjusted}');}setState(()=>out=b.toString());}catch(e){setState(()=>out='ERRO: $e');}},child:const Text('AJUSTAR POLIGONAL')),
 if(out.isNotEmpty)Card(child:Padding(padding:const EdgeInsets.all(16),child:SelectableText(out)))
 ]));
}
