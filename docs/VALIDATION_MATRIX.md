# Matriz de validação técnica — v0.2

| Módulo | Método/convenção | Verificação implementada | Situação |
|---|---|---|---|
| Direto E/N | ΔE=D·sen(Az), ΔN=D·cos(Az) | casos Norte e Leste | validado por teste |
| Inverso | atan2(ΔE,ΔN) | NE 45° | validado por teste |
| Estaqueamento | km×1000+m | 12+345,67 | validado por teste |
| Greide | Z=Z0+i·Δs | 2% em 100 m | validado por teste |
| Curva circular | relações geométricas clássicas | R=100, Δ=90° | validado por teste |
| Clotoide | A²=RL; integração de cos/sen(s²/2A²) | pequena deflexão | teste numérico |
| Curva vertical | parábola com variação linear de greide | extremos e vértice | validado por teste |
| Nivelamento geométrico | RN+ré−vante | motor direto | implementado |
| Nivelamento trig. | componente vertical via ângulo zenital | motor direto | implementado |
| Corte/aterro seção | integração trapezoidal por trechos + zero crossing | +1 para −1 | validado por teste |
| Áreas médias | (A1+A2)L/2 | caso conhecido | validado por teste |
| Prismoidal | L(A1+4Am+A2)/6 | caso conhecido | validado por teste |
| Bowditch | correção proporcional ao comprimento | fechamento artificial de 1 m | validado por teste |
| Estaca+offset | rotação ±90° do eixo | Norte + offset direita | validado por teste |
| Camadas | subtração acumulada de espessuras | caso conhecido | validado por teste |
| Resíduo 3D | diferenças cartesianas | vetor (1,2,3) | validado por teste |
| Slope stake | interseção por bisseção terreno/talude | algoritmo robusto por trecho | implementado |
| Superelevação | e+f=V²/(127R) | não aplica limites normativos | uso com ressalva |

## Não declarar como validado ainda

- transformação geodésica/datum/geóide;
- projeção UTM a partir de latitude/longitude;
- alinhamento completo com sequência tangente–clotoide–circular–clotoide;
- superlargura normativa;
- transição completa de superelevação;
- curva composta/reversa;
- interseção espacial com MDT/TIN;
- importação LandXML/IFC/DWG;
- integração Bluetooth/NMEA com GNSS;
- relatório assinado ou rastreabilidade legal.

Esses itens estão no roadmap e não devem ser apresentados como existentes na v0.2.
