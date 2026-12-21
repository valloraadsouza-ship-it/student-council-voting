create table public.elections (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  opens_at timestamptz not null,
  closes_at timestamptz not null,
  is_active boolean not null default false,
  created_at timestamptz not null default now(),
  constraint valid_election_window check (closes_at > opens_at)
);

create table public.candidates (
  id uuid primary key default gen_random_uuid(),
  election_id uuid not null references public.elections(id) on delete cascade,
  full_name text not null,
  grade_or_class text,
  manifesto text,
  created_at timestamptz not null default now()
);

create table public.votes (
  id uuid primary key default gen_random_uuid(),
  election_id uuid not null references public.elections(id) on delete cascade,
  candidate_id uuid not null references public.candidates(id) on delete cascade,
  voter_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  constraint unique_vote_per_election unique (election_id, voter_id)
);

alter table public.elections enable row level security;
alter table public.candidates enable row level security;
alter table public.votes enable row level security;

create policy "Elections are readable by authenticated users"
  on public.elections for select
  to authenticated
  using (true);

create policy "Candidates are readable by authenticated users"
  on public.candidates for select
  to authenticated
  using (true);

create policy "Users can view their own votes"
  on public.votes for select
  to authenticated
  using (auth.uid() = voter_id);

create policy "Users can insert their own vote once per election"
  on public.votes for insert
  to authenticated
  with check (auth.uid() = voter_id);
