-- Pizza Fraterna - permite registrar meses sem pizza no calendário.

alter table pizzafraterna.calendario_pizzas
  add column if not exists sem_pizza boolean not null default false;

alter table pizzafraterna.calendario_pizzas
  alter column data_pizza drop not null;

alter table pizzafraterna.calendario_pizzas
  alter column sabor_uid drop not null;

alter table pizzafraterna.calendario_pizzas
  alter column preco_vigente_uid drop not null;

alter table pizzafraterna.calendario_pizzas
  drop constraint if exists calendario_pizzas_sem_pizza_ou_dados;

alter table pizzafraterna.calendario_pizzas
  add constraint calendario_pizzas_sem_pizza_ou_dados
  check (
    sem_pizza = true
    or (
      data_pizza is not null
      and sabor_uid is not null
      and preco_vigente_uid is not null
    )
  );
