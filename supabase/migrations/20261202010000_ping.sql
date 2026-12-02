-- Fonction de « réveil » : une requête qui touche réellement la base, pour que
-- Supabase ne mette pas en pause un projet gratuit resté sans activité
-- pendant 7 jours. Appelée par `.github/workflows/supabase-ping.yml`.
-- Elle ne lit ni n'écrit aucune donnée.
create function public.ping()
returns boolean
language sql stable
set search_path = ''
as $$
  select true;
$$;

grant execute on function public.ping() to anon, authenticated;
