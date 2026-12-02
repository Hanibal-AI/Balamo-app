-- Classement de Balamo : championnat de la semaine et records de tous les temps.
--
-- À appliquer une seule fois : `supabase db push` (projet lié), ou en collant
-- ce fichier dans « SQL Editor » du tableau de bord Supabase.
-- Prérequis dans le tableau de bord : Authentication > Sign In / Providers >
-- activer « Allow anonymous sign-ins ».
--
-- Principe : l'application n'écrit jamais directement dans les tables. Tout
-- passe par des fonctions (security definer) qui contrôlent ce qu'elles
-- reçoivent. Les tables sont fermées aux rôles `anon` et `authenticated`.

-- ------------------------------------------------------------------ tables

-- Un profil par joueur. L'identifiant est celui de la connexion anonyme :
-- supprimer le compte (`supprimer_mon_compte`) efface profil et parties.
create table public.profils (
  id      uuid primary key references auth.users (id) on delete cascade,
  pseudo  text not null,
  cree_le timestamptz not null default now(),
  -- 3 à 16 caractères : lettres (accents compris), chiffres, « _ » et « - ».
  -- Exemples valides : « Zoé », « Jean-Luc_7 ». Refusés : « ab », « a b ».
  constraint pseudo_valide check (pseudo ~ '^[A-Za-z0-9À-ÿ_-]{3,16}$')
);

-- Un pseudo est unique sans tenir compte des majuscules : « Zoé » = « zoé ».
create unique index profils_pseudo_unique on public.profils (lower(pseudo));

-- Les niveaux classés (la Compétition, avec chrono) et le score maximal que
-- l'envoi accepte. Ces plafonds sont volontairement larges : ils écartent les
-- scores impossibles, pas les tricheurs prudents. Formule : 5 mots × barème
-- maximal du niveau × multiplicateur, + 30 % de bonus de vitesse, + le Coup sûr.
-- À recalculer si `lib/logic/regles.dart` ou `lib/models/niveau.dart` change.
create table public.niveaux_classes (
  niveau    smallint primary key,
  score_max int not null check (score_max > 0)
);

insert into public.niveaux_classes (niveau, score_max) values
  (3, 400), (6, 1300), (9, 2500), (10, 3200);

-- Chaque partie classée terminée. Le classement garde le meilleur score de
-- chaque joueur, par niveau et par semaine.
create table public.parties (
  id        bigint generated always as identity primary key,
  joueur_id uuid not null references public.profils (id) on delete cascade,
  niveau    smallint not null references public.niveaux_classes (niveau),
  score     int not null check (score >= 0),
  etoiles   smallint not null check (etoiles between 0 and 3),
  -- Lundi de la semaine de la partie, à Paris (voir `semaine_courante`).
  semaine   date not null,
  cree_le   timestamptz not null default now()
);

create index parties_semaine_idx on public.parties (niveau, semaine, score desc);
create index parties_records_idx on public.parties (niveau, score desc);
create index parties_joueur_idx  on public.parties (joueur_id, cree_le desc);

alter table public.profils         enable row level security;
alter table public.niveaux_classes enable row level security;
alter table public.parties         enable row level security;
-- Aucune politique : personne ne lit ni n'écrit directement.

revoke all on public.profils, public.niveaux_classes, public.parties
  from anon, authenticated;

-- --------------------------------------------------------------- fonctions

-- Lundi de la semaine en cours, à Paris : le championnat se remet à zéro le
-- lundi à minuit, heure de Paris.
create function public.semaine_courante()
returns date
language sql stable
set search_path = ''
as $$
  select date_trunc('week', now() at time zone 'Europe/Paris')::date;
$$;

-- Joueur connecté, ou erreur si la connexion anonyme manque.
create function public.joueur_courant()
returns uuid
language plpgsql stable
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'non_connecte';
  end if;
  return auth.uid();
end;
$$;

-- Le pseudo du joueur ; le profil est créé au premier appel, avec un pseudo
-- provisoire « Joueur4821 » que le joueur peut changer.
create function public.mon_pseudo()
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  moi    uuid := public.joueur_courant();
  actuel text;
  essai  text;
begin
  select pseudo into actuel from public.profils where id = moi;
  if actuel is not null then
    return actuel;
  end if;

  loop
    essai := 'Joueur' || lpad((floor(random() * 10000))::int::text, 4, '0');
    begin
      insert into public.profils (id, pseudo) values (moi, essai);
      return essai;
    exception when unique_violation then
      -- Pseudo déjà pris, ou profil créé entre-temps : on relit, sinon on
      -- retire un autre numéro.
      select pseudo into actuel from public.profils where id = moi;
      if actuel is not null then
        return actuel;
      end if;
    end;
  end loop;
end;
$$;

create function public.changer_pseudo(p_pseudo text)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  moi uuid := public.joueur_courant();
begin
  perform public.mon_pseudo();  -- crée le profil s'il n'existe pas encore
  begin
    update public.profils set pseudo = btrim(p_pseudo) where id = moi;
  exception
    when unique_violation then raise exception 'pseudo_pris';
    when check_violation  then raise exception 'pseudo_invalide';
  end;
  return btrim(p_pseudo);
end;
$$;

-- Enregistre une partie classée. Refuse un niveau non classé, un score
-- impossible, et plus d'une partie toutes les 20 secondes (une partie dure
-- bien plus longtemps : au-dessous, c'est un script).
create function public.envoyer_score(p_niveau int, p_score int, p_etoiles int)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  moi        uuid := public.joueur_courant();
  plafond    int;
  derniere   timestamptz;
begin
  select score_max into plafond
    from public.niveaux_classes where niveau = p_niveau;
  if plafond is null then
    raise exception 'niveau_non_classe';
  end if;
  if p_score < 0 or p_score > plafond or p_etoiles not between 0 and 3 then
    raise exception 'score_invalide';
  end if;

  perform public.mon_pseudo();  -- crée le profil s'il n'existe pas encore

  select max(cree_le) into derniere from public.parties where joueur_id = moi;
  if derniere is not null and derniere > now() - interval '20 seconds' then
    raise exception 'trop_rapide';
  end if;

  insert into public.parties (joueur_id, niveau, score, etoiles, semaine)
  values (moi, p_niveau, p_score, p_etoiles, public.semaine_courante());
end;
$$;

-- Le classement d'un niveau : « semaine » (championnat en cours) ou
-- « records » (tous les temps). Renvoie les p_limite premiers, plus la ligne
-- du joueur s'il est classé plus bas. À score égal, le plus ancien passe devant.
create function public.classement(
  p_niveau int,
  p_periode text,
  p_limite int default 50
)
returns table (rang bigint, pseudo text, score int, est_moi boolean)
language sql stable
security definer
set search_path = ''
as $$
  with meilleurs as (
    select p.joueur_id, max(p.score) as score
      from public.parties p
     where p.niveau = p_niveau
       and (p_periode = 'records' or p.semaine = public.semaine_courante())
     group by p.joueur_id
  ),
  atteints as (
    select m.joueur_id, m.score, min(p.cree_le) as atteint_le
      from meilleurs m
      join public.parties p
        on p.joueur_id = m.joueur_id and p.niveau = p_niveau and p.score = m.score
       and (p_periode = 'records' or p.semaine = public.semaine_courante())
     group by m.joueur_id, m.score
  ),
  classes as (
    select a.joueur_id, a.score,
           row_number() over (order by a.score desc, a.atteint_le asc) as rang
      from atteints a
  )
  select c.rang, pr.pseudo, c.score, c.joueur_id = auth.uid() as est_moi
    from classes c
    join public.profils pr on pr.id = c.joueur_id
   where c.rang <= least(greatest(p_limite, 1), 100)
      or c.joueur_id = auth.uid()
   order by c.rang;
$$;

-- RGPD : le joueur efface son compte ; profil et parties partent avec (cascade).
create function public.supprimer_mon_compte()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  delete from auth.users where id = public.joueur_courant();
end;
$$;

-- Seuls les joueurs connectés (anonymes compris) appellent ces fonctions.
revoke execute on all functions in schema public from public, anon;
grant execute on function
  public.mon_pseudo(),
  public.changer_pseudo(text),
  public.envoyer_score(int, int, int),
  public.classement(int, text, int),
  public.supprimer_mon_compte()
to authenticated;
