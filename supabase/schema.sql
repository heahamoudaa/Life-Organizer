-- Optional cloud account and sync foundation. Local-only mode works without this.
create table if not exists public.organizer_items (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  text text not null,
  category text not null,
  created_at timestamptz not null,
  due_at timestamptz,
  is_done boolean not null default false
);

alter table public.organizer_items enable row level security;

create policy "Users can read their own items"
on public.organizer_items for select
using (auth.uid() = user_id);

create policy "Users can insert their own items"
on public.organizer_items for insert
with check (auth.uid() = user_id);

create policy "Users can update their own items"
on public.organizer_items for update
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

create policy "Users can delete their own items"
on public.organizer_items for delete
using (auth.uid() = user_id);
