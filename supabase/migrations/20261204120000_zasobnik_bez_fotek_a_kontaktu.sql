-- Zásobník nápadů — zápis bez fotek a bez zveřejněného kontaktu.
--
-- Zadavatelka (4. 12. 2026) chce ve formuláři volby „Nemám žádnou
-- fotografii" a „Nechci v zásobníku uvádět žádný kontakt".
--
--   1. `fotky` smí být prázdné (0–5 fotek). Nápad bez fotky dostane na webu
--      ilustrační kresbu (vybírá ji web, v databázi se nic neukládá).
--   2. Souhlas vyfocených (`souhlas_foto`) je povinný jen tehdy, když nějaké
--      fotky jsou. Bez fotek se ukládá `false`.
--   3. `verejny_kontakt` smí být prázdný = u nápadu se nezveřejní žádný kontakt.
--
-- Data se nepřevádějí. Migrace jde pustit opakovaně.

alter table public.napady
  drop constraint if exists napady_fotky_check,
  drop constraint if exists napady_souhlas_foto_check,
  drop constraint if exists napady_verejny_kontakt_check;

alter table public.napady
  add constraint napady_fotky_check
    check (cardinality(fotky) between 0 and 5),
  add constraint napady_souhlas_foto_check
    check (souhlas_foto or cardinality(fotky) = 0),
  add constraint napady_verejny_kontakt_check
    check (verejny_kontakt <@ array['email', 'telefon']);

comment on column public.napady.fotky is
  'Cesty v bucketu napady-fotky, 0–5. Prázdné = pořadatel nemá fotografii, web ukáže ilustrační kresbu.';
comment on column public.napady.verejny_kontakt is
  'Kontakty, se zveřejněním kterých pořadatel souhlasil: email, telefon. Prázdné = žádný kontakt.';
