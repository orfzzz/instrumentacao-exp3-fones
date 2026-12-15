%% Experimento 03 - caracterização de fones de ouvido: figuras
%  Os dados ficam na pasta dados/, ao lado deste script:
%     Calibracao_Grupo01_2026-11-06.mat
%     Dados_ATM20X_Vitor_2026-11-06.mat      Dados_HD600_Jessica_2026-11-06.mat
%     Dados_HyperXCloud_Lucas_2026-11-06.mat Dados_HD650_Grupo01_2026-11-06.mat
%     ATH-M20x_internet.csv  HD600_internet.csv  HyperX_Cloud_internet.csv  HD650_internet.csv
%     <fone>_internet_<fonte>.csv            -> outras fontes do AutoEq, usadas na seção 4
%     cd_hats/LFR_L.ADA, LFR_R.ADA, DFR.ADA  -> CD de fábrica do HATS (seção 7; não vai para o GitHub)
%  Precisa da ITA-Toolbox no path e do MATLAB R2020a ou mais novo.
%  Todas as figuras são salvas em PDF na pasta "figs" (criada se não existir).
%
%  Processamento (roteiro, pós-processamento):
%   - aplica o FC de cada orelha nas medições brutas;
%   - RI = ita_divide_spk(medição, sweep estendido, 'mode','linear','regularization',[50 20000]);
%   - janela híbrida (retangular + meia Hanning) e FRF da RI janelada.
%
%  Figuras (orelha esquerda e direita lado a lado, exceto as da internet):
%   1) calibracao.pdf                    -> espectro do calibrador, sem e com FC
%   1b) RIs_Janelamento_<fone>.pdf       -> RIs das 3 reposições e a janela híbrida
%   2) medida_<fone>.pdf                 -> FRF medida: 3 reposições e média
%   3) internet_<fone>.pdf               -> FRF da internet
%   4) <fone>_vs_internet.pdf            -> média medida x internet (todas as fontes do AutoEq),
%                                           com o medido alinhado onde mais se parece com a internet
%   5) <fone>_vs_HD650.pdf               -> média do fone x média do HD650
%   6) comparacao_geral.pdf              -> médias dos 4 fones
%   7) cd_hats.pdf                       -> respostas de fábrica das orelhas (CD) e diferença L - R

clear; close all; clc

%% ========================= Configuração =========================
pasta     = fileparts(mfilename('fullpath'));    % pasta do script
if isempty(pasta), pasta = pwd; end
pastaDados = fullfile(pasta, 'dados');
pastaFigs = fullfile(pasta, 'figs');
if ~exist(pastaFigs, 'dir'), mkdir(pastaFigs); end

arqCalib = 'Calibracao_Grupo01_2026-11-06.mat';

%        nome nos gráficos  arquivo .mat                               CSV da internet              fonte da curva  nome do PDF
fones = {'ATH-M20x',     'Dados_ATM20X_Vitor_2026-11-06.mat',       'ATH-M20x_internet.csv',     'oratory1990',  'ATM20X';
         'HD600',        'Dados_HD600_Jessica_2026-11-06.mat',      'HD600_internet.csv',        'oratory1990',  'HD600';
         'HyperX Cloud', 'Dados_HyperXCloud_Lucas_2026-11-06.mat',  'HyperX_Cloud_internet.csv', 'Filk',         'HyperXCloud';
         'HD650',        'Dados_HD650_Grupo01_2026-11-06.mat',      'HD650_internet.csv',        'oratory1990',  'HD650'};
iRef = 4;                      % HD650 é a referência

% Outras fontes do AutoEq para cada fone (arquivo <fone>_internet_<fonte>.csv), usadas na seção 4.
% A Crinacle não entra: o AutoEq não publica os dados dela, só os filtros de equalização.
fontesExtra = {{'Rtings'};                                                                     % ATH-M20x
               {'Rtings', 'Innerfidelity', 'HeadphoneCom', 'Filk', 'SuperReview', ...
                'AuricularesArgentina', 'Kuulokenurkka'};                                      % HD600
               {};                                                                             % HyperX Cloud (só Filk)
               {'Rtings', 'Innerfidelity', 'HeadphoneCom', 'Kuulokenurkka', 'AuricularesArgentina'}}; % HD650

fNorm   = 1000;                % normalização em 1 kHz
fracOit = 12;                  % suavização em 1/12 de oitava (0 = sem suavização)
fLim    = [50 20000];          % faixa analisada (freqRange da medição)
yLimFRF = [-40 20];
yLabFRF = 'Amplitude normalizada @ 1 kHz (dB ref. 1)';
orelhas = {'L', 'Orelha Esquerda (L)', 'orelha esquerda';
           'R', 'Orelha Direita (R)',  'orelha direita'};
cores   = lines(7);            % cores padrão do MATLAB

% Janela híbrida: retangular até tRet e meia Hanning (descida) de tRet até tJan
tRet = 5e-3;                   % fim da parte retangular (s)
tJan = 10e-3;                  % fim da janela (s)
tPre = 0.2e-3;                 % quanto da RI fica antes do pico (s)
% Gráfico das RIs: 'uma' = só a reposição repRI; 'media' = média das reposições; 'todas' = as 3
modoRI = 'uma';
repRI  = 2;                    % reposição mostrada quando modoRI = 'uma'
nfft = 2^15;                   % pontos da FFT da RI janelada (resolução fs/nfft)
chL  = 1;  chR = 2;            % canais da medição bruta: orelha esquerda e direita

%% ===================== 1) Calibração (ajuste indireto) =====================
C   = load(fullfile(pastaDados, arqCalib));
fig = novaFigura();
for o = 1:2
    obj = C.(['rec_calib_' orelhas{o,1}]);
    x   = obj.timeData;   x  = x(:,1);
    fs  = obj.samplingRate;
    FC  = C.(['FC_' orelhas{o,1}]);
    [fc, Lsem] = espectroNPS(x,    fs);
    [~,  Lcom] = espectroNPS(x*FC, fs);

    subplot(1,2,o); hold on
    hC = semilogx(fc, Lcom, 'b');                 % com FC desenhado primeiro...
    hS = semilogx(fc, Lsem, 'm');                 % ...e o sem FC por cima, para o pico aparecer
    hA = yline(97.1, '--k', 'LineWidth', 1);
    formata([20 20000], [0 105], 'Nível de pressão sonora (dB ref. 20 uPa)', ...
        sprintf('Ajuste indireto - %s. FC = %.4f', orelhas{o,3}, FC));
    legend([hS hC hA], {'Sem FC', 'Com FC', 'Alvo: 97,1 dB'}, 'Location', 'northeast');
    axP = gca;

    % ---- detalhe em torno de 1 kHz (componentes da FFT, em Pa) ----
    % centra no pico real do tom (que pode não cair exatamente em 1000 Hz)
    jb   = find(fc > 990 & fc < 1010);
    [~, kb] = max(Lcom(jb));  i1 = jb(kb);
    nViz = 3;                                         % componentes de cada lado do pico
    j    = max(1, i1-nViz) : min(numel(fc), i1+nViz);
    df   = fc(2) - fc(1);
    pSem = 2e-5 * 10.^(Lsem(j)/20);                   % valor eficaz em Pa
    pCom = 2e-5 * 10.^(Lcom(j)/20);
    pAlvo = 2e-5 * 10^(97.1/20);                      % 1,43 Pa
    pos  = axP.Position;                              % caixa no canto superior esquerdo
    axI  = axes('Position', [pos(1)+0.07*pos(3), pos(2)+0.50*pos(4), 0.42*pos(3), 0.36*pos(4)]);
    hold(axI, 'on');  box(axI, 'on');  grid(axI, 'on');
    stem(axI, fc(j), pCom, 'filled', 'Color', 'b', 'MarkerSize', 4);
    stem(axI, fc(j), pSem, 'filled', 'Color', 'm', 'MarkerSize', 4);
    yline(axI, pAlvo, '--', 'Color', [0.4 0.4 0.4]);
    [pS1, k] = max(pSem);  pC1 = pCom(k);
    text(axI, fc(j(k)), pC1, sprintf('  %.3f Pa', pC1), 'Color', 'b', 'FontSize', 7, 'VerticalAlignment', 'bottom');
    text(axI, fc(j(k)), pS1, sprintf('  %.3f Pa', pS1), 'Color', 'm', 'FontSize', 7, 'VerticalAlignment', 'top');
    xlim(axI, [fc(j(1))-df/2, fc(j(end))+df/2]);      % pico no centro da caixa
    ylim(axI, [0 1.25*pAlvo]);
    xlabel(axI, 'Frequência (Hz)', 'FontSize', 7);  ylabel(axI, '|p| (Pa)', 'FontSize', 7);
    title(axI, 'Detalhe em 1 kHz', 'FontSize', 7, 'FontWeight', 'normal');
    axI.FontSize = 7;  axI.Toolbar.Visible = 'off';

    % nível do tom de 1 kHz (para conferir a tabela do slide)
    fprintf('  %s: 1 kHz sem FC = %.1f dB (%.3f Pa) | com FC = %.1f dB (%.3f Pa) | correção = %.1f dB\n', ...
        orelhas{o,2}, 20*log10(pS1/2e-5), pS1, 20*log10(pC1/2e-5), pC1, 20*log10(FC));
end
salva(fig, pastaFigs, 'calibracao');

%% ===================== Respostas impulsivas e FRFs =====================
% Para cada fone e reposição:
%   medição bruta x FC  ->  desconvolução com o sweep  ->  RI completa
%   A gravação tem a latência da placa de áudio, então o pico da RI não fica em t = 0.
%   Por isso a RI é recortada a partir de tPre antes do pico (o mesmo recorte para L e R,
%   para manter a sincronia entre as orelhas). Depois: janela híbrida -> FRF (dB).
% A FRF é suavizada e normalizada em 1 kHz; a "Média" é a média (em dB) das reposições.
nF   = size(fones,1);
rep  = cell(nF,2);   med = cell(nF,2);   fMed = cell(nF,1);
for i = 1:nF
    S    = load(fullfile(pastaDados, fones{i,2}));
    nRep = numel(S.medicoes_brutas);
    sw   = S.sweep_mono;
    fs   = sw.samplingRate;
    nRet = round(tRet*fs);  nJan = round(tJan*fs);  nPre = round(tPre*fs);
    janela = [ones(nRet,1); 0.5*(1 + cos(pi*(0:nJan-nRet-1)'/(nJan-nRet)))];   % retangular + meia Hanning
    t   = (0:nJan-1)'/fs;
    RIs = zeros(nJan, nRep, 2);                      % amostras x reposição x orelha
    for k = 1:nRep
        meas = S.medicoes_brutas{k};
        td   = meas.timeData;   nT = size(td,1);
        if i == 1 && k == 1
            fprintf('Medição bruta: %d canais, %d amostras\n', size(td,2), nT);
        end
        % sweep estendido com zeros até o tamanho da gravação
        x  = sw.timeData;  x = x(:,1);
        if numel(x) < nT, x(end+1:nT) = 0; else, x = x(1:nT); end
        s1 = itaAudio();  s1.samplingRate = fs;  s1.timeData = x;
        % RI completa de cada orelha (com o FC)
        hFull = zeros(nT, 2);
        for o = 1:2
            ch = [chL chR];
            FC = C.(['FC_' orelhas{o,1}]);
            m1 = itaAudio();  m1.samplingRate = fs;  m1.timeData = td(:, ch(o)) * FC;
            RI = ita_divide_spk(m1, s1, 'mode', 'linear', 'regularization', fLim);
            hh = RI.timeData;  hFull(:,o) = hh(1:nT, 1);
        end
        % recorte a partir de tPre antes do pico (mesmo recorte para L e R)
        [~, ip] = max(max(abs(hFull), [], 2));
        i0 = max(1, ip - nPre);
        i1 = min(nT, i0 + nJan - 1);
        seg = zeros(nJan, 2);  seg(1:i1-i0+1, :) = hFull(i0:i1, :);
        RIs(:,k,:) = reshape(seg, nJan, 1, 2);
        fprintf('  %s, rep. %d: pico da RI em %.2f ms (latência)\n', fones{i,1}, k, (ip-1)/fs*1e3);
        % FRF da RI janelada
        for o = 1:2
            H = fft(seg(:,o) .* janela, nfft);
            f = (0:nfft/2)' * fs / nfft;
            L = 20*log10(abs(H(1:nfft/2+1)) + eps);
            if fracOit > 0, L = suaviza(f, L, fracOit); end
            rep{i,o}(:,k) = L - interp1(f, L, fNorm);
        end
    end
    for o = 1:2, med{i,o} = mean(rep{i,o}, 2); end
    fMed{i} = f;

    % gráfico das RIs e da janela (0 a 10 ms)
    fig = novaFigura();
    for o = 1:2
        switch modoRI
            case 'uma',   y = RIs(:,repRI,o);        nomeY = sprintf('%s%d', orelhas{o,1}, repRI);
            case 'media', y = mean(RIs(:,:,o), 2);   nomeY = sprintf('Média %s1-%s%d', orelhas{o,1}, orelhas{o,1}, nRep);
            otherwise,    y = RIs(:,:,o);            nomeY = strcat(orelhas{o,1}, string(1:nRep));
        end
        subplot(1,2,o); hold on
        h = plot(t*1e3, y, 'LineWidth', 0.9);
        if size(y,2) == 1, h.Color = cores(1,:); end
        plot(t*1e3, janela*max(abs(y(:))), '--k', 'LineWidth', 1.2);
        xlim([0 tJan*1e3]);  grid on;  box on
        xlabel('Tempo (ms)');  ylabel('Amplitude (Pa)');
        title(sprintf('%s - RI e Janela - %s', orelhas{o,2}, fones{i,1}), 'FontWeight','bold');
        legend([string(nomeY), "Janela Híbrida"], 'Location', 'northeast');
        ax = gca;  ax.Toolbar.Visible = 'off';
    end
    salva(fig, pastaFigs, ['RIs_Janelamento_' fones{i,5}]);
end

%% ===================== Leitura das curvas da internet =====================
fNet = cell(nF,1);  LNet = cell(nF,1);
for i = 1:nF
    [fNet{i}, LNet{i}] = lerInternet(fullfile(pastaDados, fones{i,3}));
    LNet{i} = LNet{i} - interp1(fNet{i}, LNet{i}, fNorm);
end
% todas as fontes de cada fone numa grade comum (a principal na 1a coluna)
fG = logspace(log10(fLim(1)), log10(fLim(2)), 600)';
LG = cell(nF,1);  nomesNet = cell(nF,1);
for i = 1:nF
    LG{i} = interp1(fNet{i}, LNet{i}, fG);
    nomesNet{i} = [fones(i,4), fontesExtra{i}];
    base = erase(fones{i,3}, '.csv');
    for k = 1:numel(fontesExtra{i})
        [fe, Le] = lerInternet(fullfile(pastaDados, sprintf('%s_%s.csv', base, fontesExtra{i}{k})));
        LG{i}(:,end+1) = interp1(fe, Le - interp1(fe, Le, fNorm), fG);
    end
end

%% ===================== 2) FRF medida de cada fone =====================
for i = 1:nF
    fig = novaFigura();
    for o = 1:2
        subplot(1,2,o); hold on
        nRep = size(rep{i,o}, 2);
        for k = 1:nRep
            semilogx(fMed{i}, rep{i,o}(:,k), 'Color', cores(k,:));
        end
        semilogx(fMed{i}, med{i,o}, '--k', 'LineWidth', 1.5);
        formata(fLim, yLimFRF, yLabFRF, ...
            sprintf('%s - Normalizada @ 1 kHz - %s', orelhas{o,2}, fones{i,1}));
        legend([strcat(orelhas{o,1}, string(1:nRep)), "Média"], 'Location', 'southwest');
    end
    salva(fig, pastaFigs, ['medida_' fones{i,5}]);
end

%% ===================== 3) FRF da internet de cada fone =====================
for i = 1:nF
    fig = novaFigura(395, 384);
    hold on
    semilogx(fNet{i}, LNet{i}, 'Color', cores(i,:), 'LineWidth', 1.2);
    formata(fLim, yLimFRF, yLabFRF, sprintf('%s - Internet (%s)', fones{i,1}, fones{i,4}));
    legend({sprintf('%s (%s, via AutoEq)', fones{i,1}, fones{i,4})}, 'Location', 'southwest');
    salva(fig, pastaFigs, ['internet_' fones{i,5}]);
end

%% ===================== 4) Medido x internet (os quatro fones) =====================
% Faixa cinza: entre a menor e a maior das curvas da internet de cada fone (todas as fontes).
% Linhas cinza: cada fonte; tracejada preta: a fonte principal (a mesma da seção 3).
fVal = [1500 3000 10500];      % vales do medido, conferidos contra a faixa da internet
% O medido é deslocado para coincidir com a internet (mediana das fontes) no trecho de 1 oitava,
% dentro de fBusca, em que a diferença entre os dois varia menos (onde as formas mais se parecem).
% O trecho é o mesmo para L e R; fBusca fica acima da região da vedação e abaixo dos vales.
fBusca = [150 1200];
for i = 1:nF
    nS  = size(LG{i}, 2);
    % oitava de menor desvio-padrão da diferença medido - internet (soma das duas orelhas)
    d = [interp1(fMed{i}, med{i,1}, fG), interp1(fMed{i}, med{i,2}, fG)] - median(LG{i}, 2);
    melhor = inf;
    for c = find(fG >= fBusca(1)*sqrt(2) & fG <= fBusca(2)/sqrt(2))'
        w = fG >= fG(c)/sqrt(2) & fG <= fG(c)*sqrt(2);
        if sum(std(d(w,:))) < melhor, melhor = sum(std(d(w,:))); wAj = w; fc = fG(c); end
    end
    desl = mean(d(wAj,:));                           % um deslocamento por orelha
    fig = novaFigura();
    for o = 1:2
        subplot(1,2,o); hold on
        h = gobjects(0);  nomes = {};
        if nS > 1
            lo = min(LG{i}, [], 2);  hi = max(LG{i}, [], 2);
            h(end+1) = fill([fG; flipud(fG)], [lo; flipud(hi)], [0.85 0.85 0.85], 'EdgeColor', 'none');
            nomes{end+1} = sprintf('Faixa da internet (%d fontes)', nS);
            hx = semilogx(fG, LG{i}(:,2:end), 'Color', [0.55 0.55 0.55], 'LineWidth', 0.6);
            h(end+1) = hx(1);  nomes{end+1} = 'Outras fontes';
        end
        h(end+1) = semilogx(fG, LG{i}(:,1), '--k', 'LineWidth', 1.2);
        nomes{end+1} = sprintf('Internet (%s)', fones{i,4});
        Laj = med{i,o} - desl(o);
        h(end+1) = semilogx(fMed{i}, Laj, 'Color', cores(1,:), 'LineWidth', 1.4);
        nomes{end+1} = sprintf('Medido, alinhado em %.0f-%.0f Hz', fc/sqrt(2), fc*sqrt(2));
        formata(fLim, yLimFRF, 'Amplitude normalizada (dB ref. 1)', ...
            sprintf('%s - %s: medido x internet', orelhas{o,2}, fones{i,1}));
        legend(h, nomes, 'Location', 'southwest');
        fprintf('  %s %s: alinhado em %.0f-%.0f Hz (deslocamento %.1f dB)\n', ...
            fones{i,1}, orelhas{o,1}, fc/sqrt(2), fc*sqrt(2), -desl(o));

        % medido menos a faixa da internet nos vales (negativo = abaixo de todas as fontes)
        Lm = interp1(fMed{i}, Laj, fVal(:));
        Li = interp1(fG, LG{i}, fVal(:));            % uma linha por frequência, uma coluna por fonte
        fprintf('  %s %s: medido - mín. internet em %s Hz = %s dB (faixa: %s dB)\n', fones{i,1}, ...
            orelhas{o,1}, mat2str(fVal), mat2str((Lm - min(Li,[],2))', 2), ...
            mat2str(round((max(Li,[],2) - min(Li,[],2))')));
    end
    salva(fig, pastaFigs, [fones{i,5} '_vs_internet']);
end

%% ===================== 5) Os três fones x HD650 =====================
for i = setdiff(1:nF, iRef)
    fig = novaFigura();
    for o = 1:2
        subplot(1,2,o); hold on
        semilogx(fMed{i},    med{i,o},    'Color', cores(1,:), 'LineWidth', 1.2);
        semilogx(fMed{iRef}, med{iRef,o}, '--k',               'LineWidth', 1.2);
        formata(fLim, yLimFRF, yLabFRF, ...
            sprintf('%s - %s x HD650', orelhas{o,2}, fones{i,1}));
        legend({fones{i,1}, 'HD650'}, 'Location', 'southwest');
    end
    salva(fig, pastaFigs, [fones{i,5} '_vs_HD650']);
end

%% ===================== 6) Comparação geral das 4 medições =====================
fig = novaFigura();
for o = 1:2
    subplot(1,2,o); hold on
    for i = 1:nF
        semilogx(fMed{i}, med{i,o}, 'Color', cores(i,:), 'LineWidth', 1.2);
    end
    formata(fLim, yLimFRF, yLabFRF, sprintf('%s - Comparação geral (médias)', orelhas{o,2}));
    legend(fones(:,1), 'Location', 'southwest');
end
salva(fig, pastaFigs, 'comparacao_geral');

%% ===================== 7) CD do HATS: respostas de fábrica das orelhas =====================
% Calibração individual de fábrica (26/11/2009), no CD da B&K que acompanha o HATS 4128-C:
%   LFR_L, LFR_R = resposta de campo livre (0°) até o tímpano de cada orelha; DFR = campo difuso (típica).
% Os arquivos do CD não vão para o GitHub: copie-os para dados/cd_hats/ para gerar esta figura.
pastaCD = fullfile(pastaDados, 'cd_hats');
if exist(fullfile(pastaCD, 'LFR_L.ADA'), 'file')
    [fL, LL] = lerADA(fullfile(pastaCD, 'LFR_L.ADA'));
    [fR, LR] = lerADA(fullfile(pastaCD, 'LFR_R.ADA'));
    [fD, LD] = lerADA(fullfile(pastaCD, 'DFR.ADA'));
    fig = novaFigura();
    subplot(1,2,1); hold on
    xline([1500 3000], ':', 'Color', [0.5 0.5 0.5], 'HandleVisibility', 'off');
    semilogx(fL, LL, 'Color', cores(4,:), 'LineWidth', 1.4);
    semilogx(fR, LR, 'Color', cores(5,:), 'LineWidth', 1.4);
    semilogx(fD, LD, '--', 'Color', [0.45 0.45 0.45], 'LineWidth', 1.2);
    formata([20 20000], [-10 25], 'Magnitude (dB)', 'Orelhas do HATS - CD de fábrica (2009)');
    legend({'Campo livre, orelha L', 'Campo livre, orelha R', 'Campo difuso (típica)'}, 'Location', 'northwest');

    % diferença L - R: fábrica x medida (média dos quatro fones)
    dCD  = interp1(fL, LL, fG) - interp1(fR, LR, fG);
    dMed = zeros(numel(fG), nF);
    for i = 1:nF, dMed(:,i) = interp1(fMed{i}, med{i,1} - med{i,2}, fG); end
    subplot(1,2,2); hold on
    xline([1500 3000], ':', 'Color', [0.5 0.5 0.5], 'HandleVisibility', 'off');
    semilogx(fG, mean(dMed, 2), 'Color', cores(1,:), 'LineWidth', 1.4);
    semilogx(fG, dCD, '--k', 'LineWidth', 1.2);
    formata(fLim, [-20 10], 'Diferença L - R (dB)', 'Diferença entre as orelhas: medida x CD');
    legend({'Medida (média dos 4 fones)', 'CD de fábrica (campo livre)'}, 'Location', 'southwest');
    salva(fig, pastaFigs, 'cd_hats');

    fV = [1000 1500 3000 5000 10500];
    fprintf('  CD: LFR L = %s dB, LFR R = %s dB em %s Hz\n', mat2str(interp1(fL, LL, fV), 3), ...
        mat2str(interp1(fR, LR, fV), 3), mat2str(fV));
    fprintf('  L - R: CD = %s dB | medida = %s dB; maior |L - R| do CD até 10 kHz = %.1f dB\n', ...
        mat2str(interp1(fG, dCD, fV), 2), mat2str(interp1(fG, mean(dMed,2), fV), 2), ...
        max(abs(dCD(fG <= 10000))));
else
    fprintf('  seção 7 pulada: arquivos do CD não estão em %s\n', pastaCD);
end

fprintf('\nPronto! Figuras salvas em: %s\n', pastaFigs);

%% =========================== Funções ===========================
function [f, L] = lerInternet(arq)
% Lê o CSV da internet: 1a coluna = frequência; magnitude = coluna "raw" (AutoEq)
% ou, se não houver, a 2a coluna. Remove frequências repetidas e linhas vazias.
    T = readtable(arq);
    nomes = T.Properties.VariableNames;
    f = T{:,1};
    iRaw = find(strcmpi(nomes, 'raw'), 1);
    if isempty(iRaw), L = T{:,2}; else, L = T{:,iRaw}; end
    ok = ~isnan(f) & ~isnan(L);
    [f, iu] = unique(f(ok));
    L = L(ok);  L = L(iu);
end

function [f, L] = lerADA(arq)
% Lê um arquivo .ADA do CD da B&K: uma linha de título e depois "frequência, magnitude em dB".
    M = readmatrix(arq, 'FileType', 'text', 'Delimiter', ',', 'NumHeaderLines', 1);
    M = M(all(~isnan(M), 2), :);
    f = M(:,1);  L = M(:,2);
end

function [fc, L] = espectroNPS(x, fs)
% Espectro em valor eficaz por componente de frequência, em dB ref. 20 uPa.
    N  = numel(x);
    X  = fft(x) / N;
    nb = floor(N/2) + 1;
    A  = abs(X(1:nb));
    A(2:end) = 2*A(2:end);                  % espectro de um lado (amplitude de pico)
    L  = 20*log10(A/sqrt(2)/2e-5 + eps);    % valor eficaz -> dB ref. 20 uPa
    fc = (0:nb-1)' * fs / N;
end

function Ls = suaviza(f, LdB, frac)
% Suavização em 1/frac de oitava (média de energia) para eixo de frequência linear.
    p  = 10.^(LdB/10);
    c  = [0; cumsum(p)];
    n  = numel(f);
    lo = interp1(f, 1:n, f*2^(-1/(2*frac)), 'nearest', 1);
    hi = interp1(f, 1:n, f*2^( 1/(2*frac)), 'nearest', n);
    lo(isnan(lo)) = 1;   hi(isnan(hi)) = n;
    hi = max(hi, lo);
    Ls = 10*log10((c(hi+1) - c(lo)) ./ (hi - lo + 1));
end

function fig = novaFigura(larg, alt)
% Figura larga (L e R lado a lado), proporção pensada para ocupar a largura do slide 16:9
    if nargin < 1, larg = 1000; alt = 370; end
    fig = figure('Units','points', 'Position',[40 40 larg alt], 'Color','w');
end

function formata(xl, yl, yLab, titulo)
    ax = gca;
    set(ax, 'XScale','log');  xlim(xl);  ylim(yl);
    % marcas nos limites dos eixos e números por extenso (50, 100, 1000...), sem potências de 10
    tk = [20 50 100 200 500 1000 2000 5000 10000 20000];
    if xl(2)/xl(1) >= 1e3, tk = [100 1000 10000]; end   % faixa larga: menos marcas, para não encavalar
    tk = unique([xl(1), tk(tk > xl(1) & tk < xl(2)), xl(2)]);
    set(ax, 'XTick', tk, 'XTickLabel', string(tk));
    ty = ax.YTick;  ty = ty(abs(ty - yl(1)) > 0.04*diff(yl) & abs(ty - yl(2)) > 0.04*diff(yl));
    set(ax, 'YTick', unique([yl(1), ty, yl(2)]));
    grid on;  grid minor;  box on
    xlabel('Frequência (Hz)');  ylabel(yLab);
    title(titulo, 'FontWeight','bold');
    ax.Toolbar.Visible = 'off';
end

function salva(fig, pasta, nome)
    exportgraphics(fig, fullfile(pasta, [nome '.pdf']), 'ContentType','vector');
    fprintf('  salvo: figs/%s.pdf\n', nome);
end