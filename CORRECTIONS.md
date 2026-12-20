# Audit du code d'origine et corrections

Ce document compare le code d'origine de la machine d'Atwood oscillante avec la version corrigée. Pour chaque problème, il donne ce qui n'allait pas, la correction et la mesure qui la justifie. Toutes les mesures ont été faites dans MATLAB R2017a.

La physique et le mode d'emploi sont dans le [README](README.md).

## Fichiers concernés

| Fichier | Statut | Rôle |
|---|---|---|
| `original/MATLAB_calcul_numerique.pdf` | origine, conservé | impression d'une première version du script, fonction incluse |
| `original/AtwoodsMachine.m` + `original/function1.m` | origine, conservés | seconde version, la fonction étant dans un fichier séparé |
| `MachineAtwoodOscillante.m` | **nouveau** | script principal corrigé |
| `simulerAtwood.m` | **nouveau** | calcul (équations, tolérances, arrêt à la poulie, énergie) |
| `animerAtwood.m` | **nouveau** | animation à l'écran et export GIF |
| `generation/genererFiguresReadme.m` | **nouveau** | régénère toutes les images de `images/` |

## Ce qui était juste

**Les équations du mouvement sont correctes.** Les mêmes équations découlent du Lagrangien (dérivation complète dans le [README](README.md#2-mise-en-équations)) :

$$(1+\mu)\,\ddot r = r\dot\theta^2 - g(\mu-\cos\theta), \qquad r\ddot\theta = -2\dot r\dot\theta - g\sin\theta$$

Le passage en vecteur d'état `y = [r, r', θ, θ']`, le choix d'`ode45` et le calcul de la position (`x = r sin θ`, `z = −r cos θ`) étaient bons aussi.

## Résumé des problèmes

| # | Problème | Gravité | Où | Effet mesuré |
|---|---|---|---|---|
| 1 | Vecteur temps faux | **bloquant** | `AtwoodsMachine.m` | 0,01 s simulées au lieu de 20 s |
| 2 | Tolérances d'`ode45` par défaut | **important** | les deux versions | énergie −0,4 % et position décalée de 2 cm en 20 s ; en régime chaotique, 17 % et 0,7 m en 10 s |
| 3 | Pas de garde-fou à r → 0 | moyen | les deux versions | division par zéro, résultat faux sans message |
| 4 | Aucun contrôle de la précision | moyen | les deux versions | impossible de savoir si le résultat est fiable |
| 5 | Graphique sans repères | mineur | les deux versions | axes déformés, pas de légende ni d'unités |
| 6 | Lisibilité et style | mineur | les deux versions | `clear all`, noms ambigus, faute de frappe |

![Code d'origine contre code corrigé](images/avant_apres.png)

*a) ce que calcule `AtwoodsMachine.m` ; b) et c) effet des tolérances par défaut (version du PDF) par rapport à la version corrigée.*

---

## 1. Vecteur temps faux : 0,01 s simulées au lieu de 20 s

**Avant** (`original/AtwoodsMachine.m`, ligne 13)

```matlab
t = linspace (0,0.01,20) ;
```

`linspace(a, b, n)` renvoie `n` points entre `a` et `b`. Cette ligne demande donc **20 points entre 0 et 0,01 s**. La masse a à peine bougé et le graphique final se réduit à un point (panneau a). Le PDF, plus ancien, avait la bonne écriture `t = 0:0.01:20` (de 0 à 20 s par pas de 0,01 s). L'erreur s'est glissée lors de la conversion en `linspace`, dont l'ordre des arguments diffère de celui de `début:pas:fin`.

**Après**

```matlab
tFinal = 20;        % durée simulée (s)
dt     = 0.01;      % pas d'échantillonnage de la sortie (s)
...
0:dt:tFinal         % dans simulerAtwood.m
```

Écrire la durée et le pas dans deux variables nommées évite de confondre les arguments. L'équivalent correct avec `linspace` serait `linspace(0, 20, 2001)`.

**Vérification** : `numel(t)` valait 20, avec `t(end) = 0.01`. Il vaut maintenant 2001, avec `t(end) = 20`.

## 2. Tolérances d'`ode45` par défaut : l'énergie n'est pas conservée

**Avant**

```matlab
[t,y]=ode45(@(t,y) fun(t,y,g,mu),t,[yi(1) yi(2) yi(3) yi(4)]);
```

Sans options, `ode45` vise une erreur relative de 10⁻³ par pas (`RelTol = 1e-3`, `AbsTol = 1e-6`). Un piège fréquent : donner `t = 0:0.01:20` **ne rend pas le calcul plus précis**. Ce vecteur fixe seulement les instants où MATLAB renvoie la solution ; le pas de calcul interne reste choisi par `ode45` selon les tolérances.

Le système n'a pas de frottement, donc l'énergie mécanique doit rester constante. C'est un test de précision gratuit (panneau b) :

| Réglage | Dérive max de l'énergie (20 s) | Écart de position final | Temps de calcul |
|---|---|---|---|
| par défaut (`RelTol 1e-3`) | 4,0·10⁻³ (0,4 %) | 2,0 cm | 0,02 s |
| corrigé (`RelTol = AbsTol = 1e-10`) | 2,3·10⁻¹⁰ | référence | 0,09 s |

Avec les paramètres du script, le mouvement est régulier : l'erreur reste limitée à 2 cm (panneau c). **En régime chaotique, elle explose.** Pour μ = 6 lâché à θ₀ = 170°, le réglage par défaut fait varier l'énergie de **17 %** et décale la position de **0,69 m dès 10 s**, pour une trajectoire qui tient dans un rayon de 1,4 m. Le résultat n'a alors plus rien à voir avec la vraie trajectoire.

**Après** (`simulerAtwood.m`)

```matlab
opts = odeset('Events', @toucheLaPoulie, 'RelTol', 1e-10, 'AbsTol', 1e-10);
```

Le calcul reste instantané (0,09 s) et l'énergie est conservée à 10⁻¹⁰ près.

## 3. Pas de garde-fou quand m touche la poulie

**Avant**

```matlab
dy(4) = -(2.*y(2).*y(4)+g.*sin(y(3)))./y(1) ;
```

L'équation en θ divise par r. Si la masse m remonte jusqu'à la poulie (r → 0), les valeurs deviennent infinies. `ode45` réduit alors son pas jusqu'à échouer, ou renvoie une trajectoire absurde, sans aucun message. Ce cas n'est pas théorique : par exemple, avec μ = 4,5 et un lâcher du repos à θ₀ = 120°, la masse m atteint la poulie à t = 35,9 s.

**Après** : `ode45` reçoit une fonction événement qui arrête proprement le calcul quand r passe sous 1 mm. Le script affiche alors un avertissement :

```matlab
function [valeur, terminal, direction] = toucheLaPoulie(~, y)
valeur    = y(1) - 1e-3;   % s'annule quand r = 1 mm
terminal  = true;          % arrête l'intégration
direction = -1;            % seulement quand r diminue
end
```

```matlab
if ~isempty(tPoulie)
    warning('La masse m atteint la poulie à t = %.3f s : calcul arrêté.', tPoulie(1));
end
```

## 4. Aucun contrôle de la précision

**Avant** : rien ne permettait de savoir si la trajectoire tracée était fiable.

**Après** : le script calcule l'énergie à chaque instant, affiche sa dérive maximale et la trace en fonction du temps. Quand μ > 1, il compare aussi la longueur de fil maximale atteinte à la borne théorique tirée de l'énergie :

```
mu = 1.1185, durée calculée : 20.00 s
Dérive relative maximale de l'énergie : 2.32e-10
Borne théorique : r <= 9.439 m (r max atteint : 6.393 m)
```

## 5. Graphique sans repères

**Avant**

```matlab
figure
plot(m,n)
```

Sans `axis equal`, MATLAB étire les axes différemment et déforme la trajectoire. Il n'y avait ni unités, ni titre, ni position de la poulie, ni point de départ.

**Après** : une figure en quatre panneaux (voir le [README](README.md#5-résultats-avec-les-paramètres-par-défaut)) :

- la trajectoire à l'échelle, avec la poulie, le départ, l'arrivée et une légende ;
- r(t) et θ(t), chacun **sur son propre axe** (pas de graphique à double axe) ;
- la dérive de l'énergie sur une échelle logarithmique ;
- une animation des deux masses et des fils, avec export GIF facultatif.

## 6. Lisibilité et style

| Avant | Après | Pourquoi |
|---|---|---|
| `clear all` | `clear; close all; clc;` | `clear all` vide aussi le cache des fonctions compilées, ce qui ralentit MATLAB sans rien apporter |
| `yi(1) = 1; yi(2) = 0; ...` puis `[yi(1) yi(2) yi(3) yi(4)]` | `y0 = [r0; dr0; theta0; dtheta0]` | une variable nommée par composante, un seul vecteur |
| `m`, `n` pour les coordonnées | `x`, `z` | `m` désigne déjà une masse dans le problème |
| `y(1)`, `y(4)` dans les équations | `r`, `dtheta` | les équations se lisent comme sur papier |
| `dy(1) = ...` puis `dy = dy'` | `dy = zeros(4, 1)` d'abord | préallocation, vecteur colonne dès le départ |
| `%machine d'Atewood` | `%% Machine d'Atwood oscillante` | faute de frappe ; `%%` crée une section exécutable |
| constantes sans unités | unités en commentaire de chaque paramètre | |
| fonction dupliquée entre le PDF et `function1.m` | physique dans `simulerAtwood.m`, réutilisée par tous les scripts | une seule source de vérité |

## Point de vigilance sur l'interprétation

Avec les paramètres d'origine (μ = 1,1185, lâché du repos à θ₀ = 90°), **le mouvement est régulier, pas chaotique**. Deux lancers dont l'angle initial diffère de 10⁻⁶ rad ne s'écartent que de 10⁻⁴ m en 50 s, et cet écart grandit lentement. Le chaos de la machine d'Atwood oscillante existe bel et bien, mais il dépend de μ **et** des conditions initiales. La figure de sensibilité du [README](README.md#4-régulier-ou-chaotique) montre la différence.

## Reproduire les mesures

Les images de ce document sont produites par `generation/genererFiguresReadme.m` (à lancer avec `run generation/genererFiguresReadme.m`). Ce script exécute le code d'origine tel quel (`original/function1.m` avec `linspace(0, 0.01, 20)`) et la version du PDF (tolérances par défaut), puis les compare à la version corrigée.
