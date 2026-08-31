-- Move os objetos criados pela primeira tentativa no schema public.
-- Este script preserva os dados e não apaga o schema public.

create schema if not exists pizzafraterna;

do $do$
declare
  tabela text;
begin
  foreach tabela in array array[
    'empresas', 'usuarios_perfis', 'sabores', 'precos_vigentes', 'rotas',
    'contas_bancarias', 'calendario_pizzas', 'pessoas', 'pessoa_contatos',
    'cliente_preferencias_pizza', 'entregas', 'entrega_itens', 'pagamentos',
    'pagamento_alocacoes', 'transacoes_extrato', 'logs_auditoria'
  ] loop
    if to_regclass('public.' || tabela) is not null then
      execute format('alter table public.%I set schema pizzafraterna', tabela);
    end if;
  end loop;

  if to_regclass('public.codigo_global_seq') is not null then
    alter sequence public.codigo_global_seq set schema pizzafraterna;
  end if;

  if exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname = 'atualizar_atualizado_em' and p.pronargs = 0) then
    alter function public.atualizar_atualizado_em() set schema pizzafraterna;
  end if;
  if exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname = 'registrar_log_auditoria' and p.pronargs = 0) then
    alter function public.registrar_log_auditoria() set schema pizzafraterna;
  end if;
  if exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname = 'bloquear_entrega_fechada' and p.pronargs = 0) then
    alter function public.bloquear_entrega_fechada() set schema pizzafraterna;
  end if;
  if exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname = 'atualizar_totais_entrega' and p.pronargs = 0) then
    alter function public.atualizar_totais_entrega() set schema pizzafraterna;
  end if;
end;
$do$;

grant usage on schema pizzafraterna to authenticated;
grant usage, select on all sequences in schema pizzafraterna to authenticated;
grant select, insert, update on all tables in schema pizzafraterna to authenticated;
revoke delete on all tables in schema pizzafraterna from authenticated;
revoke insert, update, delete on table pizzafraterna.logs_auditoria from authenticated;
