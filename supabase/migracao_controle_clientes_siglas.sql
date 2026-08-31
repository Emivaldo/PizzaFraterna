-- Pizza Fraterna - controle do cliente e siglas dos sabores
-- Execute no SQL Editor somente se o schema/tabelas já existirem.
-- Esta migração não importa clientes nem saldos.

create sequence if not exists pizzafraterna.clientes_controle_seq
  start with 1
  increment by 1
  no minvalue
  no maxvalue
  cache 1;

alter table pizzafraterna.pessoas
  add column if not exists controle bigint;

alter table pizzafraterna.pessoas
  add column if not exists bairro text;

alter table pizzafraterna.sabores
  add column if not exists sigla text;

alter table pizzafraterna.sabores
  add column if not exists eh_dinamico boolean not null default false;

do $migration$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'pessoas_controle_cliente_obrigatorio'
      and conrelid = 'pizzafraterna.pessoas'::regclass
  ) then
    alter table pizzafraterna.pessoas
      add constraint pessoas_controle_cliente_obrigatorio
      check (tipo <> 'Cliente' or controle is not null);
  end if;
end;
$migration$;

create unique index if not exists pessoas_cliente_controle_unico_idx
on pizzafraterna.pessoas (empresa_uid, controle)
where tipo = 'Cliente' and controle is not null and excluido = 'N';

create unique index if not exists sabores_empresa_sigla_unico_idx
on pizzafraterna.sabores (empresa_uid, lower(sigla))
where sigla is not null and excluido = 'N';

create or replace function pizzafraterna.gerar_controle_cliente()
returns trigger
language plpgsql
as $function$
begin
  if new.tipo = 'Cliente' and new.controle is null then
    new.controle := nextval('pizzafraterna.clientes_controle_seq');
  elsif new.tipo <> 'Cliente' then
    new.controle := null;
  end if;
  return new;
end;
$function$;

create or replace function pizzafraterna.proteger_controle_cliente()
returns trigger
language plpgsql
as $function$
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
$function$;

drop trigger if exists trg_pessoas_controle_cliente on pizzafraterna.pessoas;
create trigger trg_pessoas_controle_cliente
before insert on pizzafraterna.pessoas
for each row execute function pizzafraterna.gerar_controle_cliente();

drop trigger if exists trg_pessoas_proteger_controle_cliente on pizzafraterna.pessoas;
create trigger trg_pessoas_proteger_controle_cliente
before update on pizzafraterna.pessoas
for each row execute function pizzafraterna.proteger_controle_cliente();

grant usage, select on sequence pizzafraterna.clientes_controle_seq to authenticated;
grant execute on function pizzafraterna.gerar_controle_cliente() to authenticated;
grant execute on function pizzafraterna.proteger_controle_cliente() to authenticated;
