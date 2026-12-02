-- Urdu Kids Game (حروفِ تہجی کا کھیل) - Supabase Schema
-- Run this SQL in your Supabase SQL Editor or via `supabase db push`.

-- 1. Urdu learning items (letters, words, emojis)
create table if not exists public.urdu_items (
  id integer generated always as identity primary key,
  letter text not null,
  word text not null,
  roman_hint text not null,
  emoji text not null,
  color_hex text not null default '#FF9F1C',
  sort_order integer not null default 0
);

create index if not exists idx_urdu_items_sort_order
  on public.urdu_items (sort_order);

-- 2. Kid player profiles
create table if not exists public.kids_players (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) between 1 and 30),
  avatar text not null default '🐼',
  total_stars integer not null default 0 check (total_stars >= 0),
  games_played integer not null default 0 check (games_played >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_kids_players_total_stars
  on public.kids_players (total_stars desc, updated_at desc);

-- 3. Game round scores
create table if not exists public.game_scores (
  id uuid primary key default gen_random_uuid(),
  player_id uuid not null references public.kids_players(id) on delete cascade,
  game_mode text not null check (game_mode in ('letter_match', 'word_match')),
  score integer not null check (score >= 0),
  stars_earned integer not null check (stars_earned between 0 and 3),
  total_questions integer not null check (total_questions > 0),
  played_at timestamptz not null default now()
);

create index if not exists idx_game_scores_player_id
  on public.game_scores (player_id, played_at desc);

-- 4. Keep player totals in sync when a score is recorded
create or replace function public.handle_new_game_score()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  update public.kids_players
  set
    total_stars = total_stars + new.stars_earned,
    games_played = games_played + 1,
    updated_at = now()
  where id = new.player_id;
  return new;
end;
$$;

drop trigger if exists on_game_score_inserted on public.game_scores;
create trigger on_game_score_inserted
  after insert on public.game_scores
  for each row
  execute function public.handle_new_game_score();

-- 5. Row-Level Security (RLS)
alter table public.urdu_items enable row level security;
alter table public.kids_players enable row level security;
alter table public.game_scores enable row level security;

-- Explicit grants for Data API access
grant usage on schema public to anon, authenticated;
grant select on public.urdu_items to anon, authenticated;
grant select, insert, update on public.kids_players to anon, authenticated;
grant select, insert on public.game_scores to anon, authenticated;

-- Policies for urdu_items (publicly readable)
drop policy if exists "urdu_items_public_read" on public.urdu_items;
create policy "urdu_items_public_read"
  on public.urdu_items
  for select
  to anon, authenticated
  using (true);

-- Policies for kids_players (kid-friendly open profile & leaderboard)
-- Note: For production multi-user apps, enable Supabase Anonymous Auth
-- and add `auth.uid()` ownership checks.
drop policy if exists "kids_players_public_read" on public.kids_players;
create policy "kids_players_public_read"
  on public.kids_players
  for select
  to anon, authenticated
  using (true);

drop policy if exists "kids_players_public_insert" on public.kids_players;
create policy "kids_players_public_insert"
  on public.kids_players
  for insert
  to anon, authenticated
  with check (char_length(trim(name)) between 1 and 30);

drop policy if exists "kids_players_public_update" on public.kids_players;
create policy "kids_players_public_update"
  on public.kids_players
  for update
  to anon, authenticated
  using (true)
  with check (total_stars >= 0 and games_played >= 0);

-- Policies for game_scores
drop policy if exists "game_scores_public_read" on public.game_scores;
create policy "game_scores_public_read"
  on public.game_scores
  for select
  to anon, authenticated
  using (true);

drop policy if exists "game_scores_public_insert" on public.game_scores;
create policy "game_scores_public_insert"
  on public.game_scores
  for insert
  to anon, authenticated
  with check (score >= 0 and stars_earned between 0 and 3 and total_questions > 0);

-- 6. Seed initial Urdu alphabet items
insert into public.urdu_items (letter, word, roman_hint, emoji, color_hex, sort_order)
select * from (values
  ('ا', 'انار', 'Anaar', '🍎', '#FF6B6B', 1),
  ('ب', 'بلی', 'Billi', '🐱', '#4ECDC4', 2),
  ('پ', 'پتنگ', 'Patang', '🪁', '#FF9F1C', 3),
  ('ت', 'تتلی', 'Titli', '🦋', '#A663CC', 4),
  ('ٹ', 'ٹماٹر', 'Tamatar', '🍅', '#E63946', 5),
  ('ج', 'جہاز', 'Jahaz', '✈️', '#3A86FF', 6),
  ('چ', 'چاند', 'Chaand', '🌙', '#8338EC', 7),
  ('د', 'درخت', 'Darakht', '🌳', '#2A9D8F', 8),
  ('ر', 'ریل گاڑی', 'Rail Gaari', '🚂', '#F77F00', 9),
  ('س', 'سیب', 'Saib', '🍏', '#52B788', 10),
  ('ش', 'شیر', 'Sher', '🦁', '#E07A5F', 11),
  ('ع', 'عینک', 'Ainak', '👓', '#457B9D', 12),
  ('ف', 'فوارہ', 'Fawara', '⛲', '#00B4D8', 13),
  ('ک', 'کتاب', 'Kitaab', '📖', '#F4A261', 14),
  ('گ', 'گلاب', 'Gulaab', '🌹', '#E63946', 15),
  ('م', 'مچھلی', 'Machli', '🐟', '#118AB2', 16),
  ('ہ', 'ہاتھی', 'Haathi', '🐘', '#6D597A', 17),
  ('ی', 'یکا', 'Yakka', '🐎', '#B56576', 18)
) as seed(letter, word, roman_hint, emoji, color_hex, sort_order)
where not exists (select 1 from public.urdu_items limit 1);
