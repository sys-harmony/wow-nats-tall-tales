-- Nat's Tall Tales - Locales: Deutsch
local ADDON, ns = ...
if GetLocale() ~= "deDE" then return end
local L, T = ns.L, ns.TEXT

L.ADDON_NAME        = "Nats Anglerlatein"
L.TOAST_HEADER      = "Nat erzählt..."
L.NAT_NAME          = "Nat Pagle"
L.NAT_HINT_SKIP     = "Klick: überspringen"
L.NAT_HINT_QUIET    = "Rechtsklick: Nat schweigt bei den restlichen Geschichten"
L.ANNOUNCE          = "[Nat erzählt] %s: %s"
L.TOOLTIP_LINE      = "Nats Anglerlatein: %d Pkt. - %d Tode"
L.TOOLTIP_LINE_ONE  = "Nats Anglerlatein: %d Pkt. - %d Tod"
L.QUOTE             = "Nat: „%s“"
L.POINTS            = "%d Punkte"
L.PROGRESS          = "%s / %s"
L.DATE_FORMAT       = "%d.%m.%Y"
L.FIRST_RUN         = "%d Geschichten schon erhalten, %d Punkte. Dein Tagebuch: /nat"

L.JOURNAL_SUMMARY   = "Übersicht"
L.JOURNAL_RECENT    = "Neueste Geschichten"
L.JOURNAL_NOTHING   = "Noch keine Geschichten. Mach mal was Dummes."
L.JOURNAL_NO_MATCH  = "Keine Geschichte passt zu deiner Suche."
L.JOURNAL_COUNT     = "Geschichten: %d / %d"
L.SECRET_NAME       = "???"
L.SECRET_DESC       = "Diese hier erzählt Nat nicht. Noch nicht."

L.CAT_LEVEL   = "Der lange Wurf"
L.CAT_GOLD    = "Die Köderkiste"
L.CAT_TRAVEL  = "Unbekannte Gewässer"
L.CAT_CHORES  = "Gelegenheitsjobs"
L.CAT_WATER   = "Am Wasser"
L.CAT_SPLASH  = "Große Platscher"
L.CAT_SURFACE = "Zurück an die Oberfläche"
L.CAT_SOCIAL  = "Angelkumpel"
L.CAT_SILLY   = "Unfug"
L.CAT_FLOW    = "Mit dem Strom"
L.CAT_LEGEND  = "Legende"

L.OPT_HEADER_SHARE   = "Teilen"
L.OPT_HEADER_DISPLAY = "Anzeige und Ton"
L.OPT_GROUP          = "Ankündigungen in der Gruppe"
L.OPT_GROUP_TT       = "Deiner Gruppe oder deinem Schlachtzug Bescheid geben, wenn du eine Geschichte erhältst. Höchstens eine Ankündigung alle 30 Sekunden."
L.OPT_GUILD          = "Ankündigungen in der Gilde"
L.OPT_GUILD_TT       = "Deiner Gilde Bescheid geben, wenn du eine Geschichte erhältst. Höchstens eine Ankündigung alle 30 Sekunden."
L.OPT_SHARE          = "Meine Punkte teilen"
L.OPT_SHARE_TT       = "Andere Spieler mit dem Addon sehen deine Punkte und Tode in deinem Tooltip."
L.OPT_TOOLTIP        = "Tooltip-Zeile"
L.OPT_TOOLTIP_TT     = "Punkte und Tode von Spielern mit dem Addon in ihrem Tooltip anzeigen."
L.OPT_SOUND          = "Töne"
L.OPT_SOUND_TT       = "Einen Ton abspielen, wenn eine Geschichte erscheint: die Angelrolle für die meisten, die Erfolgsfanfare für die großen."
L.OPT_NATSPEAKS      = "Nat spricht"
L.OPT_NATSPEAKS_TT   = "Nat erscheint mit seinem Porträt und liest jede Geschichte vor, eine nach der anderen, während ihr Banner auf ihn wartet. Im Kampf wartet er, bis er vorbei ist. Klick zum Überspringen, Rechtsklick lässt ihn bei den restlichen Geschichten schweigen. Aus: Seine Sprüche bleiben im Chat."
L.OPT_LEGACY         = "Nat kommentiert Legacy-Herausforderungen"
L.OPT_LEGACY_TT      = "Wenn du eine Legacy-Herausforderung abschließt, hat Nat ein Wort für dich: in seinem Porträt mit „Nat spricht“, sonst in deinem Chat. Nur du siehst es."
L.OPT_MINIMAP        = "Minikarten-Button"
L.OPT_MINIMAP_TT     = "Den Fisch-Button an der Minikarte anzeigen. Linksklick öffnet das Tagebuch, Rechtsklick die Optionen. Zum Verschieben ziehen."
L.MINIMAP_SHOWN      = "Minikarten-Button angezeigt."
L.MINIMAP_HIDDEN     = "Minikarten-Button ausgeblendet. /nat minimap holt ihn zurück."
L.OPT_OPEN           = "Öffnen"
L.OPT_OPEN_JOURNAL   = "Geschichtentagebuch"
L.COMPARTMENT_LEFT   = "Linksklick: Tagebuch öffnen"
L.COMPARTMENT_RIGHT  = "Rechtsklick: Optionen"

L.HELP = {
    "/nat - Geschichtentagebuch öffnen",
    "/nat options - Optionen öffnen",
    "/nat minimap - Minikarten-Button ein- oder ausblenden",
    "/nat debug - alle Zähler und die nächsten Geschichten anzeigen",
}

L.LEGACY_QUIPS = {
    "Eine Legacy-Herausforderung! In der Taverne sage ich, es war doppelt so schwer.",
    "Gut gemacht. Jetzt leg das weg und komm angeln.",
    "Schon wieder eine echte. Mir gehen die Übertreibungen aus.",
    "Eine Legacy-Herausforderung. Deine Enkel werden davon hören. Von mir, geschönt.",
}

T.LVL10         = { "Kleiner Fisch", "Erreiche Stufe 10.", "Ein kleiner Fisch. Werfen wir ihn zurück?" }
T.LVL30         = { "Ordentlicher Fang", "Erreiche Stufe 30.", "Nicht schlecht. In der Taverne sage ich, er war größer." }
T.LVL60         = { "Das Seeungeheuer", "Erreiche Stufe 60.", "Stufe 60. In der Taverne sage ich 80." }
T.LVL10_NODEATH = { "Verdächtig vorsichtig", "Erreiche Stufe 10, ohne zu sterben.", "So vorsichtig ist niemand. Schummelst du auch beim Kartenspiel?" }
T.LVL20_DEATH20 = { "Stammgast am Abgrund", "Erreiche Stufe 20 mit mindestens 20 Toden.", "Zwanzig Tode, zwanzig Stufen. Fairer Tausch." }
T.LEGACY1       = { "Mal was Echtes", "Schließe eine Legacy-Herausforderung ab.", "Eine echte Legacy-Herausforderung? Na sowas. Da hast du einen Dicken am Haken." }

T.GOLD10     = { "Ködergeld", "Besitze 10 Gold.", "Zehn Gold. Dafür gibt's einen prächtigen Wurm." }
T.GOLD100    = { "Köderkönig", "Besitze 100 Gold.", "Hundert Gold! Kaufst du mir eine neue Angel?" }
T.BROKE      = { "Pleite", "Sei Stufe 20 oder höher mit weniger als 1 Silber.", "Sogar meine Würmer haben mehr gespart." }
T.SALTY_BILL = { "Gesalzene Rechnung", "Zahle mehr als 10 Gold für eine einzige Reparatur.", "Für den Preis hätte ich mir ein Boot gekauft." }
T.BUYBACK10  = { "Kaufreue", "Kaufe 10 Gegenstände zurück, die du gerade verkauft hattest.", "Den Fisch zurückwerfen und dann hinterherspringen." }

T.ZONES10   = { "Unbekannte Gewässer", "Besuche 10 verschiedene Gebiete.", "So viel gelaufen. Ich habe meinen Steg nie verlassen." }
T.ZONES25   = { "Einmal um den See", "Besuche 25 verschiedene Gebiete.", "Alles gesehen und keine einzige gute Angelstelle?" }
T.CAMP10    = { "Erfahrener Camper", "Setz dich an 10 verschiedene Lagerfeuer.", "Du riechst nach Rauch. Fische lieben das." }
T.CAMP100   = { "Zertifizierter Pyromane", "Setz dich an 100 verschiedene Lagerfeuer.", "Quests? Du bist wegen der Marshmallows hier." }
T.TOURIST25 = { "Tourist", "Unternimm 25 Flüge.", "Fünfundzwanzig Flüge und kein einziger Fisch von da oben." }

T.QUEST50   = { "Mädchen für alles", "Gib 50 Quests ab.", "Fünfzig Botengänge für Fremde. Ich wäre angeln gegangen." }
T.QUEST250  = { "Laufbursche", "Gib 250 Quests ab.", "Schon wieder zehn Eberlebern? Die nehmen dich auf den Arm." }
T.QUEST1000 = { "Sklave des Ausrufezeichens", "Gib 1.000 Quests ab.", "Ein gelbes Zeichen, und du rennst. Wie eine Forelle zur Fliege." }
T.ABANDON10 = { "Bin angeln", "Brich 10 Quests ab.", "Die Arbeit liegen lassen und angeln gehen. Endlich Weisheit." }
T.FULL_LOG  = { "Kein Platz im Korb", "Habe ein volles Questlog.", "Dein Korb ist voll. Schon mal daran gedacht, ein paar zu erledigen?" }
T.HEARTH50  = { "Stubenhocker", "Benutze deinen Ruhestein 50 Mal.", "Immer zurück nach Hause. Wie ein Lachs." }
T.BINDER10  = { "Der Unentschlossene", "Ändere 10 Mal das Ziel deines Ruhesteins.", "Ein guter Angler sucht sich eine Stelle und bleibt dort." }

T.FISH1    = { "Erster Biss", "Fange beim Angeln etwas.", "Endlich jemand mit Geschmack." }
T.FISH100  = { "Sie beißen!", "Fange beim Angeln 100 Dinge.", "Hundert! Vielleicht lasse ich dich an meine Stelle." }
T.FISH1000 = { "Nats Lehrling", "Fange beim Angeln 1.000 Dinge.", "Jetzt darfst du offiziell über Fischgrößen lügen." }
T.DROWN1   = { "Den See geschluckt", "Ertrinke.", "Ertrinken. Macht sich schlecht für einen Angler." }

T.DEATH1      = { "Das erste Mal", "Stirb.", "Passiert den Besten. Und dir." }
T.DEATH25     = { "Stammkunde beim Geistheiler", "Stirb 25 Mal.", "Er kennt deine Bestellung auswendig." }
T.DEATH100    = { "Friedhofs-Treuekarte", "Stirb 100 Mal.", "Die 101. Wiederbelebung geht aufs Haus." }
T.FALL1       = { "Schwerkrafttest", "Stirb durch einen Sturz.", "Ergebnis: Die Schwerkraft funktioniert." }
T.FALL10      = { "Nichts gelernt", "Stirb 10 Mal durch einen Sturz.", "Ziel nächstes Mal aufs Wasser." }
T.DING_DONG   = { "Ding, Dong", "Stirb weniger als eine Minute nach einem Stufenaufstieg.", "Ding! Dann Dong. Kurze Party." }
T.SAME_PLAYER   = { "Gleicher Spieler, neuer Wurf I", "Stirb zweimal innerhalb von 5 Minuten.", "Gleiche Stelle, gleicher Köder, gleiches Ergebnis." }
T.SAME_PLAYER_2 = { "Gleicher Spieler, neuer Wurf II", "Stirb 3 Mal innerhalb von 10 Minuten.", "In dem Tempo ist deine Angel eher hin als deine Geduld." }
T.ALL_RED     = { "Alles rot", "Stirb, während deine gesamte Ausrüstung kaputt ist.", "Alles rot, sogar dein Gesicht. Geh zum Schmied." }

T.GHOST_RUN50       = { "Geistermarathon", "Hol dir 50 Mal deinen Leichnam zurück.", "Du kennst den Weg auswendig. Das ist kein Kompliment." }
T.SPIRIT_HEALER     = { "Das gibt Spuren", "Lass dich vom Geistheiler wiederbeleben.", "Wiederbelebungsnachwirkungen. Wie ein Kater, nur ohne die Party." }
T.SAVED_BY_STRANGER = { "Von Fremden gerettet", "Nimm eine Wiederbelebung von jemandem außerhalb deiner Gruppe an.", "Jemand hat für dich angehalten. Spendier ihm einen Fisch." }

T.ROLL_1      = { "Pech gehabt", "Würfle eine 1 mit /würfeln.", "Eins. Sogar die Fische haben gelacht." }
T.ROLL_100    = { "Goldene Hand", "Würfle eine 100 mit /würfeln.", "Hundert! Schnell die Angel auswerfen, bevor es nachlässt." }
T.HUGS50      = { "Gratis-Umarmungen", "Umarme 50 verschiedene Spieler.", "Fünfzig Umarmungen. Fische umarmen nie zurück, weißt du." }
T.NEED50      = { "Alles Bedarf", "Würfle 50 Mal auf Bedarf.", "Bedarf? Du brauchst vor allem Manieren." }
T.DUEL_LOSS10 = { "Sonntagsduellant", "Verliere 10 Duelle.", "Zehn Duelle verloren. Bleib beim Angeln, Forellen wehren sich nicht." }
T.MAIL50      = { "Briefträger", "Verschicke 50 Briefe.", "Fünfzig Briefe. Mir schreibt nie jemand." }
T.FOLLOWER    = { "Mit der Strömung", "Folge jemandem 5 Minuten am Stück automatisch.", "Fünf Minuten hinter jemandem her. Wie ein Entenküken." }

T.JUMP100   = { "Hasenhüpfer", "Spring 100 Mal.", "Hopp, hopp, hopp. Die Frösche wollen ihre Tricks zurück." }
T.JUMP1000  = { "Sprungfedern in den Stiefeln", "Spring 1.000 Mal.", "Laufen ist was für andere, was?" }
T.JUMP5000  = { "Schwerkraft optional", "Spring 5.000 Mal.", "Sogar die Frösche machen sich Sorgen." }
T.DANCE100  = { "Saturday Night Fever", "Tanze 100 Mal.", "Der Barde hat um eine Pause gebeten." }
T.CHICKEN10 = { "Angsthase", "Benutze 10 Mal /huhn.", "Bok bok. Sehr erwachsen." }
T.NAKED     = { "Im Adamskostüm", "Leg deine gesamte Ausrüstung ab.", "Zieh dir was an. Du verscheuchst die Fische." }
T.BARBER5   = { "Schick gemacht", "Geh 5 Mal zum Barbier.", "Neue Frisur, dasselbe Anglerglück." }
T.IMPATIENT = { "Keine Zeit für Geschichten", "Überspringe eine Zwischensequenz.", "Eine Geschichte überspringen? Auf meinem Steg hieltest du keine Stunde durch." }

T.AFKCITY     = { "Lebende Statue", "Verbringe 1 Stunde abwesend in einem Erholungsgebiet.", "Endlich jemand, der das Angeln verstanden hat." }
T.NIGHT_OWL   = { "Nachteule", "Spiele zwischen 3 und 5 Uhr morgens.", "Beste Zeit zum Angeln. Schlechteste zum Schlafen." }
T.MARATHON    = { "Die lange Strecke", "Spiele 6 Stunden am Stück.", "Sechs Stunden. Selbst ich mache ab und zu ein Nickerchen." }
T.WELL_RESTED = { "Gut erholt", "Logg dich mit mindestens einer ganzen Stufe Erholungserfahrung ein.", "Erholt wie ein Karpfen an einem faulen Sonntag." }

T.LEGEND20 = { "Legende vom Steg", "Erhalte 20 Geschichten.", "In der Taverne wird man über dich reden. Meistens schlecht." }
T.LEGEND40 = { "Nats Liebling", "Erhalte 40 Geschichten.", "Na gut, Kleiner. Du darfst meine Angelstelle mit mir teilen." }

-- 0.5.0 ----------------------------------------------------------------
L.CAT_OOPS              = "Verhedderte Schnüre"
L.JOURNAL_STATS         = "Statistik"
L.STAT_MINUTES          = "%d Min."
L.OPT_GUILDNEWS         = "Neuigkeiten aus der Gilde"
L.OPT_GUILDNEWS_TT      = "Zeigt in deinem Chat in deiner Sprache an, wenn ein Gildenmitglied mit dem Addon eine Geschichte erhält. Deine eigenen erreichen sie auch, außer „Meine Punkte teilen“ ist aus oder die Gildenankündigungen erzählen sie schon."
L.OPT_REMARKS           = "Nats Randbemerkungen"
L.OPT_REMARKS_TT        = "Ab und zu hat Nat ein Wort für dich: wenn du wieder und wieder stirbst, noch einmal fällst oder ertrinkst, oder während du angelst. Höchstens eins alle paar Minuten, in seinem Porträt mit „Nat spricht“, sonst in deinem Chat."
L.GUILD_NEWS_ONE        = "%s hat eine neue Geschichte: %s"
L.GUILD_NEWS_MANY       = "%s hat %d neue Geschichten: %s"
L.DEBUG_HEADER          = "Version %s, Daten v%d, %d/%d Geschichten, %d Punkte"
L.DEBUG_STATS           = "Zähler:"
L.DEBUG_NONE            = "noch keine"
L.DEBUG_NEXT            = "Am nächsten dran:"
L.STAT_DEATHS           = "Tode"
L.STAT_FALL_DEATHS      = "Tode durch Stürze"
L.STAT_DROWN_DEATHS     = "Ertrunken"
L.STAT_GHOST_RUNS       = "Geisterläufe"
L.STAT_SPIRIT_RES       = "Wiederbelebungen beim Geistheiler"
L.STAT_FISH             = "Fänge"
L.STAT_ZONES            = "Besuchte Gebiete"
L.STAT_CAMPS            = "Lagerfeuer"
L.STAT_TAXIS            = "Flüge"
L.STAT_BOOKS            = "Gelesene Bücher"
L.STAT_QUESTS           = "Abgegebene Quests"
L.STAT_ABANDONS         = "Abgebrochene Quests"
L.STAT_HEARTHS          = "Ruhestein benutzt"
L.STAT_BINDS            = "Ruhestein neu gebunden"
L.STAT_BUYBACKS         = "Zurückgekaufte Gegenstände"
L.STAT_HUGS             = "Umarmte Spieler"
L.STAT_NEEDS            = "Bedarfswürfe"
L.STAT_DUEL_LOSSES      = "Verlorene Duelle"
L.STAT_MAILS            = "Gesendete Briefe"
L.STAT_JUMPS            = "Sprünge"
L.STAT_DANCES           = "Tänze"
L.STAT_CHICKENS         = "Hühner"
L.STAT_BARBERS          = "Barbierbesuche"
L.STAT_SNACKS           = "Snacks mit voller Gesundheit"
L.STAT_WRONG_WAY        = "Falsche Richtung"
L.STAT_OUT_OF_RANGE     = "Außer Reichweite"
L.STAT_BAGS_FULL        = "Taschen voll"
L.STAT_NO_MANA          = "Nicht genug Mana"
L.STAT_MAP_OPENS        = "Weltkarte geöffnet"
L.STAT_AFK_CITY_SECONDS = "AFK in Erholungsgebieten"

-- Nat's asides (Core.lua picks one at random, now and then).
L.REMARKS = {
    DEATH = {
        "Schon wieder? Das machst du mit Absicht.",
        "Wieder tot. Der Friedhof sollte Miete verlangen.",
        "Das sah schmerzhaft aus. Von hier aus vor allem lustig.",
        "Zurück zum Geistheiler. Grüß ihn von mir.",
    },
    DEATH_AGAIN = {
        "Dreimal in zehn Minuten. Vielleicht mal eine andere Stelle?",
        "Gleicher Fehler, gleiches Ergebnis. Wie Angeln in einer Pfütze.",
        "Ich würde dir ja sagen, du sollst aufpassen, aber wo bliebe da der Spaß?",
    },
    FALL = {
        "Testest du immer noch die Schwerkraft? Sie funktioniert noch.",
        "Wieder gefallen. Der Boden dankt für den Besuch.",
        "Ziel nächstes Mal aufs Wasser. Ich sag's ja immer.",
    },
    DROWN = {
        "Schon wieder ertrunken. Willst du Schwimmstunden?",
        "Die Luft ist über dem Wasser. Nur zur Erinnerung.",
        "Die Fische fangen an, über dich zu lachen.",
    },
    FISH = {
        "Geduld. Der Große überlegt noch.",
        "Die Rute tiefer. Nein, tiefer. Perfekt. Jetzt warten.",
        "Der ist klein. Ich sage, er war riesig.",
        "Der Trick ist, es weniger zu wollen als der Fisch.",
        "Hörst du das Platschen? Das war der, der entkommen ist.",
        "Gute Stelle. Nicht so gut wie meine, natürlich.",
    },
}

T.TOURIST100      = { "Vielflieger", "Unternimm 100 Flüge.", "Hundert Flüge. Die Flugmeister kennen deinen Namen." }
T.BOOKS25         = { "Bücherwurm", "Lies 25 verschiedene Bücher, Tafeln oder Briefe.", "Fünfundzwanzig Bücher und keins übers Angeln, das einen Kupfer wert ist." }
T.FISH_CAPITAL    = { "Stadtangler", "Fange beim Angeln in einer Hauptstadt etwas.", "Stadtfische. Fett, aber misstrauisch." }
T.FATIGUE         = { "Nat sagte, da lang", "Schwimm aufs Meer hinaus, bis die Erschöpfung einsetzt.", "Ich sagte, die Großen sind da draußen. Nicht, dass du hinschwimmen sollst." }
T.VISIT_NAT       = { "Endlich ein Publikum", "Triff Nat Pagle persönlich.", "Den ganzen Weg hierher? Setz dich. Ich erzähl dir von dem, der entkommen ist." }
T.SOFT_LANDING    = { "Sanfte Landung", "Überlebe einen Sturz mit weniger als 5 % Gesundheit.", "Die Schwerkraft hat dich verfehlt. Knapp." }
T.HOT_FEET        = { "Heiße Füße", "Erleide außerhalb eines Kampfes Feuerschaden durch Lava oder ein Feuer.", "Ein Fußbad. In Lava. Mutig." }
T.GREY_KILLER     = { "Gedemütigt", "Stirb durch ein Monster, dessen Stufe für dich grau ist.", "Der hat sich nicht mal angestrengt." }
T.HOGGER          = { "Hogger lässt grüßen", "Lass dich von Hogger töten.", "Hogger. Jeder hat eine Hogger-Geschichte. Deine ist kurz." }
T.AFK_DEATH       = { "Im Schlaf gestorben", "Stirb, während du AFK bist.", "Friedlich. Wie ein Nickerchen, das nie endet." }
T.QUICK_REDEATH   = { "Expressrückkehr", "Stirb weniger als 10 Sekunden nach deiner Rückkehr ins Leben erneut.", "Schon zurück? Was vergessen?" }
T.CHARM_NPC       = { "Charmeoffensive", "Mach /küssen oder /tanzen vor einem Nichtspielercharakter.", "Nicht mal geblinzelt. Das tun sie nie." }
T.SNACK50         = { "Zweites Frühstück", "Iss 50 Mal mit voller Gesundheit.", "Kein Hunger, keine Wunde, und trotzdem essen. Ein echter Angler." }
T.WRONG_WAY100    = { "Falsch herum", "Lass dir 100 Mal sagen, dass du in die falsche Richtung schaust.", "Ich habe auch mal von der falschen Bootsseite ausgeworfen. Hab meinen Hut geangelt." }
T.OUT_OF_RANGE500 = { "Knapp daneben", "Lass dir 500 Mal sagen, dass dein Ziel außer Reichweite ist.", "Wirf näher aus. Oder kauf dir eine längere Rute." }
T.BAGS_FULL100    = { "Elster", "Lass dir 100 Mal sagen, dass deine Taschen voll sind.", "Verkauf die Steine. Ich weiß, dass du die Steine behalten hast." }
T.NO_MANA250      = { "Auf Reserve", "Lass dir 250 Mal sagen, dass du nicht genug Mana hast.", "Trink was. Wasser, am besten. Seewasser, idealerweise." }
T.MAP500          = { "Immer verirrt", "Öffne die Weltkarte 500 Mal.", "Fünfhundert Blicke auf die Karte. Ich folge einfach dem Fluss." }
T.LEGEND60        = { "Herr des Sees", "Erhalte 60 Geschichten.", "Sechzig Geschichten. Na gut. Du kriegst meine Rute, wenn ich nicht mehr bin. Nicht vorher." }

ns.AddLines(T, {
    LVL10 = "Stufe zehn. Mein Köder hat mehr Erfahrung.",
    LVL30 = "Dreißig. Langsam siehst du aus wie ein ordentlicher Fang.",
    LVL60 = "Sechzig. Nichts mehr zu lernen. Außer Angeln.",
    LVL10_NODEATH = "Kein einziger Tod. Der Geistheiler fühlt sich vernachlässigt.",
    LVL20_DEATH20 = "Ein Tod pro Stufe. Sehr ordentlich.",
    LEGACY1 = "Eine echte Leistung. Gib mir einen Moment, um etwas zum Übertreiben zu finden.",
    GOLD10 = "Zehn Gold. Gib nicht alles für denselben Köder aus.",
    GOLD100 = "Hundert Gold. Die Goblins riechen es schon.",
    BROKE = "Kein Kupfer. Wenigstens raubt dich keiner aus.",
    SALTY_BILL = "Deine Rüstung isst besser als ich.",
    BUYBACK10 = "Verkauft, bereut, zurückgekauft. Der Händler liebt dich.",
    ZONES10 = "Zehn Gebiete. Und wie viele Stege? Keinen, wette ich.",
    ZONES25 = "Deine Stiefel haben mehr gesehen als mein Boot.",
    CAMP10 = "Zehn Lagerfeuer. Hast du wenigstens den Fisch mitgebracht?",
    CAMP100 = "Hundert Feuer. Die Förster haben eine Akte über dich.",
    TOURIST25 = "Fünfundzwanzig Flüge. Und der Vogel hat die ganze Arbeit gemacht.",
    TOURIST100 = "Von da oben hättest du jeden Fisch gesehen. Hast du hingeschaut? Nein.",
    BOOKS25 = "Bücherwürmer sind schlechte Köder. Zu trocken.",
    QUEST50 = "Fünfzig Quests. Keine davon hieß „geh angeln“.",
    QUEST250 = "Zweihundertfünfzig Gefallen. Sagen die wenigstens Danke?",
    QUEST1000 = "Tausend Quests. Azeroth schuldet dir Urlaub. Mach ihn auf meinem Steg.",
    ABANDON10 = "Ich respektiere jemanden mit Prioritäten.",
    FULL_LOG = "Vierzig Versprechen auf einmal. Mutig.",
    HEARTH50 = "Fünfzigmal nach Hause. Dein Gastwirt macht sich Sorgen.",
    BINDER10 = "Die Fische ziehen nicht um. Warum du?",
    FISH1 = "Erster Fang. Rahm ihn ein. Oder iss ihn.",
    FISH100 = "Hundert Fische. Jetzt gibst du nur noch an.",
    FISH1000 = "Tausend. Na gut. Du darfst Nat zu mir sagen.",
    DROWN1 = "Das Wasser gehört nach draußen. Schreib dir das auf.",
    FISH_CAPITAL = "Iss ihn nicht. Du weißt nicht, wo er war.",
    FATIGUE = "Dreh um. Das Ufer ist der Teil, der nicht nass ist.",
    VISIT_NAT = "Pass auf den Schlamm auf. Und auf meine Stelle.",
    DEATH1 = "Der erste Tod. Der Rückweg formt den Charakter.",
    DEATH25 = "Du duzt den Engel inzwischen.",
    DEATH100 = "Hundert Tode. Der Friedhof ist jetzt dein Zuhause.",
    FALL1 = "Der Boden hat gewonnen. Das tut er meistens.",
    FALL10 = "Die Schwerkraft nimmt es langsam persönlich.",
    DING_DONG = "Eine Stufe und ein Grab in einer Minute. Effizient.",
    SAME_PLAYER = "Zweimal in fünf Minuten. Das Monster will ein Autogramm.",
    SAME_PLAYER_2 = "Das ist kein Pech mehr, das ist ein Hobby.",
    ALL_RED = "Alles kaputt, dein Stolz eingeschlossen.",
    SOFT_LANDING = "Du federst besser als mein Schwimmer.",
    HOT_FEET = "Da drin leben keine Fische. Ich hab's geprüft. Einmal.",
    GREY_KILLER = "In der Taverne sagen wir, es war ein Elite.",
    HOGGER = "Bring nächstes Mal Freunde mit. Oder einen größeren Stock.",
    AFK_DEATH = "Mach dein Nickerchen nächstes Mal beim Angeln. Sicherer.",
    GHOST_RUN50 = "Du könntest es mit geschlossenen Augen. Bitte nicht.",
    SPIRIT_HEALER = "Zehn Minuten Schwäche. Verbring sie beim Angeln.",
    SAVED_BY_STRANGER = "Ein netter Fremder. Seltener als ein goldener Karpfen.",
    QUICK_REDEATH = "Der Geistheiler konnte sich nicht mal hinsetzen.",
    ROLL_1 = "Auch Würfel haben schlechte Tage.",
    ROLL_100 = "Verschwende das nicht an Beute. Wette auf Fische.",
    HUGS50 = "Fünfzig Umarmungen. Die Gastwirte reden schon.",
    NEED50 = "Deine Taschen müssen bodenlos sein.",
    DUEL_LOSS10 = "Zehn Niederlagen. Du bist sehr großzügig mit deinen Siegen.",
    MAIL50 = "Die Post sollte dich einstellen.",
    FOLLOWER = "Fünf Minuten auf Autopilot. War die Aussicht wenigstens schön?",
    CHARM_NPC = "Hab ich mal bei einem Murloc versucht. Nie wieder.",
    JUMP100 = "Hundert Sprünge. Der Boden fühlt sich vernachlässigt.",
    JUMP1000 = "Deine Knie werden mir Briefe schreiben.",
    JUMP5000 = "Fünftausend. Schon mal überlegt, Lachs zu werden?",
    DANCE100 = "Hundert Tänze. Kein einziger mit mir.",
    CHICKEN10 = "Die echten Hühner sind beleidigt.",
    NAKED = "Die Murlocs werden rot.",
    BARBER5 = "Die Fische erkennen dich trotzdem nicht.",
    IMPATIENT = "Da hat sich jemand viel Mühe gegeben. Vermutlich.",
    SNACK50 = "Heb etwas Brot für die Enten auf.",
    WRONG_WAY100 = "Der Fisch ist vor dir. Meistens.",
    OUT_OF_RANGE500 = "Der Fisch schwimmt immer knapp hinter der Stelle, wo deine Schnur landet.",
    BAGS_FULL100 = "Ein echter Angler wirft die alten Stiefel zurück.",
    NO_MANA250 = "Sogar Würmer ruhen zwischen zwei Würfen.",
    MAP500 = "Das X markiert die Stelle. Die Stelle ist ein Steg. Mein Steg.",
    AFKCITY = "Eine Stunde regungslos. Du wärst ein prima Reiher.",
    NIGHT_OWL = "Geh ins Bett. Die Fische sind morgen auch noch da.",
    MARATHON = "Sechs Stunden. Trink Wasser. Nicht aus dem See.",
    WELL_RESTED = "So viel Erholung. Jetzt geh und verschwende sie.",
    LEGEND20 = "Zwanzig Geschichten. Nur die Hälfte muss ich übertreiben.",
    LEGEND40 = "Vierzig Geschichten. Du machst mir die Arbeit zu leicht.",
    LEGEND60 = "Nicht mal ich könnte mir deine Geschichten ausdenken.",
})

-- 0.6.0: tales the game's own statistics tell (Core.lua) ---------------
L.STAT_KILLS            = "Getötete Kreaturen"
L.STAT_DUNGEONS         = "Bezwungene Dungeons"
L.STAT_AUCTIONS         = "Eingestellte Auktionen"
L.STAT_WAVES            = "Winken"
L.STAT_DRINKS           = "Getränke"
L.STAT_CRITTERS         = "Getötete Kleintiere"
L.STAT_DUNGEON_DEATHS   = "Tode in Dungeons"
L.STAT_FACTIONS         = "Entdeckte Fraktionen"
L.STAT_BANDAGES         = "Benutzte Verbände"
L.STAT_AUCTION_BUYS     = "Käufe im Auktionshaus"
T.KILLS1000   = { "Ausdünnen", "Töte 1.000 Kreaturen.", "Tausend. Und kein einziger Fisch dabei. Was für eine Verschwendung." }
T.KILLS10000  = { "Zehntausend weniger", "Töte 10.000 Kreaturen.", "Zehntausend. Irgendwo kauft sich ein Totengräber eine größere Schaufel." }
T.VANCLEEF    = { "Ein Schiff in einer Mine", "Besiege Edwin van Cleef in den Todesminen.", "Ein Schiff. In einer Mine. Und MEINE Geschichten nennt man übertrieben." }
T.DUNGEONS5   = { "Tiefentaucher", "Besiege den letzten Boss von 5 verschiedenen Dungeons.", "Fünf Dungeons. Dunkel, feucht, und kein anständiger Fisch." }
T.DUNGEONS10  = { "Höhlengänger", "Besiege den letzten Boss von 10 verschiedenen Dungeons.", "Zehn Dungeons. Du hast mehr Höhlen gesehen als ein Höhlenfisch." }
T.DUNGEONS20  = { "Meister der Tiefe", "Besiege den letzten Boss von 20 verschiedenen Dungeons.", "Zwanzig Dungeons. Ich war mal in einem. Ich hab mich im Boot versteckt." }
T.AUCTION100  = { "Marktstand", "Stell 100 Auktionen im Auktionshaus ein.", "Hundert Auktionen. Die Goblins sagen, du bist gut fürs Geschäft." }
T.AUCTION1000 = { "Goblin im Herzen", "Stell 1.000 Auktionen im Auktionshaus ein.", "Tausend Auktionen. Fass mal deine Ohren an. Werden die spitz?" }
T.WAVE100     = { "Freundliches Winken", "Wink 100 Mal.", "Hundertmal gewinkt. Manche haben sogar zurückgewinkt." }
T.WAVE1000    = { "Leuchtturmwärter", "Wink 1.000 Mal.", "Tausendmal gewinkt. Dein Winkarm ist stärker als dein Schwertarm." }
T.DRINK500    = { "Stammgast in der Taverne", "Trink 500 Mal etwas.", "Fünfhundert Getränke. Und keine Runde für den alten Nat?" }
T.CRITTER50   = { "Kein Hase ist sicher", "Töte 50 Kleintiere.", "Fünfzig Kleintiere. Was haben dir die Eichhörnchen getan?" }
T.DUNGEON_DEATH25 = { "Klotz am Bein", "Stirb 25 Mal in Dungeons.", "Fünfundzwanzig Tode unter der Erde. Deine Gruppe muss dich lieben." }
T.FACTIONS25      = { "Jedermanns Freund", "Triff auf 25 Fraktionen.", "Fünfundzwanzig Fraktionen. Und kein einziger Angelverein dabei." }
T.BANDAGE50       = { "Zusammengeflickt", "Benutze 50 Verbände.", "Fünfzig Verbände. Du bist inzwischen mehr Leinen als Fleisch." }
T.AUCTION_BUY100  = { "Kaufrausch", "Kauf 100 Gegenstände im Auktionshaus.", "Hundert Käufe. Schon mal dran gedacht, deinen Fisch selbst zu fangen?" }
ns.AddLines(T, {
    KILLS1000 = "Lass den anderen auch noch was übrig.",
    KILLS10000 = "Wo du hingehst, wird Azeroth stiller.",
    VANCLEEF = "Hast du wenigstens im Laderaum nach Angelzeug gesucht?",
    DUNGEONS5 = "Nimm nächstes Mal eine Rute mit. Unterirdische Seen stecken voller Überraschungen.",
    DUNGEONS10 = "Zehn Bosse, zehn Beutel voller Beute. War Köder dabei?",
    DUNGEONS20 = "Zwanzig Bosse. Ich hab nur einen je besiegt: einen sehr sturen Aal.",
    AUCTION100 = "Verkauf Köder. Köder gehen immer.",
    AUCTION1000 = "Um ein Kupfer unterboten. Der älteste Trick der Welt.",
    WAVE100 = "Vorsicht, du verscheuchst die Fische.",
    WAVE1000 = "Nicht mal die Brandung winkt so oft wie du.",
    DRINK500 = "Wasser zählt auch. Hab nachgesehen. Enttäuschend.",
    CRITTER50 = "Die Hasen reden über dich. Im Flüsterton.",
    DUNGEON_DEATH25 = "Lass nächstes Mal den Tank vorgehen.",
    FACTIONS25 = "Vorsicht. Irgendeine hasst dich am Ende immer.",
    BANDAGE50 = "Zu meiner Zeit nahm man Seetang.",
    AUCTION_BUY100 = "Die Goblins winken, wenn sie dich kommen sehen.",
})
