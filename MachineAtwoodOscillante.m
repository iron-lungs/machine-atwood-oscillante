%% Machine d'Atwood oscillante (Swinging Atwood's Machine)
%
% Deux masses sont reliées par un fil inextensible qui passe sur une poulie
% idéale (sans masse, sans rayon, sans frottement) placée à l'origine :
%   - la masse M pend verticalement : elle ne peut que monter ou descendre ;
%   - la masse m oscille comme un pendule dont la longueur r(t) varie.
% Seul compte le rapport des masses  mu = M/m.
%
% Coordonnées généralisées
%   r     : longueur du fil côté m (m)
%   theta : angle du fil de m avec la verticale descendante (rad)
%
% Lagrangien (en prenant m = 1, l'altitude de M vaut r + constante)
%   L = 1/2 (1+mu) r'^2 + 1/2 r^2 theta'^2 - g r (mu - cos(theta))
%
% Équations de Lagrange
%   (1+mu) r''  =  r theta'^2 - g (mu - cos(theta))
%   r theta''   = -2 r' theta' - g sin(theta)
%
% Énergie conservée (sert à vérifier la précision du calcul)
%   E = 1/2 (1+mu) r'^2 + 1/2 r^2 theta'^2 + g r (mu - cos(theta))
%   Si mu > 1, E >= g r (mu - 1), donc r <= E / (g (mu - 1)) : le mouvement
%   reste borné. Si mu < 1, m peut s'éloigner indéfiniment.
%
% Vecteur d'état : y = [r ; r' ; theta ; theta']
%
% Selon mu et les conditions initiales, le mouvement est régulier ou
% chaotique (mu = 3 est le seul cas intégrable connu). Avec les valeurs
% ci-dessous il est régulier ; essayer mu = 6, theta0 = 170° pour du chaos.
%
% Fichiers utilisés : simulerAtwood.m (calcul), animerAtwood.m (animation).
% Explications complètes : README.md

clear; close all; clc;

%% Paramètres
g  = 9.81;          % accélération de la pesanteur (m/s^2)
mu = 1.1185;        % rapport des masses M/m

r0      = 1;         % longueur initiale du fil côté m (m)
dr0     = 0;         % vitesse radiale initiale (m/s)
theta0  = 90*pi/180; % angle initial : fil horizontal (rad)
dtheta0 = 0;         % vitesse angulaire initiale (rad/s)

tFinal = 20;        % durée simulée (s)
dt     = 0.01;      % pas d'échantillonnage de la sortie (s)

% Tolérances serrées : avec les réglages par défaut d'ode45 (RelTol = 1e-3),
% l'énergie, censée rester constante, dérive de 0,4 % en 20 s ; en régime
% chaotique, ces erreurs sont amplifiées exponentiellement.
tol = 1e-10;

animer     = true;  % true : anime le mouvement après les graphiques
fichierGif = '';    % ex. 'images/animation.gif' pour enregistrer l'animation

%% Résolution numérique
y0 = [r0; dr0; theta0; dtheta0];
[t, y, E, tPoulie] = simulerAtwood(mu, y0, tFinal, dt, tol, g);

if ~isempty(tPoulie)
    warning('La masse m atteint la poulie à t = %.3f s : calcul arrêté.', tPoulie(1));
end

r     = y(:, 1);
theta = y(:, 3);

% Position de m (la poulie est à l'origine, l'axe z vers le haut)
x = r .* sin(theta);
z = -r .* cos(theta);

%% Contrôle de la précision par l'énergie
derive = max(abs(E - E(1))) / abs(E(1));
fprintf('mu = %.4f, durée calculée : %.2f s\n', mu, t(end));
fprintf('Dérive relative maximale de l''énergie : %.2e\n', derive);
if mu > 1
    fprintf('Borne théorique : r <= %.3f m (r max atteint : %.3f m)\n', ...
            E(1) / (g * (mu - 1)), max(r));
end

%% Graphiques
bleu   = [37 125 224] / 255;
orange = [244 114 48] / 255;

figure('Name', 'Machine d''Atwood oscillante', 'Color', 'w', ...
       'Position', [100 100 1100 650]);

subplot(3, 2, [1 3 5]);
plot(x, z, '-', 'Color', bleu, 'LineWidth', 1); hold on;
plot(x(1), z(1), 'o', 'Color', orange, 'MarkerFaceColor', orange, 'MarkerSize', 8);
plot(x(end), z(end), 's', 'Color', orange, 'MarkerSize', 8, 'LineWidth', 1.5);
plot(0, 0, 'k^', 'MarkerFaceColor', 'k', 'MarkerSize', 8);
axis equal; grid on;
xlabel('x (m)'); ylabel('z (m)');
title(sprintf('Trajectoire de m (\\mu = %.4f)', mu));
legend('trajectoire', 'départ', 'arrivée', 'poulie', 'Location', 'southoutside', ...
       'Orientation', 'horizontal');

subplot(3, 2, 2);
plot(t, r, 'Color', bleu, 'LineWidth', 1); grid on;
ylabel('r (m)');
title('Longueur du fil côté m');

subplot(3, 2, 4);
plot(t, theta*180/pi, 'Color', bleu, 'LineWidth', 1); grid on;
ylabel('\theta (°)');
title('Angle avec la verticale');

subplot(3, 2, 6);
semilogy(t(2:end), abs(E(2:end) - E(1)) / abs(E(1)) + eps, 'Color', bleu);
grid on;
xlabel('t (s)'); ylabel('|E - E_0| / |E_0|');
title('Dérive relative de l''énergie');

%% Animation (facultative)
if animer || ~isempty(fichierGif)
    animerAtwood(t, x, z, r, fichierGif);
end
