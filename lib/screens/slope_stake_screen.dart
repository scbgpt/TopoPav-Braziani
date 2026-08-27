import 'package:flutter/material.dart';
import '../core/topo_math.dart';

class SlopeStakeScreen extends StatefulWidget{const SlopeStakeScreen({super.key});@override State<SlopeStakeScreen> createState()=>_SlopeStakeScreenState();}
class _SlopeStakeScreenState extends State<SlopeStakeScreen>{
 final off=TextEditingController(text:'0;2;4;6;8;10'), elev=TextEditingController(text:'100;99.8;99.4;98.9;98.2;97.4'),ho=TextEditingController(text:'3'),hz=TextEditingController(text:'100'),hv=TextEditingController(text:'2');bool descending=true;String out='';
 List<double> parse(String s)=>s.split(';').where((e)=>e.trim().isNotEmpty).map(TopoMath.parsePtBr).toList();
 @override void dispose(){for(final c in [off,elev,ho,hz,hv])c.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Slope stake')),body:ListView(padding:const EdgeInsets.all(16),children:[
 const Text('Busca o encontro entre a polilinha do terreno e o talude de projeto. Use offsets crescentes no lado analisado.'),const SizedBox(height:10),TextField(controller:off,decoration:const InputDecoration(labelText:'Offsets do terreno (;)',border:OutlineInputBorder())),const SizedBox(height:10),TextField(controller:elev,decoration:const InputDecoration(labelText:'Cotas do terreno (;)',border:OutlineInputBorder())),const SizedBox(height:10),TextField(controller:ho,decoration:const InputDecoration(labelText:'Offset da charneira',suffixText:'m',border:OutlineInputBorder())),const SizedBox(height:10),TextField(controller:hz,decoration:const InputDecoration(labelText:'Cota da charneira',suffixText:'m',border:OutlineInputBorder())),const SizedBox(height:10),TextField(controller:hv,decoration:const InputDecoration(labelText:'Talude H:1V',border:OutlineInputBorder())),SwitchListTile(value:descending,onChanged:(v)=>setState(()=>descending=v),title:const Text('Talude desce para fora do eixo')),
 FilledButton(onPressed:(){try{final r=TopoMath.slopeStake(terrainOffsets:parse(off.text),terrainElevations:parse(elev.text),hingeOffset:TopoMath.parsePtBr(ho.text),hingeElevation:TopoMath.parsePtBr(hz.text),slopeHtoV:TopoMath.parsePtBr(hv.text),descendingAwayFromCenter:descending);setState(()=>out=r.found?'Offset encontro = ${TopoMath.formatPtBr(r.offset)} m\nCota = ${TopoMath.formatPtBr(r.terrainElevation)} m':'Nenhuma interseção encontrada no trecho informado.');}catch(e){setState(()=>out='ERRO: $e');}},child:const Text('PROCURAR ENCONTRO')),
 if(out.isNotEmpty)Card(child:Padding(padding:const EdgeInsets.all(16),child:SelectableText(out,style:Theme.of(context).textTheme.titleMedium)))
 ]));
}
