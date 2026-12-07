// Langue de l'interface : français (texte source), anglais, néerlandais, allemand.
// t('Texte en français', {'n': 3}) renvoie la traduction dans la langue choisie ({n} remplacé).
// Les noms des musées viennent de Wikidata (catalog.json, champ names) ; pays, villes et continents d'ici.
import 'dart:io' show Platform;

const Map<String, String> languages = {'fr': 'Français', 'en': 'English', 'nl': 'Nederlands', 'de': 'Deutsch'};

String appLang = 'fr';

/// Langue du téléphone si elle est proposée, sinon anglais.
String deviceLang() {
  try {
    final code = Platform.localeName.split(RegExp('[_-]')).first.toLowerCase();
    return languages.containsKey(code) ? code : 'en';
  } catch (_) {
    return 'fr';
  }
}

String t(String fr, [Map<String, Object?> args = const {}]) {
  var s = appLang == 'fr' ? fr : (_tr[fr]?[appLang] ?? fr);
  args.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
  return s;
}

/// Pluriel simple : t(pl(n, 'œuvre', 'œuvres')).
String pl(num n, String one, String many) => n == 1 ? one : many;

// ---------------------------------------------------------------------------- noms propres

/// Nom propre : les libellés tout en majuscules (« MUSÉE DES BEAUX-ARTS ») passent en casse de titre,
/// les espaces superflus disparaissent.
String cleanName(String s) {
  var n = s.replaceAll(RegExp(r'\s+'), ' ').trim();
  final letters = n.replaceAll(RegExp(r'[^A-Za-zÀ-ÿ]'), '');
  if (letters.length > 3 && letters == letters.toUpperCase()) {
    const small = {'de', 'des', 'du', 'la', 'le', 'les', 'et', 'of', 'the', 'and', 'van', 'voor', 'der', 'für', 'di', 'del', 'y', 'e', 'à', 'au', 'aux', 'in', 'im'};
    var first = true;
    n = n.toLowerCase().split(' ').map((w) {
      final keep = !first && small.contains(w);
      first = false;
      if (keep || w.isEmpty) return w;
      return w.split('-').map((p) => p.isEmpty ? p : p[0].toUpperCase() + p.substring(1)).join('-');
    }).join(' ');
    n = n.replaceAllMapped(RegExp(r"\b([dl])'(\w)", caseSensitive: false),
        (m) => "${m[1]!.toLowerCase()}'${m[2]!.toUpperCase()}");
  }
  return n.isEmpty ? n : n[0].toUpperCase() + n.substring(1); // « musée Leopold » -> « Musée Leopold »
}

/// Noms des musées par langue, d'après le catalogue (rempli à chaque lecture du catalogue).
final Map<String, Map<String, String>> museumNames = {};

String museumName(String id, String fallback) {
  final names = museumNames[id];
  final n = names?[appLang] ?? names?['en'] ?? fallback;
  return cleanName(n.isEmpty ? fallback : n);
}

String countryName(String iso, [String? fallback]) {
  final c = _countries[iso.toUpperCase()];
  if (c == null) return fallback ?? iso;
  final i = const ['fr', 'en', 'nl', 'de'].indexOf(appLang);
  return c[i < 0 ? 1 : i];
}

String cityName(String frenchName) {
  final c = _cities[frenchName];
  if (c == null || appLang == 'fr') return frenchName;
  return c[const ['en', 'nl', 'de'].indexOf(appLang)];
}

String continentName(String fr) => t(fr);

// pays : [fr, en, nl, de]
const Map<String, List<String>> _countries = {
  'AT': ['Autriche', 'Austria', 'Oostenrijk', 'Österreich'],
  'BE': ['Belgique', 'Belgium', 'België', 'Belgien'],
  'CH': ['Suisse', 'Switzerland', 'Zwitserland', 'Schweiz'],
  'CZ': ['Tchéquie', 'Czechia', 'Tsjechië', 'Tschechien'],
  'DE': ['Allemagne', 'Germany', 'Duitsland', 'Deutschland'],
  'DK': ['Danemark', 'Denmark', 'Denemarken', 'Dänemark'],
  'ES': ['Espagne', 'Spain', 'Spanje', 'Spanien'],
  'FI': ['Finlande', 'Finland', 'Finland', 'Finnland'],
  'FR': ['France', 'France', 'Frankrijk', 'Frankreich'],
  'GB': ['Royaume-Uni', 'United Kingdom', 'Verenigd Koninkrijk', 'Vereinigtes Königreich'],
  'UK': ['Royaume-Uni', 'United Kingdom', 'Verenigd Koninkrijk', 'Vereinigtes Königreich'],
  'GR': ['Grèce', 'Greece', 'Griekenland', 'Griechenland'],
  'HU': ['Hongrie', 'Hungary', 'Hongarije', 'Ungarn'],
  'IE': ['Irlande', 'Ireland', 'Ierland', 'Irland'],
  'IT': ['Italie', 'Italy', 'Italië', 'Italien'],
  'VA': ['Vatican', 'Vatican City', 'Vaticaanstad', 'Vatikanstadt'],
  'LU': ['Luxembourg', 'Luxembourg', 'Luxemburg', 'Luxemburg'],
  'NL': ['Pays-Bas', 'Netherlands', 'Nederland', 'Niederlande'],
  'NO': ['Norvège', 'Norway', 'Noorwegen', 'Norwegen'],
  'PL': ['Pologne', 'Poland', 'Polen', 'Polen'],
  'PT': ['Portugal', 'Portugal', 'Portugal', 'Portugal'],
  'RO': ['Roumanie', 'Romania', 'Roemenië', 'Rumänien'],
  'SE': ['Suède', 'Sweden', 'Zweden', 'Schweden'],
  'RU': ['Russie', 'Russia', 'Rusland', 'Russland'],
  'IS': ['Islande', 'Iceland', 'IJsland', 'Island'],
  'EE': ['Estonie', 'Estonia', 'Estland', 'Estland'],
  'LV': ['Lettonie', 'Latvia', 'Letland', 'Lettland'],
  'LT': ['Lituanie', 'Lithuania', 'Litouwen', 'Litauen'],
  'SK': ['Slovaquie', 'Slovakia', 'Slowakije', 'Slowakei'],
  'SI': ['Slovénie', 'Slovenia', 'Slovenië', 'Slowenien'],
  'HR': ['Croatie', 'Croatia', 'Kroatië', 'Kroatien'],
  'RS': ['Serbie', 'Serbia', 'Servië', 'Serbien'],
  'BG': ['Bulgarie', 'Bulgaria', 'Bulgarije', 'Bulgarien'],
  'UA': ['Ukraine', 'Ukraine', 'Oekraïne', 'Ukraine'],
  'TR': ['Turquie', 'Turkey', 'Turkije', 'Türkei'],
  'MT': ['Malte', 'Malta', 'Malta', 'Malta'],
  'MC': ['Monaco', 'Monaco', 'Monaco', 'Monaco'],
  'US': ['États-Unis', 'United States', 'Verenigde Staten', 'Vereinigte Staaten'],
  'CA': ['Canada', 'Canada', 'Canada', 'Kanada'],
  'MX': ['Mexique', 'Mexico', 'Mexico', 'Mexiko'],
  'BR': ['Brésil', 'Brazil', 'Brazilië', 'Brasilien'],
  'AR': ['Argentine', 'Argentina', 'Argentinië', 'Argentinien'],
  'CL': ['Chili', 'Chile', 'Chili', 'Chile'],
  'CO': ['Colombie', 'Colombia', 'Colombia', 'Kolumbien'],
  'PE': ['Pérou', 'Peru', 'Peru', 'Peru'],
  'CU': ['Cuba', 'Cuba', 'Cuba', 'Kuba'],
  'JP': ['Japon', 'Japan', 'Japan', 'Japan'],
  'CN': ['Chine', 'China', 'China', 'China'],
  'TW': ['Taïwan', 'Taiwan', 'Taiwan', 'Taiwan'],
  'KR': ['Corée du Sud', 'South Korea', 'Zuid-Korea', 'Südkorea'],
  'IN': ['Inde', 'India', 'India', 'Indien'],
  'SG': ['Singapour', 'Singapore', 'Singapore', 'Singapur'],
  'HK': ['Hong Kong', 'Hong Kong', 'Hongkong', 'Hongkong'],
  'TH': ['Thaïlande', 'Thailand', 'Thailand', 'Thailand'],
  'IL': ['Israël', 'Israel', 'Israël', 'Israel'],
  'AE': ['Émirats arabes unis', 'United Arab Emirates', 'Verenigde Arabische Emiraten', 'Vereinigte Arabische Emirate'],
  'QA': ['Qatar', 'Qatar', 'Qatar', 'Katar'],
  'EG': ['Égypte', 'Egypt', 'Egypte', 'Ägypten'],
  'ZA': ['Afrique du Sud', 'South Africa', 'Zuid-Afrika', 'Südafrika'],
  'MA': ['Maroc', 'Morocco', 'Marokko', 'Marokko'],
  'AU': ['Australie', 'Australia', 'Australië', 'Australien'],
  'NZ': ['Nouvelle-Zélande', 'New Zealand', 'Nieuw-Zeeland', 'Neuseeland'],
};

// villes (nom français du registre) : [en, nl, de] — seulement celles dont le nom change
const Map<String, List<String>> _cities = {
  'Anvers': ['Antwerp', 'Antwerpen', 'Antwerpen'],
  'Athènes': ['Athens', 'Athene', 'Athen'],
  'Barcelone': ['Barcelona', 'Barcelona', 'Barcelona'],
  'Bruges': ['Bruges', 'Brugge', 'Brügge'],
  'Bruxelles': ['Brussels', 'Brussel', 'Brüssel'],
  'Bucarest': ['Bucharest', 'Boekarest', 'Bukarest'],
  'Bâle': ['Basel', 'Bazel', 'Basel'],
  'Cologne': ['Cologne', 'Keulen', 'Köln'],
  'Copenhague': ['Copenhagen', 'Kopenhagen', 'Kopenhagen'],
  'Cracovie': ['Kraków', 'Krakau', 'Krakau'],
  'Dresde': ['Dresden', 'Dresden', 'Dresden'],
  'Florence': ['Florence', 'Florence', 'Florenz'],
  'Francfort': ['Frankfurt', 'Frankfurt', 'Frankfurt am Main'],
  'Gand': ['Ghent', 'Gent', 'Gent'],
  'Genève': ['Geneva', 'Genève', 'Genf'],
  'Hambourg': ['Hamburg', 'Hamburg', 'Hamburg'],
  'Jérusalem': ['Jerusalem', 'Jeruzalem', 'Jerusalem'],
  'La Haye': ['The Hague', 'Den Haag', 'Den Haag'],
  'Lisbonne': ['Lisbon', 'Lissabon', 'Lissabon'],
  'Liège': ['Liège', 'Luik', 'Lüttich'],
  'Londres': ['London', 'Londen', 'London'],
  'Mexico': ['Mexico City', 'Mexico-Stad', 'Mexiko-Stadt'],
  'Milan': ['Milan', 'Milaan', 'Mailand'],
  'Montréal': ['Montreal', 'Montreal', 'Montreal'],
  'Moscou': ['Moscow', 'Moskou', 'Moskau'],
  'Munich': ['Munich', 'München', 'München'],
  'Naples': ['Naples', 'Napels', 'Neapel'],
  'Philadelphie': ['Philadelphia', 'Philadelphia', 'Philadelphia'],
  'Prague': ['Prague', 'Praag', 'Prag'],
  'Pékin': ['Beijing', 'Peking', 'Peking'],
  'Rome': ['Rome', 'Rome', 'Rom'],
  'Saint-Pétersbourg': ['Saint Petersburg', 'Sint-Petersburg', 'Sankt Petersburg'],
  'Salzbourg': ['Salzburg', 'Salzburg', 'Salzburg'],
  'Séoul': ['Seoul', 'Seoul', 'Seoul'],
  'Varsovie': ['Warsaw', 'Warschau', 'Warschau'],
  'Vatican': ['Vatican City', 'Vaticaanstad', 'Vatikanstadt'],
  'Venise': ['Venice', 'Venetië', 'Venedig'],
  'Vienne': ['Vienna', 'Wenen', 'Wien'],
  'Zurich': ['Zurich', 'Zürich', 'Zürich'],
  'Édimbourg': ['Edinburgh', 'Edinburgh', 'Edinburgh'],
  'Stockholm': ['Stockholm', 'Stockholm', 'Stockholm'],
};

// ---------------------------------------------------------------------------- textes de l'interface
// français -> {en, nl, de}

const Map<String, Map<String, String>> _tr = {
  // navigation
  'Scanner': {'en': 'Scan', 'nl': 'Scannen', 'de': 'Scannen'},
  'Ma collection': {'en': 'My collection', 'nl': 'Mijn collectie', 'de': 'Meine Sammlung'},
  'Wildcards': {'en': 'Wildcards', 'nl': 'Wildcards', 'de': 'Wildcards'},
  'Musées': {'en': 'Museums', 'nl': 'Musea', 'de': 'Museen'},
  'Langue': {'en': 'Language', 'nl': 'Taal', 'de': 'Sprache'},
  'Impossible de démarrer Clara :\n{e}': {
    'en': 'Clara could not start:\n{e}', 'nl': 'Clara kon niet starten:\n{e}', 'de': 'Clara konnte nicht starten:\n{e}'},
  // continents
  'Europe': {'en': 'Europe', 'nl': 'Europa', 'de': 'Europa'},
  'Amériques': {'en': 'Americas', 'nl': 'Amerika', 'de': 'Amerika'},
  'Asie': {'en': 'Asia', 'nl': 'Azië', 'de': 'Asien'},
  'Océanie': {'en': 'Oceania', 'nl': 'Oceanië', 'de': 'Ozeanien'},
  'Afrique': {'en': 'Africa', 'nl': 'Afrika', 'de': 'Afrika'},
  // progression, scan
  'œuvres exposées': {'en': 'works on display', 'nl': 'tentoongestelde werken', 'de': 'ausgestellte Werke'},
  'œuvres': {'en': 'works', 'nl': 'werken', 'de': 'Werke'},
  '{n} / {total} {what} découvertes · {pct} %': {
    'en': '{n} / {total} {what} discovered · {pct} %', 'nl': '{n} / {total} {what} ontdekt · {pct} %',
    'de': '{n} / {total} {what} entdeckt · {pct} %'},
  'Nouvelle œuvre : {title} — {n}/{total} à {museum} ({pct} %)': {
    'en': 'New work: {title} — {n}/{total} at {museum} ({pct} %)',
    'nl': 'Nieuw werk: {title} — {n}/{total} in {museum} ({pct} %)',
    'de': 'Neues Werk: {title} — {n}/{total} im {museum} ({pct} %)'},
  'Déjà dans ta collection : {title}': {
    'en': 'Already in your collection: {title}', 'nl': 'Al in je collectie: {title}', 'de': 'Schon in deiner Sammlung: {title}'},
  'Aucune caméra trouvée.': {'en': 'No camera found.', 'nl': 'Geen camera gevonden.', 'de': 'Keine Kamera gefunden.'},
  'Clara a besoin de la caméra pour reconnaître les œuvres. Autorise-la dans les réglages du téléphone.': {
    'en': 'Clara needs the camera to recognise artworks. Allow it in your phone settings.',
    'nl': 'Clara heeft de camera nodig om kunstwerken te herkennen. Sta dit toe in de instellingen van je telefoon.',
    'de': 'Clara braucht die Kamera, um Kunstwerke zu erkennen. Erlaube sie in den Einstellungen deines Telefons.'},
  'Caméra indisponible : {e}': {'en': 'Camera unavailable: {e}', 'nl': 'Camera niet beschikbaar: {e}', 'de': 'Kamera nicht verfügbar: {e}'},
  'Échec de la reconnaissance : {e}': {'en': 'Recognition failed: {e}', 'nl': 'Herkenning mislukt: {e}', 'de': 'Erkennung fehlgeschlagen: {e}'},
  'Où es-tu ?': {'en': 'Where are you?', 'nl': 'Waar ben je?', 'de': 'Wo bist du?'},
  'Reconnaître partout': {'en': 'Recognise everywhere', 'nl': 'Overal herkennen', 'de': 'Überall erkennen'},
  'Cadre le tableau, puis appuie': {
    'en': 'Frame the painting, then tap', 'nl': 'Kader het schilderij in en tik', 'de': 'Bild anvisieren, dann tippen'},
  'Dans les {n} musées téléchargés': {
    'en': 'In the {n} downloaded museums', 'nl': 'In de {n} gedownloade musea', 'de': 'In den {n} geladenen Museen'},
  'Télécharger d\'autres musées': {'en': 'Download more museums', 'nl': 'Meer musea downloaden', 'de': 'Weitere Museen laden'},
  'C\'est bien celle-ci ?': {'en': 'Is this the one?', 'nl': 'Is dit hem?', 'de': 'Ist es dieses?'},
  'Déjà dans ta collection': {'en': 'Already in your collection', 'nl': 'Al in je collectie', 'de': 'Schon in deiner Sammlung'},
  'Oui': {'en': 'Yes', 'nl': 'Ja', 'de': 'Ja'},
  'Oui, l\'ajouter à ma collection': {
    'en': 'Yes, add it to my collection', 'nl': 'Ja, aan mijn collectie toevoegen', 'de': 'Ja, zu meiner Sammlung hinzufügen'},
  'Ou peut-être :': {'en': 'Or maybe:', 'nl': 'Of misschien:', 'de': 'Oder vielleicht:'},
  'Aucune de celles-ci': {'en': 'None of these', 'nl': 'Geen van deze', 'de': 'Keines davon'},
  // collection
  '{n} œuvre dans {m} musée': {'en': '{n} work in {m} museum', 'nl': '{n} werk in {m} museum', 'de': '{n} Werk in {m} Museum'},
  '{n} œuvres dans {m} musée': {'en': '{n} works in {m} museum', 'nl': '{n} werken in {m} museum', 'de': '{n} Werke in {m} Museum'},
  '{n} œuvres dans {m} musées': {'en': '{n} works in {m} museums', 'nl': '{n} werken in {m} musea', 'de': '{n} Werke in {m} Museen'},
  'Favoris': {'en': 'Favourites', 'nl': 'Favorieten', 'de': 'Favoriten'},
  'Aucune œuvre pour l\'instant.\nScanne un tableau pour commencer ta collection.': {
    'en': 'No works yet.\nScan a painting to start your collection.',
    'nl': 'Nog geen werken.\nScan een schilderij om je collectie te beginnen.',
    'de': 'Noch keine Werke.\nScanne ein Gemälde, um deine Sammlung zu beginnen.'},
  // musées
  '{name} est prêt : tu peux y scanner, même hors ligne.': {
    'en': '{name} is ready: you can scan there, even offline.', 'nl': '{name} is klaar: je kunt er scannen, ook offline.',
    'de': '{name} ist bereit: du kannst dort scannen, auch offline.'},
  'Téléchargement de {name} impossible : {e}': {
    'en': 'Could not download {name}: {e}', 'nl': '{name} downloaden mislukt: {e}', 'de': '{name} konnte nicht geladen werden: {e}'},
  'Musée, ville, pays…': {'en': 'Museum, city, country…', 'nl': 'Museum, stad, land…', 'de': 'Museum, Stadt, Land…'},
  'Liste des musées indisponible ({e}) : seuls les musées déjà téléchargés sont affichés. Tire vers le bas pour réessayer.': {
    'en': 'Museum list unavailable ({e}): only downloaded museums are shown. Pull down to retry.',
    'nl': 'Museumlijst niet beschikbaar ({e}): alleen gedownloade musea worden getoond. Trek omlaag om opnieuw te proberen.',
    'de': 'Museumsliste nicht verfügbar ({e}): nur geladene Museen werden angezeigt. Zum Aktualisieren nach unten ziehen.'},
  'Liste des musées non actualisée ({e}) : dernière liste connue affichée.': {
    'en': 'Museum list not refreshed ({e}): showing the last known list.',
    'nl': 'Museumlijst niet bijgewerkt ({e}): laatst bekende lijst wordt getoond.',
    'de': 'Museumsliste nicht aktualisiert ({e}): letzte bekannte Liste wird angezeigt.'},
  '{n} musée · {i} sur ce téléphone': {
    'en': '{n} museum · {i} on this phone', 'nl': '{n} museum · {i} op deze telefoon', 'de': '{n} Museum · {i} auf diesem Telefon'},
  '{n} musées · {i} sur ce téléphone': {
    'en': '{n} museums · {i} on this phone', 'nl': '{n} musea · {i} op deze telefoon', 'de': '{n} Museen · {i} auf diesem Telefon'},
  '{n} musée': {'en': '{n} museum', 'nl': '{n} museum', 'de': '{n} Museum'},
  '{n} musées': {'en': '{n} museums', 'nl': '{n} musea', 'de': '{n} Museen'},
  'Télécharger les {n} musées ({size})': {
    'en': 'Download all {n} museums ({size})', 'nl': 'Alle {n} musea downloaden ({size})', 'de': 'Alle {n} Museen laden ({size})'},
  'Téléchargement… {pct} %': {'en': 'Downloading… {pct} %', 'nl': 'Downloaden… {pct} %', 'de': 'Wird geladen… {pct} %'},
  'Mise à jour disponible ({size})': {
    'en': 'Update available ({size})', 'nl': 'Update beschikbaar ({size})', 'de': 'Aktualisierung verfügbar ({size})'},
  'Supprimer {name} ?': {'en': 'Delete {name}?', 'nl': '{name} verwijderen?', 'de': '{name} löschen?'},
  'Ta collection est conservée ; tu pourras retélécharger le musée.': {
    'en': 'Your collection is kept; you can download the museum again.',
    'nl': 'Je collectie blijft bewaard; je kunt het museum opnieuw downloaden.',
    'de': 'Deine Sammlung bleibt erhalten; du kannst das Museum erneut laden.'},
  'Annuler': {'en': 'Cancel', 'nl': 'Annuleren', 'de': 'Abbrechen'},
  'Supprimer': {'en': 'Delete', 'nl': 'Verwijderen', 'de': 'Löschen'},
  'Scanner dans ce musée': {'en': 'Scan in this museum', 'nl': 'Scannen in dit museum', 'de': 'In diesem Museum scannen'},
  'Mettre à jour': {'en': 'Update', 'nl': 'Bijwerken', 'de': 'Aktualisieren'},
  'Supprimer du téléphone': {'en': 'Remove from phone', 'nl': 'Van telefoon verwijderen', 'de': 'Vom Telefon entfernen'},
  '{n} œuvres · {size}': {'en': '{n} works · {size}', 'nl': '{n} werken · {size}', 'de': '{n} Werke · {size}'},
  'Nécessite une version plus récente de Clara': {
    'en': 'Requires a newer version of Clara', 'nl': 'Vereist een nieuwere versie van Clara', 'de': 'Erfordert eine neuere Version von Clara'},
  'Télécharger': {'en': 'Download', 'nl': 'Downloaden', 'de': 'Laden'},
  'Ce musée ne publie pas la liste des œuvres exposées : toutes ses peintures connues sont listées, certaines peuvent être en réserve.': {
    'en': 'This museum does not publish which works are on display: all its known paintings are listed, some may be in storage.',
    'nl': 'Dit museum publiceert niet welke werken tentoongesteld zijn: alle bekende schilderijen staan erin, sommige kunnen in het depot zijn.',
    'de': 'Dieses Museum veröffentlicht nicht, welche Werke ausgestellt sind: alle bekannten Gemälde sind gelistet, manche können im Depot sein.'},
  'Titre, artiste…': {'en': 'Title, artist…', 'nl': 'Titel, kunstenaar…', 'de': 'Titel, Künstler…'},
  'Anonyme': {'en': 'Anonymous', 'nl': 'Anoniem', 'de': 'Anonym'},
  // fiche
  '{i} / {n}  ·  balaie pour passer à la suivante': {
    'en': '{i} / {n}  ·  swipe for the next one', 'nl': '{i} / {n}  ·  veeg voor de volgende', 'de': '{i} / {n}  ·  wischen für das nächste'},
  'Retirer des favoris': {'en': 'Remove from favourites', 'nl': 'Uit favorieten verwijderen', 'de': 'Aus Favoriten entfernen'},
  'Ajouter aux favoris': {'en': 'Add to favourites', 'nl': 'Aan favorieten toevoegen', 'de': 'Zu Favoriten hinzufügen'},
  'Description': {'en': 'Description', 'nl': 'Beschrijving', 'de': 'Beschreibung'},
  'À observer': {'en': 'What to look for', 'nl': 'Om op te letten', 'de': 'Worauf achten'},
  'Contexte et histoire': {'en': 'Context and history', 'nl': 'Context en geschiedenis', 'de': 'Kontext und Geschichte'},
  'Anecdotes': {'en': 'Anecdotes', 'nl': 'Anekdotes', 'de': 'Anekdoten'},
  'Iconographie': {'en': 'Iconography', 'nl': 'Iconografie', 'de': 'Ikonografie'},
  'Création': {'en': 'Creation', 'nl': 'Ontstaan', 'de': 'Entstehung'},
  'Provenance': {'en': 'Provenance', 'nl': 'Herkomst', 'de': 'Provenienz'},
  'Expositions': {'en': 'Exhibitions', 'nl': 'Tentoonstellingen', 'de': 'Ausstellungen'},
  'Artiste inconnu': {'en': 'Unknown artist', 'nl': 'Onbekende kunstenaar', 'de': 'Unbekannter Künstler'},
  'Sans titre': {'en': 'Untitled', 'nl': 'Zonder titel', 'de': 'Ohne Titel'},
  'L\'œuvre': {'en': 'The work', 'nl': 'Het werk', 'de': 'Das Werk'},
  'L\'artiste': {'en': 'The artist', 'nl': 'De kunstenaar', 'de': 'Der Künstler'},
  'Date': {'en': 'Date', 'nl': 'Datum', 'de': 'Datum'},
  'Technique': {'en': 'Technique', 'nl': 'Techniek', 'de': 'Technik'},
  'Dimensions': {'en': 'Dimensions', 'nl': 'Afmetingen', 'de': 'Maße'},
  'Matériaux': {'en': 'Materials', 'nl': 'Materialen', 'de': 'Materialien'},
  'Musée': {'en': 'Museum', 'nl': 'Museum', 'de': 'Museum'},
  'Emplacement': {'en': 'Location', 'nl': 'Locatie', 'de': 'Standort'},
  'Inventaire': {'en': 'Inventory no.', 'nl': 'Inventarisnr.', 'de': 'Inventarnr.'},
  'À propos': {'en': 'About', 'nl': 'Over dit werk', 'de': 'Über das Werk'},
  'En bref': {'en': 'At a glance', 'nl': 'In het kort', 'de': 'Auf einen Blick'},
  'Source': {'en': 'Source', 'nl': 'Bron', 'de': 'Quelle'},
  'Pour comprendre': {'en': 'Good to know', 'nl': 'Goed om te weten', 'de': 'Gut zu wissen'},
  'Sources': {'en': 'Sources', 'nl': 'Bronnen', 'de': 'Quellen'},
  'Pas d\'informations publiques sur cet artiste pour l\'instant.': {
    'en': 'No public information about this artist yet.', 'nl': 'Nog geen openbare informatie over deze kunstenaar.',
    'de': 'Noch keine öffentlichen Informationen zu diesem Künstler.'},
  'Biographie': {'en': 'Biography', 'nl': 'Biografie', 'de': 'Biografie'},
  'Style et mouvements': {'en': 'Style and movements', 'nl': 'Stijl en stromingen', 'de': 'Stil und Strömungen'},
  'Mouvements': {'en': 'Movements', 'nl': 'Stromingen', 'de': 'Strömungen'},
  'Métier': {'en': 'Occupation', 'nl': 'Beroep', 'de': 'Beruf'},
  'Maîtres': {'en': 'Teachers', 'nl': 'Leermeesters', 'de': 'Lehrer'},
  'Élèves': {'en': 'Students', 'nl': 'Leerlingen', 'de': 'Schüler'},
  'Œuvres principales': {'en': 'Major works', 'nl': 'Belangrijkste werken', 'de': 'Hauptwerke'},
  'Du même artiste, ici': {'en': 'By the same artist, here', 'nl': 'Van dezelfde kunstenaar, hier', 'de': 'Vom selben Künstler, hier'},
  'Réduire': {'en': 'Show less', 'nl': 'Minder', 'de': 'Weniger'},
  'Lire la suite': {'en': 'Read more', 'nl': 'Lees meer', 'de': 'Weiterlesen'},
  'Dans ta collection': {'en': 'In your collection', 'nl': 'In je collectie', 'de': 'In deiner Sammlung'},
  'Je l\'ai vue : ajouter à ma collection': {
    'en': 'I\'ve seen it: add to my collection', 'nl': 'Gezien: aan mijn collectie toevoegen', 'de': 'Gesehen: zu meiner Sammlung hinzufügen'},
  'Supprimer cette photo ?': {'en': 'Delete this photo?', 'nl': 'Deze foto verwijderen?', 'de': 'Dieses Foto löschen?'},
  'Le tableau': {'en': 'The painting', 'nl': 'Het schilderij', 'de': 'Das Gemälde'},
  'Touche pour voir ta photo': {'en': 'Tap to see your photo', 'nl': 'Tik om je foto te zien', 'de': 'Tippen für dein Foto'},
  'Ta photo {i}/{n} · touche pour la suivante': {
    'en': 'Your photo {i}/{n} · tap for the next', 'nl': 'Jouw foto {i}/{n} · tik voor de volgende',
    'de': 'Dein Foto {i}/{n} · tippen für das nächste'},
  'Ta photo · touche pour revenir au tableau': {
    'en': 'Your photo · tap to go back to the painting', 'nl': 'Jouw foto · tik om terug te gaan naar het schilderij',
    'de': 'Dein Foto · tippen, um zum Gemälde zurückzukehren'},
  "Photo d'archive en noir et blanc : les couleurs de l'œuvre n'y apparaissent pas": {
    'en': 'Black-and-white archive photo: the colours of the work are not shown',
    'nl': 'Zwart-witte archieffoto: de kleuren van het werk zijn niet te zien',
    'de': 'Schwarz-Weiß-Archivfoto: die Farben des Werks sind nicht zu sehen'},
  'Plein écran': {'en': 'Full screen', 'nl': 'Volledig scherm', 'de': 'Vollbild'},
  'Ta photo': {'en': 'Your photo', 'nl': 'Jouw foto', 'de': 'Dein Foto'},
  'Image du musée': {'en': 'Museum image', 'nl': 'Afbeelding van het museum', 'de': 'Bild des Museums'},
  'Ajouter une note': {'en': 'Add a note', 'nl': 'Notitie toevoegen', 'de': 'Notiz hinzufügen'},
  'Ce que tu as ressenti, remarqué…': {
    'en': 'What you felt, what you noticed…', 'nl': 'Wat je voelde, wat je opviel…', 'de': 'Was du gefühlt, was du bemerkt hast…'},
  'Terminer': {'en': 'Done', 'nl': 'Klaar', 'de': 'Fertig'},
  'Modifier': {'en': 'Edit', 'nl': 'Bewerken', 'de': 'Bearbeiten'},
  'Supprimer la note': {'en': 'Delete note', 'nl': 'Notitie verwijderen', 'de': 'Notiz löschen'},
  'Exposée': {'en': 'On display', 'nl': 'Tentoongesteld', 'de': 'Ausgestellt'},
  'Non exposée actuellement': {'en': 'Not currently on display', 'nl': 'Momenteel niet tentoongesteld', 'de': 'Derzeit nicht ausgestellt'},
  'Temporairement absente': {'en': 'Temporarily away', 'nl': 'Tijdelijk afwezig', 'de': 'Vorübergehend abwesend'},
  'né en {y}': {'en': 'born in {y}', 'nl': 'geboren in {y}', 'de': 'geboren {y}'},
  'mort en {y}': {'en': 'died in {y}', 'nl': 'overleden in {y}', 'de': 'gestorben {y}'},
  'né': {'en': 'born', 'nl': 'geboren', 'de': 'geboren'},
  'mort': {'en': 'died', 'nl': 'overleden', 'de': 'gestorben'},
  'à {place}': {'en': 'in {place}', 'nl': 'in {place}', 'de': 'in {place}'},
  // libellés venant des packs
  'Genre': {'en': 'Genre', 'nl': 'Genre', 'de': 'Gattung'},
  'Mouvement': {'en': 'Movement', 'nl': 'Stroming', 'de': 'Strömung'},
  'Sujet': {'en': 'Subject', 'nl': 'Onderwerp', 'de': 'Motiv'},
  'Sujet principal': {'en': 'Main subject', 'nl': 'Hoofdonderwerp', 'de': 'Hauptmotiv'},
  'Sujets représentés': {'en': 'Depicted', 'nl': 'Afgebeeld', 'de': 'Dargestellt'},
  'Support': {'en': 'Support', 'nl': 'Drager', 'de': 'Bildträger'},
  'Lieu de création': {'en': 'Place of creation', 'nl': 'Plaats van ontstaan', 'de': 'Entstehungsort'},
  'Commanditaire': {'en': 'Commissioned by', 'nl': 'Opdrachtgever', 'de': 'Auftraggeber'},
  'Inspiré de': {'en': 'Inspired by', 'nl': 'Geïnspireerd door', 'de': 'Inspiriert von'},
  'Entrée au musée': {'en': 'Acquired', 'nl': 'Verworven', 'de': 'Erworben'},
  'Sur Wikipédia': {'en': 'On Wikipedia', 'nl': 'Op Wikipedia', 'de': 'Auf Wikipedia'},
  'Style': {'en': 'Style', 'nl': 'Stijl', 'de': 'Stil'},
  // wildcards
  'Nouveau tirage': {'en': 'New draw', 'nl': 'Nieuwe trekking', 'de': 'Neu mischen'},
  'Des œuvres au hasard. Télécharge d\'autres musées pour élargir le tirage.': {
    'en': 'Random artworks. Download more museums to widen the draw.',
    'nl': 'Willekeurige kunstwerken. Download meer musea voor meer variatie.',
    'de': 'Zufällige Kunstwerke. Lade weitere Museen für mehr Auswahl.'},
  'Des œuvres au hasard parmi tes {n} musées. Balaie pour la suivante.': {
    'en': 'Random artworks from your {n} museums. Swipe for the next one.',
    'nl': 'Willekeurige kunstwerken uit je {n} musea. Veeg voor de volgende.',
    'de': 'Zufällige Kunstwerke aus deinen {n} Museen. Wischen für das nächste.'},
  'Télécharger des musées': {'en': 'Download museums', 'nl': 'Musea downloaden', 'de': 'Museen laden'},
  'Ajouter à ma collection': {'en': 'Add to my collection', 'nl': 'Aan mijn collectie toevoegen', 'de': 'Zu meiner Sammlung hinzufügen'},
  'Voir la fiche': {'en': 'View details', 'nl': 'Details bekijken', 'de': 'Details ansehen'},
  // erreurs du catalogue
  'pas de connexion Internet': {'en': 'no Internet connection', 'nl': 'geen internetverbinding', 'de': 'keine Internetverbindung'},
  'aucune release ne contient encore de catalogue': {
    'en': 'no release contains a catalogue yet', 'nl': 'nog geen release met een catalogus', 'de': 'noch kein Release mit Katalog'},
  'fichier corrompu (empreinte SHA-256 différente), réessaie': {
    'en': 'corrupted file (SHA-256 mismatch), please retry', 'nl': 'beschadigd bestand (SHA-256 klopt niet), probeer opnieuw',
    'de': 'beschädigte Datei (SHA-256 stimmt nicht), bitte erneut versuchen'},
};
