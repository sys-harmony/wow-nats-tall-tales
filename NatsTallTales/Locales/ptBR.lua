-- Nat's Tall Tales - Locales: Português do Brasil
local ADDON, ns = ...
if GetLocale() ~= "ptBR" then return end
local L, T = ns.L, ns.TEXT

L.ADDON_NAME        = "As histórias de pescador do Nat"
L.TOAST_HEADER      = "Nat conta..."
L.NAT_NAME          = "Nat Pagle"
L.NAT_HINT_SKIP     = "Clique: pular"
L.NAT_HINT_QUIET    = "Clique direito: Nat fica quieto nas histórias restantes"
L.ANNOUNCE          = "[Nat conta] %s: %s"
L.TOOLTIP_LINE      = "Histórias do Nat: %d pts - %d mortes"
L.TOOLTIP_LINE_ONE  = "Histórias do Nat: %d pts - %d morte"
L.QUOTE             = "Nat: \"%s\""
L.POINTS            = "%d pontos"
L.PROGRESS          = "%s / %s"
L.DATE_FORMAT       = "%d/%m/%Y"
L.FIRST_RUN         = "%d histórias já obtidas, %d pontos. Seu diário: /nat"

L.JOURNAL_SUMMARY   = "Resumo"
L.JOURNAL_RECENT    = "Últimas histórias"
L.JOURNAL_NOTHING   = "Nenhuma história ainda. Vá fazer alguma besteira."
L.JOURNAL_NO_MATCH  = "Nenhuma história corresponde à sua busca."
L.JOURNAL_COUNT     = "Histórias: %d / %d"
L.SECRET_NAME       = "???"
L.SECRET_DESC       = "Essa o Nat não conta. Ainda não."

L.CAT_LEVEL   = "O longo arremesso"
L.CAT_GOLD    = "A caixa de iscas"
L.CAT_TRAVEL  = "Águas desconhecidas"
L.CAT_CHORES  = "Bicos"
L.CAT_WATER   = "À beira d'água"
L.CAT_SPLASH  = "Grandes mergulhos"
L.CAT_SURFACE = "De volta à superfície"
L.CAT_SOCIAL  = "Parceiros de pesca"
L.CAT_SILLY   = "Besteiras"
L.CAT_FLOW    = "Ao sabor da correnteza"
L.CAT_LEGEND  = "Lenda"

L.OPT_HEADER_SHARE   = "Compartilhar"
L.OPT_HEADER_DISPLAY = "Exibição e som"
L.OPT_GROUP          = "Anúncios no grupo"
L.OPT_GROUP_TT       = "Avisar seu grupo ou raide quando você obtiver uma história. No máximo um anúncio a cada 30 segundos."
L.OPT_GUILD          = "Anúncios na guilda"
L.OPT_GUILD_TT       = "Avisar sua guilda quando você obtiver uma história. No máximo um anúncio a cada 30 segundos."
L.OPT_SHARE          = "Compartilhar minha pontuação"
L.OPT_SHARE_TT       = "Outros jogadores com o addon veem seus pontos e mortes na sua dica de ferramenta."
L.OPT_TOOLTIP        = "Linha na dica de ferramenta"
L.OPT_TOOLTIP_TT     = "Mostrar os pontos e mortes dos jogadores com o addon na dica de ferramenta deles."
L.OPT_SOUND          = "Sons"
L.OPT_SOUND_TT       = "Tocar um som quando uma história aparecer: o molinete de pesca para a maioria, a fanfarra de conquistas para as grandes."
L.OPT_NATSPEAKS      = "Nat fala"
L.OPT_NATSPEAKS_TT   = "Nat aparece com seu retrato e lê cada história, uma de cada vez, enquanto o banner dela espera por ele. Ele espera o fim do combate. Clique para pular, clique direito para silenciá-lo nas histórias restantes. Desativado: suas frases ficam no chat."
L.OPT_LEGACY         = "Nat comenta seus desafios Legacy"
L.OPT_LEGACY_TT      = "Quando você conclui um desafio Legacy, o Nat tem algo a dizer: no retrato dele com \"Nat fala\", senão no seu chat. Só você vê."
L.OPT_MINIMAP        = "Botão do minimapa"
L.OPT_MINIMAP_TT     = "Mostrar o botão do peixe no minimapa. Clique esquerdo abre o diário, clique direito as opções. Arraste para mover."
L.MINIMAP_SHOWN      = "Botão do minimapa visível."
L.MINIMAP_HIDDEN     = "Botão do minimapa oculto. /nat minimap traz ele de volta."
L.OPT_OPEN           = "Abrir"
L.OPT_OPEN_JOURNAL   = "Diário de histórias"
L.COMPARTMENT_LEFT   = "Clique esquerdo: abrir o diário"
L.COMPARTMENT_RIGHT  = "Clique direito: opções"

L.HELP = {
    "/nat - abrir o diário de histórias",
    "/nat options - abrir as opções",
    "/nat minimap - mostrar ou ocultar o botão do minimapa",
    "/nat debug - mostrar todos os contadores e as histórias mais próximas",
}

L.LEGACY_QUIPS = {
    "Um desafio Legacy! Na taverna, vou dizer que foi duas vezes mais difícil.",
    "Muito bem. Agora larga isso e vem pescar.",
    "Mais um de verdade. Estou ficando sem exageros.",
    "Um desafio Legacy. Seus netos vão ouvir falar disso. Por mim, caprichado.",
}

T.LVL10         = { "Lambari", "Alcance o nível 10.", "Um lambari. Vamos devolver pro rio?" }
T.LVL30         = { "Bela pescaria", "Alcance o nível 30.", "Nada mal. Na taverna, vou dizer que era maior." }
T.LVL60         = { "O monstro do lago", "Alcance o nível 60.", "Nível 60. Na taverna, vou dizer 80." }
T.LVL10_NODEATH = { "Cuidadoso demais", "Alcance o nível 10 sem morrer.", "Ninguém é tão cuidadoso. Você também rouba no baralho?" }
T.LVL20_DEATH20 = { "Freguês do além", "Alcance o nível 20 com pelo menos 20 mortes.", "Vinte mortes, vinte níveis. Troca justa." }
T.LEGACY1       = { "Algo de verdade, pra variar", "Conclua um desafio Legacy.", "Um desafio Legacy de verdade? Ora, vejam só. Você fisgou um dos grandes." }

T.GOLD10     = { "Dinheiro da isca", "Tenha 10 de ouro.", "Dez de ouro. Dá pra comprar uma minhoca de primeira." }
T.GOLD100    = { "Magnata da isca", "Tenha 100 de ouro.", "Cem de ouro! Vai me dar uma vara nova?" }
T.BROKE      = { "Liso", "Esteja no nível 20 ou mais com menos de 1 de prata.", "Até minhas minhocas têm mais economias." }
T.SALTY_BILL = { "Conta salgada", "Pague mais de 10 de ouro num único reparo.", "Por esse preço, eu teria comprado um barco." }
T.BUYBACK10  = { "Arrependimento de comprador", "Recompre 10 itens que você tinha acabado de vender.", "Soltar o peixe e depois pular na água atrás dele." }

T.ZONES10   = { "Águas desconhecidas", "Visite 10 zonas diferentes.", "Tanta caminhada. Eu nunca saí do meu píer." }
T.ZONES25   = { "A volta do lago", "Visite 25 zonas diferentes.", "Viu de tudo e nenhum bom pesqueiro?" }
T.CAMP10    = { "Campista experiente", "Sente-se em 10 fogueiras diferentes.", "Você está cheirando a fumaça. Os peixes adoram." }
T.CAMP100   = { "Piromaníaco certificado", "Sente-se em 100 fogueiras diferentes.", "Missões? Você vem pelos marshmallows." }
T.TOURIST25 = { "Turista", "Faça 25 voos.", "Vinte e cinco voos e nenhum peixe pescado lá de cima." }

T.QUEST50   = { "Faz-tudo", "Entregue 50 missões.", "Cinquenta tarefas para estranhos. Eu teria ido pescar." }
T.QUEST250  = { "Leva e traz", "Entregue 250 missões.", "Mais dez fígados de javali? Estão te fazendo de bobo." }
T.QUEST1000 = { "Escravo do ponto de exclamação", "Entregue 1.000 missões.", "Viu uma marca amarela, saiu correndo. Igual truta atrás da mosca." }
T.ABANDON10 = { "Fui pescar", "Abandone 10 missões.", "Largar as tarefas e ir pescar. Finalmente, sabedoria." }
T.FULL_LOG  = { "Samburá cheio", "Tenha o registro de missões cheio.", "Seu samburá está transbordando. Já pensou em terminar algumas?" }
T.HEARTH50  = { "Caseiro", "Use sua pedra de regresso 50 vezes.", "Sempre voltando pra casa. Igual salmão." }
T.BINDER10  = { "O indeciso", "Mude 10 vezes o destino da sua pedra de regresso.", "Um bom pescador escolhe o seu lugar e não sai mais dali." }

T.FISH1    = { "Primeira fisgada", "Pesque alguma coisa.", "Finalmente alguém com bom gosto." }
T.FISH100  = { "Tá mordendo!", "Pesque 100 coisas.", "Cem! Talvez eu deixe você chegar perto do meu pesqueiro." }
T.FISH1000 = { "Aprendiz do Nat", "Pesque 1.000 coisas.", "Você ganhou o direito de mentir sobre o tamanho dos peixes." }
T.DROWN1   = { "Engoliu o lago", "Morra afogado.", "Morrer afogado. Pega mal pra um pescador." }

T.DEATH1      = { "A primeira vez", "Morra.", "Acontece com os melhores. E com você." }
T.DEATH25     = { "Freguês do Curandeiro Espiritual", "Morra 25 vezes.", "Ele já sabe o seu pedido de cor." }
T.DEATH100    = { "Cartão fidelidade do cemitério", "Morra 100 vezes.", "A 101ª ressurreição é por conta da casa." }
T.FALL1       = { "Teste de gravidade", "Morra de queda.", "Resultado: a gravidade funciona." }
T.FALL10      = { "Não aprendeu a lição", "Morra de queda 10 vezes.", "Na próxima, mira na água." }
T.DING_DONG   = { "Ding, dong", "Morra menos de um minuto depois de subir de nível.", "Ding! Depois dong. Festa curta." }
T.SAME_PLAYER   = { "Mesmo jogador, novo arremesso I", "Morra duas vezes em menos de 5 minutos.", "Mesmo lugar, mesma isca, mesmo resultado." }
T.SAME_PLAYER_2 = { "Mesmo jogador, novo arremesso II", "Morra 3 vezes em menos de 10 minutos.", "Nesse ritmo, você vai gastar a vara antes da paciência." }
T.ALL_RED     = { "Tudo no vermelho", "Morra com todo o seu equipamento quebrado.", "Tudo vermelho, até a sua cara. Vai ver um ferreiro." }

T.GHOST_RUN50       = { "Maratona do fantasma", "Recupere seu corpo 50 vezes.", "Você sabe o caminho de cor. Isso não é um elogio." }
T.SPIRIT_HEALER     = { "Isso vai deixar marca", "Deixe o Curandeiro Espiritual ressuscitar você.", "Mal da ressurreição. Igual ressaca, mas sem a festa." }
T.SAVED_BY_STRANGER = { "Salvo por um estranho", "Aceite uma ressurreição de um jogador fora do seu grupo.", "Alguém parou por você. Paga um peixe pra ele." }

T.ROLL_1      = { "Azar", "Tire 1 no /rolar.", "Um. Até os peixes riram." }
T.ROLL_100    = { "Mão de ouro", "Tire 100 no /rolar.", "Cem! Rápido, joga a linha antes que passe." }
T.HUGS50      = { "Abraços grátis", "Abrace 50 jogadores diferentes.", "Cinquenta abraços. Peixe nunca abraça de volta, sabia?" }
T.NEED50      = { "Preciso de tudo", "Role Necessidade 50 vezes no saque.", "Necessidade? Você precisa é de educação." }
T.DUEL_LOSS10 = { "Duelista de domingo", "Perca 10 duelos.", "Dez duelos perdidos. Fica na pesca, truta não revida." }
T.MAIL50      = { "Carteiro", "Envie 50 cartas.", "Cinquenta cartas. Ninguém nunca me escreve." }
T.FOLLOWER    = { "Seguindo a correnteza", "Siga alguém automaticamente por 5 minutos seguidos.", "Cinco minutos atrás de alguém. Igual patinho." }

T.JUMP100   = { "Pulo de coelho", "Pule 100 vezes.", "Hop, hop, hop. Os sapos querem os passos de volta." }
T.JUMP1000  = { "Molas nas botas", "Pule 1.000 vezes.", "Andar é coisa dos outros, né?" }
T.JUMP5000  = { "Gravidade opcional", "Pule 5.000 vezes.", "Até os sapos estão preocupados." }
T.DANCE100  = { "Embalos de sábado à noite", "Dance 100 vezes.", "O bardo pediu um intervalo." }
T.CHICKEN10 = { "Galinha medrosa", "Use /galinha 10 vezes.", "Có có. Muito maduro." }
T.NAKED     = { "Como veio ao mundo", "Tire todo o seu equipamento.", "Vai se vestir. Você está espantando os peixes." }
T.BARBER5   = { "Vaidoso", "Vá 5 vezes ao barbeiro.", "Corte novo, a mesma sorte de pescador." }
T.IMPATIENT = { "Sem tempo pra histórias", "Pule uma cinemática.", "Pular uma história? No meu píer você não aguentaria uma hora." }

T.AFKCITY     = { "Estátua viva", "Passe 1 hora ausente numa área de descanso.", "Finalmente alguém que entende de pesca." }
T.NIGHT_OWL   = { "Coruja", "Jogue entre 3 e 5 da manhã.", "A melhor hora pra pescar. A pior pra dormir." }
T.MARATHON    = { "A longa jornada", "Jogue 6 horas numa única sessão.", "Seis horas. Até eu tiro um cochilo de vez em quando." }
T.WELL_RESTED = { "Bem descansado", "Entre no jogo com pelo menos um nível inteiro de experiência de descanso.", "Descansado feito carpa num domingo preguiçoso." }

T.LEGEND20 = { "Lenda do píer", "Obtenha 20 histórias.", "Vão falar de você na taverna. Quase sempre mal." }
T.LEGEND40 = { "O queridinho do Nat", "Obtenha 40 histórias.", "Tá bom, garoto. Pode dividir meu pesqueiro comigo." }

-- 0.5.0 ----------------------------------------------------------------
L.CAT_OOPS              = "Linhas embaraçadas"
L.JOURNAL_STATS         = "Estatísticas"
L.STAT_MINUTES          = "%d min"
L.OPT_GUILDNEWS         = "Novidades da guilda"
L.OPT_GUILDNEWS_TT      = "Mostra no seu chat, no seu idioma, quando alguém da guilda com o addon ganha uma história. As suas também chegam a eles, a não ser que \"Compartilhar minha pontuação\" esteja desligado ou os anúncios na guilda já contem."
L.OPT_REMARKS           = "Os comentários do Nat"
L.OPT_REMARKS_TT        = "De vez em quando o Nat solta uma: quando você morre de novo e de novo, cai ou se afoga mais uma vez, ou enquanto pesca. No máximo uma a cada poucos minutos, no retrato dele com \"Nat fala\", senão no seu chat."
L.GUILD_NEWS_ONE        = "%s tem uma história nova: %s"
L.GUILD_NEWS_MANY       = "%s tem %d histórias novas: %s"
L.DEBUG_HEADER          = "Versão %s, dados v%d, %d/%d histórias, %d pontos"
L.DEBUG_STATS           = "Contadores:"
L.DEBUG_NONE            = "nenhum ainda"
L.DEBUG_NEXT            = "Histórias mais próximas:"
L.STAT_DEATHS           = "Mortes"
L.STAT_FALL_DEATHS      = "Mortes por queda"
L.STAT_DROWN_DEATHS     = "Afogamentos"
L.STAT_GHOST_RUNS       = "Corridas de fantasma"
L.STAT_SPIRIT_RES       = "Ressurreições do Curandeiro Espiritual"
L.STAT_FISH             = "Capturas"
L.STAT_ZONES            = "Zonas visitadas"
L.STAT_CAMPS            = "Fogueiras"
L.STAT_TAXIS            = "Voos"
L.STAT_BOOKS            = "Livros lidos"
L.STAT_QUESTS           = "Missões entregues"
L.STAT_ABANDONS         = "Missões abandonadas"
L.STAT_HEARTHS          = "Usos da Pedra de Regresso"
L.STAT_BINDS            = "Mudanças de lar"
L.STAT_BUYBACKS         = "Itens recomprados"
L.STAT_HUGS             = "Jogadores abraçados"
L.STAT_NEEDS            = "Rolagens de Necessidade"
L.STAT_DUEL_LOSSES      = "Duelos perdidos"
L.STAT_MAILS            = "Cartas enviadas"
L.STAT_JUMPS            = "Pulos"
L.STAT_DANCES           = "Danças"
L.STAT_CHICKENS         = "Galinhas"
L.STAT_BARBERS          = "Idas ao barbeiro"
L.STAT_SNACKS           = "Lanches sem fome"
L.STAT_WRONG_WAY        = "Virado para o lado errado"
L.STAT_OUT_OF_RANGE     = "Fora de alcance"
L.STAT_BAGS_FULL        = "Bolsas cheias"
L.STAT_NO_MANA          = "Mana insuficiente"
L.STAT_MAP_OPENS        = "Mapa-múndi aberto"
L.STAT_AFK_CITY_SECONDS = "Ausente em áreas de descanso"

-- Nat's asides (Core.lua picks one at random, now and then).
L.REMARKS = {
    DEATH = {
        "De novo? Você está fazendo de propósito.",
        "Morto de novo. O cemitério devia cobrar aluguel.",
        "Essa pareceu doer. Daqui, pareceu mais engraçada.",
        "De volta ao Curandeiro Espiritual. Manda um abraço meu.",
    },
    DEATH_AGAIN = {
        "Três vezes em dez minutos. Que tal outro lugar?",
        "Mesmo erro, mesmo resultado. Igual pescar numa poça.",
        "Eu diria para tomar cuidado, mas aí perde a graça.",
    },
    FALL = {
        "Ainda testando a gravidade? Ainda funciona.",
        "Caiu de novo. O chão agradece a visita.",
        "Mire na água da próxima vez. Eu vivo dizendo.",
    },
    DROWN = {
        "Afogado de novo. Quer aula de natação?",
        "O ar fica em cima da água. Só lembrando.",
        "Os peixes estão começando a rir de você.",
    },
    FISH = {
        "Paciência. O grandão ainda está pensando.",
        "Segura a vara mais baixo. Não, mais. Perfeito. Agora espera.",
        "Esse é pequeno. Vou dizer que era enorme.",
        "O segredo é querer menos que o peixe.",
        "Ouviu esse barulho na água? Era o que escapou.",
        "Bom lugar. Não tão bom quanto o meu, claro.",
    },
}

T.TOURIST100      = { "Passageiro frequente", "Faça 100 voos.", "Cem voos. Os mestres de voo já sabem o seu nome." }
T.BOOKS25         = { "Rato de biblioteca", "Leia 25 livros, placas ou cartas diferentes.", "Vinte e cinco livros e nenhum sobre pesca que valha um cobre." }
T.FISH_CAPITAL    = { "Pescador da cidade", "Pesque alguma coisa numa capital.", "Peixe de cidade. Gordo, mas desconfiado." }
T.FATIGUE         = { "O Nat disse que era pra lá", "Nade mar adentro até bater a fadiga.", "Eu disse que os grandes ficavam lá longe. Não disse para ir nadando." }
T.VISIT_NAT       = { "Enfim, plateia", "Conheça Nat Pagle pessoalmente.", "Veio até aqui? Senta aí, que eu conto daquele que escapou." }
T.SOFT_LANDING    = { "Pouso suave", "Sobreviva a uma queda com menos de 5% da vida.", "A gravidade errou. Por pouco." }
T.HOT_FEET        = { "Pé quente", "Sofra dano de fogo da lava ou de uma fogueira fora de combate.", "Escalda-pés. Na lava. Corajoso." }
T.GREY_KILLER     = { "Humilhado", "Morra para um monstro de nível cinza para você.", "Esse nem estava se esforçando." }
T.HOGGER          = { "Hogger mandou um oi", "Seja morto pelo Hogger.", "Hogger. Todo mundo tem uma história com o Hogger. A sua é curta." }
T.AFK_DEATH       = { "Morreu dormindo", "Morra enquanto está ausente.", "Tranquilo. Como uma soneca que nunca acaba." }
T.QUICK_REDEATH   = { "Volta expressa", "Morra de novo menos de 10 segundos depois de voltar à vida.", "Já voltou? Esqueceu alguma coisa?" }
T.CHARM_NPC       = { "Ofensiva de charme", "Use /beijar ou /dançar diante de um personagem não jogador.", "Nem piscou. Eles nunca piscam." }
T.SNACK50         = { "Segundo café da manhã", "Coma 50 vezes com a vida cheia.", "Sem fome, sem ferida, e comendo mesmo assim. Um pescador de verdade." }
T.WRONG_WAY100    = { "Do lado errado", "Ouça 100 vezes que está virado para o lado errado.", "Uma vez lancei do lado errado do barco. Pesquei meu chapéu." }
T.OUT_OF_RANGE500 = { "Quase no alcance", "Ouça 500 vezes que o alvo está fora de alcance.", "Lança mais perto. Ou compra uma vara maior." }
T.BAGS_FULL100    = { "Pega-ladra", "Ouça 100 vezes que suas bolsas estão cheias.", "Vende as pedras. Eu sei que você guardou as pedras." }
T.NO_MANA250      = { "Na reserva", "Ouça 250 vezes que não tem mana suficiente.", "Bebe alguma coisa. Água, de preferência. Do lago, de preferência ainda." }
T.MAP500          = { "Sempre perdido", "Abra o mapa-múndi 500 vezes.", "Quinhentas olhadas no mapa. Eu só sigo o rio." }
T.LEGEND60        = { "Senhor do lago", "Ganhe 60 histórias.", "Sessenta histórias. Tá bom. Minha vara é sua quando eu me for. Antes, não." }

ns.AddLines(T, {
    LVL10 = "Nível dez. Minha isca tem mais experiência.",
    LVL30 = "Trinta. Está começando a parecer uma boa captura.",
    LVL60 = "Sessenta. Não falta mais nada pra aprender. Só pescar.",
    LVL10_NODEATH = "Nenhuma morte. O Curandeiro Espiritual se sente esquecido.",
    LVL20_DEATH20 = "Uma morte por nível. Muito organizado.",
    LEGACY1 = "Um feito de verdade. Me dá um tempo pra achar o que exagerar.",
    GOLD10 = "Dez de ouro. Não gasta tudo na mesma isca.",
    GOLD100 = "Cem de ouro. Os goblins já sentiram o cheiro.",
    BROKE = "Nem um cobre. Pelo menos ninguém vai te roubar.",
    SALTY_BILL = "Sua armadura come melhor do que eu.",
    BUYBACK10 = "Vendeu, se arrependeu, recomprou. O mercador te adora.",
    ZONES10 = "Dez zonas. E quantos píeres? Nenhum, aposto.",
    ZONES25 = "Suas botas já viram mais que o meu barco.",
    CAMP10 = "Dez fogueiras. Pelo menos trouxe o peixe?",
    CAMP100 = "Cem fogueiras. Os guardas florestais têm uma ficha sua.",
    TOURIST25 = "Vinte e cinco voos. E quem trabalhou foi o bicho.",
    TOURIST100 = "Lá de cima dava pra ver todos os peixes. Você olhou? Não.",
    BOOKS25 = "Rato de biblioteca é péssima isca. Muito seco.",
    QUEST50 = "Cinquenta missões. Nenhuma dizia \"vá pescar\".",
    QUEST250 = "Duzentos e cinquenta favores. Pelo menos dizem obrigado?",
    QUEST1000 = "Mil missões. Azeroth te deve férias. Tire no meu píer.",
    ABANDON10 = "Respeito quem tem prioridades.",
    FULL_LOG = "Quarenta promessas de uma vez. Corajoso.",
    HEARTH50 = "Cinquenta vezes pra casa. Seu taverneiro já está preocupado.",
    BINDER10 = "Os peixes não se mudam. Por que você?",
    FISH1 = "Primeira captura. Põe num quadro. Ou come.",
    FISH100 = "Cem peixes. Agora é só exibição.",
    FISH1000 = "Mil. Tá bom. Pode me chamar de Nat.",
    DROWN1 = "A água fica do lado de fora. Anota aí.",
    FISH_CAPITAL = "Não come. Você não sabe por onde ele andou.",
    FATIGUE = "Dá meia-volta. A costa é a parte que não está molhada.",
    VISIT_NAT = "Cuidado com a lama. E com o meu lugar.",
    DEATH1 = "Primeira morte. A corrida de volta forma o caráter.",
    DEATH25 = "Você já é íntimo do anjo.",
    DEATH100 = "Cem mortes. O cemitério já é a sua casa.",
    FALL1 = "O chão ganhou. Ele costuma ganhar.",
    FALL10 = "A gravidade está começando a levar pro lado pessoal.",
    DING_DONG = "Um nível e um túmulo em um minuto. Eficiente.",
    SAME_PLAYER = "Duas vezes em cinco minutos. O monstro quer seu autógrafo.",
    SAME_PLAYER_2 = "Isso já não é azar, é passatempo.",
    ALL_RED = "Tudo quebrado, inclusive o seu orgulho.",
    SOFT_LANDING = "Você quica melhor que a minha boia.",
    HOT_FEET = "Não tem peixe lá dentro. Eu conferi. Uma vez.",
    GREY_KILLER = "Na taverna a gente diz que era um elite.",
    HOGGER = "Da próxima vez, traz amigos. Ou um pau maior.",
    AFK_DEATH = "Da próxima vez, tira a soneca pescando. É mais seguro.",
    GHOST_RUN50 = "Dá pra fazer de olhos fechados. Não faça.",
    SPIRIT_HEALER = "Dez minutos de fraqueza. Passa pescando.",
    SAVED_BY_STRANGER = "Um estranho gentil. Mais raro que uma carpa dourada.",
    QUICK_REDEATH = "O Curandeiro Espiritual nem teve tempo de sentar.",
    ROLL_1 = "Até os dados têm dias ruins.",
    ROLL_100 = "Não gasta isso com saque. Aposta nos peixes.",
    HUGS50 = "Cinquenta abraços. Os taverneiros estão comentando.",
    NEED50 = "Suas bolsas devem ser sem fundo.",
    DUEL_LOSS10 = "Dez derrotas. Você é muito generoso com as suas vitórias.",
    MAIL50 = "O correio devia te contratar.",
    FOLLOWER = "Cinco minutos no piloto automático. Pelo menos curtiu a vista?",
    CHARM_NPC = "Tentei isso com um murloc uma vez. Nunca mais.",
    JUMP100 = "Cem pulos. O chão está se sentindo esquecido.",
    JUMP1000 = "Seus joelhos vão me escrever.",
    JUMP5000 = "Cinco mil. Já pensou em virar salmão?",
    DANCE100 = "Cem danças. Nenhuma comigo.",
    CHICKEN10 = "As galinhas de verdade ficaram ofendidas.",
    NAKED = "Os murlocs estão corando.",
    BARBER5 = "Os peixes continuam sem te reconhecer.",
    IMPATIENT = "Alguém se esforçou muito nisso. Provavelmente.",
    SNACK50 = "Guarda um pouco de pão pros patos.",
    WRONG_WAY100 = "O peixe está na sua frente. Normalmente.",
    OUT_OF_RANGE500 = "O peixe sempre nada logo depois de onde a sua linha cai.",
    BAGS_FULL100 = "Pescador de verdade devolve as botas velhas pra água.",
    NO_MANA250 = "Até as minhocas descansam entre um arremesso e outro.",
    MAP500 = "O X marca o lugar. O lugar é um píer. O meu.",
    AFKCITY = "Uma hora sem se mexer. Você daria uma ótima garça.",
    NIGHT_OWL = "Vai dormir. Os peixes ainda vão estar aqui amanhã.",
    MARATHON = "Seis horas. Bebe água. Não a do lago.",
    WELL_RESTED = "Tanto descanso. Agora vai lá desperdiçar.",
    LEGEND20 = "Vinte histórias. Só vou precisar exagerar metade.",
    LEGEND40 = "Quarenta histórias. Assim você facilita demais o meu trabalho.",
    LEGEND60 = "Nem eu conseguiria inventar as suas histórias.",
})

-- 0.6.0: tales the game's own statistics tell (Core.lua) ---------------
L.STAT_KILLS            = "Criaturas mortas"
L.STAT_DUNGEONS         = "Masmorras vencidas"
L.STAT_AUCTIONS         = "Leilões criados"
L.STAT_WAVES            = "Acenos"
L.STAT_DRINKS           = "Bebidas"
L.STAT_CRITTERS         = "Bichos mortos"
L.STAT_DUNGEON_DEATHS   = "Mortes em masmorras"
L.STAT_FACTIONS         = "Facções conhecidas"
L.STAT_BANDAGES         = "Ataduras usadas"
L.STAT_AUCTION_BUYS     = "Compras no leilão"
T.KILLS1000   = { "Limpando a área", "Mate 1.000 criaturas.", "Mil. E nenhum peixe no meio. Que desperdício." }
T.KILLS10000  = { "Dez mil a menos", "Mate 10.000 criaturas.", "Dez mil. Em algum lugar, um coveiro está comprando uma pá maior." }
T.VANCLEEF    = { "Um navio numa mina", "Derrote Edwin VanCleef nas Minas Mortas.", "Um navio. Numa mina. E dizem que as MINHAS histórias são exageradas." }
T.DUNGEONS5   = { "Mergulho profundo", "Derrote o último chefe de 5 masmorras diferentes.", "Cinco masmorras. Escuras, úmidas, e nem um peixe decente." }
T.DUNGEONS10  = { "Rato de masmorra", "Derrote o último chefe de 10 masmorras diferentes.", "Dez masmorras. Você já viu mais cavernas que um peixe das cavernas." }
T.DUNGEONS20  = { "Senhor das profundezas", "Derrote o último chefe de 20 masmorras diferentes.", "Vinte masmorras. Eu entrei numa, uma vez. Me escondi no barco." }
T.AUCTION100  = { "Barraca na feira", "Crie 100 leilões na casa de leilões.", "Cem leilões. Os goblins dizem que você é bom pros negócios." }
T.AUCTION1000 = { "Goblin de coração", "Crie 1.000 leilões na casa de leilões.", "Mil leilões. Pega nas orelhas. Não estão ficando pontudas?" }
T.WAVE100     = { "Aceno amigável", "Acene 100 vezes.", "Cem acenos. Alguns até acenaram de volta." }
T.WAVE1000    = { "Faroleiro", "Acene 1.000 vezes.", "Mil acenos. Seu braço de acenar é mais forte que o da espada." }
T.DRINK500    = { "Freguês da taverna", "Beba 500 vezes.", "Quinhentas bebidas. E nem uma rodada pro velho Nat?" }
T.CRITTER50   = { "Nenhum coelho está a salvo", "Mate 50 bichos.", "Cinquenta bichos. O que os esquilos te fizeram?" }
T.DUNGEON_DEATH25 = { "Peso morto", "Morra 25 vezes em masmorras.", "Vinte e cinco mortes debaixo da terra. Seu grupo deve te adorar." }
T.FACTIONS25      = { "Amigo de todo mundo", "Conheça 25 facções.", "Vinte e cinco facções. E nenhum clube de pesca." }
T.BANDAGE50       = { "Remendado", "Use 50 ataduras.", "Cinquenta ataduras. Você já é mais linho que carne." }
T.AUCTION_BUY100  = { "Mão aberta", "Compre 100 itens na casa de leilões.", "Cem compras. Já pensou em pescar o próprio peixe?" }
ns.AddLines(T, {
    KILLS1000 = "Deixa um pouco pros outros.",
    KILLS10000 = "Por onde você passa, Azeroth fica mais quieta.",
    VANCLEEF = "Pelo menos procurou equipamento de pesca no porão do navio?",
    DUNGEONS5 = "Leva uma vara da próxima vez. Lagos subterrâneos guardam surpresas.",
    DUNGEONS10 = "Dez chefes, dez sacos de espólio. Tinha isca?",
    DUNGEONS20 = "Vinte chefes. Eu só venci um: uma enguia muito teimosa.",
    AUCTION100 = "Vende isca. Isca sempre vende.",
    AUCTION1000 = "Um cobre mais barato que os outros. O truque mais velho do mundo.",
    WAVE100 = "Cuidado, vai espantar os peixes.",
    WAVE1000 = "Nem a maré acena tanto quanto você.",
    DRINK500 = "Água conta. Eu conferi. Decepcionante.",
    CRITTER50 = "Os coelhos falam de você. Aos sussurros.",
    DUNGEON_DEATH25 = "Da próxima vez, deixa o tanque ir na frente.",
    FACTIONS25 = "Cuidado. Sempre tem uma que acaba te odiando.",
    BANDAGE50 = "No meu tempo, a gente usava alga.",
    AUCTION_BUY100 = "Os goblins acenam quando te veem chegando.",
})
