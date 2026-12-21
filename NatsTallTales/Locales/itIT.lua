-- Nat's Tall Tales - Locales: Italiano
local ADDON, ns = ...
if GetLocale() ~= "itIT" then return end
local L, T = ns.L, ns.TEXT

L.ADDON_NAME        = "Le storie da pescatore di Nat"
L.TOAST_HEADER      = "Nat racconta..."
L.NAT_NAME          = "Nat Pagle"
L.NAT_HINT_SKIP     = "Clic: salta"
L.NAT_HINT_QUIET    = "Clic destro: Nat tace per le storie rimanenti"
L.ANNOUNCE          = "[Nat racconta] %s: %s"
L.TOOLTIP_LINE      = "Storie di Nat: %d pt - %d morti"
L.TOOLTIP_LINE_ONE  = "Storie di Nat: %d pt - %d morte"
L.QUOTE             = "Nat: «%s»"
L.POINTS            = "%d punti"
L.PROGRESS          = "%s / %s"
L.DATE_FORMAT       = "%d/%m/%Y"
L.FIRST_RUN         = "%d storie già ottenute, %d punti. Il tuo diario: /nat"

L.JOURNAL_SUMMARY   = "Riepilogo"
L.JOURNAL_RECENT    = "Ultime storie"
L.JOURNAL_NOTHING   = "Ancora nessuna storia. Va' a combinare qualche sciocchezza."
L.JOURNAL_NO_MATCH  = "Nessuna storia corrisponde alla tua ricerca."
L.JOURNAL_COUNT     = "Storie: %d / %d"
L.SECRET_NAME       = "???"
L.SECRET_DESC       = "Questa Nat non la racconta. Non ancora."

L.CAT_LEVEL   = "Il lungo lancio"
L.CAT_GOLD    = "La cassetta delle esche"
L.CAT_TRAVEL  = "Acque inesplorate"
L.CAT_CHORES  = "Lavoretti"
L.CAT_WATER   = "In riva all'acqua"
L.CAT_SPLASH  = "Grandi tuffi"
L.CAT_SURFACE = "Ritorno a galla"
L.CAT_SOCIAL  = "Compagni di pesca"
L.CAT_SILLY   = "Birichinate"
L.CAT_FLOW    = "Seguire la corrente"
L.CAT_LEGEND  = "Leggenda"

L.OPT_HEADER_SHARE   = "Condivisione"
L.OPT_HEADER_DISPLAY = "Visualizzazione e suono"
L.OPT_GROUP          = "Annunci nel gruppo"
L.OPT_GROUP_TT       = "Avvisa il tuo gruppo o la tua incursione quando ottieni una storia. Al massimo un annuncio ogni 30 secondi."
L.OPT_GUILD          = "Annunci nella gilda"
L.OPT_GUILD_TT       = "Avvisa la tua gilda quando ottieni una storia. Al massimo un annuncio ogni 30 secondi."
L.OPT_SHARE          = "Condividi il mio punteggio"
L.OPT_SHARE_TT       = "Gli altri giocatori che hanno l'addon vedono i tuoi punti e le tue morti nel tuo tooltip."
L.OPT_TOOLTIP        = "Riga nel tooltip"
L.OPT_TOOLTIP_TT     = "Mostra i punti e le morti dei giocatori che hanno l'addon nel loro tooltip."
L.OPT_SOUND          = "Suoni"
L.OPT_SOUND_TT       = "Riproduci un suono quando appare una storia: il mulinello da pesca per quasi tutte, la fanfara delle imprese per le più grandi."
L.OPT_NATSPEAKS      = "Nat parla"
L.OPT_NATSPEAKS_TT   = "Nat compare con il suo ritratto e legge ogni storia, una alla volta, mentre il suo riquadro lo aspetta. Aspetta la fine del combattimento. Clic per saltare, clic destro per farlo tacere fino alla fine delle storie in corso. Disattivato: le sue battute restano nella chat."
L.OPT_LEGACY         = "Nat commenta le tue sfide Legacy"
L.OPT_LEGACY_TT      = "Quando completi una sfida Legacy, Nat ti dice due parole: nel suo ritratto con «Nat parla», altrimenti nella chat. Le vedi solo tu."
L.OPT_MINIMAP        = "Pulsante della minimappa"
L.OPT_MINIMAP_TT     = "Mostra il pulsante del pesce sulla minimappa. Clic sinistro: il diario, clic destro: le opzioni. Trascinalo per spostarlo."
L.MINIMAP_SHOWN      = "Pulsante della minimappa visibile."
L.MINIMAP_HIDDEN     = "Pulsante della minimappa nascosto. /nat minimap lo fa tornare."
L.OPT_OPEN           = "Apri"
L.OPT_OPEN_JOURNAL   = "Diario delle storie"
L.COMPARTMENT_LEFT   = "Clic sinistro: apri il diario"
L.COMPARTMENT_RIGHT  = "Clic destro: opzioni"

L.HELP = {
    "/nat - apri il diario delle storie",
    "/nat options - apri le opzioni",
    "/nat minimap - mostra o nascondi il pulsante della minimappa",
    "/nat debug - mostra tutti i contatori e le storie più vicine",
}

L.LEGACY_QUIPS = {
    "Una sfida Legacy! Alla taverna dirò che era due volte più difficile.",
    "Ben fatto. Ora posa tutto e vieni a pescare.",
    "Un'altra vera. Sto finendo le esagerazioni.",
    "Una sfida Legacy. I tuoi nipoti ne sentiranno parlare. Da me, migliorata.",
}

T.LVL10         = { "Pesciolino", "Raggiungi il livello 10.", "Un pesciolino. Lo ributtiamo in acqua?" }
T.LVL30         = { "Bella preda", "Raggiungi il livello 30.", "Niente male. Alla taverna dirò che era più grosso." }
T.LVL60         = { "Il mostro del lago", "Raggiungi il livello 60.", "Livello 60. Alla taverna dirò 80." }
T.LVL10_NODEATH = { "Prudente, troppo prudente", "Raggiungi il livello 10 senza morire.", "Nessuno è così prudente. Bari anche a carte?" }
T.LVL20_DEATH20 = { "Cliente abituale dell'aldilà", "Raggiungi il livello 20 con almeno 20 morti.", "Venti morti, venti livelli. Scambio onesto." }
T.LEGACY1       = { "Una cosa vera, per una volta", "Completa una sfida Legacy.", "Una vera sfida Legacy? Ma guarda. Hai preso un pesce grosso." }

T.GOLD10     = { "Soldi per le esche", "Possiedi 10 monete d'oro.", "Dieci monete d'oro. Ci compri un verme coi fiocchi." }
T.GOLD100    = { "Magnate delle esche", "Possiedi 100 monete d'oro.", "Cento monete d'oro! Mi regali una canna nuova?" }
T.BROKE      = { "Al verde", "Sii di livello 20 o più con meno di 1 moneta d'argento.", "Perfino i miei vermi hanno più risparmi." }
T.SALTY_BILL = { "Conto salato", "Paga più di 10 monete d'oro di riparazioni in una volta.", "A quel prezzo mi sarei comprato una barca." }
T.BUYBACK10  = { "Pentimento dell'acquirente", "Ricompra 10 oggetti che avevi appena venduto.", "Ributtare il pesce in acqua, poi tuffarsi a riprenderlo." }

T.ZONES10   = { "Acque inesplorate", "Visita 10 zone diverse.", "Tutta quella strada... Io non mi sono mai mosso dal mio pontile." }
T.ZONES25   = { "Il giro del lago", "Visita 25 zone diverse.", "Hai visto tutto, e nemmeno un buon posto per pescare?" }
T.CAMP10    = { "Campeggiatore esperto", "Siediti a 10 fuochi da campo diversi.", "Sai di fumo. I pesci lo adorano." }
T.CAMP100   = { "Piromane certificato", "Siediti a 100 fuochi da campo diversi.", "Le missioni? Tu vieni per i marshmallow." }
T.TOURIST25 = { "Turista", "Prendi 25 voli.", "Venticinque voli, e nemmeno un pesce pescato da lassù." }

T.QUEST50   = { "Tuttofare", "Completa 50 missioni.", "Cinquanta commissioni per degli sconosciuti. Io sarei andato a pescare." }
T.QUEST250  = { "Fattorino di Azeroth", "Completa 250 missioni.", "Altri dieci fegati di cinghiale? Ti prendono in giro." }
T.QUEST1000 = { "Schiavo del punto esclamativo", "Completa 1.000 missioni.", "Un punto giallo, e corri. Come una trota verso la mosca." }
T.ABANDON10 = { "Andato a pescare", "Abbandona 10 missioni.", "Mollare le commissioni per andare a pescare. Finalmente un po' di saggezza." }
T.FULL_LOG  = { "Cesto pieno", "Riempi il registro delle missioni.", "Il tuo cesto trabocca. Hai pensato di finirne qualcuna?" }
T.HEARTH50  = { "Casalingo", "Usa la Pietra del Ritorno 50 volte.", "Sempre a tornare a casa. Come i salmoni." }
T.BINDER10  = { "L'indeciso", "Cambia 10 volte il luogo della tua Pietra del Ritorno.", "Un buon pescatore sceglie il suo posto e non si muove più." }

T.FISH1    = { "Prima abboccata", "Pesca qualcosa.", "Finalmente qualcuno con un po' di gusto." }
T.FISH100  = { "Abboccano!", "Fai 100 catture pescando.", "Cento! Forse ti lascerò avvicinare al mio posto." }
T.FISH1000 = { "Apprendista di Nat", "Fai 1.000 catture pescando.", "Ti sei guadagnato il diritto di mentire sulla taglia dei pesci." }
T.DROWN1   = { "Un sorso di troppo", "Muori annegando.", "Annegare. Che figura, per un pescatore." }

T.DEATH1      = { "Prima volta", "Muori.", "Capita ai migliori. E anche a te." }
T.DEATH25     = { "Di casa nell'aldilà", "Muori 25 volte.", "Al cimitero conoscono la tua ordinazione a memoria." }
T.DEATH100    = { "Tessera fedeltà del cimitero", "Muori 100 volte.", "La centunesima resurrezione è in omaggio." }
T.FALL1       = { "Prova di gravità", "Muori per una caduta.", "Risultato: la gravità funziona." }
T.FALL10      = { "Lezione non imparata", "Muori per una caduta 10 volte.", "La prossima volta, mira all'acqua." }
T.DING_DONG   = { "Din, don", "Muori meno di un minuto dopo aver guadagnato un livello.", "Din! Poi don. La festa è durata poco." }
T.SAME_PLAYER   = { "Ritenta, sarai più fortunato I", "Muori 2 volte in meno di 5 minuti.", "Stesso posto, stessa esca, stesso risultato." }
T.SAME_PLAYER_2 = { "Ritenta, sarai più fortunato II", "Muori 3 volte in meno di 10 minuti.", "Di questo passo consumerai la canna prima della pazienza." }
T.ALL_RED     = { "Tutto rosso", "Muori con tutto l'equipaggiamento rotto.", "È tutto rosso, anche la tua faccia. Va' da un fabbro." }

T.GHOST_RUN50       = { "Maratona del fantasma", "Recupera il tuo cadavere 50 volte.", "Conosci la strada a memoria. Non è un complimento." }
T.SPIRIT_HEALER     = { "Lascerà il segno", "Fatti resuscitare al cimitero.", "Il malessere da resurrezione. Come una sbornia, ma senza la festa." }
T.SAVED_BY_STRANGER = { "Salvato da uno sconosciuto", "Accetta la resurrezione di un giocatore fuori dal tuo gruppo.", "Qualcuno si è fermato per te. Offrigli un pesce." }

T.ROLL_1      = { "Che sfortuna", "Fai 1 su un /roll da 1 a 100.", "Uno. Perfino i pesci hanno riso." }
T.ROLL_100    = { "Mano d'oro", "Fai 100 su un /roll da 1 a 100.", "Cento! Presto, lancia la lenza prima che passi." }
T.HUGS50      = { "Abbracci gratis", "Abbraccia 50 giocatori diversi.", "Cinquanta abbracci. I pesci, loro, non ricambiano mai." }
T.NEED50      = { "L'ingordo", "Scegli «Necessità» 50 volte nei tiri per il bottino.", "Necessità? Ti servirebbero soprattutto le buone maniere." }
T.DUEL_LOSS10 = { "Duellante della domenica", "Perdi 10 duelli.", "Dieci duelli persi. Resta alla pesca, le trote non reagiscono." }
T.MAIL50      = { "Postino", "Invia 50 lettere.", "Cinquanta lettere. A me non scrive mai nessuno." }
T.FOLLOWER    = { "L'ombra", "Segui automaticamente qualcuno per 5 minuti di fila.", "Cinque minuti incollato a qualcuno. Come un anatroccolo." }

T.JUMP100   = { "Coniglio selvatico", "Salta 100 volte.", "Hop, hop, hop. Le rane reclamano i diritti d'autore." }
T.JUMP1000  = { "Molle negli stivali", "Salta 1.000 volte.", "Camminare è roba da altri, eh?" }
T.JUMP5000  = { "Gravità facoltativa", "Salta 5.000 volte.", "Perfino le rane si preoccupano." }
T.DANCE100  = { "La febbre del sabato sera", "Balla 100 volte.", "Il bardo ha chiesto una pausa." }
T.CHICKEN10 = { "Fifone", "Fai /chicken 10 volte.", "Coccodè. Molto maturo." }
T.NAKED     = { "In costume adamitico", "Togliti tutto l'equipaggiamento.", "Rivestiti. Fai scappare i pesci." }
T.BARBER5   = { "Vanitoso", "Va' dal barbiere 5 volte.", "Taglio nuovo, stessa fortuna da pescatore." }
T.IMPATIENT = { "Niente tempo per le storie", "Salta un filmato.", "Saltare una storia? Non dureresti un'ora sul mio pontile." }

T.AFKCITY     = { "Statua vivente", "Resta assente 1 ora in una zona di riposo.", "Finalmente qualcuno che ha capito la pesca." }
T.NIGHT_OWL   = { "Notte in bianco", "Gioca tra le 3 e le 5 del mattino.", "L'ora migliore per pescare. La peggiore per dormire." }
T.MARATHON    = { "La maratona", "Gioca 6 ore di fila.", "Sei ore. Perfino io ogni tanto faccio un pisolino." }
T.WELL_RESTED = { "Ben riposato", "Collegati con almeno un livello intero di esperienza da riposo.", "Riposato come una carpa la domenica." }

T.LEGEND20 = { "Leggenda del pontile", "Ottieni 20 storie.", "Alla taverna parleranno di te. Soprattutto male." }
T.LEGEND40 = { "Il preferito di Nat", "Ottieni 40 storie.", "Va bene. Puoi dividere con me il mio posto di pesca." }

-- 0.5.0 ----------------------------------------------------------------
L.CAT_OOPS              = "Lenze aggrovigliate"
L.JOURNAL_STATS         = "Statistiche"
L.STAT_MINUTES          = "%d min"
L.OPT_GUILDNEWS         = "Notizie della gilda"
L.OPT_GUILDNEWS_TT      = "Mostra nella tua chat, nella tua lingua, quando un membro della tua gilda che ha l'addon ottiene una storia. Le tue arrivano anche a loro, a meno che «Condividi il mio punteggio» sia disattivato o che gli annunci nella gilda li avvisino già."
L.OPT_REMARKS           = "Gli a parte di Nat"
L.OPT_REMARKS_TT        = "Ogni tanto Nat ti dice due parole: quando muori ancora e ancora, quando cadi o anneghi un'altra volta, o mentre peschi. Al massimo una parola ogni qualche minuto, nel suo ritratto con «Nat parla», altrimenti nella chat."
L.GUILD_NEWS_ONE        = "%s ha una nuova storia: %s"
L.GUILD_NEWS_MANY       = "%s ha %d nuove storie: %s"
L.DEBUG_HEADER          = "Versione %s, dati v%d, %d/%d storie, %d punti"
L.DEBUG_STATS           = "Contatori:"
L.DEBUG_NONE            = "nessuno per ora"
L.DEBUG_NEXT            = "Storie più vicine:"
L.STAT_DEATHS           = "Morti"
L.STAT_FALL_DEATHS      = "Morti per caduta"
L.STAT_DROWN_DEATHS     = "Annegamenti"
L.STAT_GHOST_RUNS       = "Corse da fantasma"
L.STAT_SPIRIT_RES       = "Resurrezioni al cimitero"
L.STAT_FISH             = "Catture"
L.STAT_ZONES            = "Zone visitate"
L.STAT_CAMPS            = "Fuochi da campo"
L.STAT_TAXIS            = "Voli"
L.STAT_BOOKS            = "Libri letti"
L.STAT_QUESTS           = "Missioni completate"
L.STAT_ABANDONS         = "Missioni abbandonate"
L.STAT_HEARTHS          = "Pietre del Ritorno usate"
L.STAT_BINDS            = "Cambi di locanda"
L.STAT_BUYBACKS         = "Oggetti ricomprati"
L.STAT_HUGS             = "Giocatori abbracciati"
L.STAT_NEEDS            = "Tiri «Necessità»"
L.STAT_DUEL_LOSSES      = "Duelli persi"
L.STAT_MAILS            = "Lettere inviate"
L.STAT_JUMPS            = "Salti"
L.STAT_DANCES           = "Balli"
L.STAT_CHICKENS         = "Coccodè"
L.STAT_BARBERS          = "Visite dal barbiere"
L.STAT_SNACKS           = "Spuntini senza fame"
L.STAT_WRONG_WAY        = "Direzione sbagliata"
L.STAT_OUT_OF_RANGE     = "Fuori portata"
L.STAT_BAGS_FULL        = "Borse piene"
L.STAT_NO_MANA          = "Mana insufficiente"
L.STAT_MAP_OPENS        = "Mappa del mondo aperta"
L.STAT_AFK_CITY_SECONDS = "Assente in zona di riposo"

-- Nat's asides (Core.lua picks one at random, now and then).
L.REMARKS = {
    DEATH = {
        "Ancora? Lo fai apposta.",
        "Un'altra morte. Il cimitero dovrebbe farti pagare l'affitto.",
        "Sembrava doloroso. Da qui, sembrava soprattutto divertente.",
        "Di nuovo al cimitero. Saluta tutti da parte mia.",
    },
    DEATH_AGAIN = {
        "Tre volte in dieci minuti. Hai provato a cambiare posto?",
        "Stesso errore, stesso risultato. Come lanciare la lenza in una pozzanghera.",
        "Ti direi di fare attenzione, ma sarebbe meno divertente.",
    },
    FALL = {
        "Stai ancora collaudando la gravità? Funziona sempre.",
        "Un'altra caduta. Il suolo ti ringrazia della visita.",
        "Mira all'acqua, la prossima volta. Te lo ripeto.",
    },
    DROWN = {
        "Un altro annegamento. Vuoi qualche lezione di nuoto?",
        "L'aria sta sopra l'acqua. Lo dico e basta.",
        "I pesci cominciano a prenderti in giro.",
    },
    FISH = {
        "Pazienza. Quello grosso ci sta ancora pensando.",
        "Tieni la canna più bassa. No, più bassa. Perfetto. Ora aspetta.",
        "È piccolo, questo. Dirò che era enorme.",
        "Il segreto è volerlo meno del pesce.",
        "Hai sentito quel tonfo? Era quello che è scappato.",
        "Bel posto. Non bello come il mio, ovviamente.",
    },
}

T.TOURIST100      = { "Grande viaggiatore", "Prendi 100 voli.", "Cento voli. I maestri di volo conoscono il tuo nome." }
T.BOOKS25         = { "Topo di biblioteca", "Leggi 25 libri, placche o lettere diversi.", "Venticinque libri, e nemmeno uno sulla pesca che valga qualcosa." }
T.FISH_CAPITAL    = { "Pescatore di città", "Pesca qualcosa in una capitale.", "I pesci di città. Grassi, ma diffidenti." }
T.FATIGUE         = { "Nat ha detto che era di là", "Nuota al largo fino all'affaticamento.", "Ho detto che i pesci grossi stanno al largo. Non che dovevi andarci a nuoto." }
T.VISIT_NAT       = { "Finalmente un pubblico", "Incontra Nat Pagle di persona.", "Hai fatto tutta questa strada? Siediti, che ti racconto di quello che è scappato." }
T.SOFT_LANDING    = { "Atterraggio morbido", "Sopravvivi a una caduta con meno del 5% della salute.", "La gravità ti ha mancato. Di poco." }
T.HOT_FEET        = { "Pediluvio", "Subisci danni da fuoco nella lava o in un fuoco, fuori dal combattimento.", "Un pediluvio. Nella lava. Audace." }
T.GREY_KILLER     = { "L'umiliazione", "Muori contro un mostro di livello grigio per te.", "Quello non si stava nemmeno impegnando." }
T.HOGGER          = { "Hogger ti saluta", "Fatti uccidere da Hogger.", "Hogger. Tutti hanno una storia con Hogger. La tua è corta." }
T.AFK_DEATH       = { "Morte da pisolino", "Muori mentre sei assente.", "Che pace. Come un pisolino che non finisce mai." }
T.QUICK_REDEATH   = { "Ritorno lampo", "Muori di nuovo meno di 10 secondi dopo il ritorno in vita.", "Già di ritorno? Hai dimenticato qualcosa?" }
T.CHARM_NPC       = { "Operazione seduzione", "Fai /kiss o /dance davanti a un personaggio non giocante.", "Non ha nemmeno battuto ciglio. Non lo fanno mai." }
T.SNACK50         = { "Lo spuntino", "Mangia 50 volte con la salute al massimo.", "Niente fame, niente ferite, e mangi lo stesso. Un vero pescatore." }
T.WRONG_WAY100    = { "Dalla parte sbagliata", "Fatti dire 100 volte che guardi nella direzione sbagliata.", "Anch'io ho lanciato dal lato sbagliato della barca. Una volta. Ho pescato il mio cappello." }
T.OUT_OF_RANGE500 = { "Appena fuori portata", "Fatti dire 500 volte che il bersaglio è fuori portata.", "Lancia più vicino. O compra una canna più lunga." }
T.BAGS_FULL100    = { "La gazza ladra", "Fatti dire 100 volte che la tua borsa è piena.", "Vendi i sassi. Lo so che hai tenuto i sassi." }
T.NO_MANA250      = { "A secco", "Fatti dire 250 volte che non hai abbastanza mana.", "Bevi qualcosa. Acqua, possibilmente. Del lago, idealmente." }
T.MAP500          = { "Senza bussola", "Apri la mappa del mondo 500 volte.", "Cinquecento occhiate alla mappa. Io seguo il fiume." }
T.LEGEND60        = { "Signore del lago", "Ottieni 60 storie.", "Sessanta storie. Va bene. Avrai la mia canna quando non ci sarò più. Non prima." }

ns.AddLines(T, {
    LVL10 = "Livello dieci. La mia esca ha più esperienza di te.",
    LVL30 = "Trenta. Cominci ad assomigliare a una bella preda.",
    LVL60 = "Sessanta. Più niente da imparare. Tranne la pesca.",
    LVL10_NODEATH = "Nemmeno una morte. Al cimitero si sentono trascurati.",
    LVL20_DEATH20 = "Una morte per livello. Che organizzazione.",
    LEGACY1 = "Una vera impresa. Dammi il tempo di trovare cosa esagerare.",
    GOLD10 = "Dieci monete d'oro. Non spenderle tutte nella stessa esca.",
    GOLD100 = "Cento monete d'oro. I goblin le fiutano già.",
    BROKE = "Nemmeno un soldo. Almeno nessuno ti deruberà.",
    SALTY_BILL = "La tua armatura mangia meglio di me.",
    BUYBACK10 = "Venduto, rimpianto, ricomprato. Il mercante ti adora.",
    ZONES10 = "Dieci zone. E quanti pontili? Nessuno, scommetto.",
    ZONES25 = "I tuoi stivali ne hanno viste più della mia barca.",
    CAMP10 = "Dieci fuochi da campo. Almeno il pesce l'hai portato?",
    CAMP100 = "Cento fuochi. Le guardie forestali hanno un fascicolo su di te.",
    TOURIST25 = "Venticinque voli. E ha fatto tutto l'uccello.",
    TOURIST100 = "Da lassù vedevi tutti i pesci. Hai guardato? No.",
    BOOKS25 = "I topi di biblioteca sono pessime esche. Troppo secchi.",
    QUEST50 = "Cinquanta missioni. Nemmeno una che diceva «va' a pescare».",
    QUEST250 = "Duecentocinquanta favori. Almeno ti dicono grazie?",
    QUEST1000 = "Mille missioni. Azeroth ti deve una vacanza. Vieni a prenderla sul mio pontile.",
    ABANDON10 = "Mi piace la gente che sa cosa conta.",
    FULL_LOG = "Quaranta promesse alla volta. Audace.",
    HEARTH50 = "Cinquanta ritorni a casa. Il tuo locandiere comincia a preoccuparsi.",
    BINDER10 = "I pesci non traslocano. Perché tu sì?",
    FISH1 = "Prima cattura. Incorniciala. O mangiala.",
    FISH100 = "Cento pesci. Ora ti dai delle arie.",
    FISH1000 = "Mille. Va bene. Puoi chiamarmi Nat.",
    DROWN1 = "L'acqua deve restare fuori. Prendi nota.",
    FISH_CAPITAL = "Non mangiarlo. Non sai da dove viene.",
    FATIGUE = "Torna indietro. La costa è la parte che non è bagnata.",
    VISIT_NAT = "Occhio al fango. E al mio posto.",
    DEATH1 = "Prima morte. La corsa del ritorno tempra il carattere.",
    DEATH25 = "Ormai dai del tu all'angelo del cimitero.",
    DEATH100 = "Cento morti. Il cimitero è casa tua.",
    FALL1 = "Ha vinto il suolo. Vince spesso.",
    FALL10 = "La gravità comincia a prenderla sul personale.",
    DING_DONG = "Un livello e una tomba in un minuto. Efficiente.",
    SAME_PLAYER = "Due volte in cinque minuti. Il mostro vuole un autografo.",
    SAME_PLAYER_2 = "Non è più sfortuna, è un passatempo.",
    ALL_RED = "È tutto rotto, orgoglio compreso.",
    SOFT_LANDING = "Rimbalzi meglio del mio galleggiante.",
    HOT_FEET = "Lì dentro non ci sono pesci. Ho controllato. Una volta.",
    GREY_KILLER = "Alla taverna diranno che era un élite.",
    HOGGER = "La prossima volta porta degli amici. O un bastone più grosso.",
    AFK_DEATH = "La prossima volta fai il pisolino pescando. È più sicuro.",
    GHOST_RUN50 = "Potresti farlo a occhi chiusi. Non farlo.",
    SPIRIT_HEALER = "Dieci minuti di debolezza. Approfittane per pescare.",
    SAVED_BY_STRANGER = "Uno sconosciuto gentile. Più raro di una carpa dorata.",
    QUICK_REDEATH = "L'angelo del cimitero non ha fatto in tempo a rimettersi seduto.",
    ROLL_1 = "Anche i dadi hanno le loro giornate storte.",
    ROLL_100 = "Non sprecarlo per il bottino. Scommetti sui pesci.",
    HUGS50 = "Cinquanta abbracci. I locandieri spettegolano.",
    NEED50 = "Le tue borse devono essere senza fondo.",
    DUEL_LOSS10 = "Dieci sconfitte. Regali vittorie a tutti.",
    MAIL50 = "Le poste dovrebbero assumerti.",
    FOLLOWER = "Cinque minuti col pilota automatico. Almeno il panorama era bello?",
    CHARM_NPC = "Una volta ci ho provato con un murloc. Mai più.",
    JUMP100 = "Cento salti. Il suolo si sente trascurato.",
    JUMP1000 = "Le tue ginocchia mi scriveranno.",
    JUMP5000 = "Cinquemila. Hai pensato di diventare un salmone?",
    DANCE100 = "Cento balli. E nemmeno uno con me.",
    CHICKEN10 = "Le vere galline sono offese.",
    NAKED = "I murloc arrossiscono.",
    BARBER5 = "I pesci continueranno a non riconoscerti.",
    IMPATIENT = "Qualcuno ci ha lavorato sodo. Probabilmente.",
    SNACK50 = "Tieni un po' di pane per le anatre.",
    WRONG_WAY100 = "Il pesce è davanti a te. Di solito.",
    OUT_OF_RANGE500 = "Il pesce nuota sempre appena oltre il punto dove cade la tua lenza.",
    BAGS_FULL100 = "Un vero pescatore ributta in acqua i vecchi stivali.",
    NO_MANA250 = "Anche i vermi si riposano tra un lancio e l'altro.",
    MAP500 = "La X segna il punto. Il punto è un pontile. Il mio.",
    AFKCITY = "Un'ora senza muoverti. Saresti un airone eccellente.",
    NIGHT_OWL = "Va' a dormire. I pesci saranno ancora qui domani.",
    MARATHON = "Sei ore. Bevi dell'acqua. Non quella del lago.",
    WELL_RESTED = "Tutto quel riposo. Ora va' a sprecarlo.",
    LEGEND20 = "Venti storie. Mi basterà esagerarne metà.",
    LEGEND40 = "Quaranta storie. Mi fai metà del lavoro.",
    LEGEND60 = "Nemmeno io avrei potuto inventare le tue storie.",
})

-- 0.6.0: tales the game's own statistics tell (Core.lua) ---------------
L.STAT_KILLS            = "Creature uccise"
L.STAT_DUNGEONS         = "Spedizioni concluse"
L.STAT_AUCTIONS         = "Oggetti messi all'asta"
L.STAT_WAVES            = "Saluti con la mano"
L.STAT_DRINKS           = "Bevande"
L.STAT_CRITTERS         = "Animaletti uccisi"
L.STAT_DUNGEON_DEATHS   = "Morti nelle spedizioni"
L.STAT_FACTIONS         = "Fazioni incontrate"
L.STAT_BANDAGES         = "Bende usate"
L.STAT_AUCTION_BUYS     = "Acquisti all'asta"
T.KILLS1000   = { "Sfoltire il branco", "Uccidi 1.000 creature.", "Mille. E nemmeno un pesce tra loro. Che spreco." }
T.KILLS10000  = { "Diecimila in meno", "Uccidi 10.000 creature.", "Diecimila. Da qualche parte, un becchino si compra una pala più grande." }
T.VANCLEEF    = { "Una nave in una miniera", "Sconfiggi Edwin VanCleef nelle Miniere della Morte.", "Una nave. In una miniera. E poi dicono che le MIE storie sono esagerate." }
T.DUNGEONS5   = { "Immersione profonda", "Sconfiggi l'ultimo boss di 5 spedizioni diverse.", "Cinque spedizioni. Buie, umide, e nemmeno un pesce decente." }
T.DUNGEONS10  = { "Topo di caverna", "Sconfiggi l'ultimo boss di 10 spedizioni diverse.", "Dieci spedizioni. Hai visto più grotte di un pesce di caverna." }
T.DUNGEONS20  = { "Signore degli abissi", "Sconfiggi l'ultimo boss di 20 spedizioni diverse.", "Venti spedizioni. Io ci sono entrato una volta. Mi sono nascosto nella barca." }
T.AUCTION100  = { "Bancarella al mercato", "Metti 100 oggetti all'asta.", "Cento aste. I goblin dicono che porti bene agli affari." }
T.AUCTION1000 = { "Goblin nel cuore", "Metti 1.000 oggetti all'asta.", "Mille aste. Toccati le orecchie. Non stanno diventando a punta?" }
T.WAVE100     = { "Saluto amichevole", "Saluta con la mano 100 volte.", "Cento saluti. Qualcuno ha perfino risposto." }
T.WAVE1000    = { "Guardiano del faro", "Saluta con la mano 1.000 volte.", "Mille saluti. Il braccio che saluta è più forte di quello che tiene la spada." }
T.DRINK500    = { "Cliente fisso della taverna", "Bevi 500 volte.", "Cinquecento bevute. E nemmeno un giro per il vecchio Nat?" }
T.CRITTER50   = { "Nessun coniglio è al sicuro", "Uccidi 50 animaletti.", "Cinquanta animaletti. Che ti hanno fatto gli scoiattoli?" }
T.DUNGEON_DEATH25 = { "La palla al piede", "Muori 25 volte nelle spedizioni.", "Venticinque morti sottoterra. Il tuo gruppo deve adorarti." }
T.FACTIONS25      = { "Amico di tutti", "Incontra 25 fazioni.", "Venticinque fazioni. E nemmeno un circolo di pesca." }
T.BANDAGE50       = { "Rattoppato", "Usa 50 bende.", "Cinquanta bende. Ormai sei più lino che carne." }
T.AUCTION_BUY100  = { "Le mani bucate", "Compra 100 oggetti all'asta.", "Cento acquisti. Hai mai pensato di pescarti il pesce da solo?" }
ns.AddLines(T, {
    KILLS1000 = "Lasciane un po' anche agli altri.",
    KILLS10000 = "Dove passi tu, Azeroth diventa più silenziosa.",
    VANCLEEF = "Hai almeno cercato attrezzi da pesca nella stiva?",
    DUNGEONS5 = "La prossima volta porta una canna. I laghi sotterranei riservano sorprese.",
    DUNGEONS10 = "Dieci boss, dieci borse di bottino. C'era qualche esca?",
    DUNGEONS20 = "Venti boss. Io ne ho sconfitto solo uno: un'anguilla molto testarda.",
    AUCTION100 = "Vendi esche. Le esche si vendono sempre.",
    AUCTION1000 = "Un rame in meno degli altri. Il trucco più vecchio del mondo.",
    WAVE100 = "Attento, spaventi i pesci.",
    WAVE1000 = "Nemmeno la marea saluta quanto te.",
    DRINK500 = "Anche l'acqua conta. Ho controllato. Deludente.",
    CRITTER50 = "I conigli parlano di te. Sottovoce.",
    DUNGEON_DEATH25 = "La prossima volta, lascia andare avanti il tank.",
    FACTIONS25 = "Attento. Ce n'è sempre una che finisce per odiarti.",
    BANDAGE50 = "Ai miei tempi si usavano le alghe.",
    AUCTION_BUY100 = "I goblin ti salutano quando ti vedono arrivare.",
})
