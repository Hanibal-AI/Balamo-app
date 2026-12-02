/// Une entrée de dictionnaire : définition et étymologie d'un mot.
class Mot {
  const Mot({
    required this.lemme,
    required this.nature,
    required this.definition,
    required this.statut,
    required this.certitude,
    required this.racines,
    required this.fiche,
  });

  final String lemme;
  final String nature;
  final String definition;

  /// « vérifiée » ou « à relire ».
  final String statut;

  /// Degré de certitude de l'étymologie (« établie », « discutée »…), s'il est connu.
  final String? certitude;

  final List<Racine> racines;
  final Fiche fiche;

  bool get definitionARelire => statut == 'à relire' && definition.isNotEmpty;

  bool get aEtymologie =>
      fiche.enUnePhrase.isNotEmpty ||
      fiche.origine.isNotEmpty ||
      racines.isNotEmpty;

  /// Entrée réduite à ce qu'apporte un [complement], pour un mot absent du
  /// dictionnaire.
  factory Mot.vide(String lemme) => Mot(
        lemme: lemme,
        nature: '',
        definition: '',
        statut: '',
        certitude: null,
        racines: const [],
        fiche: const Fiche(
            enUnePhrase: '', origine: '', aRetenir: '', sources: '', etapes: []),
      );

  /// Cette entrée, où le [complement] remplit ce qui manque. Une définition
  /// importée est « à relire ».
  Mot completePar(Complement complement) {
    final ajouteDefinition =
        definition.isEmpty && complement.definition.isNotEmpty;
    final ajouteEtymologie = !aEtymologie && complement.aEtymologie;
    if (!ajouteDefinition && !ajouteEtymologie) return this;
    return Mot(
      lemme: lemme,
      nature: nature,
      definition: ajouteDefinition ? complement.definition : definition,
      statut: ajouteDefinition ? 'à relire' : statut,
      certitude: certitude,
      racines: racines,
      fiche: !ajouteEtymologie
          ? fiche
          : complement.fiche ??
              Fiche(
                enUnePhrase: complement.etymologie,
                origine: '',
                aRetenir: fiche.aRetenir,
                sources: fiche.sources,
                etapes: fiche.etapes,
              ),
    );
  }

  factory Mot.fromJson(Map<String, dynamic> j) => Mot(
        lemme: (j['lemme'] ?? '') as String,
        nature: (j['nature'] ?? '') as String,
        definition: (j['definition'] ?? '') as String,
        statut: (j['statut'] ?? '') as String,
        certitude: j['certitude'] as String?,
        racines: ((j['racines'] ?? const []) as List)
            .map((r) => Racine.fromJson(r as Map<String, dynamic>))
            .toList(growable: false),
        fiche: Fiche.fromJson((j['fiche'] ?? const <String, dynamic>{})
            as Map<String, dynamic>),
      );
}

/// Définition et étymologie importées pour un mot (vides si absentes) : une
/// phrase venue du CSV, ou une [fiche] complète venue de
/// `tool/importer_fiches.dart`.
class Complement {
  const Complement({
    this.definition = '',
    this.etymologie = '',
    this.fiche,
    this.indiceOrigine = '',
  });

  final String definition;
  final String etymologie;
  final Fiche? fiche;

  /// Phrase de l'indice « Origine » : d'où vient ce mot, sans le nommer.
  final String indiceOrigine;

  bool get aEtymologie => etymologie.isNotEmpty || fiche != null;

  factory Complement.fromJson(Map<String, dynamic> j) => Complement(
        definition: (j['definition'] ?? '') as String,
        etymologie: (j['etymologie'] ?? '') as String,
        fiche: j['fiche'] == null
            ? null
            : Fiche.fromJson(j['fiche'] as Map<String, dynamic>),
        indiceOrigine: (j['indice_origine'] ?? '') as String,
      );
}

/// Racine (souvent indo-européenne) dont descend un mot.
class Racine {
  const Racine({
    required this.forme,
    required this.sens,
    required this.certitude,
    required this.note,
    required this.mots,
  });

  final String forme;
  final String sens;
  final String? certitude;
  final String note;

  /// Autres mots issus de la même racine.
  final List<String> mots;

  factory Racine.fromJson(Map<String, dynamic> j) => Racine(
        forme: (j['forme'] ?? '') as String,
        sens: (j['sens'] ?? '') as String,
        certitude: j['certitude'] as String?,
        note: (j['note'] ?? '') as String,
        mots: ((j['mots'] ?? const []) as List).cast<String>(),
      );
}

/// Fiche étymologique détaillée (texte en mini-markdown).
class Fiche {
  const Fiche({
    required this.enUnePhrase,
    required this.origine,
    required this.aRetenir,
    required this.sources,
    required this.etapes,
  });

  final String enUnePhrase;
  final String origine;
  final String aRetenir;
  final String sources;
  final List<EtapeFiche> etapes;

  factory Fiche.fromJson(Map<String, dynamic> j) => Fiche(
        enUnePhrase: (j['en_une_phrase'] ?? '') as String,
        origine: (j['origine'] ?? '') as String,
        aRetenir: (j['a_retenir'] ?? '') as String,
        sources: (j['sources'] ?? '') as String,
        etapes: ((j['etapes'] ?? const []) as List)
            .map((e) => EtapeFiche.fromJson(e as Map<String, dynamic>))
            .toList(growable: false),
      );
}

/// Une étape du « voyage du mot ».
class EtapeFiche {
  const EtapeFiche({required this.titre, required this.texte});

  final String titre;
  final String texte;

  factory EtapeFiche.fromJson(Map<String, dynamic> j) => EtapeFiche(
        titre: (j['titre'] ?? '') as String,
        texte: (j['texte'] ?? '') as String,
      );
}

/// Un mot de départ et ce que dit de lui une forme conjuguée ou accordée.
typedef SegmentForme = ({String lemme, List<String> descriptions});

/// Une forme conjuguée ou accordée (« giclait », « armilles »), décrite par son
/// ou ses mots de départ. Sa définition et son étymologie se déduisent de ces
/// segments : on ne stocke que le lemme et la description, pas la phrase.
class Forme {
  const Forme(this.segments);

  final List<SegmentForme> segments;

  /// « Forme de « gicler » : troisième personne du singulier de l'imparfait. »
  String get definition {
    final morceaux = [
      for (final s in segments)
        s.descriptions.isEmpty
            ? 'forme de « ${s.lemme} »'
            : 'forme de « ${s.lemme} » : ${s.descriptions.join(' ; ')}',
    ].join(' ; ');
    return '${morceaux[0].toUpperCase()}${morceaux.substring(1)}.';
  }

  /// « Son origine est celle de « gicler ». »
  String get origine =>
      'Son origine est celle de ${segments.map((s) => '« ${s.lemme} »').join(' et de ')}.';

  Complement get complement =>
      Complement(definition: definition, etymologie: origine);

  /// Lit `["gicler", 12]` : le lemme, puis les numéros de description dans
  /// [descriptions] ; plusieurs segments pour plusieurs lemmes.
  factory Forme.fromJson(List<dynamic> segments, List<String> descriptions) =>
      Forme([
        for (final brut in segments)
          (
            lemme: (brut as List).first as String,
            descriptions: [for (final i in brut.skip(1)) descriptions[i as int]],
          ),
      ]);
}
