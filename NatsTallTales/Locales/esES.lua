-- Nat's Tall Tales - Locales: Español (España y México)
local ADDON, ns = ...
local locale = GetLocale()
if locale ~= "esES" and locale ~= "esMX" then return end
local L, T = ns.L, ns.TEXT

L.ADDON_NAME        = "Las historias de pescador de Nat"
L.TOAST_HEADER      = "Nat cuenta..."
L.NAT_NAME          = "Nat Pagle"
L.NAT_HINT_SKIP     = "Clic: saltar"
L.NAT_HINT_QUIET    = "Clic derecho: Nat se calla durante las historias restantes"
L.ANNOUNCE          = "[Nat cuenta] %s: %s"
L.TOOLTIP_LINE      = "Historias de Nat: %d pts - %d muertes"
L.TOOLTIP_LINE_ONE  = "Historias de Nat: %d pts - %d muerte"
L.QUOTE             = "Nat: «%s»"
L.POINTS            = "%d puntos"
L.PROGRESS          = "%s / %s"
L.DATE_FORMAT       = "%d/%m/%Y"
L.FIRST_RUN         = "%d historias ya conseguidas, %d puntos. Tu diario: /nat"

L.JOURNAL_SUMMARY   = "Resumen"
L.JOURNAL_RECENT    = "Últimas historias"
L.JOURNAL_NOTHING   = "Aún no hay historias. Ve a hacer alguna tontería."
L.JOURNAL_NO_MATCH  = "Ninguna historia coincide con tu búsqueda."
L.JOURNAL_COUNT     = "Historias: %d / %d"
L.SECRET_NAME       = "???"
L.SECRET_DESC       = "Nat no cuenta esta. Todavía no."

L.CAT_LEVEL   = "El largo lance"
L.CAT_GOLD    = "La caja de cebos"
L.CAT_TRAVEL  = "Aguas desconocidas"
L.CAT_CHORES  = "Trabajillos"
L.CAT_WATER   = "A la orilla del agua"
L.CAT_SPLASH  = "Grandes chapuzones"
L.CAT_SURFACE = "De vuelta a la superficie"
L.CAT_SOCIAL  = "Compañeros de pesca"
L.CAT_SILLY   = "Tonterías"
L.CAT_FLOW    = "Dejarse llevar"
L.CAT_LEGEND  = "Leyenda"

L.OPT_HEADER_SHARE   = "Compartir"
L.OPT_HEADER_DISPLAY = "Pantalla y sonido"
L.OPT_GROUP          = "Anuncios en el grupo"
L.OPT_GROUP_TT       = "Avisar a tu grupo o banda cuando consigues una historia. Como mucho un anuncio cada 30 segundos."
L.OPT_GUILD          = "Anuncios en la hermandad"
L.OPT_GUILD_TT       = "Avisar a tu hermandad cuando consigues una historia. Como mucho un anuncio cada 30 segundos."
L.OPT_SHARE          = "Compartir mi puntuación"
L.OPT_SHARE_TT       = "Otros jugadores con el addon ven tus puntos y muertes en tu descripción emergente."
L.OPT_TOOLTIP        = "Línea en la descripción emergente"
L.OPT_TOOLTIP_TT     = "Mostrar los puntos y muertes de los jugadores con el addon en su descripción emergente."
L.OPT_SOUND          = "Sonidos"
L.OPT_SOUND_TT       = "Reproducir un sonido cuando aparece una historia: el carrete de pesca para la mayoría, la fanfarria de logros para las grandes."
L.OPT_NATSPEAKS      = "Nat habla"
L.OPT_NATSPEAKS_TT   = "Nat aparece con su retrato y lee cada historia, una a una, mientras su estandarte lo espera. Espera a que termine el combate. Clic para saltar, clic derecho para que se calle durante las historias restantes. Desactivado: sus frases se quedan en el chat."
L.OPT_LEGACY         = "Nat comenta tus desafíos Legacy"
L.OPT_LEGACY_TT      = "Cuando completas un desafío Legacy, Nat te dice algo: en su retrato con «Nat habla», si no en tu chat. Solo lo ves tú."
L.OPT_MINIMAP        = "Botón del minimapa"
L.OPT_MINIMAP_TT     = "Mostrar el botón del pez en el minimapa. Clic izquierdo abre el diario, clic derecho las opciones. Arrástralo para moverlo."
L.MINIMAP_SHOWN      = "Botón del minimapa visible."
L.MINIMAP_HIDDEN     = "Botón del minimapa oculto. /nat minimap lo recupera."
L.OPT_OPEN           = "Abrir"
L.OPT_OPEN_JOURNAL   = "Diario de historias"
L.COMPARTMENT_LEFT   = "Clic izquierdo: abrir el diario"
L.COMPARTMENT_RIGHT  = "Clic derecho: opciones"

L.HELP = {
    "/nat - abrir el diario de historias",
    "/nat options - abrir las opciones",
    "/nat minimap - mostrar u ocultar el botón del minimapa",
    "/nat debug - ver todos los contadores y las historias más cercanas",
}

L.LEGACY_QUIPS = {
    "¡Un desafío Legacy! En la taberna diré que fue el doble de difícil.",
    "Bien hecho. Ahora deja eso y vente a pescar.",
    "Otro de verdad. Me estoy quedando sin exageraciones.",
    "Un desafío Legacy. Tus nietos oirán hablar de él. Por mí, adornado.",
}

T.LVL10         = { "Pececillo", "Alcanza el nivel 10.", "Un pececillo. ¿Lo devolvemos al agua?" }
T.LVL30         = { "Buena pieza", "Alcanza el nivel 30.", "Nada mal. En la taberna diré que era más grande." }
T.LVL60         = { "El monstruo del lago", "Alcanza el nivel 60.", "Nivel 60. En la taberna diré 80." }
T.LVL10_NODEATH = { "Sospechosamente prudente", "Alcanza el nivel 10 sin morir.", "Nadie es tan prudente. ¿También haces trampas a las cartas?" }
T.LVL20_DEATH20 = { "Habitual del más allá", "Alcanza el nivel 20 con al menos 20 muertes.", "Veinte muertes, veinte niveles. Trato justo." }
T.LEGACY1       = { "Algo de verdad, por una vez", "Completa un desafío Legacy.", "¿Un desafío Legacy de verdad? Vaya, vaya. Has picado uno gordo." }

T.GOLD10     = { "Dinero para cebo", "Ten 10 de oro.", "Diez de oro. Da para un gusano estupendo." }
T.GOLD100    = { "Magnate del cebo", "Ten 100 de oro.", "¡Cien de oro! ¿Me compras una caña nueva?" }
T.BROKE      = { "Sin blanca", "Ten nivel 20 o más con menos de 1 de plata.", "Hasta mis gusanos tienen más ahorros." }
T.SALTY_BILL = { "Factura salada", "Paga más de 10 de oro por una sola reparación.", "A ese precio me habría comprado una barca." }
T.BUYBACK10  = { "Remordimiento de comprador", "Recompra 10 objetos que acababas de vender.", "Soltar el pez y luego tirarse al agua a por él." }

T.ZONES10   = { "Aguas desconocidas", "Visita 10 zonas distintas.", "Tanto caminar. Yo nunca salí de mi muelle." }
T.ZONES25   = { "La vuelta al lago", "Visita 25 zonas distintas.", "¿Lo has visto todo y ni un buen sitio para pescar?" }
T.CAMP10    = { "Campista experto", "Siéntate en 10 hogueras distintas.", "Hueles a humo. A los peces les encanta." }
T.CAMP100   = { "Pirómano titulado", "Siéntate en 100 hogueras distintas.", "¿Misiones? Tú vienes por los malvaviscos." }
T.TOURIST25 = { "Turista", "Haz 25 vuelos.", "Veinticinco vuelos y ni un pez pescado desde ahí arriba." }

T.QUEST50   = { "Chico para todo", "Entrega 50 misiones.", "Cincuenta recados para desconocidos. Yo me habría ido a pescar." }
T.QUEST250  = { "Recadero de Azeroth", "Entrega 250 misiones.", "¿Otros diez hígados de jabalí? Te están tomando el pelo." }
T.QUEST1000 = { "Esclavo del signo de exclamación", "Entrega 1000 misiones.", "Ves una marca amarilla y corres. Como una trucha a la mosca." }
T.ABANDON10 = { "Me fui a pescar", "Abandona 10 misiones.", "Dejar los recados para irse a pescar. Por fin, sabiduría." }
T.FULL_LOG  = { "Cesta llena", "Ten el registro de misiones lleno.", "Tu cesta rebosa. ¿Has pensado en terminar alguna?" }
T.HEARTH50  = { "Casero", "Usa tu piedra de hogar 50 veces.", "Siempre volviendo a casa. Como un salmón." }
T.BINDER10  = { "El indeciso", "Cambia 10 veces el destino de tu piedra de hogar.", "Un buen pescador elige su sitio y no se mueve de ahí." }

T.FISH1    = { "Primer mordisco", "Pesca algo.", "Por fin alguien con buen gusto." }
T.FISH100  = { "¡Pican!", "Pesca 100 veces algo.", "¡Cien! Puede que te deje acercarte a mi sitio." }
T.FISH1000 = { "Aprendiz de Nat", "Pesca 1000 veces algo.", "Te has ganado el derecho a mentir sobre el tamaño de los peces." }
T.DROWN1   = { "Tragarse el lago", "Muere ahogado.", "Ahogarse. Queda fatal para un pescador." }

T.DEATH1      = { "La primera vez", "Muere.", "Les pasa a los mejores. Y a ti." }
T.DEATH25     = { "Cliente del ángel de la resurrección", "Muere 25 veces.", "Se sabe tu pedido de memoria." }
T.DEATH100    = { "Tarjeta de cliente del cementerio", "Muere 100 veces.", "La resurrección número 101 invita la casa." }
T.FALL1       = { "Prueba de gravedad", "Muere por una caída.", "Resultado: la gravedad funciona." }
T.FALL10      = { "Lección no aprendida", "Muere por caídas 10 veces.", "La próxima vez, apunta al agua." }
T.DING_DONG   = { "Ding, dong", "Muere menos de un minuto después de subir de nivel.", "¡Ding! Y luego dong. Fiesta corta." }
T.SAME_PLAYER   = { "Mismo jugador, nuevo lance I", "Muere dos veces en menos de 5 minutos.", "Mismo sitio, mismo cebo, mismo resultado." }
T.SAME_PLAYER_2 = { "Mismo jugador, nuevo lance II", "Muere 3 veces en menos de 10 minutos.", "A este ritmo, vas a gastar la caña antes que la paciencia." }
T.ALL_RED     = { "Todo en rojo", "Muere con todo tu equipo roto.", "Todo está rojo, hasta tu cara. Ve a ver a un herrero." }

T.GHOST_RUN50       = { "Maratón del fantasma", "Recupera tu cadáver 50 veces.", "Te sabes el camino de memoria. No es un cumplido." }
T.SPIRIT_HEALER     = { "Eso dejará marca", "Deja que el ángel de la resurrección te resucite.", "Debilidad por resurrección. Como una resaca, pero sin la fiesta." }
T.SAVED_BY_STRANGER = { "Salvado por un desconocido", "Acepta una resurrección de un jugador fuera de tu grupo.", "Alguien se paró por ti. Invítale a un pez." }

T.ROLL_1      = { "Mala suerte", "Saca un 1 con /dados.", "Uno. Hasta los peces se rieron." }
T.ROLL_100    = { "Mano de oro", "Saca un 100 con /dados.", "¡Cien! Rápido, lanza el sedal antes de que se pase." }
T.HUGS50      = { "Abrazos gratis", "Abraza a 50 jugadores distintos.", "Cincuenta abrazos. Los peces nunca te devuelven el abrazo, ¿sabes?" }
T.NEED50      = { "Lo necesito todo", "Tira Necesidad 50 veces en el botín.", "¿Necesidad? Lo que necesitas son modales." }
T.DUEL_LOSS10 = { "Duelista de domingo", "Pierde 10 duelos.", "Diez duelos perdidos. Quédate con la pesca, las truchas no devuelven los golpes." }
T.MAIL50      = { "Cartero", "Envía 50 cartas.", "Cincuenta cartas. A mí nunca me escribe nadie." }
T.FOLLOWER    = { "Siguiendo la corriente", "Sigue automáticamente a alguien 5 minutos seguidos.", "Cinco minutos detrás de alguien. Como un patito." }

T.JUMP100   = { "Salto de conejo", "Salta 100 veces.", "Hop, hop, hop. Las ranas quieren que les devuelvas sus pasos." }
T.JUMP1000  = { "Muelles en las botas", "Salta 1000 veces.", "Caminar es cosa de otros, ¿eh?" }
T.JUMP5000  = { "Gravedad opcional", "Salta 5000 veces.", "Hasta las ranas están preocupadas." }
T.DANCE100  = { "Fiebre del sábado noche", "Baila 100 veces.", "El bardo ha pedido un descanso." }
T.CHICKEN10 = { "Gallina", "Usa /gallina 10 veces.", "Coc coc. Muy maduro." }
T.NAKED     = { "Como vino al mundo", "Quítate todo el equipo.", "Vístete. Estás espantando a los peces." }
T.BARBER5   = { "Presumido", "Ve 5 veces a la barbería.", "Corte nuevo, la misma suerte de pescador." }
T.IMPATIENT = { "Sin tiempo para historias", "Sáltate una cinemática.", "¿Saltarte una historia? En mi muelle no aguantarías ni una hora." }

T.AFKCITY     = { "Estatua viviente", "Pasa 1 hora ausente en una zona de descanso.", "Por fin alguien que entiende la pesca." }
T.NIGHT_OWL   = { "Ave nocturna", "Juega entre las 3 y las 5 de la madrugada.", "La mejor hora para pescar. La peor para dormir." }
T.MARATHON    = { "La gran travesía", "Juega 6 horas en una sola sesión.", "Seis horas. Hasta yo me echo una siesta de vez en cuando." }
T.WELL_RESTED = { "Bien descansado", "Conéctate con al menos un nivel entero de experiencia de descanso.", "Descansado como una carpa un domingo." }

T.LEGEND20 = { "Leyenda del muelle", "Consigue 20 historias.", "Hablarán de ti en la taberna. Sobre todo mal." }
T.LEGEND40 = { "El favorito de Nat", "Consigue 40 historias.", "Vale, chaval. Puedes compartir mi sitio de pesca." }

-- 0.5.0 ----------------------------------------------------------------
L.CAT_OOPS              = "Sedales enredados"
L.JOURNAL_STATS         = "Estadísticas"
L.STAT_MINUTES          = "%d min"
L.OPT_GUILDNEWS         = "Noticias de la hermandad"
L.OPT_GUILDNEWS_TT      = "Muestra en tu chat, en tu idioma, cuando un miembro de tu hermandad con el addon consigue una historia. Las tuyas también les llegan, salvo si «Compartir mi puntuación» está desactivado o si los anuncios en la hermandad ya se lo cuentan."
L.OPT_REMARKS           = "Los comentarios de Nat"
L.OPT_REMARKS_TT        = "De vez en cuando Nat te suelta algo: cuando mueres una y otra vez, vuelves a caerte o a ahogarte, o mientras pescas. Como mucho uno cada pocos minutos, en su retrato con «Nat habla» y, si no, en tu chat."
L.GUILD_NEWS_ONE        = "%s tiene una historia nueva: %s"
L.GUILD_NEWS_MANY       = "%s tiene %d historias nuevas: %s"
L.DEBUG_HEADER          = "Versión %s, datos v%d, %d/%d historias, %d puntos"
L.DEBUG_STATS           = "Contadores:"
L.DEBUG_NONE            = "ninguno todavía"
L.DEBUG_NEXT            = "Historias más cercanas:"
L.STAT_DEATHS           = "Muertes"
L.STAT_FALL_DEATHS      = "Muertes por caída"
L.STAT_DROWN_DEATHS     = "Ahogamientos"
L.STAT_GHOST_RUNS       = "Carreras de fantasma"
L.STAT_SPIRIT_RES       = "Resurrecciones del ángel"
L.STAT_FISH             = "Capturas"
L.STAT_ZONES            = "Zonas visitadas"
L.STAT_CAMPS            = "Hogueras"
L.STAT_TAXIS            = "Vuelos"
L.STAT_BOOKS            = "Libros leídos"
L.STAT_QUESTS           = "Misiones entregadas"
L.STAT_ABANDONS         = "Misiones abandonadas"
L.STAT_HEARTHS          = "Usos de la piedra de hogar"
L.STAT_BINDS            = "Cambios de hogar"
L.STAT_BUYBACKS         = "Objetos recomprados"
L.STAT_HUGS             = "Jugadores abrazados"
L.STAT_NEEDS            = "Tiradas de «Necesidad»"
L.STAT_DUEL_LOSSES      = "Duelos perdidos"
L.STAT_MAILS            = "Cartas enviadas"
L.STAT_JUMPS            = "Saltos"
L.STAT_DANCES           = "Bailes"
L.STAT_CHICKENS         = "Gallinas"
L.STAT_BARBERS          = "Visitas al barbero"
L.STAT_SNACKS           = "Comidas sin hambre"
L.STAT_WRONG_WAY        = "Mirando al otro lado"
L.STAT_OUT_OF_RANGE     = "Fuera de alcance"
L.STAT_BAGS_FULL        = "Bolsas llenas"
L.STAT_NO_MANA          = "Sin maná suficiente"
L.STAT_MAP_OPENS        = "Mapa del mundo abierto"
L.STAT_AFK_CITY_SECONDS = "Ausente en zonas de descanso"

-- Nat's asides (Core.lua picks one at random, now and then).
L.REMARKS = {
    DEATH = {
        "¿Otra vez? Lo haces a propósito.",
        "Muerto otra vez. El cementerio debería cobrarte alquiler.",
        "Eso pareció doloroso. Desde aquí, sobre todo gracioso.",
        "Otra vez con el ángel. Salúdalo de mi parte.",
    },
    DEATH_AGAIN = {
        "Tres veces en diez minutos. ¿Y si pruebas otro sitio?",
        "Mismo error, mismo resultado. Como pescar en un charco.",
        "Te diría que tengas cuidado, pero ¿dónde estaría la gracia?",
    },
    FALL = {
        "¿Sigues probando la gravedad? Sigue funcionando.",
        "Otra caída. El suelo te agradece la visita.",
        "La próxima vez apunta al agua. Te lo digo siempre.",
    },
    DROWN = {
        "Ahogado otra vez. ¿Quieres clases de natación?",
        "El aire está encima del agua. Solo te lo recuerdo.",
        "Los peces empiezan a reírse de ti.",
    },
    FISH = {
        "Paciencia. El grande todavía se lo está pensando.",
        "Baja la caña. No, más. Perfecto. Ahora espera.",
        "Ese es pequeño. Diré que era enorme.",
        "El truco es tener menos ganas que el pez.",
        "¿Oyes ese chapoteo? Era el que se escapó.",
        "Buen sitio. No tan bueno como el mío, claro.",
    },
}

T.TOURIST100      = { "Viajero frecuente", "Haz 100 vuelos.", "Cien vuelos. Los maestros de vuelo se saben tu nombre." }
T.BOOKS25         = { "Ratón de biblioteca", "Lee 25 libros, placas o cartas distintos.", "Veinticinco libros y ni uno sobre pesca que valga un cobre." }
T.FISH_CAPITAL    = { "Pescador de ciudad", "Pesca algo en una capital.", "Peces de ciudad. Gordos, pero desconfiados." }
T.FATIGUE         = { "Nat dijo que era por ahí", "Nada mar adentro hasta que llegue la fatiga.", "Dije que los grandes estaban mar adentro. No que fueras nadando." }
T.VISIT_NAT       = { "Por fin, público", "Conoce a Nat Pagle en persona.", "¿Has venido hasta aquí? Siéntate, que te cuento lo del que se escapó." }
T.SOFT_LANDING    = { "Aterrizaje suave", "Sobrevive a una caída con menos del 5 % de tu salud.", "La gravedad falló. Por poco." }
T.HOT_FEET        = { "Pies calientes", "Recibe daño de fuego de la lava o de un fuego fuera de combate.", "Un baño de pies. En lava. Valiente." }
T.GREY_KILLER     = { "Humillado", "Muere a manos de un monstruo de nivel gris para ti.", "Ese ni siquiera se estaba esforzando." }
T.HOGGER          = { "Hogger te saluda", "Deja que Hogger te mate.", "Hogger. Todo el mundo tiene una historia con Hogger. La tuya es corta." }
T.AFK_DEATH       = { "Muerto en la siesta", "Muere mientras estás ausente.", "Tranquilo. Como una siesta que nunca acaba." }
T.QUICK_REDEATH   = { "Regreso exprés", "Vuelve a morir menos de 10 segundos después de volver a la vida.", "¿Ya de vuelta? ¿Se te olvidó algo?" }
T.CHARM_NPC       = { "Ofensiva de encanto", "Haz /besar o /bailar ante un personaje no jugador.", "Ni pestañeó. Nunca lo hacen." }
T.SNACK50         = { "Segundo desayuno", "Come 50 veces con la salud al máximo.", "Sin hambre, sin heridas, y comiendo igual. Un pescador de verdad." }
T.WRONG_WAY100    = { "Mirando al otro lado", "Que te digan 100 veces que estás mirando hacia el lado equivocado.", "Una vez lancé desde el lado equivocado de la barca. Pesqué mi sombrero." }
T.OUT_OF_RANGE500 = { "Justo fuera de alcance", "Que te digan 500 veces que tu objetivo está fuera de alcance.", "Lanza más cerca. O cómprate una caña más larga." }
T.BAGS_FULL100    = { "Urraca", "Que te digan 100 veces que tus bolsas están llenas.", "Vende las piedras. Sé que te has quedado las piedras." }
T.NO_MANA250      = { "En la reserva", "Que te digan 250 veces que no tienes maná suficiente.", "Bebe algo. Agua, a ser posible. Del lago, idealmente." }
T.MAP500          = { "Siempre perdido", "Abre el mapa del mundo 500 veces.", "Quinientos vistazos al mapa. Yo sigo el río y ya está." }
T.LEGEND60        = { "Señor del lago", "Consigue 60 historias.", "Sesenta historias. Vale. Mi caña será tuya cuando yo falte. No antes." }

ns.AddLines(T, {
    LVL10 = "Nivel diez. Mi cebo tiene más experiencia.",
    LVL30 = "Treinta. Empiezas a parecer una buena captura.",
    LVL60 = "Sesenta. Ya no te queda nada por aprender. Salvo pescar.",
    LVL10_NODEATH = "Ni una muerte. El ángel se siente abandonado.",
    LVL20_DEATH20 = "Una muerte por nivel. Muy ordenado.",
    LEGACY1 = "Una hazaña de verdad. Dame un momento para encontrar qué exagerar.",
    GOLD10 = "Diez de oro. No te lo gastes todo en el mismo señuelo.",
    GOLD100 = "Cien de oro. Los goblins ya lo huelen.",
    BROKE = "Ni un cobre. Al menos nadie te robará.",
    SALTY_BILL = "Tu armadura come mejor que yo.",
    BUYBACK10 = "Vendido, lamentado, recomprado. El mercader te adora.",
    ZONES10 = "Diez zonas. ¿Y cuántos muelles? Ninguno, apuesto.",
    ZONES25 = "Tus botas han visto más que mi barca.",
    CAMP10 = "Diez hogueras. ¿Al menos trajiste el pescado?",
    CAMP100 = "Cien hogueras. Los guardabosques tienen un expediente tuyo.",
    TOURIST25 = "Veinticinco vuelos. Y el pájaro hizo todo el trabajo.",
    TOURIST100 = "Desde ahí arriba veías todos los peces. ¿Miraste? No.",
    BOOKS25 = "Los ratones de biblioteca son mal cebo. Demasiado secos.",
    QUEST50 = "Cincuenta misiones. Ninguna decía «vete a pescar».",
    QUEST250 = "Doscientos cincuenta favores. ¿Al menos te dan las gracias?",
    QUEST1000 = "Mil misiones. Azeroth te debe unas vacaciones. Tómalas en mi muelle.",
    ABANDON10 = "Respeto a la gente con prioridades.",
    FULL_LOG = "Cuarenta promesas a la vez. Valiente.",
    HEARTH50 = "Cincuenta veces a casa. Tu tabernero empieza a preocuparse.",
    BINDER10 = "Los peces no se mudan. ¿Por qué tú sí?",
    FISH1 = "Primera captura. Enmárcala. O cómetela.",
    FISH100 = "Cien peces. Ahora solo estás presumiendo.",
    FISH1000 = "Mil. Vale. Puedes llamarme Nat.",
    DROWN1 = "El agua va por fuera. Apúntalo.",
    FISH_CAPITAL = "No te lo comas. No sabes de dónde ha salido.",
    FATIGUE = "Da la vuelta. La costa es la parte que no está mojada.",
    VISIT_NAT = "Cuidado con el barro. Y con mi sitio.",
    DEATH1 = "Primera muerte. La carrera de vuelta forja el carácter.",
    DEATH25 = "Ya tuteas al ángel.",
    DEATH100 = "Cien muertes. El cementerio ya es tu casa.",
    FALL1 = "Ganó el suelo. Suele ganar.",
    FALL10 = "La gravedad empieza a tomárselo como algo personal.",
    DING_DONG = "Un nivel y una tumba en un minuto. Eficiente.",
    SAME_PLAYER = "Dos veces en cinco minutos. El monstruo quiere tu autógrafo.",
    SAME_PLAYER_2 = "Eso ya no es mala suerte, es una afición.",
    ALL_RED = "Todo roto, tu orgullo incluido.",
    SOFT_LANDING = "Rebotas mejor que mi corcho.",
    HOT_FEET = "Ahí dentro no vive ningún pez. Lo comprobé. Una vez.",
    GREY_KILLER = "En la taberna diremos que era un élite.",
    HOGGER = "La próxima vez trae amigos. O un palo más grande.",
    AFK_DEATH = "La próxima vez, échate la siesta pescando. Es más seguro.",
    GHOST_RUN50 = "Podrías hacerlo con los ojos cerrados. No lo hagas.",
    SPIRIT_HEALER = "Diez minutos de debilidad. Pásalos pescando.",
    SAVED_BY_STRANGER = "Un desconocido amable. Más raro que una carpa dorada.",
    QUICK_REDEATH = "El ángel ni siquiera tuvo tiempo de sentarse.",
    ROLL_1 = "Hasta los dados tienen días malos.",
    ROLL_100 = "No lo malgastes en botín. Apuesta por los peces.",
    HUGS50 = "Cincuenta abrazos. Los taberneros ya hablan.",
    NEED50 = "Tus bolsas deben de no tener fondo.",
    DUEL_LOSS10 = "Diez derrotas. Qué generoso eres con tus victorias.",
    MAIL50 = "Correos debería contratarte.",
    FOLLOWER = "Cinco minutos en piloto automático. ¿Al menos disfrutaste de las vistas?",
    CHARM_NPC = "Lo probé una vez con un múrloc. Nunca más.",
    JUMP100 = "Cien saltos. El suelo se siente abandonado.",
    JUMP1000 = "Tus rodillas me van a escribir.",
    JUMP5000 = "Cinco mil. ¿Has pensado en hacerte salmón?",
    DANCE100 = "Cien bailes. Y ninguno conmigo.",
    CHICKEN10 = "Las gallinas de verdad están ofendidas.",
    NAKED = "Los múrlocs se están sonrojando.",
    BARBER5 = "Los peces siguen sin reconocerte.",
    IMPATIENT = "Alguien se esforzó mucho en eso. Seguramente.",
    SNACK50 = "Guarda algo de pan para los patos.",
    WRONG_WAY100 = "El pez está delante de ti. Normalmente.",
    OUT_OF_RANGE500 = "El pez siempre nada justo después de donde cae tu sedal.",
    BAGS_FULL100 = "Un pescador de verdad devuelve las botas viejas al agua.",
    NO_MANA250 = "Hasta los gusanos descansan entre lance y lance.",
    MAP500 = "La X marca el sitio. El sitio es un muelle. El mío.",
    AFKCITY = "Una hora sin moverte. Serías una garza estupenda.",
    NIGHT_OWL = "Vete a la cama. Los peces seguirán aquí mañana.",
    MARATHON = "Seis horas. Bebe agua. Pero no del lago.",
    WELL_RESTED = "Tanto descanso. Ahora ve a desperdiciarlo.",
    LEGEND20 = "Veinte historias. Solo tendré que exagerar la mitad.",
    LEGEND40 = "Cuarenta historias. Me lo pones demasiado fácil.",
    LEGEND60 = "Ni yo podría inventarme tus historias.",
})

-- 0.6.0: tales the game's own statistics tell (Core.lua) ---------------
L.STAT_KILLS            = "Criaturas asesinadas"
L.STAT_DUNGEONS         = "Mazmorras superadas"
L.STAT_AUCTIONS         = "Subastas puestas"
L.STAT_WAVES            = "Saludos con la mano"
L.STAT_DRINKS           = "Bebidas"
L.STAT_CRITTERS         = "Alimañas asesinadas"
L.STAT_DUNGEON_DEATHS   = "Muertes en mazmorras"
L.STAT_FACTIONS         = "Facciones conocidas"
L.STAT_BANDAGES         = "Vendas usadas"
L.STAT_AUCTION_BUYS     = "Compras en subastas"
T.KILLS1000   = { "Limpieza de campo", "Mata 1000 criaturas.", "Mil. Y ni un solo pez entre ellas. Qué desperdicio." }
T.KILLS10000  = { "Diez mil menos", "Mata 10 000 criaturas.", "Diez mil. En algún lugar, un sepulturero se compra una pala más grande." }
T.VANCLEEF    = { "Un barco en una mina", "Derrota a Edwin VanCleef en las Minas de la Muerte.", "Un barco. En una mina. Y luego dicen que MIS historias son exageradas." }
T.DUNGEONS5   = { "Buceo profundo", "Derrota al último jefe de 5 mazmorras distintas.", "Cinco mazmorras. Oscuras, húmedas y sin un pez decente." }
T.DUNGEONS10  = { "Explorador de mazmorras", "Derrota al último jefe de 10 mazmorras distintas.", "Diez mazmorras. Has visto más cuevas que un pez de las cavernas." }
T.DUNGEONS20  = { "Señor de las profundidades", "Derrota al último jefe de 20 mazmorras distintas.", "Veinte mazmorras. Yo entré en una, una vez. Me escondí en el barco." }
T.AUCTION100  = { "Puesto en el mercado", "Pon 100 subastas en la casa de subastas.", "Cien subastas. Los goblins dicen que eres bueno para el negocio." }
T.AUCTION1000 = { "Goblin de corazón", "Pon 1000 subastas en la casa de subastas.", "Mil subastas. Tócate las orejas. ¿No se te están poniendo puntiagudas?" }
T.WAVE100     = { "Saludo amistoso", "Saluda con la mano 100 veces.", "Cien saludos. Algunos hasta te devolvieron el saludo." }
T.WAVE1000    = { "Farero", "Saluda con la mano 1000 veces.", "Mil saludos. Tu brazo de saludar es más fuerte que el de la espada." }
T.DRINK500    = { "Cliente de la taberna", "Bebe 500 veces.", "Quinientas bebidas. ¿Y ni una ronda para el viejo Nat?" }
T.CRITTER50   = { "Ningún conejo está a salvo", "Mata 50 alimañas.", "Cincuenta alimañas. ¿Qué te hicieron las ardillas?" }
T.DUNGEON_DEATH25 = { "El lastre del grupo", "Muere 25 veces en mazmorras.", "Veinticinco muertes bajo tierra. Tu grupo debe de adorarte." }
T.FACTIONS25      = { "Amigo de todos", "Conoce 25 facciones.", "Veinticinco facciones. Y ni un solo club de pesca." }
T.BANDAGE50       = { "Remendado", "Usa 50 vendas.", "Cincuenta vendas. Ya eres más lino que carne." }
T.AUCTION_BUY100  = { "Comprador compulsivo", "Compra 100 objetos en la casa de subastas.", "Cien compras. ¿Nunca has pensado en pescar tu propio pescado?" }
ns.AddLines(T, {
    KILLS1000 = "Deja algunas para los demás.",
    KILLS10000 = "Azeroth se vuelve más silencioso por donde pasas.",
    VANCLEEF = "¿Al menos buscaste aparejos de pesca en la bodega?",
    DUNGEONS5 = "La próxima vez lleva una caña. Los lagos subterráneos dan sorpresas.",
    DUNGEONS10 = "Diez jefes, diez bolsas de botín. ¿Había cebo?",
    DUNGEONS20 = "Veinte jefes. Yo solo he vencido a uno: una anguila muy terca.",
    AUCTION100 = "Vende cebo. El cebo siempre se vende.",
    AUCTION1000 = "Un cobre más barato que los demás. El truco más viejo del mundo.",
    WAVE100 = "Cuidado, vas a espantar a los peces.",
    WAVE1000 = "Ni la marea saluda tanto como tú.",
    DRINK500 = "El agua cuenta. Lo comprobé. Decepcionante.",
    CRITTER50 = "Los conejos hablan de ti. En susurros.",
    DUNGEON_DEATH25 = "La próxima vez, deja que el tanque vaya delante.",
    FACTIONS25 = "Cuidado. Siempre hay una que acaba odiándote.",
    BANDAGE50 = "En mis tiempos usábamos algas.",
    AUCTION_BUY100 = "Los goblins te saludan cuando te ven llegar.",
})
