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
```

Cada seção do script (`%%`) gera um grupo de figuras. Os slides da apresentação indicam, em cada gráfico, a seção que o gerou.

## Dados

Medições feitas num HATS B&K 4128-C, com fones posicionados três vezes cada (reposições), *sweep* exponencial a 48 kHz.

- **`Calibracao_...mat`:** gravações do calibrador B&K 4231 em cada orelha e os fatores de correção `FC_L` e `FC_R`.
- **`Dados_...mat`:** `medicoes_brutas` (uma `itaAudio` por reposição, com os canais `HATS_L`, `HATS_R` e `Loopback`), `sweep_mono` (sinal enviado ao fone) e `info` (configuração da medição).
- **`*_internet.csv`:** curvas brutas publicadas no AutoEq (oratory1990 para ATH-M20x, HD600 e HD650; Filk para o HyperX Cloud).
- **`*_internet_<fonte>.csv`:** as outras fontes que o AutoEq tem para cada fone, usadas na seção 4 para validar a comparação: HD650 (Rtings, Innerfidelity, Headphone.com Legacy, Kuulokenurkka, Auriculares Argentina), HD600 (Rtings, Innerfidelity, Headphone.com Legacy, Filk, Super Review, Auriculares Argentina, Kuulokenurkka) e ATH-M20x (Rtings). Para o HyperX Cloud o AutoEq só tem a de Filk. A Crinacle não entra: o AutoEq não publica os dados dela.

## Como rodar

Requisitos:
- MATLAB R2020a ou mais novo;
- [ITA-Toolbox](https://www.ita-toolbox.org/) no path.

Abra `PlotsExp3.m` e rode. As figuras vão para `figs/`, em PDF.
