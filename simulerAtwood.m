function [t, y, E, tPoulie] = simulerAtwood(mu, y0, tFinal, dt, tol, g)
%SIMULERATWOOD Intègre la machine d'Atwood oscillante.
%
%   [t, y, E, tPoulie] = simulerAtwood(mu, y0, tFinal, dt, tol, g)
%
%   mu      rapport des masses M/m
%   y0      état initial [r ; r' ; theta ; theta']  (m, m/s, rad, rad/s)
%   tFinal  durée simulée (s)
%   dt      pas d'échantillonnage de la sortie (s)
%   tol     tolérance relative et absolue d'ode45 ([] = réglages par défaut
%           de MATLAB, RelTol = 1e-3 et AbsTol = 1e-6). Défaut : 1e-10
%   g       pesanteur (m/s^2). Défaut : 9.81
%
%   t       instants de sortie (colonne)
%   y       états, une ligne par instant : [r, r', theta, theta']
%   E       énergie mécanique par unité de masse m, à chaque instant
%   tPoulie instant où m touche la poulie (r < 1 mm), vide sinon
%
%   Équations (voir README.md) :
%     (1+mu) r''  =  r theta'^2 - g (mu - cos(theta))
%     r theta''   = -2 r' theta' - g sin(theta)

if nargin < 5, tol = 1e-10; end
if nargin < 6, g = 9.81; end

opts = odeset('Events', @toucheLaPoulie);
if ~isempty(tol)
    opts = odeset(opts, 'RelTol', tol, 'AbsTol', tol);
end

[t, y, tPoulie] = ode45(@(t, y) atwoodODE(t, y, g, mu), ...
                        0:dt:tFinal, y0(:), opts);
E = energieAtwood(y, g, mu);
end

function dy = atwoodODE(~, y, g, mu)
% Second membre du système : y = [r ; r' ; theta ; theta']
r      = y(1);
dr     = y(2);
theta  = y(3);
dtheta = y(4);

dy = zeros(4, 1);
dy(1) = dr;
dy(2) = (r * dtheta^2 - g * (mu - cos(theta))) / (1 + mu);
dy(3) = dtheta;
dy(4) = -(2 * dr * dtheta + g * sin(theta)) / r;
end

function [valeur, terminal, direction] = toucheLaPoulie(~, y)
% Événement : r passe sous 1 mm en décroissant (l'équation en theta divise
% par r, le modèle n'a plus de sens au contact de la poulie)
valeur    = y(1) - 1e-3;
terminal  = true;
direction = -1;
end

function E = energieAtwood(y, g, mu)
% Énergie mécanique par unité de masse m (constante en théorie)
E = 0.5 * (1 + mu) * y(:, 2).^2 ...
  + 0.5 * y(:, 1).^2 .* y(:, 4).^2 ...
  + g * y(:, 1) .* (mu - cos(y(:, 3)));
end
