%% Génère les images du README dans le dossier images/
%
% Depuis la racine du projet :  run generation/genererFiguresReadme.m
% (ou depuis n'importe quel dossier avec le chemin complet ; le script se
% place lui-même à la racine du projet). Durée : environ 1 à 2 minutes.
%   images/trajectoire.png  figure principale de MachineAtwoodOscillante.m
%   images/animation.gif    animation du mouvement
%   images/avant_apres.png  code d'origine contre code corrigé
%   images/sensibilite.png  sensibilité aux conditions initiales
%   images/galerie_mu.png   trajectoires pour plusieurs rapports de masses

%% 0. Se placer à la racine du projet
% Racine = dossier parent de generation/. original/ contient function1.m,
% le code d'origine exécuté tel quel pour la figure avant/après.
racine = fileparts(fileparts(mfilename('fullpath')));
cd(racine);
addpath(fullfile(racine, 'original'));

%% 1. Figure principale et animation (paramètres de MachineAtwoodOscillante.m)
MachineAtwoodOscillante;       % efface l'espace de travail puis calcule t, x, z, r

% Chemin absolu : exist('images', 'dir') trouverait aussi le dossier
% « images » de la Image Processing Toolbox sur le chemin MATLAB.
dossier = fullfile(pwd, 'images');
if exist(dossier, 'dir') ~= 7, mkdir(dossier); end

print(figure(1), fullfile(dossier, 'trajectoire.png'), '-dpng', '-r100');
animerAtwood(t, x, z, r, fullfile(dossier, 'animation.gif'));
close all;

%% Réglages communs
bleu   = [37 125 224] / 255;   % code corrigé
orange = [244 114 48] / 255;   % code d'origine
g      = 9.81;
mu     = 1.1185;
y0     = [1; 0; pi/2; 0];
position = @(y) [y(:, 1) .* sin(y(:, 3)), -y(:, 1) .* cos(y(:, 3))];

%% 2. Avant / après
% Code du PDF : bon vecteur temps mais tolérances par défaut d'ode45
[tA, yA, EA] = simulerAtwood(mu, y0, 20, 0.01, []);
% Code corrigé : tolérances 1e-10
[tB, yB, EB] = simulerAtwood(mu, y0, 20, 0.01);
% AtwoodsMachine.m tel quel : linspace(0, 0.01, 20) et function1.m
[~, yO] = ode45(@(t, y) function1(t, y, g, mu), linspace(0, 0.01, 20), y0);

pA = position(yA);  pB = position(yB);  pO = position(yO);

figure('Color', 'w', 'Position', [100 100 1350 430]);

subplot(1, 3, 1);
plot(pB(:, 1), pB(:, 2), '-', 'Color', bleu, 'LineWidth', 1); hold on;
plot(pO(:, 1), pO(:, 2), 'o', 'Color', 'w', 'MarkerFaceColor', orange, 'MarkerSize', 9);
plot(0, 0, 'k^', 'MarkerFaceColor', 'k');
text(1.15, -0.35, {'AtwoodsMachine.m', 's''arrête ici :', '20 points en 0,01 s'}, ...
     'FontSize', 9, 'Color', [0.1 0.1 0.1]);
axis equal; grid on; xlim([-2.3 3.9]);
xlabel('x (m)'); ylabel('z (m)');
title('a) Durée simulée : 0,01 s au lieu de 20 s');
legend('corrigé (20 s)', 'AtwoodsMachine.m', 'poulie', 'Location', 'southoutside', ...
       'Orientation', 'horizontal');

subplot(1, 3, 2);
semilogy(tA(2:end), abs(EA(2:end) - EA(1)) / abs(EA(1)) + eps, 'Color', orange); hold on;
semilogy(tB(2:end), abs(EB(2:end) - EB(1)) / abs(EB(1)) + eps, 'Color', bleu);
grid on; ylim([1e-14 1e-1]);
xlabel('t (s)'); ylabel('|E - E_0| / |E_0|');
title('b) Dérive de l''énergie (doit rester nulle)');
legend('ode45 par défaut (RelTol 10^{-3})', 'corrigé (RelTol 10^{-10})', ...
       'Location', 'southeast');

subplot(1, 3, 3);
ecart = sqrt(sum((pA - pB).^2, 2));
semilogy(tA(2:end), ecart(2:end) + eps, 'Color', orange);
grid on;
xlabel('t (s)'); ylabel('écart (m)');
title('c) Écart de position dû aux tolérances');

print(gcf, fullfile(dossier, 'avant_apres.png'), '-dpng', '-r100');
close(gcf);

%% 3. Sensibilité aux conditions initiales
% Pour chaque cas, deux lancers dont l'angle initial diffère de 1e-6 rad.
%   régulier   : les paramètres du script (mu = 1.1185, theta0 = 90°)
%   chaotique  : mu = 6, lâché du repos à theta0 = 170°
dTheta = 1e-6;                                          % rad
cas = {mu, y0,                        'régulier : \mu = 1.1185, \theta_0 = 90°', bleu;
       6,  [1; 0; 170*pi/180; 0],     'chaotique : \mu = 6, \theta_0 = 170°',    orange};

figure('Color', 'w', 'Position', [100 100 850 400]);
for i = 1:size(cas, 1)
    [tS, yS1] = simulerAtwood(cas{i, 1}, cas{i, 2}, 50, 0.01);
    [~,  yS2] = simulerAtwood(cas{i, 1}, cas{i, 2} + [0; 0; dTheta; 0], 50, 0.01);
    n = min(size(yS1, 1), size(yS2, 1));
    ecartS = sqrt(sum((position(yS1(1:n, :)) - position(yS2(1:n, :))).^2, 2));
    semilogy(tS(1:n), ecartS + eps, 'Color', cas{i, 4}, 'LineWidth', 1); hold on;
end
grid on; ylim([1e-8 1e1]);
xlabel('t (s)'); ylabel('écart entre les deux lancers (m)');
title('Deux lancers dont l''angle initial diffère de 10^{-6} rad');
legend(cas{:, 3}, 'Location', 'southeast');
print(gcf, fullfile(dossier, 'sensibilite.png'), '-dpng', '-r100');
close(gcf);

%% 4. Galerie de rapports de masses
valeursMu = [0.8 1.1185 1.5 2 3 5];
figure('Color', 'w', 'Position', [100 100 1200 720]);
for i = 1:numel(valeursMu)
    [~, yG, ~, tP] = simulerAtwood(valeursMu(i), y0, 20, 0.01);
    pG = position(yG);
    subplot(2, 3, i);
    plot(pG(:, 1), pG(:, 2), '-', 'Color', bleu, 'LineWidth', 0.8); hold on;
    plot(0, 0, 'k^', 'MarkerFaceColor', 'k');
    axis equal; grid on;
    if i > 3, xlabel('x (m)'); end
    if mod(i, 3) == 1, ylabel('z (m)'); end
    titre = sprintf('\\mu = %g', valeursMu(i));
    if valeursMu(i) < 1, titre = [titre ' : non borné']; end
    if valeursMu(i) == 3, titre = [titre ' : cas intégrable']; end
    if ~isempty(tP), titre = [titre ' (touche la poulie)']; end
    title(titre);
end
print(gcf, fullfile(dossier, 'galerie_mu.png'), '-dpng', '-r100');
close(gcf);

disp('Images enregistrées dans le dossier images/');
