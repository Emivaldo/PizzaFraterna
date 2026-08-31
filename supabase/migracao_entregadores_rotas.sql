-- Pizza Fraterna - cadastro de entregadores de rotas
-- Esta migração é incremental e não remove dados existentes.

create table if not exists pizzafraterna.entregadores_rotas (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  empresa_uid uuid not null references pizzafraterna.empresas(uid) on delete restrict,
  nome text not null,
  cpf text,
  celular text,
  tipo text not null default 'Principal'
    check (tipo in ('Principal', 'Substituto')),
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint entregadores_rotas_codigo_unico unique (codigo),
  constraint entregadores_rotas_empresa_uid_unico unique (empresa_uid, uid)
);

create index if not exists idx_entregadores_rotas_empresa
  on pizzafraterna.entregadores_rotas (empresa_uid)
  where excluido = 'N';

alter table pizzafraterna.entregadores_rotas enable row level security;

drop policy if exists entregadores_rotas_select on pizzafraterna.entregadores_rotas;
create policy entregadores_rotas_select
on pizzafraterna.entregadores_rotas for select to authenticated
using (pizzafraterna.tem_acesso_empresa(empresa_uid));

drop policy if exists entregadores_rotas_insert on pizzafraterna.entregadores_rotas;
create policy entregadores_rotas_insert
on pizzafraterna.entregadores_rotas for insert to authenticated
with check (pizzafraterna.tem_acesso_empresa(empresa_uid));

drop policy if exists entregadores_rotas_update on pizzafraterna.entregadores_rotas;
create policy entregadores_rotas_update
on pizzafraterna.entregadores_rotas for update to authenticated
using (pizzafraterna.tem_acesso_empresa(empresa_uid))
with check (pizzafraterna.tem_acesso_empresa(empresa_uid));

grant select, insert, update on table pizzafraterna.entregadores_rotas to authenticated;

drop trigger if exists trg_entregadores_rotas_atualizado_em on pizzafraterna.entregadores_rotas;
create trigger trg_entregadores_rotas_atualizado_em
before update on pizzafraterna.entregadores_rotas
for each row execute function pizzafraterna.atualizar_atualizado_em();

drop trigger if exists trg_entregadores_rotas_auditoria on pizzafraterna.entregadores_rotas;
create trigger trg_entregadores_rotas_auditoria
after insert or update or delete on pizzafraterna.entregadores_rotas
for each row execute function pizzafraterna.registrar_log_auditoria();

drop trigger if exists trg_entregadores_rotas_codigo on pizzafraterna.entregadores_rotas;
create trigger trg_entregadores_rotas_codigo
before insert on pizzafraterna.entregadores_rotas
for each row execute function pizzafraterna.gerar_codigo_automatico();

drop trigger if exists trg_entregadores_rotas_uid_codigo on pizzafraterna.entregadores_rotas;
create trigger trg_entregadores_rotas_uid_codigo
before update on pizzafraterna.entregadores_rotas
for each row execute function pizzafraterna.proteger_uid_codigo();

alter table pizzafraterna.rotas
  drop constraint if exists rotas_entregador_empresa_fk;

alter table pizzafraterna.rotas
  add constraint rotas_entregador_empresa_fk
  foreign key (empresa_uid, entregador_uid)
  references pizzafraterna.entregadores_rotas(empresa_uid, uid)
  on delete restrict;
