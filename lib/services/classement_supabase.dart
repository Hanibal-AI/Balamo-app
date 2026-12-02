import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';
import '../models/niveau.dart';
import 'classement.dart';

/// Codes d'erreur levés par les fonctions SQL (`raise exception '…'`), et ce
/// que le joueur en lit. Un code absent d'ici donne [_messageParDefaut].
const Map<String, String> _messagesServeur = {
  'trop_rapide': 'Tu envoies tes scores trop vite : réessaie dans un instant.',
  'score_invalide': 'Ce score a été refusé par le classement.',
  'niveau_non_classe': "Ce niveau n'a pas de classement.",
};

const String _messageParDefaut =
    'Le classement est injoignable. Vérifie ta connexion et réessaie.';

Future<Classement>? _classementOuvert;

/// Ouvre le classement en ligne. Si Supabase ne démarre pas, le jeu reste
/// jouable : le classement est alors [ClassementIndisponible]. Supabase ne
/// s'initialise qu'une fois : les appels suivants renvoient le même résultat.
Future<Classement> ouvrirClassement() => _classementOuvert ??= _ouvrir();

Future<Classement> _ouvrir() async {
  try {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.clePublique,
    );
    return ClassementSupabase(Supabase.instance.client);
  } catch (e) {
    debugPrint('Classement indisponible : $e');
    return const ClassementIndisponible();
  }
}

/// Classement hébergé sur Supabase : connexion anonyme (aucun compte à créer),
/// puis appels aux fonctions SQL de `supabase/migrations/`.
class ClassementSupabase implements Classement {
  ClassementSupabase(this._client);

  final SupabaseClient _client;

  @override
  Future<String> monPseudo() async => await _appeler('mon_pseudo') as String;

  @override
  Future<String> changerPseudo(String pseudo) async {
    if (!Classement.formatPseudo.hasMatch(pseudo.trim())) {
      throw const PseudoInvalide();
    }
    return await _appeler('changer_pseudo', {'p_pseudo': pseudo}) as String;
  }

  @override
  Future<void> envoyerScore({
    required Niveau niveau,
    required int score,
    required int etoiles,
  }) => _appeler('envoyer_score', {
    'p_niveau': niveau.numero,
    'p_score': score,
    'p_etoiles': etoiles,
  });

  @override
  Future<List<LigneClassement>> lire(Niveau niveau, Periode periode) async {
    final lignes = await _appeler('classement', {
      'p_niveau': niveau.numero,
      'p_periode': periode.codeServeur,
    }) as List<dynamic>;
    return [
      for (final ligne in lignes.cast<Map<String, dynamic>>())
        LigneClassement(
          rang: (ligne['rang'] as num).toInt(),
          pseudo: ligne['pseudo'] as String,
          score: (ligne['score'] as num).toInt(),
          estMoi: ligne['est_moi'] as bool,
        ),
    ];
  }

  @override
  Future<void> supprimerCompte() async {
    await _appeler('supprimer_mon_compte');
    await _client.auth.signOut();
  }

  /// Appelle une fonction SQL après s'être assuré d'une connexion, et traduit
  /// toute erreur en [ErreurClassement] lisible par le joueur.
  Future<dynamic> _appeler(
    String fonction, [
    Map<String, dynamic>? params,
  ]) async {
    try {
      if (_client.auth.currentSession == null) {
        await _client.auth.signInAnonymously();
      }
      return await _client.rpc(fonction, params: params);
    } on PostgrestException catch (e) {
      throw _traduire(e);
    } catch (e) {
      debugPrint('Classement : $e');
      throw const ErreurClassement(_messageParDefaut);
    }
  }

  ErreurClassement _traduire(PostgrestException e) {
    switch (e.message) {
      case 'pseudo_pris':
        return const PseudoPris();
      case 'pseudo_invalide':
        return const PseudoInvalide();
    }
    debugPrint('Classement : ${e.message}');
    return ErreurClassement(_messagesServeur[e.message] ?? _messageParDefaut);
  }
}
