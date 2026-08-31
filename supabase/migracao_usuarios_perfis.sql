-- Pizza Fraterna - Migração do modelo de usuários e perfis
--
-- Execute este script no SQL Editor do Supabase.
-- Esta migração é incremental: não exclui schema, tabelas, empresa ou usuários.
--
-- Modelo:
--   auth.users          = autenticação técnica do Supabase
--   usuarios            = cadastro do usuário da aplicação
--   perfis              = catálogo de perfis/permissões
--   usuario_perfis      = vínculo usuário + perfil + empresa
--
-- O usuário não precisa acessar o Supabase. As inclusões futuras serão feitas
-- pelas telas do sistema através de Edge Functions protegidas.

create schema if not exists pizzafraterna;

create sequence if not exists pizzafraterna.codigo_global_seq
  start with 1000
  increment by 1
  no minvalue
  no maxvalue
  cache 1;

-- ============================================================
-- Cadastro global de usuários da aplicação
-- ============================================================

create table if not exists pizzafraterna.usuarios (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  auth_uid uuid not null references auth.users(id) on delete restrict,
  nome text not null,
  email text not null,
  telefone text,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint usuarios_codigo_unico unique (codigo),
  constraint usuarios_auth_uid_unico unique (auth_uid)
);

create unique index if not exists usuarios_email_unico_idx
  on pizzafraterna.usuarios (lower(email));

-- ============================================================
-- Catálogo global de perfis
-- ============================================================

create table if not exists pizzafraterna.perfis (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  nome text not null,
  escopo text not null default 'Empresa'
    check (escopo in ('Sistema', 'Empresa')),
  descricao text,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint perfis_codigo_unico unique (codigo),
  constraint perfis_nome_unico unique (nome)
);

-- ============================================================
-- Vínculo usuário + perfil + empresa
--
-- empresa_uid é nulo somente para o perfil global SYSDBA.
-- Para os demais perfis, a empresa será obrigatória pela trigger abaixo.
-- ============================================================

create table if not exists pizzafraterna.usuario_perfis (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  usuario_uid uuid not null references pizzafraterna.usuarios(uid) on delete restrict,
  perfil_uid uuid not null references pizzafraterna.perfis(uid) on delete restrict,
  empresa_uid uuid references pizzafraterna.empresas(uid) on delete restrict,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint usuario_perfis_codigo_unico unique (codigo)
);

create unique index if not exists usuario_perfis_empresa_unico_idx
  on pizzafraterna.usuario_perfis (usuario_uid, perfil_uid, empresa_uid)
  where empresa_uid is not null;

create unique index if not exists usuario_perfis_sistema_unico_idx
  on pizzafraterna.usuario_perfis (usuario_uid, perfil_uid)
  where empresa_uid is null;

create index if not exists usuario_perfis_empresa_idx
  on pizzafraterna.usuario_perfis (empresa_uid)
  where empresa_uid is not null;

create index if not exists usuario_perfis_usuario_idx
  on pizzafraterna.usuario_perfis (usuario_uid);

-- ============================================================
-- Regras e funções de segurança
-- ============================================================

create or replace function pizzafraterna.validar_usuario_perfil_v2()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, pizzafraterna
as $func$
declare
  escopo_perfil text;
begin
  select escopo
    into escopo_perfil
    from pizzafraterna.perfis
   where uid = new.perfil_uid;

  if escopo_perfil is null then
    raise exception 'Perfil não encontrado.';
  end if;

  if escopo_perfil = 'Sistema' and new.empresa_uid is not null then
    raise exception 'Perfil de Sistema não pode ser vinculado a uma empresa.';
  end if;

  if escopo_perfil = 'Empresa' and new.empresa_uid is null then
    raise exception 'Perfil de Empresa exige uma empresa.';
  end if;

  return new;
end;
$func$;

drop trigger if exists trg_usuario_perfis_validar_v2
  on pizzafraterna.usuario_perfis;
create trigger trg_usuario_perfis_validar_v2
before insert or update on pizzafraterna.usuario_perfis
for each row execute function pizzafraterna.validar_usuario_perfil_v2();

drop trigger if exists trg_usuarios_atualizado_em_v2
  on pizzafraterna.usuarios;
create trigger trg_usuarios_atualizado_em_v2
before update on pizzafraterna.usuarios
for each row execute function pizzafraterna.atualizar_atualizado_em();

drop trigger if exists trg_perfis_atualizado_em_v2
  on pizzafraterna.perfis;
create trigger trg_perfis_atualizado_em_v2
before update on pizzafraterna.perfis
for each row execute function pizzafraterna.atualizar_atualizado_em();

drop trigger if exists trg_usuario_perfis_atualizado_em_v2
  on pizzafraterna.usuario_perfis;
create trigger trg_usuario_perfis_atualizado_em_v2
before update on pizzafraterna.usuario_perfis
for each row execute function pizzafraterna.atualizar_atualizado_em();

create or replace function pizzafraterna.usuario_aplicacao_atual_v2()
returns uuid
language sql
stable
security definer
set search_path = pg_catalog, pizzafraterna
as $func$
  select uid
    from pizzafraterna.usuarios
   where auth_uid = auth.uid()
     and ativo = 'S'
     and excluido = 'N'
   limit 1;
$func$;

create or replace function pizzafraterna.eh_sysdba_v2()
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, pizzafraterna
as $func$
  select exists (
    select 1
      from pizzafraterna.usuario_perfis up
      join pizzafraterna.perfis p on p.uid = up.perfil_uid
     where up.usuario_uid = pizzafraterna.usuario_aplicacao_atual_v2()
       and up.empresa_uid is null
       and p.nome = 'SYSDBA'
       and up.ativo = 'S'
       and up.excluido = 'N'
       and p.ativo = 'S'
       and p.excluido = 'N'
  );
$func$;

create or replace function pizzafraterna.tem_acesso_empresa_v2(p_empresa_uid uuid)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, pizzafraterna
as $func$
  select pizzafraterna.eh_sysdba_v2()
      or exists (
        select 1
          from pizzafraterna.usuario_perfis up
         where up.usuario_uid = pizzafraterna.usuario_aplicacao_atual_v2()
           and up.empresa_uid = p_empresa_uid
           and up.ativo = 'S'
           and up.excluido = 'N'
      );
$func$;

-- Retorna o primeiro contexto empresarial do usuário autenticado.
create or replace function pizzafraterna.obter_contexto_aplicacao_v2()
returns table (
  usuario_uid uuid,
  usuario_codigo bigint,
  usuario_nome text,
  usuario_email text,
  perfil_uid uuid,
  perfil_codigo bigint,
  perfil_nome text,
  empresa_uid uuid,
  empresa_codigo bigint,
  empresa_nome text,
  empresa_razao_social text,
  empresa_logo_url text
)
language sql
stable
security definer
set search_path = pg_catalog, pizzafraterna
as $func$
  select
    u.uid,
    u.codigo,
    u.nome,
    u.email,
    p.uid,
    p.codigo,
    p.nome,
    e.uid,
    e.codigo,
    e.nome_exibicao,
    e.razao_social,
    e.logo_url
  from pizzafraterna.usuarios u
  join pizzafraterna.usuario_perfis up on up.usuario_uid = u.uid
  join pizzafraterna.perfis p on p.uid = up.perfil_uid
  left join pizzafraterna.empresas e on e.uid = up.empresa_uid
  where u.auth_uid = auth.uid()
    and u.ativo = 'S'
    and u.excluido = 'N'
    and up.ativo = 'S'
    and up.excluido = 'N'
    and p.ativo = 'S'
    and p.excluido = 'N'
    and (e.uid is null or (e.ativo = 'S' and e.excluido = 'N'))
  order by
    case when p.nome = 'Administrador' and e.uid is not null then 0
         when p.nome = 'SYSDBA' then 1
         else 2 end,
    up.criado_em
  limit 1;
$func$;

-- ============================================================
-- Perfis padrão
-- ============================================================

insert into pizzafraterna.perfis (nome, escopo, descricao)
values
  ('SYSDBA', 'Sistema', 'Administrador global de manutenção da plataforma.'),
  ('Administrador', 'Empresa', 'Acesso administrativo à empresa vinculada.'),
  ('Financeiro', 'Empresa', 'Acesso às rotinas financeiras da empresa.'),
  ('Entregador', 'Empresa', 'Acesso às listas e confirmações de entrega.'),
  ('Consulta', 'Empresa', 'Acesso somente para consulta.')
on conflict (nome) do update
  set escopo = excluded.escopo,
      descricao = excluded.descricao,
      atualizado_em = now();

-- ============================================================
-- Migração do usuário atual
-- ============================================================

do $bootstrap$
declare
  v_auth_uid uuid;
  v_usuario_uid uuid;
  v_empresa_uid uuid;
  v_sysdba_uid uuid;
  v_admin_uid uuid;
begin
  select id
    into v_auth_uid
    from auth.users
   where lower(email) = lower('centroespiritauniao.rv@gmail.com')
   limit 1;

  if v_auth_uid is null then
    raise exception 'O usuário centroespiritauniao.rv@gmail.com não foi encontrado no Auth.';
  end if;

  insert into pizzafraterna.usuarios (auth_uid, nome, email)
  select v_auth_uid, 'SYSDBA', email
    from auth.users
   where id = v_auth_uid
  on conflict (auth_uid) do update
    set email = excluded.email,
        atualizado_em = now();

  select uid
    into v_usuario_uid
    from pizzafraterna.usuarios
   where auth_uid = v_auth_uid;

  select uid
    into v_sysdba_uid
    from pizzafraterna.perfis
   where nome = 'SYSDBA';

  select uid
    into v_admin_uid
    from pizzafraterna.perfis
   where nome = 'Administrador';

  insert into pizzafraterna.usuario_perfis (usuario_uid, perfil_uid, empresa_uid)
  select v_usuario_uid, v_sysdba_uid, null
   where not exists (
     select 1
       from pizzafraterna.usuario_perfis
      where usuario_uid = v_usuario_uid
        and perfil_uid = v_sysdba_uid
        and empresa_uid is null
   );

  select uid
    into v_empresa_uid
    from pizzafraterna.empresas
   where lower(nome_exibicao) = lower('Pizza Fraterna')
   order by criado_em
   limit 1;

  if v_empresa_uid is null then
    select uid
      into v_empresa_uid
      from pizzafraterna.empresas
     order by criado_em
     limit 1;
  end if;

  if v_empresa_uid is not null then
    insert into pizzafraterna.usuario_perfis (usuario_uid, perfil_uid, empresa_uid)
    select v_usuario_uid, v_admin_uid, v_empresa_uid
     where not exists (
       select 1
         from pizzafraterna.usuario_perfis
        where usuario_uid = v_usuario_uid
          and perfil_uid = v_admin_uid
          and empresa_uid = v_empresa_uid
     );
  end if;
end;
$bootstrap$;

-- ============================================================
-- RLS e permissões
-- ============================================================

alter table pizzafraterna.usuarios enable row level security;
alter table pizzafraterna.perfis enable row level security;
alter table pizzafraterna.usuario_perfis enable row level security;

drop policy if exists usuarios_select_v2 on pizzafraterna.usuarios;
create policy usuarios_select_v2
on pizzafraterna.usuarios for select to authenticated
using (uid = pizzafraterna.usuario_aplicacao_atual_v2() or pizzafraterna.eh_sysdba_v2());

drop policy if exists usuarios_update_v2 on pizzafraterna.usuarios;
create policy usuarios_update_v2
on pizzafraterna.usuarios for update to authenticated
using (uid = pizzafraterna.usuario_aplicacao_atual_v2() or pizzafraterna.eh_sysdba_v2())
with check (uid = pizzafraterna.usuario_aplicacao_atual_v2() or pizzafraterna.eh_sysdba_v2());

drop policy if exists perfis_select_v2 on pizzafraterna.perfis;
create policy perfis_select_v2
on pizzafraterna.perfis for select to authenticated
using (auth.uid() is not null and ativo = 'S' and excluido = 'N');

drop policy if exists usuario_perfis_select_v2 on pizzafraterna.usuario_perfis;
create policy usuario_perfis_select_v2
on pizzafraterna.usuario_perfis for select to authenticated
using (
  usuario_uid = pizzafraterna.usuario_aplicacao_atual_v2()
  or pizzafraterna.eh_sysdba_v2()
  or (empresa_uid is not null and pizzafraterna.tem_acesso_empresa_v2(empresa_uid))
);

drop policy if exists usuario_perfis_update_v2 on pizzafraterna.usuario_perfis;
create policy usuario_perfis_update_v2
on pizzafraterna.usuario_perfis for update to authenticated
using (pizzafraterna.eh_sysdba_v2() or (empresa_uid is not null and pizzafraterna.tem_acesso_empresa_v2(empresa_uid)))
with check (pizzafraterna.eh_sysdba_v2() or (empresa_uid is not null and pizzafraterna.tem_acesso_empresa_v2(empresa_uid)));

grant usage on schema pizzafraterna to authenticated;
grant select, update on table pizzafraterna.usuarios to authenticated;
grant select on table pizzafraterna.perfis to authenticated;
grant select, update on table pizzafraterna.usuario_perfis to authenticated;

revoke insert, delete on table pizzafraterna.usuarios from authenticated;
revoke insert, update, delete on table pizzafraterna.perfis from authenticated;
revoke insert, delete on table pizzafraterna.usuario_perfis from authenticated;

revoke all on function pizzafraterna.validar_usuario_perfil_v2() from public;
revoke all on function pizzafraterna.usuario_aplicacao_atual_v2() from public;
revoke all on function pizzafraterna.eh_sysdba_v2() from public;
revoke all on function pizzafraterna.tem_acesso_empresa_v2(uuid) from public;
revoke all on function pizzafraterna.obter_contexto_aplicacao_v2() from public;

grant execute on function pizzafraterna.usuario_aplicacao_atual_v2() to authenticated;
grant execute on function pizzafraterna.eh_sysdba_v2() to authenticated;
grant execute on function pizzafraterna.tem_acesso_empresa_v2(uuid) to authenticated;
grant execute on function pizzafraterna.obter_contexto_aplicacao_v2() to authenticated;

-- Verificação opcional após a execução:
-- select u.codigo, u.nome, u.email, u.auth_uid,
--        p.nome as perfil, up.empresa_uid,
--        e.nome_exibicao as empresa
-- from pizzafraterna.usuarios u
-- join pizzafraterna.usuario_perfis up on up.usuario_uid = u.uid
-- join pizzafraterna.perfis p on p.uid = up.perfil_uid
-- left join pizzafraterna.empresas e on e.uid = up.empresa_uid
-- order by u.codigo, p.codigo;

