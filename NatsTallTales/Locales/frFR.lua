-- Nat's Tall Tales - Locales: Français
local ADDON, ns = ...
if GetLocale() ~= "frFR" then return end
local L, T = ns.L, ns.TEXT

L.ADDON_NAME        = "Les histoires de pêcheur de Nat"
L.TOAST_HEADER      = "Nat raconte..."
L.NAT_NAME          = "Nat Pagle"
L.NAT_HINT_SKIP     = "Clic : passer"
L.NAT_HINT_QUIET    = "Clic droit : Nat se tait pour les histoires restantes"
L.ANNOUNCE          = "[Nat raconte] %s : %s"
L.TOOLTIP_LINE      = "Histoires de Nat : %d pts - %d morts"
L.TOOLTIP_LINE_ONE  = "Histoires de Nat : %d pts - %d mort"
L.QUOTE             = "Nat : « %s »"
L.POINTS            = "%d points"
L.PROGRESS          = "%s / %s"
L.DATE_FORMAT       = "%d/%m/%Y"
L.FIRST_RUN         = "%d histoires déjà obtenues, %d points. Ton journal : /nat"

L.JOURNAL_SUMMARY   = "Résumé"
L.JOURNAL_RECENT    = "Dernières histoires"
L.JOURNAL_NOTHING   = "Aucune histoire pour l'instant. Va faire une bêtise."
L.JOURNAL_NO_MATCH  = "Aucune histoire ne correspond à ta recherche."
L.JOURNAL_COUNT     = "Histoires : %d / %d"
L.SECRET_NAME       = "???"
L.SECRET_DESC       = "Nat ne raconte pas celle-là. Pas encore."

L.CAT_LEVEL   = "Le parcours du pêcheur"
L.CAT_GOLD    = "La boîte à appâts"
L.CAT_TRAVEL  = "Eaux inconnues"
L.CAT_CHORES  = "Petits boulots"
L.CAT_WATER   = "Au bord de l'eau"
L.CAT_SPLASH  = "Les grands plongeons"
L.CAT_SURFACE = "Retour à la surface"
L.CAT_SOCIAL  = "Compagnons de pêche"
L.CAT_SILLY   = "Bêtises"
L.CAT_FLOW    = "Au fil de l'eau"
L.CAT_LEGEND  = "Légende"

L.OPT_HEADER_SHARE   = "Partage"
L.OPT_HEADER_DISPLAY = "Affichage et son"
L.OPT_GROUP          = "Annonces en groupe"
L.OPT_GROUP_TT       = "Prévenir ton groupe ou ton raid quand tu obtiens une histoire. Une annonce toutes les 30 secondes au maximum."
L.OPT_GUILD          = "Annonces en guilde"
L.OPT_GUILD_TT       = "Prévenir ta guilde quand tu obtiens une histoire. Une annonce toutes les 30 secondes au maximum."
L.OPT_SHARE          = "Partager mon score"
L.OPT_SHARE_TT       = "Les autres joueurs qui ont l'addon voient tes points et tes morts dans ton infobulle."
L.OPT_TOOLTIP        = "Ligne d'infobulle"
L.OPT_TOOLTIP_TT     = "Afficher les points et les morts des joueurs qui ont l'addon dans leur infobulle."
L.OPT_SOUND          = "Sons"
L.OPT_SOUND_TT       = "Jouer un son quand une histoire apparaît : le moulinet de pêche pour la plupart, la fanfare des hauts faits pour les plus grosses."
L.OPT_NATSPEAKS      = "Nat parle"
L.OPT_NATSPEAKS_TT   = "Nat apparaît avec son portrait et lit chaque histoire, une par une, pendant que son bandeau l'attend. Il attend la fin d'un combat. Clic pour passer, clic droit pour le faire taire jusqu'à la fin des histoires en cours. Désactivé : ses répliques restent dans la discussion."
L.OPT_LEGACY         = "Nat commente tes défis Legacy"
L.OPT_LEGACY_TT      = "Quand tu réussis un défi Legacy, Nat te glisse un mot : dans son portrait avec « Nat parle », sinon dans ton chat. Toi seul le vois."
L.OPT_MINIMAP        = "Bouton de la minicarte"
L.OPT_MINIMAP_TT     = "Afficher le bouton poisson sur la minicarte. Clic gauche : le journal, clic droit : les options. Fais-le glisser pour le déplacer."
L.MINIMAP_SHOWN      = "Bouton de la minicarte affiché."
L.MINIMAP_HIDDEN     = "Bouton de la minicarte masqué. /nat minimap le fait revenir."
L.OPT_OPEN           = "Ouvrir"
L.OPT_OPEN_JOURNAL   = "Journal des histoires"
L.COMPARTMENT_LEFT   = "Clic gauche : ouvrir le journal"
L.COMPARTMENT_RIGHT  = "Clic droit : options"

L.HELP = {
    "/nat - ouvrir le journal des histoires",
    "/nat options - ouvrir les options",
    "/nat minimap - afficher ou masquer le bouton de la minicarte",
    "/nat debug - afficher tous les compteurs et les histoires les plus proches",
}

L.LEGACY_QUIPS = {
    "Un défi Legacy ! À la taverne, je dirai que c'était deux fois plus dur.",
    "Bien joué. Maintenant, pose ça et viens pêcher.",
    "Encore un vrai. Je vais manquer d'exagérations.",
    "Un défi Legacy. Tes petits-enfants en entendront parler. Par moi, en mieux.",
}

T.LVL10         = { "Petit gardon", "Atteindre le niveau 10.", "Un petit gardon. On le relâche ?" }
T.LVL30         = { "Belle prise", "Atteindre le niveau 30.", "Pas mal. À la taverne, je dirai qu'il était plus gros." }
T.LVL60         = { "Le monstre du lac", "Atteindre le niveau 60.", "Niveau 60. À la taverne, je dirai 80." }
T.LVL10_NODEATH = { "Prudent, trop prudent", "Atteindre le niveau 10 sans mourir.", "Personne n'est aussi prudent. Tu triches aux cartes aussi ?" }
T.LVL20_DEATH20 = { "Expérience de mort répétée", "Atteindre le niveau 20 avec au moins 20 morts.", "Vingt morts, vingt niveaux. C'est équitable." }
T.LEGACY1       = { "Un vrai truc, pour une fois", "Réussir un défi Legacy.", "Un vrai défi Legacy ? Ça alors. Tu en as ferré un gros." }

T.GOLD10     = { "L'argent des appâts", "Posséder 10 pièces d'or.", "Dix pièces d'or. De quoi s'offrir un beau ver." }
T.GOLD100    = { "Magnat de l'appât", "Posséder 100 pièces d'or.", "Cent pièces d'or ! Tu m'offres une canne neuve ?" }
T.BROKE      = { "Fauché comme les blés", "Être niveau 20 ou plus avec moins d'1 pièce d'argent.", "Même mes vers de terre ont plus d'économies." }
T.SALTY_BILL = { "Facture salée", "Payer plus de 10 pièces d'or de réparation d'un coup.", "À ce prix-là, je me serais acheté une barque." }
T.BUYBACK10  = { "Remords d'acheteur", "Racheter 10 objets que tu venais de vendre.", "Relâcher le poisson, puis plonger pour le rattraper." }

T.ZONES10   = { "Eaux inconnues", "Visiter 10 zones différentes.", "Tout ce chemin... Moi, je n'ai pas quitté mon ponton." }
T.ZONES25   = { "Le tour du lac", "Visiter 25 zones différentes.", "Tu as tout vu, et pas un seul bon coin de pêche ?" }
T.CAMP10    = { "Campeur confirmé", "T'asseoir à 10 feux de camp différents.", "Tu sens la fumée. Les poissons adorent." }
T.CAMP100   = { "Pyromane certifié", "T'asseoir à 100 feux de camp différents.", "Les quêtes ? Tu viens pour les guimauves." }
T.TOURIST25 = { "Touriste", "Prendre 25 vols.", "Vingt-cinq vols, et pas un poisson pêché de là-haut." }

T.QUEST50   = { "Homme à tout faire", "Rendre 50 quêtes.", "Cinquante corvées pour des inconnus. Moi, je serais allé pêcher." }
T.QUEST250  = { "Coursier d'Azeroth", "Rendre 250 quêtes.", "Encore dix foies de sanglier ? On se moque de toi." }
T.QUEST1000 = { "Esclave du point d'exclamation", "Rendre 1 000 quêtes.", "Un point jaune, et tu cours. Comme une truite vers la mouche." }
T.ABANDON10 = { "Parti pêcher", "Abandonner 10 quêtes.", "Planter les corvées pour aller pêcher. Enfin la sagesse." }
T.FULL_LOG  = { "Panier plein", "Avoir un journal de quêtes plein.", "Ton panier déborde. Tu as pensé à en finir quelques-unes ?" }
T.HEARTH50  = { "Pantouflard", "Utiliser ta pierre de foyer 50 fois.", "Toujours à rentrer à la maison. Comme les saumons." }
T.BINDER10  = { "L'indécis", "Changer 10 fois le lieu de ta pierre de foyer.", "Un bon pêcheur choisit son coin et n'en bouge plus." }

T.FISH1    = { "Première touche", "Attraper quelque chose en pêchant.", "Enfin quelqu'un qui a du goût." }
T.FISH100  = { "Ça mord !", "Faire 100 prises en pêchant.", "Cent ! Je te laisserai peut-être approcher de mon coin." }
T.FISH1000 = { "Apprenti de Nat", "Faire 1 000 prises en pêchant.", "Tu as gagné le droit de mentir sur la taille des poissons." }
T.DROWN1   = { "Boire la tasse", "Mourir noyé.", "Se noyer. Ça la fiche mal, pour un pêcheur." }

T.DEATH1      = { "Première fois", "Mourir.", "Ça arrive aux meilleurs. Et à toi." }
T.DEATH25     = { "Habitué du Gardien des esprits", "Mourir 25 fois.", "Il connaît ta commande par cœur." }
T.DEATH100    = { "Carte de fidélité du cimetière", "Mourir 100 fois.", "La 101e résurrection est offerte." }
T.FALL1       = { "Test de gravité", "Mourir d'une chute.", "Résultat : la gravité fonctionne." }
T.FALL10      = { "Leçon non retenue", "Mourir de chute 10 fois.", "La prochaine fois, vise l'eau." }
T.DING_DONG   = { "Ding, dong", "Mourir moins d'une minute après avoir pris un niveau.", "Ding ! Puis dong. La fête a été courte." }
T.SAME_PLAYER   = { "Même joueur lance encore I", "Mourir 2 fois en moins de 5 minutes.", "Même coin, même appât, même résultat." }
T.SAME_PLAYER_2 = { "Même joueur lance encore II", "Mourir 3 fois en moins de 10 minutes.", "À ce rythme, tu vas user ta canne avant ta patience." }
T.ALL_RED     = { "Tout en rouge", "Mourir avec tout ton équipement cassé.", "Tout est rouge, même ta figure. Va voir un forgeron." }

T.GHOST_RUN50       = { "Marathon du fantôme", "Récupérer ton cadavre 50 fois.", "Tu connais le chemin par cœur. Ce n'est pas un compliment." }
T.SPIRIT_HEALER     = { "Ça va laisser des traces", "Te faire ressusciter par le Gardien des esprits.", "Le mal de résurrection. Comme une gueule de bois, sans la soirée." }
T.SAVED_BY_STRANGER = { "Sauvé par un inconnu", "Accepter la résurrection d'un joueur hors de ton groupe.", "Quelqu'un s'est arrêté pour toi. Offre-lui un poisson." }

T.ROLL_1      = { "Pas de chance", "Faire 1 sur un /roll de 1 à 100.", "Un. Même les poissons ont ri." }
T.ROLL_100    = { "Main d'or", "Faire 100 sur un /roll de 1 à 100.", "Cent ! Vite, lance ta ligne avant que ça passe." }
T.HUGS50      = { "Câlins gratuits", "Faire un câlin à 50 joueurs différents.", "Cinquante câlins. Les poissons, eux, ne rendent jamais les câlins." }
T.NEED50      = { "Le cupide", "Choisir « Besoin » 50 fois sur des jets de butin.", "Besoin ? Tu as surtout besoin de savoir-vivre." }
T.DUEL_LOSS10 = { "Duelliste du dimanche", "Perdre 10 duels.", "Dix duels perdus. Reste à la pêche, les truites ne ripostent pas." }
T.MAIL50      = { "Facteur", "Envoyer 50 courriers.", "Cinquante lettres. Personne ne m'écrit jamais, à moi." }
T.FOLLOWER    = { "Le suiveur", "Suivre automatiquement quelqu'un 5 minutes d'affilée.", "Cinq minutes collé à quelqu'un. Comme un caneton." }

T.JUMP100   = { "Lapin de garenne", "Sauter 100 fois.", "Hop, hop, hop. Les grenouilles réclament leurs droits d'auteur." }
T.JUMP1000  = { "Ressorts dans les bottes", "Sauter 1 000 fois.", "Marcher, c'est pour les autres, hein ?" }
T.JUMP5000  = { "Gravité facultative", "Sauter 5 000 fois.", "Même les grenouilles s'inquiètent." }
T.DANCE100  = { "La fièvre du samedi soir", "Danser 100 fois.", "Le barde a demandé une pause." }
T.CHICKEN10 = { "Poule mouillée", "Faire /poulet 10 fois.", "Cot cot. Très mature." }
T.NAKED     = { "Tenue d'Adam", "Retirer toutes tes pièces d'équipement.", "Rhabille-toi. Tu fais fuir les poissons." }
T.BARBER5   = { "Coquet", "Aller 5 fois chez le coiffeur.", "Nouvelle coupe, même chance de pêcheur." }
T.IMPATIENT = { "Pas le temps pour les histoires", "Passer une cinématique.", "Sauter une histoire ? Tu ne tiendrais pas une heure sur mon ponton." }

T.AFKCITY     = { "Statue vivante", "Passer 1 heure absent dans une zone de repos.", "Enfin quelqu'un qui a compris la pêche." }
T.NIGHT_OWL   = { "Nuit blanche", "Jouer entre 3 h et 5 h du matin.", "La meilleure heure pour pêcher. La pire pour dormir." }
T.MARATHON    = { "Le marathon", "Jouer 6 heures d'affilée.", "Six heures. Même moi, je fais une sieste de temps en temps." }
T.WELL_RESTED = { "Bien reposé", "Te connecter avec au moins un niveau entier d'expérience de repos.", "Reposé comme une carpe un dimanche." }

T.LEGEND20 = { "Légende du ponton", "Obtenir 20 histoires.", "On parlera de toi à la taverne. En mal, surtout." }
T.LEGEND40 = { "Le chouchou de Nat", "Obtenir 40 histoires.", "Bon, gamin. Tu peux partager mon coin de pêche." }

-- 0.5.0 ----------------------------------------------------------------
L.CAT_OOPS              = "Lignes emmêlées"
L.JOURNAL_STATS         = "Statistiques"
L.STAT_MINUTES          = "%d min"
L.OPT_GUILDNEWS         = "Nouvelles de la guilde"
L.OPT_GUILDNEWS_TT      = "Afficher dans ton chat, dans ta langue, quand un membre de ta guilde qui a l'addon obtient une histoire. Les tiennes leur parviennent aussi, sauf si « Partager mon score » est désactivé ou si les annonces en guilde les préviennent déjà."
L.OPT_REMARKS           = "Les apartés de Nat"
L.OPT_REMARKS_TT        = "De temps en temps, Nat te glisse un mot : quand tu meurs encore et encore, que tu retombes ou te noies une fois de plus, ou pendant que tu pêches. Un mot toutes les quelques minutes au plus, dans son portrait avec « Nat parle », sinon dans ton chat."
L.GUILD_NEWS_ONE        = "%s a une nouvelle histoire : %s"
L.GUILD_NEWS_MANY       = "%s a %d nouvelles histoires : %s"
L.DEBUG_HEADER          = "Version %s, données v%d, %d/%d histoires, %d points"
L.DEBUG_STATS           = "Compteurs :"
L.DEBUG_NONE            = "aucun pour l'instant"
L.DEBUG_NEXT            = "Histoires les plus proches :"
L.STAT_DEATHS           = "Morts"
L.STAT_FALL_DEATHS      = "Morts de chute"
L.STAT_DROWN_DEATHS     = "Noyades"
L.STAT_GHOST_RUNS       = "Courses du fantôme"
L.STAT_SPIRIT_RES       = "Résurrections par le Gardien des esprits"
L.STAT_FISH             = "Prises"
L.STAT_ZONES            = "Zones visitées"
L.STAT_CAMPS            = "Feux de camp"
L.STAT_TAXIS            = "Vols"
L.STAT_BOOKS            = "Livres lus"
L.STAT_QUESTS           = "Quêtes rendues"
L.STAT_ABANDONS         = "Quêtes abandonnées"
L.STAT_HEARTHS          = "Pierres de foyer utilisées"
L.STAT_BINDS            = "Changements de foyer"
L.STAT_BUYBACKS         = "Objets rachetés"
L.STAT_HUGS             = "Joueurs câlinés"
L.STAT_NEEDS            = "Jets « Besoin »"
L.STAT_DUEL_LOSSES      = "Duels perdus"
L.STAT_MAILS            = "Courriers envoyés"
L.STAT_JUMPS            = "Sauts"
L.STAT_DANCES           = "Danses"
L.STAT_CHICKENS         = "Poulets"
L.STAT_BARBERS          = "Passages chez le coiffeur"
L.STAT_SNACKS           = "Repas sans faim"
L.STAT_WRONG_WAY        = "Mauvais sens"
L.STAT_OUT_OF_RANGE     = "Hors de portée"
L.STAT_BAGS_FULL        = "Sacs pleins"
L.STAT_NO_MANA          = "Pas assez de mana"
L.STAT_MAP_OPENS        = "Carte du monde ouverte"
L.STAT_AFK_CITY_SECONDS = "Absent en zone de repos"

-- Nat's asides (Core.lua picks one at random, now and then).
L.REMARKS = {
    DEATH = {
        "Encore ? Tu le fais exprès.",
        "Encore mort. Le cimetière devrait te faire payer un loyer.",
        "Ça avait l'air douloureux. D'ici, ça avait surtout l'air drôle.",
        "Retour chez le Gardien des esprits. Salue-le de ma part.",
    },
    DEATH_AGAIN = {
        "Trois fois en dix minutes. Tu as essayé un autre coin ?",
        "Même erreur, même résultat. Comme lancer sa ligne dans une flaque.",
        "Je te dirais bien de faire attention, mais ce serait moins drôle.",
    },
    FALL = {
        "Toujours en train de tester la gravité ? Elle marche toujours.",
        "Encore une chute. Le sol te remercie de ta visite.",
        "Vise l'eau, la prochaine fois. Je te le répète.",
    },
    DROWN = {
        "Encore noyé. Tu veux des cours de natation ?",
        "L'air, c'est au-dessus de l'eau. Je dis ça comme ça.",
        "Les poissons commencent à se moquer de toi.",
    },
    FISH = {
        "Patience. Le gros réfléchit encore.",
        "Tiens ta canne plus bas. Non, plus bas. Parfait. Maintenant, attends.",
        "Il est petit, celui-là. Je dirai qu'il était énorme.",
        "Le secret, c'est d'en avoir moins envie que le poisson.",
        "Tu as entendu ce plouf ? C'était celui qui s'est échappé.",
        "Bon coin. Pas aussi bon que le mien, évidemment.",
    },
}

T.TOURIST100      = { "Grand voyageur", "Prendre 100 vols.", "Cent vols. Les maîtres de vol connaissent ton nom." }
T.BOOKS25         = { "Rat de bibliothèque", "Lire 25 livres, plaques ou lettres différents.", "Vingt-cinq livres, et pas un sur la pêche qui vaille un sou." }
T.FISH_CAPITAL    = { "Pêcheur des villes", "Attraper quelque chose en pêchant dans une capitale.", "Les poissons des villes. Gras, mais méfiants." }
T.FATIGUE         = { "Nat a dit que c'était par là", "Nager au large jusqu'à la fatigue.", "J'ai dit que les gros étaient au large. Pas qu'il fallait y aller à la nage." }
T.VISIT_NAT       = { "Enfin un public", "Rencontrer Nat Pagle en personne.", "Tu as fait tout ce chemin ? Assieds-toi, que je te raconte celui qui s'est échappé." }
T.SOFT_LANDING    = { "Atterrissage en douceur", "Survivre à une chute avec moins de 5 % de ta vie.", "La gravité t'a raté. De peu." }
T.HOT_FEET        = { "Bain de pieds", "Prendre des dégâts de feu dans la lave ou un feu, hors combat.", "Un bain de pieds. Dans la lave. Audacieux." }
T.GREY_KILLER     = { "L'humiliation", "Mourir face à un monstre de niveau gris pour toi.", "Celui-là ne faisait même pas d'effort." }
T.HOGGER          = { "Lardeur te salue", "Te faire tuer par Lardeur.", "Lardeur. Tout le monde a une histoire avec Lardeur. La tienne est courte." }
T.AFK_DEATH       = { "Mort au champ de sieste", "Mourir en étant absent.", "Paisible. Comme une sieste qui ne finit jamais." }
T.QUICK_REDEATH   = { "Retour express", "Remourir moins de 10 secondes après être revenu à la vie.", "Déjà de retour ? Tu as oublié quelque chose ?" }
T.CHARM_NPC       = { "Opération séduction", "Faire /bisou ou /danse devant un personnage non joueur.", "Il n'a même pas cillé. Ils ne cillent jamais." }
T.SNACK50         = { "Le petit creux", "Manger 50 fois en ayant toute ta vie.", "Pas faim, pas blessé, et tu manges quand même. Un vrai pêcheur." }
T.WRONG_WAY100    = { "Dans le mauvais sens", "Te faire dire 100 fois que tu regardes dans le mauvais sens.", "Moi aussi, j'ai lancé du mauvais côté de la barque. Une fois. J'ai pêché mon chapeau." }
T.OUT_OF_RANGE500 = { "Juste hors de portée", "Te faire dire 500 fois que ta cible est hors de portée.", "Lance plus près. Ou achète une canne plus longue." }
T.BAGS_FULL100    = { "La pie voleuse", "Te faire dire 100 fois que ton sac est plein.", "Vends les cailloux. Je sais que tu as gardé les cailloux." }
T.NO_MANA250      = { "Panne sèche", "Te faire dire 250 fois que tu n'as pas assez de mana.", "Bois un coup. De l'eau, de préférence. Du lac, idéalement." }
T.MAP500          = { "Toujours perdu", "Ouvrir la carte du monde 500 fois.", "Cinq cents coups d'œil à la carte. Moi, je suis la rivière." }
T.LEGEND60        = { "Seigneur du lac", "Obtenir 60 histoires.", "Soixante histoires. Bon. Tu auras ma canne quand je ne serai plus là. Pas avant." }

ns.AddLines(T, {
    LVL10 = "Niveau dix. Mon appât a plus d'expérience que toi.",
    LVL30 = "Trente. Tu commences à ressembler à une belle prise.",
    LVL60 = "Soixante. Plus rien à apprendre. Sauf la pêche.",
    LVL10_NODEATH = "Pas une seule mort. Le Gardien des esprits se sent délaissé.",
    LVL20_DEATH20 = "Une mort par niveau. Très organisé.",
    LEGACY1 = "Un vrai exploit. Laisse-moi le temps de trouver quoi exagérer.",
    GOLD10 = "Dix pièces d'or. Ne dépense pas tout dans le même leurre.",
    GOLD100 = "Cent pièces d'or. Les gobelins les sentent déjà.",
    BROKE = "Pas un sou. Au moins, personne ne te volera.",
    SALTY_BILL = "Ton armure mange mieux que moi.",
    BUYBACK10 = "Vendu, regretté, racheté. Le marchand t'adore.",
    ZONES10 = "Dix zones. Et combien de pontons ? Aucun, je parie.",
    ZONES25 = "Tes bottes en ont vu plus que ma barque.",
    CAMP10 = "Dix feux de camp. Tu as au moins apporté le poisson ?",
    CAMP100 = "Cent feux. Les gardes forestiers ont un dossier sur toi.",
    TOURIST25 = "Vingt-cinq vols. Et c'est l'oiseau qui a tout fait.",
    TOURIST100 = "De là-haut, tu voyais tous les poissons. Tu as regardé ? Non.",
    BOOKS25 = "Les rats de bibliothèque font de mauvais appâts. Trop secs.",
    QUEST50 = "Cinquante quêtes. Pas une seule qui disait « va pêcher ».",
    QUEST250 = "Deux cent cinquante services rendus. Ils disent merci, au moins ?",
    QUEST1000 = "Mille quêtes. Azeroth te doit des vacances. Viens les prendre sur mon ponton.",
    ABANDON10 = "J'aime les gens qui savent ce qui compte.",
    FULL_LOG = "Quarante promesses à la fois. Audacieux.",
    HEARTH50 = "Cinquante retours à la maison. Ton aubergiste commence à s'inquiéter.",
    BINDER10 = "Les poissons ne déménagent pas, eux. Pourquoi toi ?",
    FISH1 = "Première prise. Encadre-la. Ou mange-la.",
    FISH100 = "Cent poissons. Là, tu frimes.",
    FISH1000 = "Mille. Bon. Tu peux m'appeler Nat.",
    DROWN1 = "L'eau, ça reste dehors. Note-le.",
    FISH_CAPITAL = "Ne le mange pas. Tu ne sais pas d'où il sort.",
    FATIGUE = "Fais demi-tour. La côte, c'est la partie qui n'est pas mouillée.",
    VISIT_NAT = "Attention à la boue. Et à mon coin.",
    DEATH1 = "Première mort. La course du retour, ça forge le caractère.",
    DEATH25 = "Tu tutoies l'ange, maintenant.",
    DEATH100 = "Cent morts. Le cimetière, c'est chez toi.",
    FALL1 = "Le sol a gagné. Il gagne souvent.",
    FALL10 = "La gravité commence à le prendre personnellement.",
    DING_DONG = "Un niveau et une tombe en une minute. Efficace.",
    SAME_PLAYER = "Deux fois en cinq minutes. Le monstre veut un autographe.",
    SAME_PLAYER_2 = "Ce n'est plus de la malchance, c'est un loisir.",
    ALL_RED = "Tout est cassé, ta fierté comprise.",
    SOFT_LANDING = "Tu rebondis mieux que mon bouchon.",
    HOT_FEET = "Il n'y a pas de poisson là-dedans. J'ai vérifié. Une fois.",
    GREY_KILLER = "À la taverne, on dira que c'était un élite.",
    HOGGER = "La prochaine fois, viens avec des amis. Ou un plus gros bâton.",
    AFK_DEATH = "La prochaine fois, fais la sieste en pêchant. C'est plus sûr.",
    GHOST_RUN50 = "Tu pourrais le faire les yeux fermés. Ne le fais pas.",
    SPIRIT_HEALER = "Dix minutes de faiblesse. Profites-en pour pêcher.",
    SAVED_BY_STRANGER = "Un inconnu serviable. Plus rare qu'une carpe dorée.",
    QUICK_REDEATH = "Le Gardien des esprits n'a même pas eu le temps de se rasseoir.",
    ROLL_1 = "Même les dés ont leurs mauvais jours.",
    ROLL_100 = "Ne gâche pas ça sur du butin. Parie sur les poissons.",
    HUGS50 = "Cinquante câlins. Les aubergistes jasent.",
    NEED50 = "Tes sacs doivent être sans fond.",
    DUEL_LOSS10 = "Dix défaites. Tu es généreux avec tes victoires.",
    MAIL50 = "La poste devrait t'embaucher.",
    FOLLOWER = "Cinq minutes en pilote automatique. La vue était belle, au moins ?",
    CHARM_NPC = "J'ai essayé avec un murloc, une fois. Plus jamais.",
    JUMP100 = "Cent sauts. Le sol se sent délaissé.",
    JUMP1000 = "Tes genoux vont m'écrire.",
    JUMP5000 = "Cinq mille. Tu as pensé à devenir saumon ?",
    DANCE100 = "Cent danses. Et pas une avec moi.",
    CHICKEN10 = "Les vraies poules sont vexées.",
    NAKED = "Les murlocs rougissent.",
    BARBER5 = "Les poissons ne te reconnaîtront toujours pas.",
    IMPATIENT = "Quelqu'un a travaillé dur dessus. Sans doute.",
    SNACK50 = "Garde un peu de pain pour les canards.",
    WRONG_WAY100 = "Le poisson est devant toi. En général.",
    OUT_OF_RANGE500 = "Le poisson nage toujours juste après l'endroit où tombe ta ligne.",
    BAGS_FULL100 = "Un vrai pêcheur rejette les vieilles bottes à l'eau.",
    NO_MANA250 = "Même les vers se reposent entre deux lancers.",
    MAP500 = "La croix marque l'endroit. L'endroit, c'est un ponton. Le mien.",
    AFKCITY = "Une heure sans bouger. Tu ferais un excellent héron.",
    NIGHT_OWL = "Va te coucher. Les poissons seront encore là demain.",
    MARATHON = "Six heures. Bois de l'eau. Pas celle du lac.",
    WELL_RESTED = "Tout ce repos. Maintenant, va le gaspiller.",
    LEGEND20 = "Vingt histoires. Je n'aurai qu'à en exagérer la moitié.",
    LEGEND40 = "Quarante histoires. Tu me mâches le travail.",
    LEGEND60 = "Même moi, je n'aurais pas pu inventer tes histoires.",
})

-- 0.6.0: tales the game's own statistics tell (Core.lua) ---------------
L.STAT_KILLS            = "Créatures tuées"
L.STAT_DUNGEONS         = "Donjons vaincus"
L.STAT_AUCTIONS         = "Objets mis aux enchères"
L.STAT_WAVES            = "Signes de la main"
L.STAT_DRINKS           = "Boissons"
L.STAT_CRITTERS         = "Bestioles tuées"
L.STAT_DUNGEON_DEATHS   = "Morts en donjon"
L.STAT_FACTIONS         = "Factions rencontrées"
L.STAT_BANDAGES         = "Bandages utilisés"
L.STAT_AUCTION_BUYS     = "Achats aux enchères"
T.KILLS1000   = { "Faire le ménage", "Tuer 1 000 créatures.", "Mille. Et pas un seul poisson dans le lot. Quel gâchis." }
T.KILLS10000  = { "Dix mille de moins", "Tuer 10 000 créatures.", "Dix mille. Quelque part, un fossoyeur s'achète une plus grande pelle." }
T.VANCLEEF    = { "Un navire dans une mine", "Vaincre Edwin VanCleef dans les Mortemines.", "Un navire. Dans une mine. Et c'est MES histoires qu'on trouve exagérées." }
T.DUNGEONS5   = { "Plongée profonde", "Vaincre le dernier boss de 5 donjons différents.", "Cinq donjons. Sombres, humides, et pas un poisson digne de ce nom." }
T.DUNGEONS10  = { "Rat de donjon", "Vaincre le dernier boss de 10 donjons différents.", "Dix donjons. Tu as vu plus de grottes qu'un poisson des cavernes." }
T.DUNGEONS20  = { "Maître des profondeurs", "Vaincre le dernier boss de 20 donjons différents.", "Vingt donjons. Moi, j'y suis allé une fois. Je me suis caché dans le bateau." }
T.AUCTION100  = { "Étal au marché", "Mettre 100 objets aux enchères.", "Cent enchères. Les gobelins disent que tu es bon pour les affaires." }
T.AUCTION1000 = { "Gobelin dans l'âme", "Mettre 1 000 objets aux enchères.", "Mille enchères. Touche tes oreilles. Elles ne deviennent pas pointues ?" }
T.WAVE100     = { "Petit coucou", "Faire 100 signes de la main.", "Cent coucous. Il y en a même qui t'ont répondu." }
T.WAVE1000    = { "Gardien de phare", "Faire 1 000 signes de la main.", "Mille coucous. Ton bras qui salue est plus musclé que celui qui tient l'épée." }
T.DRINK500    = { "Habitué de la taverne", "Boire 500 fois.", "Cinq cents verres. Et pas une tournée pour le vieux Nat ?" }
T.CRITTER50   = { "Aucun lapin n'est à l'abri", "Tuer 50 bestioles.", "Cinquante bestioles. Qu'est-ce que les écureuils t'ont fait ?" }
T.DUNGEON_DEATH25 = { "Le boulet du groupe", "Mourir 25 fois en donjon.", "Vingt-cinq morts sous terre. Ton groupe doit t'adorer." }
T.FACTIONS25      = { "Ami de tout le monde", "Rencontrer 25 factions.", "Vingt-cinq factions. Et pas un seul club de pêche dans le lot." }
T.BANDAGE50       = { "Rafistolé", "Utiliser 50 bandages.", "Cinquante bandages. Tu es plus en lin qu'en chair, maintenant." }
T.AUCTION_BUY100  = { "Panier percé", "Acheter 100 objets à l'hôtel des ventes.", "Cent achats. Tu as déjà pensé à pêcher ton poisson toi-même ?" }
ns.AddLines(T, {
    KILLS1000 = "Laisses-en un peu aux autres.",
    KILLS10000 = "Azeroth devient plus calme partout où tu passes.",
    VANCLEEF = "Tu as au moins fouillé la cale pour trouver du matériel de pêche ?",
    DUNGEONS5 = "Prends une canne la prochaine fois. Les lacs souterrains réservent des surprises.",
    DUNGEONS10 = "Dix boss, dix sacs de butin. Il y avait des appâts dedans ?",
    DUNGEONS20 = "Vingt boss. Moi, je n'en ai battu qu'un : une anguille très têtue.",
    AUCTION100 = "Vends des appâts. Les appâts, ça se vend toujours.",
    AUCTION1000 = "Une pièce de cuivre de moins que les autres. Le plus vieux truc du monde.",
    WAVE100 = "Doucement, tu vas faire fuir les poissons.",
    WAVE1000 = "Même la marée fait moins de vagues que toi.",
    DRINK500 = "L'eau compte. J'ai vérifié. Décevant.",
    CRITTER50 = "Les lapins parlent de toi. À voix basse.",
    DUNGEON_DEATH25 = "La prochaine fois, laisse passer le tank devant.",
    FACTIONS25 = "Attention. Il y en a toujours une qui finit par te détester.",
    BANDAGE50 = "De mon temps, on se soignait avec des algues.",
    AUCTION_BUY100 = "Les gobelins te font signe quand ils te voient arriver.",
})
