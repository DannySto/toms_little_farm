import Foundation

enum SpanishText {
    static let animalNames: [String: String] = [
        "chicken": "Gallina", "cow": "Vaca", "sheep": "Oveja", "pig": "Cerdo",
        "goat": "Cabra", "dog": "Perro", "cat": "Gato", "horse": "Caballo",
        "donkey": "Burro", "goose": "Ganso", "bird": "Pájaro", "rabbit": "Conejo",
        "duck": "Pato"
    ]

    static func number(_ value: Int) -> String {
        [0: "cero", 1: "un", 2: "dos", 3: "tres", 4: "cuatro", 5: "cinco"][value] ?? String(value)
    }

    private static let strings: [String: String] = [
        "You can always catch apples. Ask a parent for help with the other games.": "Siempre puedes atrapar manzanas. Pide ayuda a un adulto para los demás juegos.",
        "Free play for children ages 3–5. There are no timers or leaderboards.": "Juego libre para niños de 3 a 5 años. Sin límites de tiempo ni clasificaciones.",
        "Real recordings of a cow, pig, sheep, chicken, horse, rabbit, goat, duck, goose, donkey, dog, cat and bird. You can hear the rabbit nibble. All recordings are stored on this device under CC0 1.0.": "Grabaciones reales de vaca, cerdo, oveja, gallina, caballo, conejo, cabra, pato, ganso, burro, perro, gato y pájaro. También puedes oír al conejo mordisquear. Todas las grabaciones están guardadas en el dispositivo bajo CC0 1.0.",
        "Recordings: calebmills99, JarredGibb, michaelperfect, D4XX, Salsero_classic, BeeProductive, TheKingOfGeeks360, gibarroule, swiftoid and jahjahjahjah (Freesound); Joseph SARDIN (BigSoundBank).": "Grabaciones: calebmills99, JarredGibb, michaelperfect, D4XX, Salsero_classic, BeeProductive, TheKingOfGeeks360, gibarroule, swiftoid y jahjahjahjah (Freesound); Joseph SARDIN (BigSoundBank).",
        "This app saves your language and sound settings, the last activity you chose, your tractor game progress and your egg and apple totals on this device. There are no accounts, ads or tracking. The update check in parent settings only requests public app information from Apple. Speech and sounds play on this device.": "Esta app guarda en el dispositivo el idioma, los ajustes de sonido, la última actividad, el progreso del tractor y los totales de huevos y manzanas. No hay cuentas, anuncios ni seguimiento. La búsqueda de actualizaciones solo solicita a Apple información pública de la app. La voz y los sonidos se reproducen en el dispositivo.",
        "Could not open the purchase screen": "No se pudo abrir la pantalla de compra",
        "Hold your iPhone upright and try again.": "Coloca el iPhone en vertical e inténtalo de nuevo.",
        "For parents: what is seven times eight?": "Para padres: ¿cuánto es siete por ocho?",
        "Delete last digit": "Borrar el último número",
        "Open parent settings": "Abrir los ajustes para padres",
        "Catch apples is free. Unlock the other ten games with one purchase.": "Atrapa manzanas es gratis. Desbloquea los otros diez juegos con una sola compra.",
        "Match the baby animals": "Une las crías con sus padres",
        "Hide and seek": "El escondite",
        "Fix the fence": "Arregla la valla",
        "Help the ducklings cross": "Ayuda a los patitos a cruzar",
        "Back to farm map": "Volver al mapa de la granja",
        "Opening for a board": "Hueco para una tabla",
        "Board": "Tabla", "Hammer": "Martillo", "Nail": "Clavo",
        "Stone already in place": "Piedra ya colocada",
        "Place in the water": "Lugar en el agua",
        "Return to the bank": "Volver a la orilla",
        "Stepping stone": "Piedra para cruzar",
        "Select, then choose a destination.": "Selecciona y luego elige un destino.",
        "Checking for updates…": "Buscando actualizaciones…",
        "The app could not be found in the App Store yet.": "La app todavía no aparece en el App Store.",
        "An update is available.": "Hay una actualización disponible.",
        "This version is up to date.": "Esta versión está actualizada.",
        "The App Store is currently unavailable.": "El App Store no está disponible ahora.",
        "Pig": "Cerdo", "Lamb": "Cordero", "Farmer": "Granjero",
        "Catch apples for free. Unlock the other ten games with a single purchase.": "Atrapa manzanas gratis. Desbloquea los otros diez juegos con una sola compra.",
        "What animal do you hear? Animals: ": "¿Qué animal oyes? Animales: ",
        "Toms Little Farm": "La pequeña granja de Tom",
        "Play": "Jugar", "For parents": "Para padres", "Back": "Volver",
        "Language": "Idioma", "Automatic (region)": "Automático (región)",
        "App version": "Versión de la app", "Check for updates": "Buscar actualizaciones",
        "Sound": "Sonido", "Music": "Música", "Animal ambience": "Sonidos de animales de fondo",
        "Spoken instructions": "Instrucciones habladas", "Game sounds": "Sonidos del juego",
        "About the app": "Acerca de la app", "Animal sounds": "Sonidos de animales",
        "Close": "Cerrar", "Answer": "Respuesta", "Try again.": "Inténtalo de nuevo.",
        "Games": "Juegos", "Load price": "Cargar precio", "Restore purchases": "Restaurar compras",
        "No purchase found.": "No se encontró ninguna compra.",
        "The purchase is awaiting approval.": "La compra está pendiente de aprobación.",
        "The price could not be loaded.": "No se pudo cargar el precio.",
        "Something went wrong. Try again.": "Algo salió mal. Inténtalo de nuevo.",
        "Feed the animals": "Dar de comer a los animales", "Wash and brush": "Lavar y cepillar",
        "Drive the tractor": "Conducir el tractor", "The vegetable garden": "El huerto",
        "Find the eggs": "Buscar los huevos", "What animal do you hear?": "¿Qué animal oyes?",
        "Catch apples": "Atrapar manzanas", "Hay": "Heno", "Grain": "Grano",
        "Carrot": "Zanahoria", "Apple": "Manzana", "Tomato": "Tomate",
        "Peas": "Guisantes", "Bone": "Hueso", "Bowl of milk": "Cuenco de leche",
        "Fish": "Pescado", "Come play on the farm!": "¡Ven a jugar a la granja!",
        "Welcome to the barn": "Bienvenido al granero",
        "Can you wash me with the sponge? Move it over my coat.": "¿Me puedes lavar con la esponja? Pásala por mi pelaje.",
        "Can you brush me? Move the brush over my coat.": "¿Me puedes cepillar? Pasa el cepillo por mi pelaje.",
        "Can you rinse me? Move the shower head over my coat.": "¿Me puedes enjuagar? Pasa la ducha por mi pelaje.",
        "The farm could not load.": "No se pudo cargar la granja.",
        "Water the seed with the watering can.": "Riega la semilla con la regadera.",
        "Look, the little plant is growing!": "¡Mira, la plantita está creciendo!",
        "Drag the vegetables to the basket. The bunny likes carrots.": "Lleva las verduras a la cesta. Al conejito le gustan las zanahorias.",
        "Drag a seed to the soil.": "Lleva una semilla a la tierra.",
        "empty": "vacío", "planted": "sembrado", "watered": "regado",
        "growing": "creciendo", "ready to pick": "listo para recoger", "harvested": "recogido",
        "The bunny is coming.": "El conejito está llegando.",
        "The bunny is sitting by the basket.": "El conejito está junto a la cesta.",
        "The bunny is munching on the carrot.": "El conejito está comiendo la zanahoria.",
        "The bunny is hopping away.": "El conejito se aleja saltando.",
        "Oops, that egg is the wrong color": "Vaya, ese huevo es de otro color",
        "one two three four five": "uno dos tres cuatro cinco",
        " The tree is being watered.": " El árbol está recibiendo agua.",
        " Use the watering can to water the tree trunk.": " Riega el tronco con la regadera.",
        " There is a bale on the trailer.": " Hay una bala de heno en el remolque.",
        "The barn": "El granero", "The field": "El campo", "The garden": "El huerto",
        "The chicken coop": "El gallinero", "Apples": "Manzanas",
        "This game is locked": "Este juego está bloqueado",
        "All eleven games are unlocked.": "Los once juegos están desbloqueados.",
        "The games work offline and have no ads, accounts or subscriptions.": "Los juegos funcionan sin conexión y no tienen anuncios, cuentas ni suscripciones."
    ]

    static func translate(_ english: String) -> String {
        if let translated = strings[english] { return translated }
        if english.hasPrefix("Version ") { return "Versión " + english.dropFirst(8) }
        if english.hasPrefix("Open version ") { return "Abrir versión " + english.dropFirst(13) }
        if english.hasPrefix("Plot ") { return english.replacingOccurrences(of: "Plot ", with: "Parcela ") }
        return english
    }
}
