-- Pizza Fraterna - schema multiempresa
--
-- Execute este script uma única vez no SQL Editor do Supabase, depois de
-- remover os schemas/tabelas antigos.
--
-- Regras deste modelo:
-- 1) "uid" é a chave primária técnica de todas as tabelas.
-- 2) "codigo" é numérico, obrigatório, automático e sequencial.
-- 3) Todas as tabelas, exceto empresas, possuem empresa_uid obrigatório.
-- 4) O codigo usa uma sequência única para evitar reutilização de números.
-- 5) Os registros não devem ser apagados: use ativo/excluido.
-- 6) RLS isola os dados por empresa para usuários autenticados.

create extension if not exists pgcrypto with schema extensions;
create schema if not exists pizzafraterna;

revoke create on schema pizzafraterna from public;

create sequence if not exists pizzafraterna.codigo_global_seq
  start with 1000
  increment by 1
  no minvalue
  no maxvalue
  cache 1;

create sequence if not exists pizzafraterna.clientes_controle_seq
  start with 1
  increment by 1
  no minvalue
  no maxvalue
  cache 1;

-- ============================================================
-- Tabelas principais
-- ============================================================

create table if not exists pizzafraterna.empresas (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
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
  atualizado_em timestamptz not null default now(),
  constraint empresas_codigo_unico unique (codigo)
);

create table if not exists pizzafraterna.usuarios_perfis (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  empresa_uid uuid not null references pizzafraterna.empresas(uid) on delete restrict,
  usuario_uid uuid not null references auth.users(id) on delete restrict,
  nome_exibicao text not null,
  email text,
  perfil text not null default 'Consulta'
    check (perfil in ('Administrador', 'Entregador', 'Financeiro', 'Consulta')),
  telefone text,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint usuarios_perfis_codigo_unico unique (codigo),
  constraint usuarios_perfis_empresa_uid_unico unique (empresa_uid, uid),
  constraint usuarios_perfis_empresa_usuario_unico unique (empresa_uid, usuario_uid)
);

create table if not exists pizzafraterna.sabores (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  empresa_uid uuid not null references pizzafraterna.empresas(uid) on delete restrict,
  sigla text,
  nome text not null,
  categoria text not null default 'Tradicional'
    check (categoria in ('Tradicional', 'Especial', 'Adaptação')),
  descricao text,
  eh_dinamico boolean not null default false,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint sabores_codigo_unico unique (codigo),
  constraint sabores_empresa_uid_unico unique (empresa_uid, uid)
);

create table if not exists pizzafraterna.precos_vigentes (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  empresa_uid uuid not null references pizzafraterna.empresas(uid) on delete restrict,
  valor numeric(12, 2) not null check (valor >= 0),
  inicio_vigencia date not null,
  fim_vigencia date,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint precos_vigentes_codigo_unico unique (codigo),
  constraint precos_vigentes_empresa_uid_unico unique (empresa_uid, uid),
  constraint precos_periodo_valido
    check (fim_vigencia is null or fim_vigencia >= inicio_vigencia),
  constraint precos_inicio_empresa_unico unique (empresa_uid, inicio_vigencia)
);

create table if not exists pizzafraterna.rotas (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  empresa_uid uuid not null references pizzafraterna.empresas(uid) on delete restrict,
  nome text not null,
  entregador_uid uuid,
  posicao_inicial integer,
  bairros text,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint rotas_codigo_unico unique (codigo),
  constraint rotas_empresa_uid_unico unique (empresa_uid, uid),
  constraint rotas_entregador_empresa_fk
    foreign key (empresa_uid, entregador_uid)
    references pizzafraterna.usuarios_perfis(empresa_uid, uid)
    on delete restrict
);

create table if not exists pizzafraterna.contas_bancarias (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  empresa_uid uuid not null references pizzafraterna.empresas(uid) on delete restrict,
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
  atualizado_em timestamptz not null default now(),
  constraint contas_bancarias_codigo_unico unique (codigo),
  constraint contas_bancarias_empresa_uid_unico unique (empresa_uid, uid)
);

create table if not exists pizzafraterna.calendario_pizzas (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  empresa_uid uuid not null references pizzafraterna.empresas(uid) on delete restrict,
  ano smallint not null check (ano between 2000 and 2100),
  mes smallint not null check (mes between 1 and 12),
  data_pizza date,
  sabor_uid uuid,
  preco_vigente_uid uuid,
  sem_pizza boolean not null default false,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint calendario_pizzas_codigo_unico unique (codigo),
  constraint calendario_pizzas_empresa_uid_unico unique (empresa_uid, uid),
  constraint calendario_pizzas_sabor_empresa_fk
    foreign key (empresa_uid, sabor_uid)
    references pizzafraterna.sabores(empresa_uid, uid)
    on delete restrict,
  constraint calendario_pizzas_preco_empresa_fk
    foreign key (empresa_uid, preco_vigente_uid)
    references pizzafraterna.precos_vigentes(empresa_uid, uid)
    on delete restrict,
  constraint calendario_pizzas_data_valida
    check (
      extract(year from data_pizza)::smallint = ano
      and extract(month from data_pizza)::smallint = mes
    ),
  constraint calendario_pizzas_mes_empresa_unico unique (empresa_uid, ano, mes),
  constraint calendario_pizzas_data_empresa_unica unique (empresa_uid, data_pizza),
  constraint calendario_pizzas_sem_pizza_ou_dados check (
    sem_pizza = true
    or (
      data_pizza is not null
      and sabor_uid is not null
      and preco_vigente_uid is not null
    )
  )
);

create table if not exists pizzafraterna.pessoas (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  empresa_uid uuid not null references pizzafraterna.empresas(uid) on delete restrict,
  tipo text not null check (tipo in ('Cliente', 'Fornecedor')),
  controle bigint,
  nome_principal text not null,
  titular_financeiro text,
  rota_uid uuid,
  ordem_rota integer,
  email_geral text,
  endereco text,
  bairro text,
  observacoes text,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint pessoas_codigo_unico unique (codigo),
  constraint pessoas_controle_cliente_obrigatorio check (tipo <> 'Cliente' or controle is not null),
  constraint pessoas_empresa_uid_unico unique (empresa_uid, uid),
  constraint pessoas_rota_empresa_fk
    foreign key (empresa_uid, rota_uid)
    references pizzafraterna.rotas(empresa_uid, uid)
    on delete restrict,
  constraint pessoas_ordem_rota_valida
    check (ordem_rota is null or ordem_rota > 0)
);

create unique index if not exists pessoas_empresa_rota_ordem_unico
  on pizzafraterna.pessoas (empresa_uid, rota_uid, ordem_rota)
  where excluido = 'N' and ativo = 'S' and rota_uid is not null and ordem_rota is not null;

create index if not exists pessoas_empresa_rota_ordem_idx
  on pizzafraterna.pessoas (empresa_uid, rota_uid, ordem_rota, controle)
  where excluido = 'N' and ativo = 'S';

create table if not exists pizzafraterna.pessoa_contatos (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  empresa_uid uuid not null references pizzafraterna.empresas(uid) on delete restrict,
  pessoa_uid uuid not null,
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
  atualizado_em timestamptz not null default now(),
  constraint pessoa_contatos_codigo_unico unique (codigo),
  constraint pessoa_contatos_empresa_uid_unico unique (empresa_uid, uid),
  constraint pessoa_contatos_pessoa_empresa_fk
    foreign key (empresa_uid, pessoa_uid)
    references pizzafraterna.pessoas(empresa_uid, uid)
    on delete restrict
);

create table if not exists pizzafraterna.cliente_preferencias_pizza (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  empresa_uid uuid not null references pizzafraterna.empresas(uid) on delete restrict,
  cliente_uid uuid not null,
  sabor_uid uuid not null,
  quantidade integer not null check (quantidade > 0),
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint cliente_preferencias_codigo_unico unique (codigo),
  constraint cliente_preferencias_empresa_uid_unico unique (empresa_uid, uid),
  constraint cliente_preferencias_cliente_empresa_fk
    foreign key (empresa_uid, cliente_uid)
    references pizzafraterna.pessoas(empresa_uid, uid)
    on delete restrict,
  constraint cliente_preferencias_sabor_empresa_fk
    foreign key (empresa_uid, sabor_uid)
    references pizzafraterna.sabores(empresa_uid, uid)
    on delete restrict,
  constraint cliente_preferencias_cliente_sabor_unico
    unique (empresa_uid, cliente_uid, sabor_uid)
);

-- ============================================================
-- Entregas e financeiro
-- ============================================================

create table if not exists pizzafraterna.entregas (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  empresa_uid uuid not null references pizzafraterna.empresas(uid) on delete restrict,
  cliente_uid uuid not null,
  rota_uid uuid,
  calendario_uid uuid,
  data_entrega date not null,
  quantidade_solicitada integer not null default 0 check (quantidade_solicitada >= 0),
  quantidade_entregue integer not null default 0 check (quantidade_entregue >= 0),
  status text not null default 'Não entregue'
    check (status in ('Entregue', 'Não entregue')),
  ausente char(1) not null default 'N' check (ausente in ('S', 'N')),
  fechada_em timestamptz,
  fechada_por_uid uuid,
  reagendada_para date,
  observacoes text,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint entregas_codigo_unico unique (codigo),
  constraint entregas_empresa_uid_unico unique (empresa_uid, uid),
  constraint entregas_cliente_empresa_fk
    foreign key (empresa_uid, cliente_uid)
    references pizzafraterna.pessoas(empresa_uid, uid)
    on delete restrict,
  constraint entregas_rota_empresa_fk
    foreign key (empresa_uid, rota_uid)
    references pizzafraterna.rotas(empresa_uid, uid)
    on delete restrict,
  constraint entregas_calendario_empresa_fk
    foreign key (empresa_uid, calendario_uid)
    references pizzafraterna.calendario_pizzas(empresa_uid, uid)
    on delete restrict,
  constraint entregas_fechada_por_empresa_fk
    foreign key (empresa_uid, fechada_por_uid)
    references pizzafraterna.usuarios_perfis(empresa_uid, uid)
    on delete restrict,
  constraint entregas_quantidade_valida
    check (quantidade_entregue <= quantidade_solicitada),
  constraint entregas_status_consistente
    check (
      (status = 'Entregue' and quantidade_solicitada > 0
       and quantidade_entregue = quantidade_solicitada)
      or
      (status = 'Não entregue' and quantidade_entregue < quantidade_solicitada)
      or
      (status = 'Não entregue' and quantidade_solicitada = 0
       and quantidade_entregue = 0)
    )
);

create table if not exists pizzafraterna.entrega_itens (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  empresa_uid uuid not null references pizzafraterna.empresas(uid) on delete restrict,
  entrega_uid uuid not null,
  sabor_uid uuid not null,
  quantidade_solicitada integer not null check (quantidade_solicitada > 0),
  quantidade_entregue integer not null default 0 check (quantidade_entregue >= 0),
  preco_unitario numeric(12, 2) not null check (preco_unitario >= 0),
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint entrega_itens_codigo_unico unique (codigo),
  constraint entrega_itens_empresa_uid_unico unique (empresa_uid, uid),
  constraint entrega_itens_entrega_empresa_fk
    foreign key (empresa_uid, entrega_uid)
    references pizzafraterna.entregas(empresa_uid, uid)
    on delete restrict,
  constraint entrega_itens_sabor_empresa_fk
    foreign key (empresa_uid, sabor_uid)
    references pizzafraterna.sabores(empresa_uid, uid)
    on delete restrict,
  constraint entrega_itens_quantidade_valida
    check (quantidade_entregue <= quantidade_solicitada)
);

create table if not exists pizzafraterna.pagamentos (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  empresa_uid uuid not null references pizzafraterna.empresas(uid) on delete restrict,
  cliente_uid uuid not null,
  conta_bancaria_uid uuid,
  data_pagamento date not null,
  valor numeric(12, 2) not null check (valor > 0),
  origem text not null default 'Manual' check (origem in ('Manual', 'Extrato')),
  forma_pagamento text check (forma_pagamento in ('Pix', 'Transferência', 'Dinheiro', 'Outro')),
  referencia_pix text,
  observacoes text,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint pagamentos_codigo_unico unique (codigo),
  constraint pagamentos_empresa_uid_unico unique (empresa_uid, uid),
  constraint pagamentos_cliente_empresa_fk
    foreign key (empresa_uid, cliente_uid)
    references pizzafraterna.pessoas(empresa_uid, uid)
    on delete restrict,
  constraint pagamentos_conta_empresa_fk
    foreign key (empresa_uid, conta_bancaria_uid)
    references pizzafraterna.contas_bancarias(empresa_uid, uid)
    on delete restrict
);

create table if not exists pizzafraterna.pagamento_alocacoes (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  empresa_uid uuid not null references pizzafraterna.empresas(uid) on delete restrict,
  pagamento_uid uuid not null,
  entrega_uid uuid not null,
  valor_alocado numeric(12, 2) not null check (valor_alocado > 0),
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint pagamento_alocacoes_codigo_unico unique (codigo),
  constraint pagamento_alocacoes_empresa_uid_unico unique (empresa_uid, uid),
  constraint pagamento_alocacoes_pagamento_empresa_fk
    foreign key (empresa_uid, pagamento_uid)
    references pizzafraterna.pagamentos(empresa_uid, uid)
    on delete restrict,
  constraint pagamento_alocacoes_entrega_empresa_fk
    foreign key (empresa_uid, entrega_uid)
    references pizzafraterna.entregas(empresa_uid, uid)
    on delete restrict,
  constraint pagamento_alocacoes_pagamento_entrega_unico
    unique (empresa_uid, pagamento_uid, entrega_uid)
);

create table if not exists pizzafraterna.transacoes_extrato (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  empresa_uid uuid not null references pizzafraterna.empresas(uid) on delete restrict,
  conta_bancaria_uid uuid,
  data_transacao date not null,
  descricao_bancaria text not null,
  valor numeric(12, 2) not null,
  identificador_bancario text,
  status text not null default 'Pendente'
    check (status in ('Pendente', 'Conciliado', 'Ignorado')),
  pagamento_uid uuid,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  constraint transacoes_extrato_codigo_unico unique (codigo),
  constraint transacoes_extrato_empresa_uid_unico unique (empresa_uid, uid),
  constraint transacoes_extrato_conta_empresa_fk
    foreign key (empresa_uid, conta_bancaria_uid)
    references pizzafraterna.contas_bancarias(empresa_uid, uid)
    on delete restrict,
  constraint transacoes_extrato_pagamento_empresa_fk
    foreign key (empresa_uid, pagamento_uid)
    references pizzafraterna.pagamentos(empresa_uid, uid)
    on delete restrict
);

create table if not exists pizzafraterna.logs_auditoria (
  uid uuid primary key default gen_random_uuid(),
  codigo bigint not null default nextval('pizzafraterna.codigo_global_seq'),
  empresa_uid uuid not null references pizzafraterna.empresas(uid) on delete restrict,
  usuario_uid uuid references auth.users(id) on delete set null,
  tabela text not null,
  registro_uid uuid,
  registro_codigo bigint,
  acao text not null check (acao in ('insert', 'edit', 'delete')),
  dados_antes jsonb,
  dados_depois jsonb,
  dados jsonb,
  ativo char(1) not null default 'S' check (ativo in ('S', 'N')),
  excluido char(1) not null default 'N' check (excluido in ('S', 'N')),
  criado_em timestamptz not null default now(),
  constraint logs_auditoria_codigo_unico unique (codigo),
  constraint logs_auditoria_empresa_uid_unico unique (empresa_uid, uid)
);

-- ============================================================
-- Índices de empresa e chaves estrangeiras
-- ============================================================

create index if not exists idx_usuarios_perfis_empresa on pizzafraterna.usuarios_perfis (empresa_uid);
create index if not exists idx_sabores_empresa on pizzafraterna.sabores (empresa_uid);
create index if not exists idx_precos_empresa on pizzafraterna.precos_vigentes (empresa_uid);
create index if not exists idx_rotas_empresa on pizzafraterna.rotas (empresa_uid);
create index if not exists idx_contas_bancarias_empresa on pizzafraterna.contas_bancarias (empresa_uid);
create index if not exists idx_calendario_empresa_data on pizzafraterna.calendario_pizzas (empresa_uid, data_pizza);
create index if not exists idx_pessoas_empresa_tipo on pizzafraterna.pessoas (empresa_uid, tipo) where excluido = 'N';
create index if not exists idx_pessoas_empresa_rota on pizzafraterna.pessoas (empresa_uid, rota_uid) where excluido = 'N';
create index if not exists idx_contatos_empresa_pessoa on pizzafraterna.pessoa_contatos (empresa_uid, pessoa_uid) where excluido = 'N';
create index if not exists idx_preferencias_empresa_cliente on pizzafraterna.cliente_preferencias_pizza (empresa_uid, cliente_uid) where excluido = 'N';
create index if not exists idx_entregas_empresa_data on pizzafraterna.entregas (empresa_uid, data_entrega) where excluido = 'N';
create index if not exists idx_entregas_empresa_cliente on pizzafraterna.entregas (empresa_uid, cliente_uid) where excluido = 'N';
create index if not exists idx_itens_empresa_entrega on pizzafraterna.entrega_itens (empresa_uid, entrega_uid) where excluido = 'N';
create index if not exists idx_pagamentos_empresa_cliente on pizzafraterna.pagamentos (empresa_uid, cliente_uid) where excluido = 'N';
create index if not exists idx_alocacoes_empresa_pagamento on pizzafraterna.pagamento_alocacoes (empresa_uid, pagamento_uid) where excluido = 'N';
create index if not exists idx_extrato_empresa_data on pizzafraterna.transacoes_extrato (empresa_uid, data_transacao) where excluido = 'N';
create index if not exists idx_logs_empresa_data on pizzafraterna.logs_auditoria (empresa_uid, criado_em desc);

-- ============================================================
-- Funções
-- ============================================================

create or replace function pizzafraterna.atualizar_atualizado_em()
returns trigger
language plpgsql
security invoker
set search_path = pg_catalog, pizzafraterna
as $func$
begin
  new.atualizado_em = now();
  return new;
end;
$func$;

-- O código é sempre emitido pelo banco. Mesmo que a aplicação envie um valor,
-- o trigger substitui pelo próximo número da sequência global.
create or replace function pizzafraterna.gerar_codigo_automatico()
returns trigger
language plpgsql
security invoker
set search_path = pg_catalog, pizzafraterna
as $func$
begin
  new.codigo := nextval('pizzafraterna.codigo_global_seq');
  return new;
end;
$func$;

-- UID e codigo não podem ser alterados depois da criação do registro.
create or replace function pizzafraterna.proteger_uid_codigo()
returns trigger
language plpgsql
security invoker
set search_path = pg_catalog, pizzafraterna
as $func$
begin
  if new.uid <> old.uid then
    raise exception 'O uid não pode ser alterado.';
  end if;
  new.codigo := old.codigo;
  return new;
end;
$func$;

-- Função interna usada pelas políticas RLS para validar a empresa do usuário.
create or replace function pizzafraterna.tem_acesso_empresa(p_empresa_uid uuid)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, pizzafraterna
as $func$
  select exists (
    select 1
    from pizzafraterna.usuarios_perfis up
    where up.empresa_uid = p_empresa_uid
      and up.usuario_uid = auth.uid()
      and up.ativo = 'S'
      and up.excluido = 'N'
  );
$func$;

-- Retorna o perfil e a empresa do usuário autenticado sem expor dados de outras empresas.
create or replace function pizzafraterna.obter_contexto_usuario()
returns table (
  perfil_uid uuid,
  perfil_codigo bigint,
  empresa_uid uuid,
  usuario_uid uuid,
  nome_exibicao text,
  email text,
  perfil text,
  telefone text,
  empresa_codigo bigint,
  empresa_nome_exibicao text,
  empresa_razao_social text,
  empresa_logo_url text
)
language sql
stable
security definer
set search_path = pg_catalog, pizzafraterna
as $func$
  select
    up.uid,
    up.codigo,
    up.empresa_uid,
    up.usuario_uid,
    up.nome_exibicao,
    up.email,
    up.perfil,
    up.telefone,
    e.codigo,
    e.nome_exibicao,
    e.razao_social,
    e.logo_url
  from pizzafraterna.usuarios_perfis up
  join pizzafraterna.empresas e on e.uid = up.empresa_uid
  where up.usuario_uid = auth.uid()
    and up.ativo = 'S'
    and up.excluido = 'N'
    and e.ativo = 'S'
    and e.excluido = 'N'
  order by up.criado_em
  limit 1;
$func$;

create or replace function pizzafraterna.registrar_log_auditoria()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, pizzafraterna
as $func$
declare
  dados_antes jsonb;
  dados_depois jsonb;
  dados_registro jsonb;
  registro_uid_local uuid;
  registro_codigo_local bigint;
  empresa_uid_local uuid;
  acao_log text;
begin
  if tg_op = 'INSERT' then
    dados_depois := to_jsonb(new);
    dados_registro := dados_depois;
    registro_uid_local := new.uid;
    acao_log := 'insert';
  elsif tg_op = 'UPDATE' then
    dados_antes := to_jsonb(old);
    dados_depois := to_jsonb(new);
    dados_registro := jsonb_build_object('antes', dados_antes, 'depois', dados_depois);
    registro_uid_local := new.uid;
    acao_log := case
      when old.excluido = 'N' and new.excluido = 'S' then 'delete'
      else 'edit'
    end;
  else
    dados_antes := to_jsonb(old);
    dados_registro := dados_antes;
    registro_uid_local := old.uid;
    acao_log := 'delete';
  end if;

  if tg_op = 'DELETE' then
    registro_codigo_local := nullif(dados_antes ->> 'codigo', '')::bigint;
    if tg_table_name = 'empresas' then
      empresa_uid_local := old.uid;
    else
      empresa_uid_local := nullif(dados_antes ->> 'empresa_uid', '')::uuid;
    end if;
  else
    registro_codigo_local := nullif(dados_depois ->> 'codigo', '')::bigint;
    if tg_table_name = 'empresas' then
      empresa_uid_local := new.uid;
    else
      empresa_uid_local := nullif(dados_depois ->> 'empresa_uid', '')::uuid;
    end if;
  end if;

  insert into pizzafraterna.logs_auditoria (
    empresa_uid, usuario_uid, tabela, registro_uid, registro_codigo, acao,
    dados_antes, dados_depois, dados
  ) values (
    empresa_uid_local, auth.uid(), tg_table_schema || '.' || tg_table_name,
    registro_uid_local, registro_codigo_local, acao_log,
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
set search_path = pg_catalog, pizzafraterna
as $func$
declare
  entrega_uid_fechada uuid;
  empresa_uid_local uuid;
  eh_administrador boolean;
begin
  empresa_uid_local := case when tg_op = 'DELETE' then old.empresa_uid else new.empresa_uid end;

  select exists (
    select 1
    from pizzafraterna.usuarios_perfis up
    where up.empresa_uid = empresa_uid_local
      and up.usuario_uid = auth.uid()
      and up.perfil = 'Administrador'
      and up.ativo = 'S'
      and up.excluido = 'N'
  ) into eh_administrador;

  if eh_administrador then
    if tg_op = 'DELETE' then return old; else return new; end if;
  end if;

  if tg_table_name = 'entregas' then
    if tg_op in ('UPDATE', 'DELETE') and old.fechada_em is not null then
      raise exception 'A entrega está fechada e só pode ser alterada por um administrador.';
    end if;
  elsif tg_table_name = 'entrega_itens' then
    entrega_uid_fechada := case when tg_op = 'DELETE' then old.entrega_uid else new.entrega_uid end;
    if exists (
      select 1
      from pizzafraterna.entregas e
      where e.empresa_uid = empresa_uid_local
        and e.uid = entrega_uid_fechada
        and e.fechada_em is not null
    ) then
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
set search_path = pg_catalog, pizzafraterna
as $func$
declare
  entrega_uid_atual uuid;
  empresa_uid_atual uuid;
begin
  entrega_uid_atual := case when tg_op = 'DELETE' then old.entrega_uid else new.entrega_uid end;
  empresa_uid_atual := case when tg_op = 'DELETE' then old.empresa_uid else new.empresa_uid end;

  with totais as (
    select
      coalesce(sum(i.quantidade_solicitada), 0)::integer as quantidade_solicitada,
      coalesce(sum(i.quantidade_entregue), 0)::integer as quantidade_entregue
    from pizzafraterna.entrega_itens i
    where i.empresa_uid = empresa_uid_atual
      and i.entrega_uid = entrega_uid_atual
      and i.excluido = 'N'
  )
  update pizzafraterna.entregas e
  set quantidade_solicitada = totais.quantidade_solicitada,
      quantidade_entregue = totais.quantidade_entregue,
      status = case
        when totais.quantidade_solicitada > 0
         and totais.quantidade_entregue >= totais.quantidade_solicitada
          then 'Entregue'
        else 'Não entregue'
      end,
      atualizado_em = now()
  from totais
  where e.empresa_uid = empresa_uid_atual
    and e.uid = entrega_uid_atual;

  if tg_op = 'DELETE' then return old; else return new; end if;
end;
$func$;

create or replace function pizzafraterna.gerar_controle_cliente()
returns trigger
language plpgsql
as $func$
begin
  if new.tipo = 'Cliente' and new.controle is null then
    new.controle := nextval('pizzafraterna.clientes_controle_seq');
  elsif new.tipo <> 'Cliente' then
    new.controle := null;
  end if;
  return new;
end;
$func$;

create or replace function pizzafraterna.proteger_controle_cliente()
returns trigger
language plpgsql
as $func$
begin
  if new.tipo = 'Cliente' and old.tipo = 'Cliente' then
    new.controle := old.controle;
  elsif new.tipo = 'Cliente' and new.controle is null then
    new.controle := nextval('pizzafraterna.clientes_controle_seq');
  elsif new.tipo <> 'Cliente' then
    new.controle := null;
  end if;
  return new;
end;
$func$;

create unique index if not exists sabores_empresa_sigla_unico_idx
on pizzafraterna.sabores (empresa_uid, lower(sigla))
where sigla is not null and excluido = 'N';

create unique index if not exists pessoas_cliente_controle_unico_idx
on pizzafraterna.pessoas (empresa_uid, controle)
where tipo = 'Cliente' and controle is not null and excluido = 'N';

-- ============================================================
-- Triggers
-- ============================================================

do $triggers$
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
    execute format(
      'create trigger trg_%s_atualizado_em before update on pizzafraterna.%I for each row execute function pizzafraterna.atualizar_atualizado_em()',
      tabela, tabela
    );
    execute format('drop trigger if exists trg_%s_auditoria on pizzafraterna.%I', tabela, tabela);
    execute format(
      'create trigger trg_%s_auditoria after insert or update or delete on pizzafraterna.%I for each row execute function pizzafraterna.registrar_log_auditoria()',
      tabela, tabela
    );
  end loop;
end;
$triggers$;

do $codigo_triggers$
declare
  tabela text;
begin
  foreach tabela in array array[
    'empresas', 'usuarios_perfis', 'sabores', 'precos_vigentes', 'rotas',
    'contas_bancarias', 'calendario_pizzas', 'pessoas', 'pessoa_contatos',
    'cliente_preferencias_pizza', 'entregas', 'entrega_itens', 'pagamentos',
    'pagamento_alocacoes', 'transacoes_extrato', 'logs_auditoria'
  ] loop
    execute format('drop trigger if exists trg_%s_codigo on pizzafraterna.%I', tabela, tabela);
    execute format(
      'create trigger trg_%s_codigo before insert on pizzafraterna.%I for each row execute function pizzafraterna.gerar_codigo_automatico()',
      tabela, tabela
    );
    execute format('drop trigger if exists trg_%s_uid_codigo on pizzafraterna.%I', tabela, tabela);
    execute format(
      'create trigger trg_%s_uid_codigo before update on pizzafraterna.%I for each row execute function pizzafraterna.proteger_uid_codigo()',
      tabela, tabela
    );
  end loop;
end;
$codigo_triggers$;

drop trigger if exists trg_pessoas_controle_cliente on pizzafraterna.pessoas;
create trigger trg_pessoas_controle_cliente
before insert on pizzafraterna.pessoas
for each row execute function pizzafraterna.gerar_controle_cliente();

drop trigger if exists trg_pessoas_proteger_controle_cliente on pizzafraterna.pessoas;
create trigger trg_pessoas_proteger_controle_cliente
before update on pizzafraterna.pessoas
for each row execute function pizzafraterna.proteger_controle_cliente();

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

-- ============================================================
-- RLS multiempresa
-- ============================================================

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

drop policy if exists empresas_select on pizzafraterna.empresas;
create policy empresas_select
on pizzafraterna.empresas for select to authenticated
using (pizzafraterna.tem_acesso_empresa(uid));

drop policy if exists empresas_insert on pizzafraterna.empresas;
create policy empresas_insert
on pizzafraterna.empresas for insert to authenticated
with check ((select auth.uid()) is not null);

drop policy if exists empresas_update on pizzafraterna.empresas;
create policy empresas_update
on pizzafraterna.empresas for update to authenticated
using (pizzafraterna.tem_acesso_empresa(uid))
with check (pizzafraterna.tem_acesso_empresa(uid));

do $policies$
declare
  tabela text;
begin
  foreach tabela in array array[
    'usuarios_perfis', 'sabores', 'precos_vigentes', 'rotas',
    'contas_bancarias', 'calendario_pizzas', 'pessoas', 'pessoa_contatos',
    'cliente_preferencias_pizza', 'entregas', 'entrega_itens', 'pagamentos',
    'pagamento_alocacoes', 'transacoes_extrato'
  ] loop
    execute format('drop policy if exists %I on pizzafraterna.%I', tabela || '_select', tabela);
    execute format(
      'create policy %I on pizzafraterna.%I for select to authenticated using (pizzafraterna.tem_acesso_empresa(empresa_uid))',
      tabela || '_select', tabela
    );

    execute format('drop policy if exists %I on pizzafraterna.%I', tabela || '_insert', tabela);
    execute format(
      'create policy %I on pizzafraterna.%I for insert to authenticated with check (pizzafraterna.tem_acesso_empresa(empresa_uid))',
      tabela || '_insert', tabela
    );

    execute format('drop policy if exists %I on pizzafraterna.%I', tabela || '_update', tabela);
    execute format(
      'create policy %I on pizzafraterna.%I for update to authenticated using (pizzafraterna.tem_acesso_empresa(empresa_uid)) with check (pizzafraterna.tem_acesso_empresa(empresa_uid))',
      tabela || '_update', tabela
    );
  end loop;
end;
$policies$;

drop policy if exists logs_auditoria_select on pizzafraterna.logs_auditoria;
create policy logs_auditoria_select
on pizzafraterna.logs_auditoria for select to authenticated
using (pizzafraterna.tem_acesso_empresa(empresa_uid));

-- Não há políticas DELETE. A exclusão lógica usa excluido = 'S'.

-- ============================================================
-- Permissões para o Data API
-- ============================================================

grant usage on schema pizzafraterna to authenticated;
grant usage, select on sequence pizzafraterna.codigo_global_seq to authenticated;
grant usage, select on sequence pizzafraterna.clientes_controle_seq to authenticated;

do $grants$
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
$grants$;

grant select on table pizzafraterna.logs_auditoria to authenticated;
revoke insert, update, delete on table pizzafraterna.logs_auditoria from authenticated;

revoke all on function pizzafraterna.tem_acesso_empresa(uuid) from public;
revoke all on function pizzafraterna.obter_contexto_usuario() from public;
revoke all on function pizzafraterna.atualizar_atualizado_em() from public;
revoke all on function pizzafraterna.gerar_codigo_automatico() from public;
revoke all on function pizzafraterna.proteger_uid_codigo() from public;
revoke all on function pizzafraterna.registrar_log_auditoria() from public;
revoke all on function pizzafraterna.gerar_controle_cliente() from public;
revoke all on function pizzafraterna.proteger_controle_cliente() from public;
revoke all on function pizzafraterna.bloquear_entrega_fechada() from public;
revoke all on function pizzafraterna.atualizar_totais_entrega() from public;
grant execute on function pizzafraterna.tem_acesso_empresa(uuid) to authenticated;
grant execute on function pizzafraterna.obter_contexto_usuario() to authenticated;
grant execute on function pizzafraterna.atualizar_atualizado_em() to authenticated;
grant execute on function pizzafraterna.gerar_codigo_automatico() to authenticated;
grant execute on function pizzafraterna.proteger_uid_codigo() to authenticated;
grant execute on function pizzafraterna.registrar_log_auditoria() to authenticated;
grant execute on function pizzafraterna.gerar_controle_cliente() to authenticated;
grant execute on function pizzafraterna.proteger_controle_cliente() to authenticated;
grant execute on function pizzafraterna.bloquear_entrega_fechada() to authenticated;
grant execute on function pizzafraterna.atualizar_totais_entrega() to authenticated;

comment on schema pizzafraterna is 'Schema multiempresa do sistema Pizza Fraterna.';
comment on column pizzafraterna.empresas.codigo is 'Código numérico automático, obrigatório e único da empresa.';
comment on column pizzafraterna.empresas.uid is 'Chave primária técnica da empresa.';
comment on table pizzafraterna.pessoas is 'Cadastro mestre unificado de clientes e fornecedores.';
comment on table pizzafraterna.pessoa_contatos is 'Contatos e responsáveis vinculados a cada pessoa.';
comment on table pizzafraterna.cliente_preferencias_pizza is 'Detalhes de sabores e quantidades habituais do cliente.';
comment on table pizzafraterna.logs_auditoria is 'Registro das operações realizadas no sistema.';

-- ============================================================
-- Verificação após a execução
-- ============================================================
-- select table_schema, table_name
-- from information_schema.tables
-- where table_schema = 'pizzafraterna'
-- order by table_name;
--
-- select table_name, column_name, is_nullable, data_type
-- from information_schema.columns
-- where table_schema = 'pizzafraterna'
--   and column_name in ('uid', 'codigo', 'empresa_uid')
-- order by table_name, column_name;
