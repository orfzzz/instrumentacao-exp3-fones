# Experimento 3: caracterização de fones de ouvido em simulador de cabeça e torso

Código e dados do Experimento 3 da disciplina Instrumentação em Acústica e Vibrações (Engenharia Acústica, UFSM), 2026.

Autores: J. O. Alves, L. S. Marques e V. V. Gambini.

## Conteúdo

```
PlotsExp3.m                                 processamento e figuras, em seções
dados/
  Calibracao_Grupo01_2026-11-06.mat         ajuste indireto das orelhas L e R com o calibrador
  Dados_<fone>_<autor>_2026-11-06.mat       medições de cada fone (ATM20X, HD600, HyperXCloud, HD650)
  <fone>_internet.csv                       curvas da internet (AutoEq), usadas na comparação
  <fone>_internet_<fonte>.csv               outras fontes do AutoEq para o mesmo fone (faixa da internet)
  cd_hats/                                  (não incluído) arquivos LFR_L.ADA, LFR_R.ADA e DFR.ADA do CD do HATS
```

A RI de cada orelha é a medição (com o FC) dividida pelo canal `Loopback` gravado junto, por desconvolução linear regularizada (`ita_divide_spk`, 50 Hz a 20 kHz), como pede o roteiro. A divisão tira a resposta e a latência da placa, então a RI já começa em t = 0.

Cada seção do script (`%%`) gera um grupo de figuras. Os slides da apresentação indicam, em cada gráfico, a seção que o gerou.

## Dados

Medições feitas num HATS B&K 4128-C, com fones posicionados três vezes cada (reposições), *sweep* exponencial a 48 kHz.

- **`Calibracao_...mat`:** gravações do calibrador B&K 4231 em cada orelha e os fatores de correção `FC_L` e `FC_R`.
- **`Dados_...mat`:** `medicoes_brutas` (uma `itaAudio` por reposição, com os canais `HATS_L`, `HATS_R` e `Loopback`), `sweep_mono` (sinal enviado ao fone) e `info` (configuração da medição).
- **`*_internet.csv`:** curvas brutas publicadas no AutoEq (oratory1990 para ATH-M20x, HD600 e HD650; Filk para o HyperX Cloud).
- **`*_internet_<fonte>.csv`:** as outras fontes que o AutoEq tem para cada fone, usadas na seção 4 para validar a comparação: HD650 (Rtings, Innerfidelity, Headphone.com Legacy, Kuulokenurkka, Auriculares Argentina), HD600 (Rtings, Innerfidelity, Headphone.com Legacy, Filk, Super Review, Auriculares Argentina, Kuulokenurkka) e ATH-M20x (Rtings). Para o HyperX Cloud o AutoEq só tem a de Filk. A Crinacle não entra: o AutoEq não publica os dados dela.

- **`cd_hats/` (não incluído):** a seção 7 do script compara a diferença entre as orelhas medida com a da calibração de fábrica do HATS (CD da Brüel & Kjær, 2009). Os arquivos do CD são do fabricante e não estão no repositório; quem tiver o CD copia `2012dat/LFR_L.ADA`, `2012dat/LFR_R.ADA` e `2012dat/Ascii/DFR.ADA` para `dados/cd_hats/`. Sem eles, a seção 7 é pulada.

## Como rodar

Requisitos:
- MATLAB R2020a ou mais novo;
- [ITA-Toolbox](https://www.ita-toolbox.org/) no path.

Abra `PlotsExp3.m` e rode. As figuras vão para `figs/`, em PDF.
