-- MyResume 短链接分享 · Supabase 安全配置（可重复执行）
-- 设计：表开启 RLS 且无任何策略、撤销直接权限；
-- 前端（publishable key / anon 角色）只能调用三个 security definer RPC，
-- 无法列表、无法遍历、无法直接读写表。分享 7 天过期，可凭 token 删除。

create extension if not exists pgcrypto with schema extensions;

create table if not exists public.shared_resumes (
  id text primary key,
  data jsonb not null,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '7 days'),
  delete_token_hash text not null
);

alter table public.shared_resumes enable row level security;

-- 删除该表上可能存在的旧策略（旧版公开可读策略必须清掉）
do $$
declare pol record;
begin
  for pol in select policyname from pg_policies
             where schemaname = 'public' and tablename = 'shared_resumes'
  loop
    execute format('drop policy if exists %I on public.shared_resumes', pol.policyname);
  end loop;
end $$;

-- 撤销一切直接访问；只允许走下面的 RPC
revoke all on public.shared_resumes from public;
revoke all on public.shared_resumes from anon;
revoke all on public.shared_resumes from authenticated;

-- 创建分享：服务端生成 128-bit 随机 id 与删除 token（只存 hash）
create or replace function public.create_share(p_data jsonb)
returns table (id text, delete_token text)
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_id text;
  v_token text;
begin
  -- 基本结构与大小校验（含压缩照片上限约 300KB，防滥用灌数据）
  if p_data is null or jsonb_typeof(p_data) <> 'object' then
    raise exception 'invalid payload';
  end if;
  if jsonb_typeof(p_data -> 'personal') is distinct from 'object' then
    raise exception 'invalid payload: personal missing';
  end if;
  if pg_column_size(p_data) > 307200 then
    raise exception 'payload too large';
  end if;
  if p_data ? 'photo' and p_data -> 'photo' is not null
     and (jsonb_typeof(p_data -> 'photo') <> 'string'
          or length(p_data ->> 'photo') > 200000
          or p_data ->> 'photo' not like 'data:image/%') then
    raise exception 'invalid photo';
  end if;

  -- 顺手清理过期分享
  delete from public.shared_resumes where expires_at < now();

  v_id := encode(gen_random_bytes(16), 'hex');       -- 128-bit 不可猜
  v_token := encode(gen_random_bytes(32), 'hex');    -- 删除凭证，只返回这一次
  insert into public.shared_resumes (id, data, delete_token_hash)
  values (v_id, p_data, encode(digest(v_token, 'sha256'), 'hex'));

  return query select v_id, v_token;
end;
$$;

-- 读取分享：仅按 id 精确查询，未过期才返回；无任何列表接口
create or replace function public.get_share(p_id text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_data jsonb;
begin
  if p_id is null or p_id !~ '^[0-9a-f]{32}$' then
    return null;
  end if;
  select data into v_data
  from public.shared_resumes
  where id = p_id and expires_at > now();
  return v_data;  -- 不存在/已过期返回 null
end;
$$;

-- 删除分享：token hash 匹配才删
create or replace function public.delete_share(p_id text, p_token text)
returns boolean
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_deleted int;
begin
  if p_id is null or p_token is null then
    return false;
  end if;
  delete from public.shared_resumes
  where id = p_id
    and delete_token_hash = encode(digest(p_token, 'sha256'), 'hex');
  get diagnostics v_deleted = row_count;
  return v_deleted > 0;
end;
$$;

-- 只把三个 RPC 的执行权给 anon；先撤销默认的 public 执行权
revoke all on function public.create_share(jsonb) from public;
revoke all on function public.get_share(text) from public;
revoke all on function public.delete_share(text, text) from public;
grant execute on function public.create_share(jsonb) to anon;
grant execute on function public.get_share(text) to anon;
grant execute on function public.delete_share(text, text) to anon;

-- ===== 迁移：分享有效期 30 天 -> 7 天（可重复执行）=====
-- 新分享默认 7 天过期；存量分享一并缩短到创建后 7 天
alter table public.shared_resumes
  alter column expires_at set default (now() + interval '7 days');
update public.shared_resumes
set expires_at = least(expires_at, created_at + interval '7 days');

-- ===== 验证查询（运行后应看到：策略 0 行、三个函数存在） =====
select policyname from pg_policies
where schemaname = 'public' and tablename = 'shared_resumes';

select proname from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and proname in ('create_share', 'get_share', 'delete_share');
