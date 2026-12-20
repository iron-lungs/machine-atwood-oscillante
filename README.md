# Machine d'Atwood oscillante (MATLAB)

Simulation numérique d'une **machine d'Atwood oscillante** (*Swinging Atwood's Machine*) : deux masses reliées par un fil qui passe sur une poulie. L'une pend, l'autre se balance comme un pendule dont la longueur change. Ce système simple à décrire peut produire des mouvements réguliers comme chaotiques.

<p align="center">
  <img src="images/animation.gif" alt="Animation : la masse m (bleue) se balance pendant que M (orange) monte et descend" width="420">
</p>

<p align="center"><em>μ = 1,1185, m lâchée du repos avec le fil horizontal. M est plus lourde que m, et pourtant elle ne tombe pas : le balancement de m suffit à la retenir.</em></p>

## Démarrage rapide

Dans MATLAB (R2016b ou plus récent), placez-vous dans ce dossier puis lancez :

```matlab
MachineAtwoodOscillante
```

Le script affiche la vérification de la précision, trace la figure de résultats, puis anime le mouvement. Les paramètres se règlent en haut du script (voir [Paramètres](#7-paramètres)).

## Sommaire

1. [Le système](#1-le-système)
2. [Mise en équations](#2-mise-en-équations)
3. [Ce que l'énergie nous apprend](#3-ce-que-lénergie-nous-apprend)
4. [Régulier ou chaotique](#4-régulier-ou-chaotique)
5. [Résultats avec les paramètres par défaut](#5-résultats-avec-les-paramètres-par-défaut)
6. [Méthode numérique](#6-méthode-numérique)
7. [Paramètres](#7-paramètres)
8. [Fichiers et régénération des images](#8-fichiers-et-régénération-des-images)
9. [Limites du modèle](#9-limites-du-modèle)
10. [Références](#10-références)

---

## 1. Le système

```
                  poulie (origine O)
         ───────────────o───────────────
                       /│
                      / │
                   r /  │
                    / θ │  fil de M
                   /    │
                  ●     │
                  m     ■  M
                        │
                        ↓ z < 0
```

- Une **poulie idéale** est placée à l'origine (sans masse, sans rayon, sans frottement).
- Un **fil inextensible** de longueur totale L la contourne.
- La masse **M** pend verticalement : elle ne peut que monter ou descendre.
- La masse **m** oscille dans le plan vertical. Son fil a une longueur **r(t)** et fait un angle **θ(t)** avec la verticale descendante.

Le fil étant inextensible, quand m s'éloigne de la poulie (r augmente), M remonte d'autant. Deux coordonnées suffisent donc : **r** et **θ**. Seul compte le **rapport des masses** :

$$\mu = \frac{M}{m}$$

## 2. Mise en équations

### Positions

On prend l'axe z vers le haut, la poulie en O.

- Masse m : $x_m = r\sin\theta$, $z_m = -r\cos\theta$
- Masse M : elle est suspendue à un fil de longueur $L - r$, donc $z_M = -(L - r) = r - L$

### Énergies

Vitesse de m en coordonnées polaires : $v_m^2 = \dot r^2 + r^2\dot\theta^2$. M se déplace à la vitesse $\dot z_M = \dot r$.

$$T = \tfrac12 M \dot r^2 + \tfrac12 m\left(\dot r^2 + r^2\dot\theta^2\right)$$

$$V = M g z_M + m g z_m = g\,r\,(M - m\cos\theta) + \text{constante}$$

### Lagrangien

En divisant par m (ce qui ne change pas les équations) :

$$\mathcal{L} = \frac{T - V}{m} = \tfrac12(1+\mu)\,\dot r^2 + \tfrac12 r^2\dot\theta^2 - g\,r\,(\mu - \cos\theta)$$

### Équations de Lagrange

$\dfrac{d}{dt}\dfrac{\partial\mathcal L}{\partial\dot q} = \dfrac{\partial\mathcal L}{\partial q}$ pour $q = r$ puis $q = \theta$ donne :

$$\boxed{(1+\mu)\,\ddot r = r\dot\theta^2 - g\,(\mu - \cos\theta)}$$

$$\boxed{r\,\ddot\theta = -2\,\dot r\,\dot\theta - g\sin\theta}$$

### Lecture physique des termes

| Terme | Signification |
|---|---|
| $(1+\mu)\,\ddot r$ | les deux masses sont accélérées ensemble par le fil : l'inertie totale est $M + m$ |
| $r\dot\theta^2$ | effet **centrifuge** : plus m tourne vite, plus elle tire sur le fil et retient M |
| $-g(\mu - \cos\theta)$ | le poids de M tire le fil vers le bas, la composante du poids de m le long du fil le tire de l'autre côté |
| $-2\dot r\dot\theta$ | effet **Coriolis** : quand le fil raccourcit, m tourne plus vite (comme une patineuse qui ramène ses bras) |
| $-g\sin\theta$ | rappel du pendule |

La seconde équation s'écrit aussi $\dfrac{d}{dt}\left(r^2\dot\theta\right) = -g\,r\sin\theta$ : le moment cinétique de m autour de la poulie ne varie que sous l'effet du couple du poids.

### Deux cas limites pour vérifier

- **Sans balancement** ($\theta = 0$, $\dot\theta = 0$) : $\ddot r = -g\,\dfrac{\mu - 1}{\mu + 1}$. On retrouve la **machine d'Atwood classique**, d'accélération $\dfrac{M - m}{M + m}\,g$.
- **M infiniment lourde** ($\mu \to \infty$) : la première équation impose $\ddot r \to 0$. Avec r fixe, la seconde devient $r\ddot\theta = -g\sin\theta$ : c'est le **pendule simple**.

## 3. Ce que l'énergie nous apprend

Sans frottement, l'énergie mécanique (par unité de masse m) se conserve :

$$E = \tfrac12(1+\mu)\,\dot r^2 + \tfrac12 r^2\dot\theta^2 + g\,r\,(\mu - \cos\theta)$$

**Le mouvement est borné si μ > 1.** Comme $\cos\theta \le 1$ et que les termes cinétiques sont positifs :

$$E \ge g\,r\,(\mu - 1) \quad\Longrightarrow\quad r \le \frac{E}{g\,(\mu - 1)}$$

Quand M est la plus lourde, m ne peut donc pas s'éloigner indéfiniment de la poulie. L'énergie ne dit rien en revanche de l'autre extrême : rien en elle n'empêche r de tendre vers 0, c'est-à-dire M de tomber en plaquant m contre la poulie. Ce qui l'empêche, c'est l'effet centrifuge $r\dot\theta^2$ : tant que m se balance, elle tire sur le fil assez fort pour retenir une masse plus lourde qu'elle. C'est le résultat surprenant illustré par l'animation. Il a ses exceptions : pour certaines conditions initiales, m finit bien par atteindre la poulie (voir [Paramètres](#7-paramètres)).

Si au contraire **μ < 1**, rien n'empêche m de s'éloigner sans fin (voir μ = 0,8 dans la galerie ci-dessous).

Le script s'en sert de deux façons :
- la **dérive de E** au cours du calcul mesure la précision numérique (elle devrait être nulle) ;
- la **borne sur r** est comparée à la longueur maximale réellement atteinte.

**Invariance d'échelle.** Les équations restent inchangées si l'on multiplie r par λ et t par √λ. La longueur initiale r₀ ne fixe donc que l'échelle du dessin et la durée du mouvement, pas sa forme. Seuls comptent μ, θ₀ et les vitesses initiales (une fois rendues sans dimension).

## 4. Régulier ou chaotique

Le système a deux degrés de liberté et une seule quantité conservée connue en général, l'énergie. Cela ne suffit pas à rendre le mouvement prévisible. Selon μ et les conditions initiales, on observe :

- des **mouvements réguliers** (périodiques ou quasi périodiques) : deux lancers presque identiques restent proches ;
- des **mouvements chaotiques** : un écart initial infime grandit exponentiellement, et la trajectoire devient imprévisible à long terme.

Le cas **μ = 3** est particulier. Une seconde quantité conservée existe : le système est **intégrable** et jamais chaotique (Tufillaro, Abbott et Griffiths, 1984).

![Sensibilité aux conditions initiales](images/sensibilite.png)

*Pour chaque cas, on compare deux lancers dont l'angle initial diffère de 10⁻⁶ rad. Avec les paramètres du script (bleu), l'écart reste autour de 10⁻⁵ à 10⁻⁴ m : le mouvement est régulier. Pour μ = 6 lâché à θ₀ = 170° (orange), l'écart suit une droite sur l'échelle logarithmique, donc une croissance exponentielle (environ ×10 toutes les 7 s). Il atteint la taille de la trajectoire en 45 s : c'est du chaos.*

![Trajectoires pour plusieurs rapports de masses](images/galerie_mu.png)

*Même lâcher pour tous (repos, r₀ = 1 m, θ₀ = 90°), pendant 20 s. Pour μ = 0,8, m tombe : 260 m en 20 s. Un tracé enchevêtré n'est pas forcément chaotique : pour μ = 3, le mouvement est intégrable malgré sa trajectoire compliquée.*

## 5. Résultats avec les paramètres par défaut

![Figure produite par le script](images/trajectoire.png)

Avec μ = 1,1185 et m lâchée du repos, fil horizontal à 1 m de la poulie :

```
mu = 1.1185, durée calculée : 20.00 s
Dérive relative maximale de l'énergie : 2.32e-10
Borne théorique : r <= 9.439 m (r max atteint : 6.393 m)
```

- La masse m commence par plonger. Le fil côté m s'allonge jusqu'à **6,4 m** pendant que M remonte, puis le mouvement repart en sens inverse. La trajectoire dessine une série de boucles symétriques.
- r reste entre 0,77 m et 6,39 m, sous la borne théorique de 9,44 m.
- L'énergie est conservée à **2·10⁻¹⁰** près : le calcul est fiable.

## 6. Méthode numérique

**Système du premier ordre.** `ode45` intègre des équations du type $\dot y = f(t, y)$. Les deux équations du second ordre deviennent quatre équations du premier ordre avec le vecteur d'état $y = [r,\ \dot r,\ \theta,\ \dot\theta]$ :

```matlab
dy(1) = dr;
dy(2) = (r * dtheta^2 - g * (mu - cos(theta))) / (1 + mu);
dy(3) = dtheta;
dy(4) = -(2 * dr * dtheta + g * sin(theta)) / r;
```

**Solveur.** `ode45` est une méthode de Runge-Kutta d'ordre 4(5) à pas adaptatif (Dormand-Prince). Il compare à chaque pas deux estimations d'ordres 4 et 5 et ajuste la taille du pas pour respecter les tolérances.

**Tolérances : `RelTol = AbsTol = 1e-10`.** Les réglages par défaut (`1e-3`) sont trop lâches ici. L'énergie dérive de 0,4 % en 20 s avec les paramètres du script, et de 17 % en régime chaotique, où la trajectoire calculée devient fausse en quelques secondes. Le vecteur `0:dt:tFinal` ne fixe que les instants de sortie, pas la précision. Le détail chiffré est dans [CORRECTIONS.md](CORRECTIONS.md#2-tolérances-dode45-par-défaut--lénergie-nest-pas-conservée).

**Arrêt à la poulie.** L'équation en θ divise par r. Une fonction événement arrête le calcul si r passe sous 1 mm, et le script affiche alors un avertissement.

**Contrôle.** L'énergie est recalculée à chaque instant et sa dérive est affichée puis tracée.

## 7. Paramètres

Tous en haut de `MachineAtwoodOscillante.m` :

| Variable | Défaut | Rôle |
|---|---|---|
| `mu` | `1.1185` | rapport des masses M/m |
| `r0` | `1` | longueur initiale du fil côté m (m) |
| `dr0` | `0` | vitesse radiale initiale (m/s) |
| `theta0` | `90*pi/180` | angle initial (rad) ; 90° = fil horizontal |
| `dtheta0` | `0` | vitesse angulaire initiale (rad/s) |
| `tFinal` | `20` | durée simulée (s) |
| `dt` | `0.01` | pas des instants de sortie (s), sans effet sur la précision |
| `tol` | `1e-10` | tolérances d'`ode45` (`[]` = réglages par défaut de MATLAB) |
| `animer` | `true` | lance l'animation après les graphiques |
| `fichierGif` | `''` | par exemple `'images/animation.gif'` pour enregistrer l'animation |

**À essayer**

| Réglage | Ce qu'on observe |
|---|---|
| `mu = 3` | cas intégrable : jamais de chaos |
| `mu = 6`, `theta0 = 170*pi/180` | mouvement chaotique |
| `mu = 0.8` | μ < 1 : m tombe sans fin |
| `mu = 4.5`, `theta0 = 120*pi/180`, `tFinal = 60` | m touche la poulie à t ≈ 36 s, le calcul s'arrête avec un avertissement |
| `tol = []` avec un cas chaotique | trajectoire fausse, énergie qui dérive : l'intérêt des tolérances serrées |

## 8. Fichiers et régénération des images

| Fichier | Rôle |
|---|---|
| `MachineAtwoodOscillante.m` | script principal : paramètres, calcul, figure, animation |
| `simulerAtwood.m` | calcul : équations, tolérances, arrêt à la poulie, énergie |
| `animerAtwood.m` | animation à l'écran et export GIF |
| `images/` | figures et animation de ce README |
| `generation/genererFiguresReadme.m` | régénère toutes les images de `images/` (1 à 2 min) |
| `original/` | code d'origine (`AtwoodsMachine.m`, `function1.m`, `MATLAB_calcul_numerique.pdf`), conservé pour comparaison |
| `CORRECTIONS.md` | audit du code d'origine et justification de chaque correction |
| `LICENSE` | licence MIT |

Pour régénérer les images après avoir changé des paramètres, depuis la racine du projet :

```matlab
run generation/genererFiguresReadme.m
```

Le script se place lui-même à la racine du projet. On peut donc aussi le lancer depuis un autre dossier, avec son chemin complet.

> **Encodage.** Les fichiers `.m` sont stockés en UTF-8 dans le dépôt, ce qui permet de lire les accents sur GitHub. Au clonage, git les écrit en Windows-1252 sur le disque (règle `working-tree-encoding` du fichier `.gitattributes`), car c'est l'encodage que MATLAB R2017a attend sous Windows. Dans VS Code, rouvrez-les avec *Reopen with Encoding → Western (Windows 1252)* si les accents apparaissent mal.

## 9. Limites du modèle

- **Poulie ponctuelle** : en réalité, le fil s'enroule sur une poulie de rayon non nul, ce qui ajoute un terme aux équations.
- **Poulie sans masse ni frottement** : une poulie réelle a une inertie qui s'ajoute à $(M+m)$ et dissipe de l'énergie.
- **Fil toujours tendu** : le modèle suppose une tension positive. Lors de mouvements violents, le fil réel pourrait se détendre, ce que les équations ne détectent pas.
- **Pas de collision** : rien n'empêche numériquement M de traverser la poulie ou m de passer au-dessus, sauf l'arrêt à r < 1 mm.
- **Mouvement plan** : m oscille dans un seul plan vertical.

## 10. Références

- N. B. Tufillaro, T. A. Abbott, D. J. Griffiths, « Swinging Atwood's Machine », *American Journal of Physics* **52**, 895 (1984). L'article fondateur, qui étudie les trajectoires et le cas intégrable μ = 3.
- Documentation MATLAB : [`ode45`](https://www.mathworks.com/help/matlab/ref/ode45.html), [`odeset`](https://www.mathworks.com/help/matlab/ref/odeset.html) (tolérances, fonctions événements).

## Licence

Code et documentation sous licence [MIT](LICENSE).
