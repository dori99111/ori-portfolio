-- 오리반 잔향노트 v0.1: 서버 경유형 저장소. 새 프로젝트에서 SQL Editor로 실행.
-- 브라우저에는 service_role 절대 공개 금지. 모든 데이터 테이블 RLS 활성화 + 공개 권한 제거.
create table if not exists public.ori_classes (
 id uuid primary key default gen_random_uuid(), owner_id uuid not null references auth.users(id) on delete cascade,
 code text not null unique, school text not null, year integer not null, grade integer not null check(grade between 1 and 6),
 room integer not null check(room>0), title text not null default '오리반',
 state jsonb not null default '{}'::jsonb, revision bigint not null default 0, created_at timestamptz default now(),
 unique(owner_id,year,school,grade,room)
);
create table if not exists public.ori_sessions (
 token_hash text primary key, role text not null check(role in ('teacher','student')), actor_id text not null,
 class_id uuid references public.ori_classes(id) on delete cascade, credential_version integer not null default 0,
 expires_at timestamptz not null
);
create table if not exists public.ori_login_attempts (key text primary key, attempts integer not null, window_start timestamptz not null);
alter table public.ori_classes enable row level security;
alter table public.ori_sessions enable row level security;
alter table public.ori_login_attempts enable row level security;
revoke all on public.ori_classes,public.ori_sessions,public.ori_login_attempts from anon,authenticated;
-- No browser policies: only server service_role accesses these tables.
create or replace function public.ori_attempt(p_key text,p_limit integer default 8,p_minutes integer default 15)
returns boolean language plpgsql security definer set search_path=public as $$
declare n integer;
begin
 insert into ori_login_attempts(key,attempts,window_start) values(p_key,1,now())
 on conflict(key) do update set attempts=case when ori_login_attempts.window_start < now()-make_interval(mins=>p_minutes) then 1 else ori_login_attempts.attempts+1 end,
 window_start=case when ori_login_attempts.window_start < now()-make_interval(mins=>p_minutes) then now() else ori_login_attempts.window_start end returning attempts into n;
 return n<=p_limit;
end $$;
revoke all on function public.ori_attempt(text,integer,integer) from public,anon,authenticated;
grant execute on function public.ori_attempt(text,integer,integer) to service_role;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('ori-private','ori-private',false,900000,array['image/jpeg']) on conflict(id) do update set public=false,file_size_limit=900000,allowed_mime_types=array['image/jpeg'];
-- No storage policies for this bucket: backend checks note ownership/publication before signing a URL.
-- Read-only SQL views for teachers' server-side reporting. No browser access.
create or replace view public.ori_learning_records with (security_invoker=true) as
 select c.id as class_id,n->>'id' as note_id,n->>'studentId' as student_id,n->>'lessonId' as lesson_id,n->>'groupId' as group_id,n->'versions' as submitted_versions
 from public.ori_classes c cross join lateral jsonb_array_elements(coalesce(c.state->'notes','[]'::jsonb)) n;
create or replace view public.ori_students with (security_invoker=true) as
 select c.id as class_id,s->>'id' as student_id,s->>'number' as number,s->>'name' as name,s->>'active' as active
 from public.ori_classes c cross join lateral jsonb_array_elements(coalesce(c.state->'students','[]'::jsonb)) s;
revoke all on public.ori_learning_records,public.ori_students from public,anon,authenticated;
grant select on public.ori_learning_records,public.ori_students to service_role;
-- Explicit server permissions, independent of project default grants.
grant select,insert,update,delete on public.ori_classes,public.ori_sessions,public.ori_login_attempts to service_role;
