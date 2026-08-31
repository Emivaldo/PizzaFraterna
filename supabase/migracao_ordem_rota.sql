-- Pizza Fraterna - posição do cliente dentro da rota
-- A posição é opcional até ser informada no cadastro do cliente.

alter table pizzafraterna.pessoas
  add column if not exists ordem_rota integer;

alter table pizzafraterna.pessoas
  drop constraint if exists pessoas_ordem_rota_valida;

alter table pizzafraterna.pessoas
  add constraint pessoas_ordem_rota_valida
  check (ordem_rota is null or ordem_rota > 0);

create unique index if not exists pessoas_empresa_rota_ordem_unico
  on pizzafraterna.pessoas (empresa_uid, rota_uid, ordem_rota)
  where excluido = 'N' and ativo = 'S' and rota_uid is not null and ordem_rota is not null;

create index if not exists pessoas_empresa_rota_ordem_idx
  on pizzafraterna.pessoas (empresa_uid, rota_uid, ordem_rota, controle)
  where excluido = 'N' and ativo = 'S';
