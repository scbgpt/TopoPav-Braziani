# TopoPav Braziani v0.2

Aplicativo Flutter offline para cálculos topográficos ligados à implantação e ao controle de obras de pavimentação.

## O que já funciona

- problema direto e inverso de coordenadas;
- azimute, rumo, DMS e estaqueamento;
- greide e declividade;
- curva horizontal circular simples;
- clotoide: coordenadas locais e deflexão;
- curva vertical parabólica;
- nivelamento geométrico e trigonométrico;
- estaca + offset em segmento reto;
- área de corte/aterro em seção com cruzamento automático da linha zero;
- volume por áreas médias e fórmula prismoidal;
- ajuste de poligonal por Bowditch;
- cota das camadas do pavimento;
- superelevação teórica e aviso de verificação normativa;
- resíduos de locação 3D;
- slope stake por interseção terreno × talude;
- funções de área de polígono, interseção de retas e diagrama de massas no motor matemático.

## Convenções críticas

1. Azimute: 0° no Norte, crescendo no sentido horário.
2. Coordenadas planas: E (Este), N (Norte).
3. Offset positivo: direita olhando no sentido crescente do eixo.
4. Seção corte/aterro: diferença = terreno - projeto. Positivo = corte; negativo = aterro.
5. Unidades do núcleo: metros, metros quadrados, metros cúbicos e graus, salvo indicação explícita.
6. O cálculo de superelevação fornece a relação teórica `e + f = V²/(127R)`; limites normativos e critérios de transição devem vir do projeto/norma aplicável.

## Como abrir

Pré-requisitos: Flutter estável e Android Studio/SDK configurados.

```bash
flutter pub get
flutter test
flutter run
```

Para APK:

```bash
flutter build apk --release
```

O arquivo é gerado em `build/app/outputs/flutter-apk/app-release.apk`.

Se as pastas de plataforma não existirem, execute uma única vez na raiz:

```bash
flutter create --platforms=android .
```

Depois repita `flutter pub get`, `flutter test` e `flutter build apk --release`.

## Segurança técnica

TopoPav é ferramenta de cálculo. Antes de locar ou liberar serviço, confira datum/projeção, unidade, orientação do eixo, convenção de offset, revisão do projeto, tolerâncias contratuais e pontos de controle. Resultados críticos devem ser conferidos pelo responsável técnico.

## Novidade v0.4 — Projetos e Nota de Serviço
A versão 0.4 adiciona banco local de projetos rodoviários, eixo sequencial (T/C/S), perfil vertical (G/V), superelevação por estaca, camadas, locação E/N/Z e geração de Nota de Serviço em PDF.

### Sintaxe do eixo horizontal
- `T;L` — tangente.
- `C;L;R;D/E` — curva circular.
- `S;L;Rinicial;Rfinal;D/E` — clotoide. Use `0` no raio correspondente à tangente/infinito.

### Sintaxe do perfil vertical
- `G;L;greide%` — rampa.
- `V;L;g1%;g2%` — curva vertical parabólica.

### Nota de Serviço
Uma linha por ponto: `Ponto;Estaca;Offset;Camada;Observação`. O app calcula E/N/Z e gera PDF compartilhável.
