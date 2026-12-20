function animerAtwood(t, x, z, r, fichierGif)
%ANIMERATWOOD Anime la machine d'Atwood oscillante.
%
%   animerAtwood(t, x, z, r)              anime à l'écran
%   animerAtwood(t, x, z, r, fichierGif)  enregistre aussi un GIF animé
%
%   t, x, z, r : instants, position de m et longueur du fil côté m,
%   tels que calculés par MachineAtwoodOscillante.m
%
%   La poulie est à l'origine. M pend juste à côté ; la longueur totale du
%   fil est choisie pour que M reste toujours sous la poulie.

if nargin < 5, fichierGif = ''; end

bleu   = [37 125 224] / 255;    % m et sa trace
orange = [244 114 48] / 255;    % M
gris   = [0.4 0.4 0.4];         % fils, poulie

lTot = max(r) + min(r);
xM   = 0.06 * max(r);           % décalage horizontal pour dessiner M
zM   = -(lTot - r);
% Cadre ajusté aux données, fenêtre aux mêmes proportions
xl   = max(abs(x)) * 1.1 + xM;
zBas = min([z; zM]) - 0.08 * max(r);
zHaut = 0.1 * max(r);
hauteur = 600;
largeur = round(hauteur * (2 * xl) / (zHaut - zBas)) + 120;
largeur = min(max(largeur, 320), 900);

fig = figure('Name', 'Animation', 'Color', 'w', 'Position', [100 100 largeur hauteur]);
axis equal; axis([-xl xl zBas zHaut]); grid on; hold on; box on;
set(gca, 'GridAlpha', 0.12);
xlabel('x (m)'); ylabel('z (m)');
trace = plot(x(1), z(1), '-', 'Color', [bleu 0.45], 'LineWidth', 1);
filM  = plot([xM xM], [0 zM(1)], '-', 'Color', gris, 'LineWidth', 1);
film  = plot([0 x(1)], [0 z(1)], '-', 'Color', gris, 'LineWidth', 1);
plot([0 xM], [0 0], '-', 'Color', gris, 'LineWidth', 1);
plot(xM/2, 0, 'o', 'Color', gris, 'MarkerFaceColor', 'w', 'MarkerSize', 9);
massM = plot(xM, zM(1), 's', 'Color', 'w', 'MarkerFaceColor', orange, 'MarkerSize', 12);
massm = plot(x(1), z(1), 'o', 'Color', 'w', 'MarkerFaceColor', bleu, 'MarkerSize', 10);
titre = title('');

% ~400 images à l'écran, ~150 dans le GIF (fichier léger)
if isempty(fichierGif)
    nImages = 400;
else
    nImages = 150;
end
% Palette fixe pour le GIF : dégradés du blanc vers chaque couleur utilisée,
% identique pour toutes les images (couleurs stables d'une image à l'autre)
a     = linspace(0, 1, 16)';
carte = [1 - a .* (1 - bleu); 1 - a .* (1 - orange); 1 - a .* (1 - gris); ...
         repmat(1 - a, 1, 3); 0.92 * ones(1, 3)];   % noir (texte), gris de grille

pas    = max(1, round(numel(t) / nImages));
delai  = pas * (t(2) - t(1));   % le GIF défile en temps réel

for k = 1:pas:numel(t)
    if ~ishandle(fig), return; end      % fenêtre fermée : on s'arrête
    set(trace, 'XData', x(1:k), 'YData', z(1:k));
    set(film,  'XData', [0 x(k)], 'YData', [0 z(k)]);
    set(filM,  'YData', [0 zM(k)]);
    set(massm, 'XData', x(k), 'YData', z(k));
    set(massM, 'YData', zM(k));
    set(titre, 'String', sprintf('t = %5.2f s', t(k)));
    drawnow;

    if ~isempty(fichierGif)
        image = print(fig, '-RGBImage', '-r80');   % résolution fixe
        ind   = rgb2ind(image, carte, 'nodither');
        if k == 1
            imwrite(ind, carte, fichierGif, 'gif', 'LoopCount', Inf, 'DelayTime', delai);
        else
            imwrite(ind, carte, fichierGif, 'gif', 'WriteMode', 'append', 'DelayTime', delai);
        end
    end
end
end
