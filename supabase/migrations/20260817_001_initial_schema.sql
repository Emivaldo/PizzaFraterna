-- Pizza Fraterna
-- Primeira migração do schema pizzafraterna.
-- Execute este arquivo no SQL Editor do Supabase.

create extension if not exists pgcrypto with schema extensions;
create schema if not exists pizzafraterna;

create sequence if not exists pizzafraterna.codigo_global_seq
  start with 1000
  increment by 1
  no minvalue
  no maxvalue
  cache 1;

create table if not exists pizzafraterna.empresas (
  id uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq') unique,
  nome_exibicao text not null,
  razao_social text,
  cnpj text,
  telefone text,
  email text,
  cidade text,
  estado char(2),
  endereco text,
  logo_url text,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

create table if not exists pizzafraterna.usuarios_perfis (
  id uuid primary key references auth.users(id) on delete restrict,
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq') unique,
  nome_exibicao text not null,
  email text,
  perfil text not null default 'Consulta' check (perfil in ('Administrador', 'Entregador', 'Financeiro', 'Consulta')),
  telefone text,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

create table if not exists pizzafraterna.sabores (
  id uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq') unique,
  nome text not null,
  categoria text not null default 'Tradicional' check (categoria in ('Tradicional', 'Especial', 'Adaptação')),
  descricao text,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

create table if not exists pizzafraterna.precos_vigentes (
  id uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq') unique,
  valor numeric(12, 2) not null check (valor >= 0),
  inicio_vigencia date not null,
  fim_vigencia date,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint precos_periodo_valido check (fim_vigencia is null or fim_vigencia >= inicio_vigencia)
);

create table if not exists pizzafraterna.rotas (
  id uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq') unique,
  nome text not null,
  entregador_id uuid references pizzafraterna.usuarios_perfis(id) on delete restrict,
  posicao_inicial integer,
  bairros text,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

create table if not exists pizzafraterna.contas_bancarias (
  id uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq') unique,
  empresa_id uuid references pizzafraterna.empresas(id) on delete restrict,
  banco text not null,
  tipo_conta text not null check (tipo_conta in ('Conta corrente', 'Conta poupança')),
  agencia text,
  numero_conta text,
  titular text,
  chave_pix text,
  principal boolean not null default false,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

create table if not exists pizzafraterna.calendario_pizzas (
  id uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq') unique,
  ano smallint not null,
  mes smallint not null check (mes between 1 and 12),
  data_pizza date not null,
  sabor_id uuid not null references pizzafraterna.sabores(id) on delete restrict,
  preco_vigente_id uuid not null references pizzafraterna.precos_vigentes(id) on delete restrict,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  unique (ano, mes)
);

create table if not exists pizzafraterna.pessoas (
  id uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq') unique,
  tipo text not null check (tipo in ('Cliente', 'Fornecedor')),
  nome_principal text not null,
  titular_financeiro text,
  rota_id uuid references pizzafraterna.rotas(id) on delete restrict,
  email_geral text,
  endereco text,
  observacoes text,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

create table if not exists pizzafraterna.pessoa_contatos (
  id uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq') unique,
  pessoa_id uuid not null references pizzafraterna.pessoas(id) on delete restrict,
  nome text not null,
  parentesco_funcao text,
  telefone_whatsapp text,
  email text,
  principal boolean not null default false,
  pode_receber boolean not null default false,
  responsavel_pagamento boolean not null default false,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

create table if not exists pizzafraterna.cliente_preferencias_pizza (
  id uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq') unique,
  cliente_id uuid not null references pizzafraterna.pessoas(id) on delete restrict,
  sabor_id uuid not null references pizzafraterna.sabores(id) on delete restrict,
  quantidade integer not null check (quantidade > 0),
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  unique (cliente_id, sabor_id)
);

create table if not exists pizzafraterna.entregas (
  id uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq') unique,
  cliente_id uuid not null references pizzafraterna.pessoas(id) on delete restrict,
  rota_id uuid references pizzafraterna.rotas(id) on delete restrict,
  calendario_id uuid references pizzafraterna.calendario_pizzas(id) on delete restrict,
  data_entrega date not null,
  quantidade_solicitada integer not null default 0 check (quantidade_solicitada >= 0),
  quantidade_entregue integer not null default 0 check (quantidade_entregue >= 0),
  status text not null default 'Não entregue' check (status in ('Entregue', 'Não entregue')),
  fechada_em timestamptz,
  fechada_por uuid references pizzafraterna.usuarios_perfis(id) on delete restrict,
  reagendada_para date,
  observacoes text,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint entregas_quantidade_valida check (quantidade_entregue <= quantidade_solicitada)
);

create table if not exists pizzafraterna.entrega_itens (
  id uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq') unique,
  entrega_id uuid not null references pizzafraterna.entregas(id) on delete restrict,
  sabor_id uuid not null references pizzafraterna.sabores(id) on delete restrict,
  quantidade_solicitada integer not null check (quantidade_solicitada > 0),
  quantidade_entregue integer not null default 0 check (quantidade_entregue >= 0),
  preco_unitario numeric(12, 2) not null check (preco_unitario >= 0),
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint entrega_itens_quantidade_valida check (quantidade_entregue <= quantidade_solicitada)
);

create table if not exists pizzafraterna.pagamentos (
  id uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq') unique,
  cliente_id uuid not null references pizzafraterna.pessoas(id) on delete restrict,
  conta_bancaria_id uuid references pizzafraterna.contas_bancarias(id) on delete restrict,
  data_pagamento date not null,
  valor numeric(12, 2) not null check (valor > 0),
  origem text not null default 'Manual' check (origem in ('Manual', 'Extrato')),
  forma_pagamento text check (forma_pagamento in ('Pix', 'Transferência', 'Dinheiro', 'Outro')),
  referencia_pix text,
  observacoes text,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

create table if not exists pizzafraterna.pagamento_alocacoes (
  id uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq') unique,
  pagamento_id uuid not null references pizzafraterna.pagamentos(id) on delete restrict,
  entrega_id uuid not null references pizzafraterna.entregas(id) on delete restrict,
  valor_alocado numeric(12, 2) not null check (valor_alocado > 0),
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  unique (pagamento_id, entrega_id)
);

create table if not exists pizzafraterna.transacoes_extrato (
  id uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq') unique,
  conta_bancaria_id uuid references pizzafraterna.contas_bancarias(id) on delete restrict,
  data_transacao date not null,
  descricao_bancaria text not null,
  valor numeric(12, 2) not null,
  identificador_bancario text,
  status text not null default 'Pendente' check (status in ('Pendente', 'Conciliado', 'Ignorado')),
  pagamento_id uuid references pizzafraterna.pagamentos(id) on delete restrict,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

create table if not exists pizzafraterna.logs_auditoria (
  id uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq') unique,
  usuario_id uuid references auth.users(id) on delete set null,
  tabela text not null,
  registro_id uuid,
  registro_codigo bigint,
  acao text not null check (acao in ('insert', 'edit', 'delete')),
  dados_antes jsonb,
  dados_depois jsonb,
  dados jsonb,
  criado_em timestamptz not null default now()
);

create index if not exists idx_pessoas_tipo on pizzafraterna.pessoas (tipo) where excluido = 'N';
create index if not exists idx_pessoas_rota on pizzafraterna.pessoas (rota_id) where excluido = 'N';
create index if not exists idx_contatos_pessoa on pizzafraterna.pessoa_contatos (pessoa_id) where excluido = 'N';
create index if not exists idx_preferencias_cliente on pizzafraterna.cliente_preferencias_pizza (cliente_id) where excluido = 'N';
create index if not exists idx_entregas_data on pizzafraterna.entregas (data_entrega) where excluido = 'N';
create index if not exists idx_entregas_cliente on pizzafraterna.entregas (cliente_id) where excluido = 'N';
create index if not exists idx_pagamentos_cliente on pizzafraterna.pagamentos (cliente_id) where excluido = 'N';
create index if not exists idx_logs_tabela_data on pizzafraterna.logs_auditoria (tabela, criado_em desc);

create or replace function pizzafraterna.atualizar_atualizado_em()
returns trigger
language plpgsql
security invoker
set search_path = pizzafraterna
as $func$
begin
  new.atualizado_em = now();
  return new;
end;
$func$;

create or replace function pizzafraterna.registrar_log_auditoria()
returns trigger
language plpgsql
security definer
set search_path = pizzafraterna
as $func$
declare
  dados_antes jsonb;
  dados_depois jsonb;
  dados_registro jsonb;
  registro_id uuid;
  registro_codigo bigint;
  acao_log text;
begin
  if tg_op = 'INSERT' then
    dados_depois := to_jsonb(new);
    dados_registro := dados_depois;
    registro_id := new.id;
    acao_log := 'insert';
  elsif tg_op = 'UPDATE' then
    dados_antes := to_jsonb(old);
    dados_depois := to_jsonb(new);
    dados_registro := jsonb_build_object('antes', dados_antes, 'depois', dados_depois);
    registro_id := new.id;
    acao_log := 'edit';
  else
    dados_antes := to_jsonb(old);
    dados_registro := dados_antes;
    registro_id := old.id;
    acao_log := 'delete';
  end if;

  if tg_op = 'DELETE' then
    registro_codigo := nullif(dados_antes ->> 'codigo', '')::bigint;
  else
    registro_codigo := nullif(dados_depois ->> 'codigo', '')::bigint;
  end if;

  insert into pizzafraterna.logs_auditoria (
    usuario_id, tabela, registro_id, registro_codigo, acao,
    dados_antes, dados_depois, dados
  ) values (
    auth.uid(), tg_table_name, registro_id, registro_codigo, acao_log,
    dados_antes, dados_depois, dados_registro
  );

  if tg_op = 'DELETE' then
    return old;
  end if;
  return new;
end;
$func$;

create or replace function pizzafraterna.bloquear_entrega_fechada()
returns trigger
language plpgsql
security definer
set search_path = pizzafraterna
as $func$
declare
  entrega_id_fechada uuid;
  eh_administrador boolean;
begin
  select exists (
    select 1 from pizzafraterna.usuarios_perfis
    where id = auth.uid() and perfil = 'Administrador' and ativo = 'S' and excluido = 'N'
  ) into eh_administrador;

  if eh_administrador then
    if tg_op = 'DELETE' then return old; else return new; end if;
  end if;

  if tg_table_name = 'entregas' then
    if tg_op in ('UPDATE', 'DELETE') and old.fechada_em is not null then
      raise exception 'A entrega está fechada e só pode ser reaberta por um administrador.';
    end if;
  elsif tg_table_name = 'entrega_itens' then
    entrega_id_fechada := case when tg_op = 'DELETE' then old.entrega_id else new.entrega_id end;
    if exists (select 1 from pizzafraterna.entregas where id = entrega_id_fechada and fechada_em is not null) then
      raise exception 'A lista de entrega está fechada e só pode ser alterada por um administrador.';
    end if;
  end if;

  if tg_op = 'DELETE' then return old; else return new; end if;
end;
$func$;

create or replace function pizzafraterna.atualizar_totais_entrega()
returns trigger
language plpgsql
security definer
set search_path = pizzafraterna
as $func$
declare
  entrega_id_atual uuid;
begin
  entrega_id_atual := case when tg_op = 'DELETE' then old.entrega_id else new.entrega_id end;
  update pizzafraterna.entregas e
  set quantidade_solicitada = coalesce((select sum(i.quantidade_solicitada)::integer from pizzafraterna.entrega_itens i where i.entrega_id = entrega_id_atual and i.excluido = 'N'), 0),
      quantidade_entregue = coalesce((select sum(i.quantidade_entregue)::integer from pizzafraterna.entrega_itens i where i.entrega_id = entrega_id_atual and i.excluido = 'N'), 0),
      status = case
        when coalesce((select sum(i.quantidade_solicitada)::integer from pizzafraterna.entrega_itens i where i.entrega_id = entrega_id_atual and i.excluido = 'N'), 0) > 0
         and coalesce((select sum(i.quantidade_entregue)::integer from pizzafraterna.entrega_itens i where i.entrega_id = entrega_id_atual and i.excluido = 'N'), 0) >= coalesce((select sum(i.quantidade_solicitada)::integer from pizzafraterna.entrega_itens i where i.entrega_id = entrega_id_atual and i.excluido = 'N'), 0)
        then 'Entregue' else 'Não entregue' end,
      atualizado_em = now()
  where e.id = entrega_id_atual;
  if tg_op = 'DELETE' then return old; else return new; end if;
end;
$func$;

do $do$
declare
  tabela text;
begin
  foreach tabela in array array[
    'empresas', 'usuarios_perfis', 'sabores', 'precos_vigentes', 'rotas',
    'contas_bancarias', 'calendario_pizzas', 'pessoas', 'pessoa_contatos',
    'cliente_preferencias_pizza', 'entregas', 'entrega_itens', 'pagamentos',
    'pagamento_alocacoes', 'transacoes_extrato'
  ] loop
    execute format('drop trigger if exists trg_%s_atualizado_em on pizzafraterna.%I', tabela, tabela);
    execute format('create trigger trg_%s_atualizado_em before update on pizzafraterna.%I for each row execute function pizzafraterna.atualizar_atualizado_em()', tabela, tabela);
    execute format('drop trigger if exists trg_%s_auditoria on pizzafraterna.%I', tabela, tabela);
    execute format('create trigger trg_%s_auditoria after insert or update or delete on pizzafraterna.%I for each row execute function pizzafraterna.registrar_log_auditoria()', tabela, tabela);
  end loop;
end;
$do$;

drop trigger if exists trg_entregas_bloqueada on pizzafraterna.entregas;
create trigger trg_entregas_bloqueada
before update or delete on pizzafraterna.entregas
for each row execute function pizzafraterna.bloquear_entrega_fechada();

drop trigger if exists trg_entrega_itens_bloqueada on pizzafraterna.entrega_itens;
create trigger trg_entrega_itens_bloqueada
before insert or update or delete on pizzafraterna.entrega_itens
for each row execute function pizzafraterna.bloquear_entrega_fechada();

drop trigger if exists trg_entrega_itens_totais on pizzafraterna.entrega_itens;
create trigger trg_entrega_itens_totais
after insert or update or delete on pizzafraterna.entrega_itens
for each row execute function pizzafraterna.atualizar_totais_entrega();

alter table pizzafraterna.empresas enable row level security;
alter table pizzafraterna.usuarios_perfis enable row level security;
alter table pizzafraterna.sabores enable row level security;
alter table pizzafraterna.precos_vigentes enable row level security;
alter table pizzafraterna.rotas enable row level security;
alter table pizzafraterna.contas_bancarias enable row level security;
alter table pizzafraterna.calendario_pizzas enable row level security;
alter table pizzafraterna.pessoas enable row level security;
alter table pizzafraterna.pessoa_contatos enable row level security;
alter table pizzafraterna.cliente_preferencias_pizza enable row level security;
alter table pizzafraterna.entregas enable row level security;
alter table pizzafraterna.entrega_itens enable row level security;
alter table pizzafraterna.pagamentos enable row level security;
alter table pizzafraterna.pagamento_alocacoes enable row level security;
alter table pizzafraterna.transacoes_extrato enable row level security;
alter table pizzafraterna.logs_auditoria enable row level security;

do $do$
declare
  tabela text;
begin
  foreach tabela in array array[
    'empresas', 'usuarios_perfis', 'sabores', 'precos_vigentes', 'rotas',
    'contas_bancarias', 'calendario_pizzas', 'pessoas', 'pessoa_contatos',
    'cliente_preferencias_pizza', 'entregas', 'entrega_itens', 'pagamentos',
    'pagamento_alocacoes', 'transacoes_extrato'
  ] loop
    execute format('drop policy if exists %I on pizzafraterna.%I', tabela || '_select', tabela);
    execute format('drop policy if exists %I on pizzafraterna.%I', tabela || '_insert', tabela);
    execute format('drop policy if exists %I on pizzafraterna.%I', tabela || '_update', tabela);
    execute format('create policy %I on pizzafraterna.%I for select to authenticated using (true)', tabela || '_select', tabela);
    execute format('create policy %I on pizzafraterna.%I for insert to authenticated with check (true)', tabela || '_insert', tabela);
    execute format('create policy %I on pizzafraterna.%I for update to authenticated using (true) with check (true)', tabela || '_update', tabela);
  end loop;
end;
$do$;

drop policy if exists logs_auditoria_leitura on pizzafraterna.logs_auditoria;
create policy logs_auditoria_leitura
on pizzafraterna.logs_auditoria for select to authenticated using (true);

grant usage on schema pizzafraterna to authenticated;
grant usage, select on sequence pizzafraterna.codigo_global_seq to authenticated;

do $do$
declare
  tabela text;
begin
  foreach tabela in array array[
    'empresas', 'usuarios_perfis', 'sabores', 'precos_vigentes', 'rotas',
    'contas_bancarias', 'calendario_pizzas', 'pessoas', 'pessoa_contatos',
    'cliente_preferencias_pizza', 'entregas', 'entrega_itens', 'pagamentos',
    'pagamento_alocacoes', 'transacoes_extrato'
  ] loop
    execute format('grant select, insert, update on table pizzafraterna.%I to authenticated', tabela);
    execute format('revoke delete on table pizzafraterna.%I from authenticated', tabela);
  end loop;
end;
$do$;

grant select on table pizzafraterna.logs_auditoria to authenticated;
revoke insert, update, delete on table pizzafraterna.logs_auditoria from authenticated;

comment on table pizzafraterna.pessoas is 'Cadastro mestre unificado de clientes e fornecedores.';
comment on table pizzafraterna.pessoa_contatos is 'Contatos e responsáveis vinculados a cada pessoa/cliente.';
comment on table pizzafraterna.cliente_preferencias_pizza is 'Detalhes de sabores e quantidades habituais do cliente.';
comment on table pizzafraterna.logs_auditoria is 'Registro imutável das operações realizadas no sistema.';

