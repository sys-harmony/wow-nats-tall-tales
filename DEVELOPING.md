# Développer Nat's Tall Tales

Ce fichier, `tools/` et `tests/` servent au développement : ils ne partent pas dans le zip des joueurs (voir `.gitattributes` et `.pkgmeta`).

## Les fichiers

| Fichier | Rôle |
|---|---|
| `Feats.lua` | La liste des histoires et des catégories : données seulement |
| `Locales/*.lua` | Les textes, une langue par fichier. `enUS.lua` sert de secours à toutes les autres |
| `Core.lua` | Sauvegardes et migrations, suivi des événements du jeu, partage du score, infobulle, commandes `/nat` |
| `Alerts.lua`, `Alerts.xml` | Les bandeaux (celui des hauts faits avec 1 à 3 étoiles, le légendaire pour les Légendes), leurs sons et le défilé : les histoires obtenues ensemble passent en file, en crescendo, les Légendes à la fin |
| `Nat.lua`, `Nat.xml` | Nat qui parle : son portrait et sa réplique, copie de la tête qui parle du jeu, inscrite dans la chaîne des alertes pour que les bandeaux s'empilent au-dessus de lui. `Nat.lua` se charge avant `Nat.xml` |
| `Journal.lua`, `Journal.xml` | La fenêtre du journal |
| `Options.lua` | Panneau d'options, bouton du menu des addons, raccourci clavier |
| `Minimap.lua` | Le bouton de la minicarte |
| `CHANGELOG.md` | Ce qui change, version par version, pour les joueurs |
| `curseforge/` | Le kit de la page CurseForge : fiche de publication, description (anglais puis français), changelog d'envoi, logo, images et le script qui les fabrique |

## Ajouter une histoire

### 1. La définir dans `Feats.lua`

Une ligne, dans la catégorie voulue. Trois façons de l'obtenir :

```lua
-- Un compteur atteint un seuil (le plus courant)
{ id = "FISH500", cat = "WATER", points = 20, icon = I.."INV_Fishingpole_02", stat = "fish", goal = 500 },

-- Une condition testée régulièrement (niveau, or, nombre d'histoires...)
{ id = "LVL40", cat = "LEVEL", points = 15, icon = I.."INV_Misc_Fish_02", check = level(40) },

-- Un événement précis, déclenché depuis Core.lua avec Trigger("MON_ID")
{ id = "MON_ID", cat = "SILLY", points = 10, icon = I.."INV_Misc_QuestionMark", event = true },
```

Options facultatives :

- `secret = true` : affichée « ??? » dans le journal jusqu'à ce qu'on l'obtienne.
- `serious = true` : joue la fanfare des hauts faits au lieu du plouf de pêche (paliers de niveau, gros compteurs).
- `legendary = true` : bandeau et son légendaires. Réservé aux histoires les plus rares (aujourd'hui les deux Légendes).

Toutes les autres prennent le bandeau des hauts faits, avec 1 étoile jusqu'à 5 points, 2 jusqu'à 15, 3 au-delà. Quand plusieurs histoires arrivent ensemble, elles défilent de la plus petite à la plus grosse, les Légendes en dernier. Nat lit chaque histoire : le défilé suit son rythme, un bandeau à la fois, retenu à l'écran tant qu'il parle (sans Nat, en combat ou après un clic droit, les bandeaux passent deux par deux).

Règles :

- **L'identifiant ne change jamais une fois publié** : c'est la clé des sauvegardes des joueurs.
- Supprimer une histoire ne casse rien, l'addon ignore les anciennes entrées.
- Les icônes sont celles du jeu (`Interface\Icons\...`). Une icône absente s'affiche en carré vert : vérifie-la avec `/nat test` ou dans le journal.

### 2. Écrire ses textes

Une ligne dans chaque fichier de `Locales/` : nom, condition, phrase de Nat.

```lua
T.FISH500 = { "Grosse pêche", "Faire 500 prises en pêchant.", "Cinq cents. Laisses-en un peu pour moi." }
```

L'anglais (`enUS.lua`) est obligatoire. Une langue qui n'a pas encore sa ligne affiche l'anglais, sans erreur.

Nat peut avoir plusieurs répliques pour une même histoire : ajoute les suivantes dans le bloc `ns.AddLines(T, { ... })` en bas du fichier de langue (`FISH500 = "Encore ? Il n'en restera plus pour personne.",`). Une réplique est tirée au sort quand l'histoire est obtenue, puis gardée (`cdb.lines`) : le bandeau, Nat, le journal et le chat racontent tous la même version. `tools/check.py` signale les histoires qui n'ont qu'une réplique.

### 3. Si le compteur n'existe pas encore : `Core.lua`

Les compteurs existants : `jumps`, `deaths`, `fallDeaths`, `drownDeaths`, `camps`, `afkCitySeconds`, `dances`, `chickens`, `quests`, `zones`, `fish`, `hearths`, `ghostRuns`, `spiritRes`, `needs`, `duelLosses`, `mails`, `buybacks`, `barbers`, `binds`, `abandons`, `taxis`, `hugs`, `books`, `snacks`, `mapOpens`, et ceux des messages d'erreur rouges : `wrongWay`, `outOfRange`, `bagsFull`, `noMana`.

Un message d'erreur rouge du jeu se compte sans code : ajoute le nom de la chaîne du jeu (`ERR_...` ou `SPELL_FAILED_...`) à `ERROR_STRINGS` en haut de `Core.lua`. La même erreur compte au plus une fois par seconde.

Un nouveau compteur va aussi dans la page Statistiques du journal : ajoute-le à `STAT_GROUPS` (`Journal.lua`) et écris son libellé `L.STAT_MON_COMPTEUR` dans chaque langue (le nom du compteur en majuscules, un `_` avant chaque majuscule).

Pour un nouveau compteur, écoute l'événement du jeu et appelle `Inc("monCompteur")` :

```lua
-- dans la liste des événements de PLAYER_LOGIN : "MON_EVENEMENT",
function handlers.MON_EVENEMENT() Inc("monCompteur") end
```

Pour une histoire `event = true`, appelle `Trigger("MON_ID")` au bon moment. Les deux s'occupent du reste : bandeau, son, réplique de Nat, annonce, score partagé, journal, Légendes.

Avant d'utiliser une fonction ou un événement du jeu, vérifie qu'il existe dans Forever : la documentation générée de l'API est dans la copie publique du code d'interface du client, branche `forever` du dépôt GitHub `Gethe/wow-ui-source` (dossier `Interface/AddOns/Blizzard_APIDocumentationGenerated`). Rien de ce qui se passe en combat ne doit servir à calculer : les règles de Forever l'interdisent. Le journal de combat (`COMBAT_LOG_EVENT_UNFILTERED`) est réservé au jeu : on s'en passe. Certaines valeurs (vie, GUID, etc.) peuvent être « secrètes » : teste-les avec `isSecret` avant de les comparer.

### 4. Ajouter une catégorie (facultatif)

Ajoute son identifiant dans `ns.Categories` (`Feats.lua`), à la place voulue, et une ligne `L.CAT_MONID = "..."` dans chaque langue. Le journal crée le bouton tout seul.

## Vérifier

```sh
python3 tools/check.py          # définitions et traductions
cd tests && npm install         # une seule fois (installe fengari, une machine Lua)
node tests/run.js               # test simulé dans les 8 langues
node tests/run.js frFR          # une langue, avec le détail
```

`tools/check.py` s'arrête sur une vraie erreur (catégorie inconnue, texte anglais manquant, `%d` perdu dans une traduction, histoire `event` jamais déclenchée...) et signale les traductions qui manquent encore.

Le test simulé charge l'addon comme le jeu (à partir du `.toc`), part de sauvegardes de la 0.3.0, déclenche les événements et vérifie chaque suivi, les bandeaux et leurs étoiles, les sons, Nat qui parle, le journal, les options et le bouton de la minicarte. Il vérifie aussi que **chaque** histoire, ancienne ou nouvelle, a son texte, son bandeau et sa carte de journal. Il ne remplace pas un essai en jeu : l'affichage réel, les sons, le modèle 3D de Nat et les icônes se vérifient avec `/nat test` et `/nat`.

## Sauvegardes et migrations

Les données sont dans `NatsTallTalesDB` (compte) et `NatsTallTalesCharDB` (personnage), chacune avec un numéro `schema`. Pour changer leur format, augmente `SCHEMA` dans `Core.lua` et ajoute une migration numérotée dans `ACCOUNT_MIGRATIONS` ou `CHAR_MIGRATIONS`. Ne modifie jamais une migration déjà publiée : ajoutes-en une nouvelle.

Une nouvelle option se déclare dans `ACCOUNT_DEFAULTS` (`Core.lua`) et dans la liste `OPTIONS` (`Options.lua`), avec ses textes dans chaque langue.

## Publier une version

1. Change `## Version:` dans `NatsTallTales.toc`.
2. Ajoute la version en haut de `CHANGELOG.md`, dans le même style : ce que le joueur voit, puis une ligne « Unchanged: ».
3. Commite, puis `sh tools/build.sh` : vérifications, tests, puis `NatsTallTales-<version>.zip` à côté du dossier de l'addon.
4. Tague la version (`git tag v0.5.0`).

Pour CurseForge et Wago, le BigWigs packager lit `.pkgmeta` et publie la même chose automatiquement depuis GitHub à chaque tag.
