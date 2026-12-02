#!/usr/bin/env python3
"""Extrait du dump du Wiktionnaire français ce dont Balamo a besoin.

Le dump pèse plusieurs Go : on le lit en flux et on ne garde que les pages dont
le titre est un mot du jeu (liste fournie en CSV). Pour chacune, on garde
seulement les lignes de définition des sections « forme conjuguée ou accordée »
(`{{S|nature|fr|flexion}}`) et on note si la page a aussi une entrée de mot
« normal » (un lemme). Le résultat est un fichier JSON par ligne, que lit
`tool/importer_wiktionnaire.dart`.

    1. Télécharger le dump (≈ 900 Mo) :
       https://dumps.wikimedia.org/frwiktionary/latest/frwiktionary-latest-pages-articles.xml.bz2
    2. dart run tool/exporter_a_remplir.dart --sortie=/chemin/a-remplir.csv
    3. python3 -I tool/extraire_wiktionnaire.py dump.xml.bz2 a-remplir.csv extrait.jsonl

Pour les mots « normaux » (lemmes), on garde aussi les premières définitions
et l'étymologie, nettoyées du wikitexte (`definitions`, `etymologie`). Une
étymologie absente ou réduite à une ébauche est laissée vide.

Le contenu du Wiktionnaire est sous licence CC BY-SA 4.0 : voir docs/sources.md.
"""
import bz2
import json
import re
import sys
import xml.etree.ElementTree as ET

# Début de la section française, et de la section d'une autre langue.
SECTION_FR = '== {{langue|fr}} =='
AUTRE_LANGUE = re.compile(r'^== \{\{langue\|', re.M)

# En-tête d'une section de nature : « === {{S|verbe|fr|flexion}} === ».
ENTETE = re.compile(r'^=+ *\{\{S\|([^|}]+)\|fr(\|[^}]*)?\}\} *=+ *$', re.M)

# Un mot rare du jeu peut avoir plusieurs formes : on borne le volume gardé.
LIGNES_MAX = 12

# Définitions gardées par mot, et longueur maximale d'un texte gardé.
DEFINITIONS_MAX = 3
LONGUEUR_MAX = 400

# Section d'étymologie : « === {{S|étymologie}} === » et son texte.
ETYMOLOGIE = re.compile(r'^=+ *\{\{S\|étymologie\}\} *=+ *$', re.M)
PROCHAINE_SECTION = re.compile(r'^=', re.M)

# Langues les plus courantes dans {{étyl|code|fr|mot=…}}.
LANGUES = {
    'la': 'latin', 'grc': 'grec ancien', 'en': 'anglais', 'it': 'italien',
    'es': 'espagnol', 'de': 'allemand', 'ar': 'arabe', 'nl': 'néerlandais',
    'pt': 'portugais', 'fro': 'ancien français', 'frm': 'moyen français',
    'gmh': 'moyen haut allemand', 'frk': 'francique', 'gem': 'germanique',
    'ca': 'catalan', 'oc': 'occitan', 'ja': 'japonais', 'ru': 'russe',
    'la-vul': 'latin vulgaire', 'lat': 'latin', 'ine': 'indo-européen',
    'sa': 'sanskrit', 'tr': 'turc', 'fa': 'persan', 'he': 'hébreu',
    'la-med': 'latin médiéval', 'la-tar': 'latin tardif', 'ga': 'irlandais',
    'br': 'breton', 'sv': 'suédois', 'da': 'danois', 'no': 'norvégien',
    'pl': 'polonais', 'cs': 'tchèque', 'hu': 'hongrois', 'zh': 'chinois',
}

LIEN = re.compile(r'\[\[([^\]|]+)(?:\|([^\]]*))?\]\]')
ETYL = re.compile(r'\{\{étyl\|([^|}]+)\|[^|}]+(?:\|([^}]*))?\}\}')
MODELE = re.compile(r'\{\{([^{}]*)\}\}')
BALISE = re.compile(r'<ref[^>]*>.*?</ref>|<ref[^>/]*/>|<[^>]+>', re.S)


def _etyl(m):
    """`{{étyl|la|fr|mot=aqua}}` → « latin aqua »."""
    langue = LANGUES.get(m.group(1), '')
    mot = ''
    for morceau in (m.group(2) or '').split('|'):
        if morceau.startswith('mot='):
            mot = morceau[4:]
    return f'{langue} {mot}'.strip() if langue else mot


def _modele(m):
    """Un modèle simple : on garde ce qui se lit, on jette le reste."""
    morceaux = m.group(1).split('|')
    nom = morceaux[0].strip()
    libres = [x for x in morceaux[1:] if x and '=' not in x]
    if nom in ('lexique', 'term'):
        domaines = [x for x in libres if x != 'fr']
        return f"({', '.join(domaines)}) " if domaines else ''
    if nom in ('w', 'lien', 'l', 'mot', 'terme', 'date'):
        return libres[0] if libres else ''
    if nom in ('siècle', 'siècle2'):
        return f'{libres[0]}e siècle' if libres else ''
    return ''


def nettoyer(wikitexte):
    """Du wikitexte au texte brut lisible (liens, modèles, balises retirés)."""
    texte = BALISE.sub('', wikitexte)
    texte = ETYL.sub(_etyl, texte)
    precedent = None
    while precedent != texte:
        precedent = texte
        texte = MODELE.sub(_modele, texte)
    texte = LIEN.sub(lambda m: m.group(2) or m.group(1).split('#')[0], texte)
    texte = texte.replace("'" * 3, '').replace("'" * 2, '').replace('’', "'")
    texte = re.sub(r'\(\s*\)', '', texte)
    texte = re.sub(r'\s+([,.;:])', r'\1', texte)
    return re.sub(r'\s+', ' ', texte).strip(' ,;:')


def definitions_du_lemme(corps):
    """Les premières définitions « # … » d'une section de nature."""
    definitions = []
    for ligne in corps.splitlines():
        if not ligne.startswith('# '):
            continue
        if 'ébauche-déf' in ligne or '{{sens-numéroté' in ligne:
            continue
        texte = nettoyer(ligne[2:])
        if len(texte) >= 3:
            definitions.append(texte[:LONGUEUR_MAX])
        if len(definitions) == DEFINITIONS_MAX:
            break
    return definitions


def etymologie_de(francais):
    """L'étymologie nettoyée de la section française, ou '' si absente/ébauche."""
    debut = ETYMOLOGIE.search(francais)
    if not debut:
        return ''
    reste = francais[debut.end():]
    suite = PROCHAINE_SECTION.search(reste)
    corps = reste[:suite.start()] if suite else reste
    if 'ébauche-étym' in corps:
        return ''
    texte = nettoyer(corps)
    texte = re.sub(r'^:+\s*', '', texte)
    return texte[:LONGUEUR_MAX] if len(texte) >= 8 else ''


def titres_du_jeu(chemin_csv):
    """Les mots (deuxième colonne) du CSV exporté par exporter_a_remplir.dart."""
    with open(chemin_csv, encoding='utf-8-sig') as f:
        lignes = f.read().splitlines()[1:]
    return {ligne.split('|')[1] for ligne in lignes if ligne}


def analyser_page(wikitexte):
    """`{'flexions': [lignes de définition], 'lemme': bool}`, ou None."""
    morceaux = wikitexte.split(SECTION_FR, 1)
    if len(morceaux) < 2:
        return None
    francais = AUTRE_LANGUE.split(morceaux[1], 1)[0]

    entetes = list(ENTETE.finditer(francais))
    flexions, lemme, definitions = [], False, []
    for i, entete in enumerate(entetes):
        est_flexion = 'flexion' in (entete.group(2) or '')
        fin = entetes[i + 1].start() if i + 1 < len(entetes) else len(francais)
        if not est_flexion:
            lemme = True
            corps = re.split(r'^=+ *\{\{S\|', francais[entete.end():fin], 1, flags=re.M)[0]
            definitions += definitions_du_lemme(corps)
            continue
        # Sections non-nature (anagrammes, synonymes…) : on coupe au « === » suivant.
        corps = re.split(r'^=+ *\{\{S\|', francais[entete.end():fin], 1, flags=re.M)[0]
        for ligne in corps.splitlines():
            # « # définition » : les exemples (« #* ») ne nous servent pas.
            if ligne.startswith('# '):
                flexions.append(ligne)
    if not flexions and not lemme:
        return None
    page = {'flexions': flexions[:LIGNES_MAX], 'lemme': lemme}
    if lemme:
        page['definitions'] = definitions[:DEFINITIONS_MAX]
        page['etymologie'] = etymologie_de(francais)
    return page


def main():
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    dump, csv, sortie = sys.argv[1:]
    voulus = titres_du_jeu(csv)
    lues = gardees = 0

    with bz2.open(dump, 'rb') as source, open(sortie, 'w', encoding='utf-8') as out:
        titre = ns = racine = None
        for evenement, elem in ET.iterparse(source, events=('start', 'end')):
            if racine is None:
                racine = elem
            if evenement == 'start':
                continue
            nom = elem.tag.rsplit('}', 1)[-1]
            if nom == 'title':
                titre = elem.text
            elif nom == 'ns':
                ns = elem.text
            elif nom == 'text' and ns == '0':
                lues += 1
                if titre in voulus and elem.text:
                    page = analyser_page(elem.text)
                    if page:
                        out.write(json.dumps({'titre': titre, **page}, ensure_ascii=False) + '\n')
                        gardees += 1
            elif nom == 'page':
                racine.clear()  # sinon le dump entier s'accumule en mémoire
                titre = ns = None
                if lues and lues % 200000 == 0:
                    print(f'{lues} pages lues, {gardees} gardées', file=sys.stderr, flush=True)
    print(f'{sortie} : {gardees} pages gardées sur {lues} lues.')


if __name__ == '__main__':
    main()
