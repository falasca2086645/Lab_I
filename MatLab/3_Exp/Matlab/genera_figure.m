%% genera_figure.m
%  Genera in MATLAB le 31 figure della Relazione 3 a partire dai file .mat
%  acquisiti al banco, e le salva in PNG con i nomi che il sorgente LaTeX si
%  aspetta. In console stampa i valori dei parametri, da confrontare col testo.
%
%  USO
%    1. apri MATLAB (R2016b o successiva)
%    2. controlla la riga DIR_DATI qui sotto
%    3. esegui lo script
%    4. ricompila Relazione_3.tex due volte
%
%  Il file e' salvato in UTF-8.
%  Gruppo 18 - Laboratorio Multidisciplinare di Elettronica I

clear; close all; clc;

% ----------------------------------------------------------------------------
% CONFIGURAZIONE
% ----------------------------------------------------------------------------
DIR_DATI = '/Users/Tato/Desktop/LAB MULTIPDISC/Esercitazione_03/Matlab';
QUI      = fileparts(mfilename('fullpath'));
if isempty(QUI), QUI = pwd; end
DIR_OUT  = fullfile(fileparts(QUI), 'Images', 'Relazione3_Foto');
RISOLUZIONE = 200;   % dpi del PNG esportato
% ----------------------------------------------------------------------------

if ~exist(DIR_DATI, 'dir')          % seconda scelta: la cartella del repository
    DIR_DATI = fullfile(fileparts(fileparts(QUI)), 'MatLab', '3_Exp', 'Matlab');
end
if ~exist(DIR_OUT, 'dir'), mkdir(DIR_OUT); end
fprintf('dati  : %s\n', DIR_DATI);
fprintf('uscita: %s\n\n', DIR_OUT);

ROSSO  = [0.80 0.14 0.18];
BLU    = [0.12 0.42 0.65];
GRIGIO = [0.86 0.86 0.86];
Z0 = 50;

%% ===========================================================================
%  CAPITOLO 1 - RESISTORE IN RIFLESSIONE
%  ===========================================================================

zr = leggi(DIR_DATI, '1_1_Real_Zin.mat');
zi = leggi(DIR_DATI, '1_1_Im_Zin.mat');
f  = zr.x;  w = 2*pi*f;

% --- parametri del modello -------------------------------------------------
pR = fitFinestra(f, zr.y, 10, 40);   R  = pR(2);
pL = fitFinestra(f, zi.y, 15, 40);
k  = find(zi.y(1:end-1) > 0 & zi.y(2:end) <= 0, 1, 'first');
fr = f(k) - zi.y(k)*(f(k+1)-f(k))/(zi.y(k+1)-zi.y(k));
L  = pL(1)/(2*pi);
for n = 1:50                          % L - R^2*C1 = pendenza/(2*pi)
    C1 = 1/((2*pi*fr)^2*L);
    L  = pL(1)/(2*pi) + R^2*C1;
end
Q = 2*pi*fr*L/R;
fprintf('cap. 1: R = %.4f ohm, L = %.3f nH, fr = %.2f MHz, C1 = %.3f pF, Q = %.2f\n', ...
        R, L*1e9, fr/1e6, C1*1e12, Q);
fprintf('        Re(Zin) a fr = %.1f ohm, L/(R*C1) = %.1f ohm\n', ...
        interp1(f, zr.y, fr), L/(R*C1));

figFit(f, zr.y, 10, 40, true, [0 50], [5.6 6.2], 'Re(Z_{in}) (\Omega)', ...
       'northwest', ROSSO, BLU, GRIGIO, DIR_OUT, '1_1_Re_Zin_fit.png', RISOLUZIONE);
figUna(f, zr.y, [0 1500], 'Re(Z_{in}) (\Omega)', ROSSO, DIR_OUT, '1_1_Re_Zin_span.png', RISOLUZIONE);
figFit(f, zi.y, 15, 40, false, [0 50], [0 14], 'Im(Z_{in}) (\Omega)', ...
       'northwest', ROSSO, BLU, GRIGIO, DIR_OUT, '1_2_Im_Zin_fit.png', RISOLUZIONE);
figUna(f, zi.y, [-1000 1000], 'Im(Z_{in}) (\Omega)', ROSSO, DIR_OUT, '1_2_Im_Zin_span.png', RISOLUZIONE);

% --- traccia dello strumento e conversione di S11 --------------------------
Za = Z0*(1+zr.s)./(1-zr.s);   Zb = Z0*(1+zi.s)./(1-zi.s);
strum = 'traccia dello strumento';
figDue(f, zr.y, real(Za), 'Re(Z_{in}) (\Omega)', strum, 'conversione di S_{11}', [0 1500], ...
       ROSSO, BLU, DIR_OUT, '1_3_Re_Zin_confronto.png', RISOLUZIONE);
figDue(f, zi.y, imag(Zb), 'Im(Z_{in}) (\Omega)', strum, 'conversione di S_{11}', [-1000 1000], ...
       ROSSO, BLU, DIR_OUT, '1_3_Im_Zin_confronto.png', RISOLUZIONE);

% --- modello R, L, C1 ------------------------------------------------------
Zm  = (R + 1i*w*L)./(1 - w.^2*L*C1 + 1i*w*R*C1);
S1m = (Zm-Z0)./(Zm+Z0);
s1  = leggi(DIR_DATI, '1_3_S11_LogMag.mat');
figDue(f, s1.y, 20*log10(abs(S1m)), '|S_{11}| (dB)', 'misura', 'modello', [-3 0.2], ...
       ROSSO, BLU, DIR_OUT, '1_4_S11_modulo.png', RISOLUZIONE);
figSmith(s1.s, S1m, ROSSO, BLU, DIR_OUT, '1_4_S11_smith.png', RISOLUZIONE);

%% ===========================================================================
%  CAPITOLO 2 - CONDENSATORE IN RIFLESSIONE
%  ===========================================================================

yi = leggi(DIR_DATI, '2_2Im_Capacita.mat');
yr = leggi(DIR_DATI, '2_3_RealY.mat');
pC = fitFinestra(f, yi.y, 10, 30);   C2 = pC(1)/(2*pi);
pG = fitFinestra(f, yr.y, 10, 30);   G2 = pG(2);
fprintf('cap. 2: C = %.2f pF, G = %.3f mS, R = %.2f ohm\n', C2*1e12, G2*1e3, 1/G2);

figFit(f, yi.y*1e3, 10, 30, false, [0 40], [0 18], 'Im(Y) (mS)', ...
       'northwest', ROSSO, BLU, GRIGIO, DIR_OUT, '2_2_Im_Y_fit.png', RISOLUZIONE);
figFit(f, yr.y*1e3, 10, 30, true, [0 40], [19.9 20.7], 'Re(Y) (mS)', ...
       'northwest', ROSSO, BLU, GRIGIO, DIR_OUT, '2_3_Re_Y_fit.png', RISOLUZIONE);

Ya = (1-yr.s)./(Z0*(1+yr.s));   Yb = (1-yi.s)./(Z0*(1+yi.s));
figDue(f, yr.y*1e3, real(Ya)*1e3, 'Re(Y) (mS)', strum, 'conversione di S_{11}', [0 1400], ...
       ROSSO, BLU, DIR_OUT, '2_4_Re_Y_confronto.png', RISOLUZIONE);
figDue(f, yi.y*1e3, imag(Yb)*1e3, 'Im(Y) (mS)', strum, 'conversione di S_{11}', [-800 600], ...
       ROSSO, BLU, DIR_OUT, '2_4_Im_Y_confronto.png', RISOLUZIONE);

Ym  = G2 + 1i*w*C2;   S2m = (1-Z0*Ym)./(1+Z0*Ym);
s2  = leggi(DIR_DATI, '2_5_ModuloLineareS11.mat');
figDue(f, s2.y, abs(S2m), '|S_{11}|', 'misura', 'modello', [0 1.05], ...
       ROSSO, BLU, DIR_OUT, '2_5_S11_modulo.png', RISOLUZIONE);
figSmith(s2.s, S2m, ROSSO, BLU, DIR_OUT, '2_5_S11_smith.png', RISOLUZIONE);

%% ===========================================================================
%  CAPITOLO 3 - POWER SPLITTER E INDUTTORE IN RIFLESSIONE
%  ===========================================================================

p1 = leggi(DIR_DATI, '3_2_ImS11.mat');
p2 = leggi(DIR_DATI, '3_3FaseZreflect.mat');
p3 = leggi(DIR_DATI, '3_4_ModuloZin_Lineare.mat');
pA = fitFinestra(f, p1.y, 10, 20);   L32 = Z0*pA(1)/pi;
pB = fitFinestra(f, p2.y, 10, 20);   L33 = Z0*pB(1)/384;
fprintf('cap. 3: L = %.2f nH da Im(S11), L = %.2f nH dalla fase di Zin1\n', L32*1e9, L33*1e9);

figFit(f, p1.y, 10, 20, false, [0 30], [0 0.12], 'Im(S_{11})', ...
       'northwest', ROSSO, BLU, GRIGIO, DIR_OUT, '3_2_Im_S11_fit.png', RISOLUZIONE);
figFit(f, p2.y, 10, 20, false, [0 30], [0 14], '{\angle}Z_{IN1} (gradi)', ...
       'northwest', ROSSO, BLU, GRIGIO, DIR_OUT, '3_3_fase_Zin_fit.png', RISOLUZIONE);

for n = 1:2
    if n == 1, Lk = L32; nome = '3_4_modZin_L32.png'; else, Lk = L33; nome = '3_4_modZin_L33.png'; end
    t  = w*Lk/Z0;
    Zk = Z0*(3+5i*t)./(5+3i*t);
    figDue(f, p3.y, abs(Zk), '|Z_{IN1}| (\Omega)', 'misura', ...
           sprintf('modello con L = %.1f nH', Lk*1e9), [20 90], ...
           ROSSO, BLU, DIR_OUT, nome, RISOLUZIONE);
end

%% ===========================================================================
%  CAPITOLO 4 - RESISTORE IN TRASMISSIONE
%  ===========================================================================

a1 = leggi(DIR_DATI, '4_1_Real_Zs.mat');   a2 = leggi(DIR_DATI, '4_1_Im_Zs.mat');
b1 = leggi(DIR_DATI, '4_2_Real_Zt.mat');   b2 = leggi(DIR_DATI, '4_2_Im_Zt.mat');
Zs1 = 2*Z0*(1-a1.s)./a1.s;   Zs2 = 2*Z0*(1-a2.s)./a2.s;
Zt1 = Z0/2*b1.s./(1-b1.s);   Zt2 = Z0/2*b2.s./(1-b2.s);
conv21 = 'conversione di S_{21}';
figDue(f, a1.y, real(Zs1), 'Re(Z_s) (\Omega)', strum, conv21, [-500 3000], ...
       ROSSO, BLU, DIR_OUT, '4_1_Re_Zs_confronto.png', RISOLUZIONE);
figDue(f, a2.y, imag(Zs2), 'Im(Z_s) (\Omega)', strum, conv21, [-1000 2500], ...
       ROSSO, BLU, DIR_OUT, '4_1_Im_Zs_confronto.png', RISOLUZIONE);
figDue(f, b1.y, real(Zt1), 'Re(Z_t) (\Omega)', strum, conv21, [-100 600], ...
       ROSSO, BLU, DIR_OUT, '4_2_Re_Zt_confronto.png', RISOLUZIONE);
figDue(f, b2.y, imag(Zt2), 'Im(Z_t) (\Omega)', strum, conv21, [-400 300], ...
       ROSSO, BLU, DIR_OUT, '4_2_Im_Zt_confronto.png', RISOLUZIONE);

s4 = leggi(DIR_DATI, '4_1_Log_Mag_S21.mat');
S4m = 2*Zm./(2*Zm+Z0);
figDue(f, s4.y, 20*log10(abs(S4m)), '|S_{21}| (dB)', 'misura', 'modello', [-35 2], ...
       ROSSO, BLU, DIR_OUT, '4_3_S21_modulo.png', RISOLUZIONE);

%% ===========================================================================
%  CAPITOLO 5 - CONDENSATORE IN TRASMISSIONE
%  ===========================================================================

c1 = leggi(DIR_DATI, '5_2_Im_S21.mat');
c2 = leggi(DIR_DATI, '5_3_Phase_S21.mat');
c3 = leggi(DIR_DATI, '5_4_Modulo_S21.mat');
pD = fitFinestra(f, c1.y, 10, 20);   C52 = -pD(1)/(pi*Z0);
pE = fitFinestra(f, c2.y, 10, 20);   C53 = -pE(1)/(180*Z0);
Cm = (C52+C53)/2;
fprintf('cap. 5: C = %.2f pF da Im(S21), C = %.2f pF dalla fase, media %.2f pF\n', ...
        C52*1e12, C53*1e12, Cm*1e12);

figFit(f, c1.y, 10, 20, false, [0 30], [-0.3 0], 'Im(S_{21})', ...
       'southwest', ROSSO, BLU, GRIGIO, DIR_OUT, '5_2_Im_S21_fit.png', RISOLUZIONE);
figFit(f, c2.y, 10, 20, false, [0 30], [-20 0], '{\angle}S_{21} (gradi)', ...
       'southwest', ROSSO, BLU, GRIGIO, DIR_OUT, '5_3_fase_S21_fit.png', RISOLUZIONE);
S5m = 2./(2+1i*w*Z0*Cm);
et5 = sprintf('modello con C = %.1f pF', Cm*1e12);
figDue(f, c3.y, abs(S5m), '|S_{21}|', 'misura', et5, [0 1.1], ...
       ROSSO, BLU, DIR_OUT, '5_4_S21_span.png', RISOLUZIONE);
figDue(f, c3.y, abs(S5m), '|S_{21}|', 'misura', et5, [0.6 1.02], ...
       ROSSO, BLU, DIR_OUT, '5_4_S21_zoom.png', RISOLUZIONE, [0 100]);

%% ===========================================================================
%  CAPITOLO 6 - POWER SPLITTER E INDUTTORE IN TRASMISSIONE
%  ===========================================================================

d1 = leggi(DIR_DATI, '6_2_Im_S21.mat');
d3 = leggi(DIR_DATI, '6_4_Modulo_S21.mat');
fase6 = unwrap(angle(d1.s))*180/pi;      % il .mat della 6.3 non e' stato salvato
pF = fitFinestra(f, d1.y,  10, 20);   L62 = Z0*pF(1)/pi;
pH = fitFinestra(f, fase6, 10, 20);   L63 = Z0*pH(1)/720;
Lm = (L62+L63)/2;
fprintf('cap. 6: L = %.2f nH da Im(S21), L = %.2f nH dalla fase, media %.2f nH\n', ...
        L62*1e9, L63*1e9, Lm*1e9);

figFit(f, d1.y, 10, 20, false, [0 30], [0 0.12], 'Im(S_{21})', ...
       'northwest', ROSSO, BLU, GRIGIO, DIR_OUT, '6_2_Im_S21_fit.png', RISOLUZIONE);
figFit(f, fase6, 10, 20, false, [0 30], [0 24], '{\angle}S_{21} (gradi)', ...
       'northwest', ROSSO, BLU, GRIGIO, DIR_OUT, '6_3_fase_S21_fit.png', RISOLUZIONE);
t   = w*Lm/Z0;
S6m = 0.25*(1+3i*t)./(1+1i*t);
et6 = sprintf('modello con L = %.1f nH', Lm*1e9);
figDue(f, d3.y, abs(S6m), '|S_{21}|', 'misura', et6, [0.2 0.8], ...
       ROSSO, BLU, DIR_OUT, '6_4_S21_span.png', RISOLUZIONE);
figDue(f, d3.y, abs(S6m), '|S_{21}|', 'misura', et6, [0.24 0.5], ...
       ROSSO, BLU, DIR_OUT, '6_4_S21_zoom.png', RISOLUZIONE, [0 100]);

fprintf('\nfatto: 31 figure scritte in %s\n', DIR_OUT);


%% ===========================================================================
%  FUNZIONI DI SERVIZIO
%  ===========================================================================

function d = leggi(dirDati, nome)
    T  = load(fullfile(dirDati, nome));
    ds = T.dataStruct;
    d.x = double(ds.xaxis(:));
    d.y = double(ds.formattedData(:));
    d.s = double(ds.Real(:)) + 1i*double(ds.Imag(:));
end

function p = fitFinestra(f, y, a, b)
    m = f >= a*1e6 & f <= b*1e6;
    x = f(m)/1e6;                          % in MHz, per non perdere cifre
    c = polyfit(x, y(m), 1);
    p = [c(1)/1e6, c(2)];                  % pendenza per Hz e intercetta
end

function h = nuovaFig(larg, alt)
    h  = figure('Units','centimeters','Position',[2 2 larg alt],'Color','w');
    ax = axes('Parent', h);
    hold(ax,'on'); grid(ax,'on'); box(ax,'on');
    set(ax, 'FontSize', 11, 'GridColor', [0.82 0.82 0.82], 'GridAlpha', 1, ...
            'Position', [0.165 0.18 0.785 0.775]);
end

function figUna(f, y, yl, ety, colore, dirOut, nome, dpi)
    h = nuovaFig(13, 8.5);
    plot(f/1e6, y, '-', 'Color', colore, 'LineWidth', 1.4);
    xlabel('frequenza (MHz)'); ylabel(ety); xlim([0 1500]); ylim(yl);
    set(gca, 'XTick', 0:250:1500);
    salva(h, dirOut, nome, dpi);
end

function figFit(f, y, a, b, finoAZero, xl, yl, ety, dove, col1, col2, grigio, dirOut, nome, dpi)
    p = fitFinestra(f, y, a, b);
    h = nuovaFig(13, 8.5);
    set(gca, 'TickDir', 'out');            % le tacche restano visibili sotto la fascia
    h0 = patch([a b b a], [yl(1) yl(1) yl(2) yl(2)], grigio, 'EdgeColor', 'none');
    m = f <= xl(2)*1e6;
    h1 = plot(f(m)/1e6, y(m), '.-', 'Color', col1, 'LineWidth', 1.2, 'MarkerSize', 10);
    if finoAZero, x = [0 b]; else, x = [a b]; end
    h2 = plot(x, p(1)*x*1e6 + p(2), '--', 'Color', col2, 'LineWidth', 2.0);
    xlabel('frequenza (MHz)'); ylabel(ety); xlim(xl); ylim(yl);
    legend([h1 h2 h0], {'misura','fit lineare','finestra di fit'}, 'Location', dove);
    salva(h, dirOut, nome, dpi);
end

function figDue(f, y1, y2, ety, et1, et2, yl, col1, col2, dirOut, nome, dpi, xl)
    if nargin < 13, xl = [0 1500]; end
    if xl(2) > 1000, xt = 0:250:1500; else, xt = 0:20:xl(2); end
    h  = nuovaFig(13, 9.5);
    h1 = plot(f/1e6, y1, '-',  'Color', col1, 'LineWidth', 1.6);
    h2 = plot(f/1e6, y2, '--', 'Color', col2, 'LineWidth', 1.6);
    xlabel('frequenza (MHz)'); ylabel(ety); xlim(xl); ylim(yl);
    set(gca, 'XTick', xt, 'Position', [0.165 0.29 0.785 0.67]);
    legend([h1 h2], {et1, et2}, 'Location', 'southoutside', 'Orientation', 'horizontal');
    salva(h, dirOut, nome, dpi);
end

function figSmith(S1, S2, col1, col2, dirOut, nome, dpi)
    h  = figure('Units','centimeters','Position',[2 2 11 11.5],'Color','w');
    ax = axes('Parent', h, 'Position', [0.05 0.13 0.90 0.84]); hold(ax,'on');
    g  = [0.78 0.78 0.78];  th = linspace(0, 2*pi, 400);
    for r = [0.2 0.5 1 2 5]                                  % resistenza costante
        plot(r/(1+r) + cos(th)/(1+r), sin(th)/(1+r), '-', 'Color', g, 'LineWidth', 0.6);
    end
    rr = [0 logspace(-3, 3, 400)];
    for x = [0.2 0.5 1 2 5]                                  % reattanza costante
        G = (rr + 1i*x - 1)./(rr + 1i*x + 1);
        plot(real(G),  imag(G), '-', 'Color', g, 'LineWidth', 0.6);
        plot(real(G), -imag(G), '-', 'Color', g, 'LineWidth', 0.6);
        e = 1.09*(1i*x - 1)/(1i*x + 1);
        text(real(e),  imag(e), sprintf('j%g', x),  'HorizontalAlignment','center', 'FontSize', 9);
        text(real(e), -imag(e), sprintf('-j%g', x), 'HorizontalAlignment','center', 'FontSize', 9);
    end
    for r = [0.2 0.5 1 2 5]
        text((r-1)/(r+1)-0.008, 0.04, sprintf('%g', r), 'HorizontalAlignment','right', ...
             'FontSize', 8, 'Color', [0.35 0.35 0.35]);
    end
    plot([-1 1], [0 0], '-', 'Color', g, 'LineWidth', 0.6);
    plot(cos(th), sin(th), 'k-', 'LineWidth', 1.2);
    h1 = plot(real(S1), imag(S1), '-',  'Color', col1, 'LineWidth', 1.8);
    h2 = plot(real(S2), imag(S2), '--', 'Color', col2, 'LineWidth', 1.8);
    plot(real([S1(1) S2(1)]), imag([S1(1) S2(1)]), 'ko', 'MarkerSize', 5, 'MarkerFaceColor', 'w', 'LineWidth', 1.2);
    plot(real([S1(end) S2(end)]), imag([S1(end) S2(end)]), 'ks', 'MarkerSize', 5, 'MarkerFaceColor', 'k');
    h3 = plot(NaN, NaN, 'ko', 'MarkerSize', 5, 'MarkerFaceColor', 'w', 'LineWidth', 1.2);
    h4 = plot(NaN, NaN, 'ks', 'MarkerSize', 5, 'MarkerFaceColor', 'k');
    axis(ax, 'equal'); axis(ax, 'off'); xlim([-1.18 1.18]); ylim([-1.12 1.12]);
    set(ax, 'FontSize', 10);
    legend([h1 h2 h3 h4], {'misura','modello','5 MHz','1.5 GHz'}, ...
           'Location','southoutside', 'Orientation','horizontal');
    salva(h, dirOut, nome, dpi);
end

function salva(h, dirOut, nome, dpi)
    % PNG della stessa dimensione della figura: cosi' l'impaginazione della
    % relazione non cambia fra MATLAB e Octave
    p = get(h, 'Position');                  % larghezza e altezza in cm
    set(h, 'PaperUnits', 'centimeters', 'PaperPosition', [0 0 p(3) p(4)]);
    opz = {'-dpng', sprintf('-r%d', dpi)};
    if exist('OCTAVE_VERSION', 'builtin'), opz{end+1} = '-painters'; end
    print(h, fullfile(dirOut, nome), opz{:});
    close(h);
    fprintf('  %s\n', nome);
end
