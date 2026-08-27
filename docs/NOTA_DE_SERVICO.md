# Nota de Serviço — TopoPav Braziani v0.4

## Fluxo
1. Cadastre um projeto rodoviário.
2. Informe eixo horizontal, perfil vertical, superelevação e camadas.
3. Abra **Gerar Nota de Serviço**.
4. Informe uma linha por ponto:

`Ponto;Estaca;Offset;Camada;Observação`

Exemplo:

`P01;12+340,00;0;GREIDE;Eixo`
`P02;12+360,00;3,50;Base;Bordo direito`
`P03;12+360,00;-3,50;Base;Bordo esquerdo`

## Saída
Para cada ponto o aplicativo calcula:
- Estaca;
- offset;
- coordenada E;
- coordenada N;
- cota Z;
- azimute do eixo;
- camada;
- observação.

O PDF inclui identificação do projeto, sistema de coordenadas e convenções de cálculo.

## Convenções v0.4
- Azimute: Norte = 0°, sentido horário.
- Offset positivo: direita no sentido crescente do eixo.
- Superelevação positiva: eleva o lado direito.
- Cota da camada: cota do eixo + offset × superelevação/100 − profundidade acumulada da camada.
- Clotoide: curvatura varia linearmente entre o raio inicial e final.
