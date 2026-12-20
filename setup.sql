-- Таблица: 31 250 чисел по 32 галочки = 1 000 000 галочек
create table if not exists public.words (
  id int primary key check (id >= 0 and id < 31250),
  v  int not null default 0
);

-- Читать могут все, напрямую менять — никто
alter table public.words enable row level security;
drop policy if exists "read all" on public.words;
create policy "read all" on public.words for select using (true);

-- Переключить галочку: меняет один бит, без конфликтов между людьми
create or replace function public.toggle(word_id int, mask int)
returns int
language sql
security definer
set search_path = public
as $$
  insert into words (id, v) values (word_id, mask)
  on conflict (id) do update set v = words.v # excluded.v
  returning v;
$$;
revoke all on function public.toggle(int, int) from public;
grant execute on function public.toggle(int, int) to anon, authenticated;

-- Чтобы изменения прилетали всем сразу
alter publication supabase_realtime add table public.words;
