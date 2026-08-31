-- Pizza Fraterna
-- Importação das entregas de 2026 a partir da aba Entregra.
-- Importa somente: cliente, rota, data da entrega e quantidade entregue.
-- Não importa data de baixa, valor pago, forma de pagamento ou saldo.
-- A quantidade entregue por sabor não existe na planilha; o script faz um rateio
-- determinístico entre as preferências atuais do cliente, preservando o total da entrega.
--
-- Execute no SQL Editor do Supabase.
begin;

create temporary table tmp_empresa_import_2026 (
  uid uuid primary key
) on commit drop;

insert into tmp_empresa_import_2026 (uid)
select uid
from pizzafraterna.empresas
where lower(trim(nome_exibicao)) = 'pizza fraterna'
  and ativo = 'S'
  and excluido = 'N';

create temporary table tmp_entregas_planilha_2026 (
  controle bigint not null,
  nome_planilha text,
  data_entrega date not null,
  rota_numero integer not null,
  quantidade_entregue integer not null check (quantidade_entregue >= 0)
) on commit drop;

insert into tmp_entregas_planilha_2026
  (controle, nome_planilha, data_entrega, rota_numero, quantidade_entregue)
values
  (3, 'WELIA', '2026-08-16', 1, 0),
  (40, 'LINDALVA e OLICIO JUNIOR', '2026-08-16', 1, 0),
  (46, 'CASSIO BRUNO E MARAIZA', '2026-08-16', 1, 0),
  (4, 'ARCILENE FREITAS (MAMEDIO E FREITAS)', '2026-08-16', 1, 0),
  (49, 'ELLEN KAMICHARA A. Q. FILHA OSVELAR, SHELIDA', '2026-08-16', 1, 0),
  (56, 'LUIZ EGIDIO', '2026-08-16', 1, 0),
  (7, 'WELLINGTON DIAS BORGES JR', '2026-08-16', 1, 0),
  (72, 'CRYSTIANE CRUVINEL DE OLIVEIRA FREITAS', '2026-08-16', 1, 0),
  (61, 'ROSEMEYRE E ADRIANO', '2026-08-16', 1, 0),
  (10, 'MARIA HELENA E EMIVALDO', '2026-08-16', 1, 0),
  (11, 'NEIDE INACIO GALVÃO', '2026-08-16', 1, 0),
  (57, 'CECILIA  SOUSA', '2026-08-16', 1, 0),
  (16, 'CLAUDINA CARDOSO FERREIRA', '2026-08-16', 1, 0),
  (71, 'JULIANA OLIVEIRA RAMALHO NUNES', '2026-08-16', 1, 0),
  (20, 'HUDSON DOURADO RELIGIOSO', '2026-08-16', 1, 0),
  (41, 'DIEGO NOGUEIRA LACATIVA', '2026-08-16', 1, 0),
  (60, 'PAULO CESAR (TODY) E MARCIA  PIRES BARBOSA COSTA', '2026-08-16', 1, 0),
  (2, 'EMIVALDO JUNIOR E DALILA', '2026-08-16', 1, 0),
  (63, 'YASSUI', '2026-08-16', 1, 0),
  (66, 'CLEIDE MESSIAS', '2026-08-16', 1, 0),
  (67, 'ROSENILDE E MARCELO', '2026-08-16', 1, 0),
  (70, 'GRACIELLE T PADUA', '2026-08-16', 1, 0),
  (17, 'TANIA FERREIRA ANDRADE', '2026-08-16', 2, 0),
  (25, 'WANDER CRUVINEL FERREIRA', '2026-08-16', 2, 0),
  (24, 'WILSON JR', '2026-08-16', 2, 0),
  (19, 'ERICA VELOSO LIMA', '2026-08-16', 2, 0),
  (23, 'MARINA JACINTO DA COSTA', '2026-08-16', 2, 0),
  (48, 'CORACI COSTA', '2026-08-16', 2, 0),
  (22, 'RITA VIDICA', '2026-08-16', 2, 0),
  (18, 'TIAGO TREICHEL', '2026-08-16', 2, 0),
  (21, 'PATRICIA KOMPIER', '2026-08-16', 2, 0),
  (26, 'ERLY DE FÁTIMA TELES ARANTES', '2026-08-16', 2, 0),
  (51, 'BRUNA PESSONI e JORDAN', '2026-08-16', 2, 0),
  (68, 'LUCIENE ALVES e MARCIA MATIAS', '2026-08-16', 2, 0),
  (27, 'ADILSON PESSONI', '2026-08-16', 2, 0),
  (28, 'ELBA FONSECA CAMPOS', '2026-08-16', 3, 0),
  (58, 'WALESKA FONSECA C. DE OLIVEIRA', '2026-08-16', 3, 0),
  (34, 'JOSÉ FLAVIO NETO', '2026-08-16', 3, 0),
  (29, 'APARECIDA GIFONE', '2026-08-16', 3, 0),
  (33, 'ELZA CHIOGNA', '2026-08-16', 3, 0),
  (31, 'FABIANE LEÃO GUERRA E FILIPE GUERRA / LUCIVAL MARTINS DO VALE', '2026-08-16', 3, 0),
  (30, 'EDUARDO MIRANDA BORGES', '2026-08-16', 3, 0),
  (53, 'ALESSANDRO CHIOGNA', '2026-08-16', 3, 0),
  (50, 'TAKESHI', '2026-08-16', 3, 0),
  (64, 'MARCOS GODOY', '2026-08-16', 3, 0),
  (55, 'JOSÉ DE ALMEIDA/APARECIDA N. ALMEIDA', '2026-08-16', 4, 0),
  (42, 'CECILIA C MARTINS E JOSE HUMBERTO', '2026-08-16', 4, 0),
  (37, 'MARCIA A. H. YOKOSAMA', '2026-08-16', 4, 0),
  (38, 'WALDERE SOUZA JUNIOR e NADYNE FURQUIM', '2026-08-16', 4, 0),
  (69, 'IRACI MARIA ROQUETE MACEDO', '2026-08-16', 4, 0),
  (39, 'LINDOYSA MESQUITA  GONÇALVES', '2026-08-16', 4, 0),
  (45, 'SELMA ZEFERINO', '2026-08-16', 4, 0),
  (43, 'MARCOS ANTONIO MOREIRA', '2026-08-16', 4, 0),
  (3, 'WELIA', '2026-06-14', 1, 1),
  (40, 'LINDALVA e OLICIO JUNIOR', '2026-06-14', 1, 1),
  (46, 'CASSIO BRUNO E MARAIZA', '2026-06-14', 1, 1),
  (4, 'ARCILENE FREITAS (MAMEDIO E FREITAS)', '2026-06-14', 1, 2),
  (49, 'ELLEN KAMICHARA A. Q. FILHA OSVELAR, SHELIDA', '2026-06-14', 1, 0),
  (56, 'LUIZ EGIDIO', '2026-06-14', 1, 1),
  (7, 'WELLINGTON DIAS BORGES JR', '2026-06-14', 1, 1),
  (72, 'CRYSTIANE CRUVINEL DE OLIVEIRA FREITAS', '2026-06-14', 1, 1),
  (61, 'ROSEMEYRE E ADRIANO', '2026-06-14', 1, 1),
  (10, 'MARIA HELENA E EMIVALDO', '2026-06-14', 1, 2),
  (11, 'NEIDE INACIO GALVÃO', '2026-06-14', 1, 1),
  (57, 'CECILIA  SOUSA', '2026-06-14', 1, 1),
  (16, 'CLAUDINA CARDOSO FERREIRA', '2026-06-14', 1, 2),
  (71, 'JULIANA OLIVEIRA RAMALHO NUNES', '2026-06-14', 1, 1),
  (20, 'HUDSON DOURADO RELIGIOSO', '2026-06-14', 1, 1),
  (41, 'DIEGO NOGUEIRA LACATIVA', '2026-06-14', 1, 1),
  (60, 'PAULO CESAR (TODY) E MARCIA  PIRES BARBOSA COSTA', '2026-06-14', 1, 1),
  (2, 'EMIVALDO JUNIOR E DALILA', '2026-06-14', 1, 1),
  (63, 'YASSUI', '2026-06-14', 1, 2),
  (66, 'CLEIDE MESSIAS', '2026-06-14', 1, 1),
  (67, 'ROSENILDE E MARCELO', '2026-06-14', 1, 3),
  (70, 'GRACIELLE T PADUA', '2026-06-14', 1, 1),
  (17, 'TANIA FERREIRA ANDRADE', '2026-06-14', 2, 1),
  (25, 'WANDER CRUVINEL FERREIRA', '2026-06-14', 2, 1),
  (24, 'WILSON JR', '2026-06-14', 2, 1),
  (19, 'ERICA VELOSO LIMA', '2026-06-14', 2, 1),
  (23, 'MARINA JACINTO DA COSTA', '2026-06-14', 2, 1),
  (48, 'CORACI COSTA', '2026-06-14', 2, 1),
  (22, 'RITA VIDICA', '2026-06-14', 2, 1),
  (18, 'TIAGO TREICHEL', '2026-06-14', 2, 1),
  (21, 'PATRICIA KOMPIER', '2026-06-14', 2, 1),
  (26, 'ERLY DE FÁTIMA TELES ARANTES', '2026-06-14', 2, 1),
  (51, 'BRUNA PESSONI e JORDAN', '2026-06-14', 2, 1),
  (68, 'LUCIENE ALVES e MARCIA MATIAS', '2026-06-14', 2, 1),
  (27, 'ADILSON PESSONI', '2026-06-14', 2, 1),
  (28, 'ELBA FONSECA CAMPOS', '2026-06-14', 3, 2),
  (58, 'WALESKA FONSECA C. DE OLIVEIRA', '2026-06-14', 3, 1),
  (34, 'JOSÉ FLAVIO NETO', '2026-06-14', 3, 1),
  (29, 'APARECIDA GIFONE', '2026-06-14', 3, 2),
  (33, 'ELZA CHIOGNA', '2026-06-14', 3, 1),
  (31, 'FABIANE LEÃO GUERRA E FILIPE GUERRA / LUCIVAL MARTINS DO VALE', '2026-06-14', 3, 1),
  (30, 'EDUARDO MIRANDA BORGES', '2026-06-14', 3, 1),
  (53, 'ALESSANDRO CHIOGNA', '2026-06-14', 3, 1),
  (50, 'TAKESHI', '2026-06-14', 3, 1),
  (64, 'MARCOS GODOY', '2026-06-14', 3, 2),
  (55, 'JOSÉ DE ALMEIDA/APARECIDA N. ALMEIDA', '2026-06-14', 4, 1),
  (42, 'CECILIA C MARTINS E JOSE HUMBERTO', '2026-06-14', 4, 1),
  (37, 'MARCIA A. H. YOKOSAMA', '2026-06-14', 4, 1),
  (38, 'WALDERE SOUZA JUNIOR e NADYNE FURQUIM', '2026-06-14', 4, 1),
  (69, 'IRACI MARIA ROQUETE MACEDO', '2026-06-14', 4, 0),
  (39, 'LINDOYSA MESQUITA  GONÇALVES', '2026-06-14', 4, 1),
  (45, 'SELMA ZEFERINO', '2026-06-14', 4, 2),
  (43, 'MARCOS ANTONIO MOREIRA', '2026-06-14', 4, 1),
  (3, 'WELIA', '2026-05-17', 1, 1),
  (40, 'LINDALVA e OLICIO JUNIOR', '2026-05-17', 1, 1),
  (46, 'CASSIO BRUNO E MARAIZA', '2026-05-17', 1, 1),
  (4, 'ARCILENE FREITAS (MAMEDIO E FREITAS)', '2026-05-17', 1, 2),
  (49, 'ELLEN KAMICHARA A. Q. FILHA OSVELAR, SHELIDA', '2026-05-17', 1, 0),
  (56, 'LUIZ EGIDIO', '2026-05-17', 1, 1),
  (7, 'WELLINGTON DIAS BORGES JR', '2026-05-17', 1, 1),
  (72, 'CRYSTIANE CRUVINEL DE OLIVEIRA FREITAS', '2026-05-17', 1, 1),
  (61, 'ROSEMEYRE E ADRIANO', '2026-05-17', 1, 1),
  (10, 'MARIA HELENA E EMIVALDO', '2026-05-17', 1, 2),
  (11, 'NEIDE INACIO GALVÃO', '2026-05-17', 1, 1),
  (57, 'CECILIA  SOUSA', '2026-05-17', 1, 1),
  (16, 'CLAUDINA CARDOSO FERREIRA', '2026-05-17', 1, 2),
  (71, 'JULIANA OLIVEIRA RAMALHO NUNES', '2026-05-17', 1, 1),
  (20, 'HUDSON DOURADO RELIGIOSO', '2026-05-17', 1, 1),
  (41, 'DIEGO NOGUEIRA LACATIVA', '2026-05-17', 1, 1),
  (60, 'PAULO CESAR (TODY) E MARCIA  PIRES BARBOSA COSTA', '2026-05-17', 1, 1),
  (2, 'EMIVALDO JUNIOR E DALILA', '2026-05-17', 1, 2),
  (63, 'YASSUI', '2026-05-17', 1, 2),
  (66, 'CLEIDE MESSIAS', '2026-05-17', 1, 1),
  (67, 'ROSENILDE E MARCELO', '2026-05-17', 1, 2),
  (70, 'GRACIELLE T PADUA', '2026-05-17', 1, 1),
  (17, 'TANIA FERREIRA ANDRADE', '2026-05-17', 2, 1),
  (25, 'WANDER CRUVINEL FERREIRA', '2026-05-17', 2, 1),
  (24, 'WILSON JR', '2026-05-17', 2, 1),
  (19, 'ERICA VELOSO LIMA', '2026-05-17', 2, 1),
  (23, 'MARINA JACINTO DA COSTA', '2026-05-17', 2, 1),
  (48, 'CORACI COSTA', '2026-05-17', 2, 1),
  (22, 'RITA VIDICA', '2026-05-17', 2, 1),
  (18, 'TIAGO TREICHEL', '2026-05-17', 2, 1),
  (21, 'PATRICIA KOMPIER', '2026-05-17', 2, 1),
  (26, 'ERLY DE FÁTIMA TELES ARANTES', '2026-05-17', 2, 1),
  (51, 'BRUNA PESSONI e JORDAN', '2026-05-17', 2, 1),
  (68, 'LUCIENE ALVES e MARCIA MATIAS', '2026-05-17', 2, 1),
  (27, 'ADILSON PESSONI', '2026-05-17', 2, 1),
  (28, 'ELBA FONSECA CAMPOS', '2026-05-17', 3, 2),
  (58, 'WALESKA FONSECA C. DE OLIVEIRA', '2026-05-17', 3, 1),
  (34, 'JOSÉ FLAVIO NETO', '2026-05-17', 3, 1),
  (29, 'APARECIDA GIFONE', '2026-05-17', 3, 2),
  (33, 'ELZA CHIOGNA', '2026-05-17', 3, 2),
  (31, 'FABIANE LEÃO GUERRA E FILIPE GUERRA / LUCIVAL MARTINS DO VALE', '2026-05-17', 3, 1),
  (30, 'EDUARDO MIRANDA BORGES', '2026-05-17', 3, 1),
  (53, 'ALESSANDRO CHIOGNA', '2026-05-17', 3, 1),
  (50, 'TAKESHI', '2026-05-17', 3, 1),
  (64, 'MARCOS GODOY', '2026-05-17', 3, 2),
  (55, 'JOSÉ DE ALMEIDA/APARECIDA N. ALMEIDA', '2026-05-17', 4, 1),
  (42, 'CECILIA C MARTINS E JOSE HUMBERTO', '2026-05-17', 4, 1),
  (37, 'MARCIA A. H. YOKOSAMA', '2026-05-17', 4, 1),
  (38, 'WALDERE SOUZA JUNIOR e NADYNE FURQUIM', '2026-05-17', 4, 1),
  (69, 'IRACI MARIA ROQUETE MACEDO', '2026-05-17', 4, 1),
  (39, 'LINDOYSA MESQUITA  GONÇALVES', '2026-05-17', 4, 0),
  (45, 'SELMA ZEFERINO', '2026-05-17', 4, 2),
  (43, 'MARCOS ANTONIO MOREIRA', '2026-05-17', 4, 1),
  (3, 'WELIA', '2026-04-12', 1, 1),
  (40, 'LINDALVA e OLICIO JUNIOR', '2026-04-12', 1, 1),
  (46, 'CASSIO BRUNO E MARAIZA', '2026-04-12', 1, 1),
  (4, 'ARCILENE FREITAS (MAMEDIO E FREITAS)', '2026-04-12', 1, 2),
  (49, 'ELLEN KAMICHARA A. Q. FILHA OSVELAR, SHELIDA', '2026-04-12', 1, 0),
  (56, 'LUIZ EGIDIO', '2026-04-12', 1, 1),
  (7, 'WELLINGTON DIAS BORGES JR', '2026-04-12', 1, 1),
  (72, 'CRYSTIANE CRUVINEL DE OLIVEIRA FREITAS', '2026-04-12', 1, 1),
  (61, 'ROSEMEYRE E ADRIANO', '2026-04-12', 1, 1),
  (10, 'MARIA HELENA E EMIVALDO', '2026-04-12', 1, 2),
  (11, 'NEIDE INACIO GALVÃO', '2026-04-12', 1, 1),
  (57, 'CECILIA  SOUSA', '2026-04-12', 1, 1),
  (62, 'GIOVANNA MARTINS E MARIA LUCIA', '2026-04-12', 1, 2),
  (16, 'CLAUDINA CARDOSO FERREIRA', '2026-04-12', 1, 2),
  (71, 'JULIANA OLIVEIRA RAMALHO NUNES', '2026-04-12', 1, 1),
  (20, 'HUDSON DOURADO RELIGIOSO', '2026-04-12', 1, 1),
  (41, 'DIEGO NOGUEIRA LACATIVA', '2026-04-12', 1, 1),
  (60, 'PAULO CESAR (TODY) E MARCIA  PIRES BARBOSA COSTA', '2026-04-12', 1, 1),
  (2, 'EMIVALDO JUNIOR E DALILA', '2026-04-12', 1, 3),
  (63, 'YASSUI', '2026-04-12', 1, 2),
  (66, 'CLEIDE MESSIAS', '2026-04-12', 1, 1),
  (67, 'ROSENILDE E MARCELO', '2026-04-12', 1, 3),
  (70, 'GRACIELLE T PADUA', '2026-04-12', 1, 1),
  (17, 'TANIA FERREIRA ANDRADE', '2026-04-12', 2, 1),
  (25, 'WANDER CRUVINEL FERREIRA', '2026-04-12', 2, 1),
  (24, 'WILSON JR', '2026-04-12', 2, 1),
  (19, 'ERICA VELOSO LIMA', '2026-04-12', 2, 1),
  (23, 'MARINA JACINTO DA COSTA', '2026-04-12', 2, 1),
  (48, 'CORACI COSTA', '2026-04-12', 2, 1),
  (22, 'RITA VIDICA', '2026-04-12', 2, 1),
  (18, 'TIAGO TREICHEL', '2026-04-12', 2, 1),
  (21, 'PATRICIA KOMPIER', '2026-04-12', 2, 1),
  (26, 'ERLY DE FÁTIMA TELES ARANTES', '2026-04-12', 2, 1),
  (51, 'BRUNA PESSONI e JORDAN', '2026-04-12', 2, 1),
  (68, 'LUCIENE ALVES e MARCIA MATIAS', '2026-04-12', 2, 1),
  (27, 'ADILSON PESSONI', '2026-04-12', 2, 1),
  (28, 'ELBA FONSECA CAMPOS', '2026-04-12', 3, 2),
  (58, 'WALESKA FONSECA C. DE OLIVEIRA', '2026-04-12', 3, 1),
  (34, 'JOSÉ FLAVIO NETO', '2026-04-12', 3, 0),
  (29, 'APARECIDA GIFONE', '2026-04-12', 3, 2),
  (33, 'ELZA CHIOGNA', '2026-04-12', 3, 2),
  (31, 'FABIANE LEÃO GUERRA E FILIPE GUERRA / LUCIVAL MARTINS DO VALE', '2026-04-12', 3, 1),
  (30, 'EDUARDO MIRANDA BORGES', '2026-04-12', 3, 1),
  (53, 'ALESSANDRO CHIOGNA', '2026-04-12', 3, 1),
  (50, 'TAKESHI', '2026-04-12', 3, 1),
  (64, 'MARCOS GODOY', '2026-04-12', 3, 2),
  (55, 'JOSÉ DE ALMEIDA/APARECIDA N. ALMEIDA', '2026-04-12', 4, 1),
  (42, 'CECILIA C MARTINS E JOSE HUMBERTO', '2026-04-12', 4, 1),
  (37, 'MARCIA A. H. YOKOSAMA', '2026-04-12', 4, 1),
  (38, 'WALDERE SOUZA JUNIOR e NADYNE FURQUIM', '2026-04-12', 4, 1),
  (69, 'IRACI MARIA ROQUETE MACEDO', '2026-04-12', 4, 1),
  (39, 'LINDOYSA MESQUITA  GONÇALVES', '2026-04-12', 4, 1),
  (45, 'SELMA ZEFERINO', '2026-04-12', 4, 2),
  (43, 'MARCOS ANTONIO MOREIRA', '2026-04-12', 4, 1),
  (3, 'WELIA', '2026-03-08', 1, 1),
  (40, 'LINDALVA e OLICIO JUNIOR', '2026-03-08', 1, 1),
  (46, 'CASSIO BRUNO E MARAIZA', '2026-03-08', 1, 1),
  (4, 'ARCILENE FREITAS (MAMEDIO E FREITAS)', '2026-03-08', 1, 2),
  (49, 'ELLEN KAMICHARA A. Q. FILHA OSVELAR, SHELIDA', '2026-03-08', 1, 0),
  (56, 'LUIZ EGIDIO', '2026-03-08', 1, 1),
  (7, 'WELLINGTON DIAS BORGES JR', '2026-03-08', 1, 1),
  (61, 'ROSEMEYRE E ADRIANO', '2026-03-08', 1, 1),
  (10, 'MARIA HELENA E EMIVALDO', '2026-03-08', 1, 2),
  (11, 'NEIDE INACIO GALVÃO', '2026-03-08', 1, 1),
  (57, 'CECILIA  SOUSA', '2026-03-08', 1, 1),
  (62, 'GIOVANNA MARTINS E MARIA LUCIA', '2026-03-08', 1, 2),
  (16, 'CLAUDINA CARDOSO FERREIRA', '2026-03-08', 1, 2),
  (20, 'HUDSON DOURADO RELIGIOSO', '2026-03-08', 1, 1),
  (41, 'DIEGO NOGUEIRA LACATIVA', '2026-03-08', 1, 0),
  (60, 'PAULO CESAR (TODY) E MARCIA  PIRES BARBOSA COSTA', '2026-03-08', 1, 0),
  (2, 'EMIVALDO JUNIOR E DALILA', '2026-03-08', 1, 2),
  (63, 'YASSUI', '2026-03-08', 1, 2),
  (66, 'CLEIDE MESSIAS', '2026-03-08', 1, 1),
  (67, 'ROSENILDE E MARCELO', '2026-03-08', 1, 3),
  (71, 'JULIANA OLIVEIRA RAMALHO NUNES', '2026-03-08', 1, 1),
  (70, 'GRACIELLE T PADUA', '2026-03-08', 1, 1),
  (17, 'TANIA FERREIRA ANDRADE', '2026-03-08', 2, 1),
  (25, 'WANDER CRUVINEL FERREIRA', '2026-03-08', 2, 1),
  (24, 'WILSON JR', '2026-03-08', 2, 1),
  (19, 'ERICA VELOSO LIMA', '2026-03-08', 2, 1),
  (23, 'MARINA JACINTO DA COSTA', '2026-03-08', 2, 1),
  (48, 'CORACI COSTA', '2026-03-08', 2, 1),
  (22, 'RITA VIDICA', '2026-03-08', 2, 1),
  (18, 'TIAGO TREICHEL', '2026-03-08', 2, 1),
  (21, 'PATRICIA KOMPIER', '2026-03-08', 2, 1),
  (26, 'ERLY DE FÁTIMA TELES ARANTES', '2026-03-08', 2, 1),
  (51, 'BRUNA PESSONI e JORDAN', '2026-03-08', 2, 1),
  (68, 'LUCIENE ALVES e MARCIA MATIAS', '2026-03-08', 2, 1),
  (27, 'ADILSON PESSONI', '2026-03-08', 2, 1),
  (28, 'ELBA FONSECA CAMPOS', '2026-03-08', 3, 2),
  (58, 'WALESKA FONSECA C. DE OLIVEIRA', '2026-03-08', 3, 1),
  (34, 'JOSÉ FLAVIO NETO', '2026-03-08', 3, 1),
  (29, 'APARECIDA GIFONE', '2026-03-08', 3, 2),
  (33, 'ELZA CHIOGNA', '2026-03-08', 3, 2),
  (31, 'FABIANE LEÃO GUERRA E FILIPE GUERRA / LUCIVAL MARTINS DO VALE', '2026-03-08', 3, 0),
  (30, 'EDUARDO MIRANDA BORGES', '2026-03-08', 3, 1),
  (53, 'ALESSANDRO CHIOGNA', '2026-03-08', 3, 1),
  (50, 'TAKESHI', '2026-03-08', 3, 1),
  (64, 'MARCOS GODOY', '2026-03-08', 3, 2),
  (55, 'JOSÉ DE ALMEIDA/APARECIDA N. ALMEIDA', '2026-03-08', 4, 1),
  (42, 'CECILIA C MARTINS E JOSE HUMBERTO', '2026-03-08', 4, 1),
  (37, 'MARCIA A. H. YOKOSAMA', '2026-03-08', 4, 1),
  (38, 'WALDERE SOUZA JUNIOR e NADYNE FURQUIM', '2026-03-08', 4, 1),
  (69, 'IRACI MARIA ROQUETE MACEDO', '2026-03-08', 4, 1),
  (39, 'LINDOYSA MESQUITA  GONÇALVES', '2026-03-08', 4, 1),
  (45, 'SELMA ZEFERINO', '2026-03-08', 4, 2),
  (3, 'WELIA', '2026-02-08', 1, 1),
  (40, 'LINDALVA e OLICIO JUNIOR', '2026-02-08', 1, 1),
  (46, 'CASSIO BRUNO E MARAIZA', '2026-02-08', 1, 1),
  (4, 'ARCILENE FREITAS (MAMEDIO E FREITAS)', '2026-02-08', 1, 2),
  (49, 'ELLEN KAMICHARA A. Q. FILHA OSVELAR, SHELIDA', '2026-02-08', 1, 0),
  (56, 'LUIZ EGIDIO', '2026-02-08', 1, 1),
  (7, 'WELLINGTON DIAS BORGES JR', '2026-02-08', 1, 1),
  (61, 'ROSEMEYRE E ADRIANO', '2026-02-08', 1, 1),
  (10, 'MARIA HELENA E EMIVALDO', '2026-02-08', 1, 2),
  (11, 'NEIDE INACIO GALVÃO', '2026-02-08', 1, 1),
  (57, 'CECILIA  SOUSA', '2026-02-08', 1, 1),
  (62, 'GIOVANNA MARTINS E MARIA LUCIA', '2026-02-08', 1, 2),
  (16, 'CLAUDINA CARDOSO FERREIRA', '2026-02-08', 1, 2),
  (20, 'HUDSON DOURADO RELIGIOSO', '2026-02-08', 1, 1),
  (41, 'DIEGO NOGUEIRA LACATIVA', '2026-02-08', 1, 1),
  (60, 'PAULO CESAR (TODY) E MARCIA  PIRES BARBOSA COSTA', '2026-02-08', 1, 0),
  (2, 'EMIVALDO JUNIOR E DALILA', '2026-02-08', 1, 2),
  (63, 'YASSUI', '2026-02-08', 1, 2),
  (65, 'MONIQUE GUERRA', '2026-02-08', 1, 0),
  (66, 'CLEIDE MESSIAS', '2026-02-08', 1, 1),
  (67, 'ROSENILDE E MARCELO', '2026-02-08', 1, 2),
  (70, 'GRACIELLE T PADUA', '2026-02-08', 1, 1),
  (17, 'TANIA FERREIRA ANDRADE', '2026-02-08', 2, 1),
  (25, 'WANDER CRUVINEL FERREIRA', '2026-02-08', 2, 1),
  (24, 'WILSON JR', '2026-02-08', 2, 1),
  (19, 'ERICA VELOSO LIMA', '2026-02-08', 2, 1),
  (23, 'MARINA JACINTO DA COSTA', '2026-02-08', 2, 1),
  (48, 'CORACI COSTA', '2026-02-08', 2, 1),
  (22, 'RITA VIDICA', '2026-02-08', 2, 1),
  (18, 'TIAGO TREICHEL', '2026-02-08', 2, 1),
  (21, 'PATRICIA KOMPIER', '2026-02-08', 2, 1),
  (26, 'ERLY DE FÁTIMA TELES ARANTES', '2026-02-08', 2, 1),
  (51, 'BRUNA PESSONI e JORDAN', '2026-02-08', 2, 1),
  (68, 'LUCIENE ALVES e MARCIA MATIAS', '2026-02-08', 2, 1),
  (27, 'ADILSON PESSONI', '2026-02-08', 2, 1),
  (28, 'ELBA FONSECA CAMPOS', '2026-02-08', 3, 2),
  (58, 'WALESKA FONSECA C. DE OLIVEIRA', '2026-02-08', 3, 1),
  (34, 'JOSÉ FLAVIO NETO', '2026-02-08', 3, 1),
  (29, 'APARECIDA GIFONE', '2026-02-08', 3, 2),
  (33, 'ELZA CHIOGNA', '2026-02-08', 3, 2),
  (31, 'FABIANE LEÃO GUERRA E FILIPE GUERRA / LUCIVAL MARTINS DO VALE', '2026-02-08', 3, 1),
  (30, 'EDUARDO MIRANDA BORGES', '2026-02-08', 3, 1),
  (53, 'ALESSANDRO CHIOGNA', '2026-02-08', 3, 1),
  (50, 'TAKESHI', '2026-02-08', 3, 1),
  (64, 'MARCOS GODOY', '2026-02-08', 3, 2),
  (55, 'JOSÉ DE ALMEIDA/APARECIDA N. ALMEIDA', '2026-02-08', 4, 1),
  (42, 'CECILIA C MARTINS E JOSE HUMBERTO', '2026-02-08', 4, 1),
  (37, 'MARCIA A. H. YOKOSAMA', '2026-02-08', 4, 1),
  (59, 'GRASIELLE GARCIA DE MORAES', '2026-02-08', 4, 0),
  (38, 'WALDERE SOUZA JUNIOR e NADYNE FURQUIM', '2026-02-08', 4, 1),
  (69, 'IRACI MARIA ROQUETE MACEDO', '2026-02-08', 4, 1),
  (39, 'LINDOYSA MESQUITA  GONÇALVES', '2026-02-08', 4, 1),
  (45, 'SELMA ZEFERINO', '2026-02-08', 4, 2),
  (43, 'MARCOS ANTONIO MOREIRA', '2026-02-08', 4, 1);

do $$
declare
  v_empresa_count integer;
begin
  select count(*) into v_empresa_count from tmp_empresa_import_2026;
  if v_empresa_count <> 1 then
    raise exception 'Esperada exatamente 1 empresa Pizza Fraterna ativa; encontradas: %', v_empresa_count;
  end if;

  if exists (
    select 1
    from tmp_entregas_planilha_2026 t
    left join pizzafraterna.pessoas p
      on p.empresa_uid = (select uid from tmp_empresa_import_2026)
     and p.controle = t.controle
     and p.tipo = 'Cliente'
     and p.excluido = 'N'
    where p.uid is null
  ) then
    raise exception 'Existem entregas com cliente não encontrado pelo campo controle.';
  end if;

  if exists (
    select 1
    from tmp_entregas_planilha_2026 t
    left join pizzafraterna.calendario_pizzas c
      on c.empresa_uid = (select uid from tmp_empresa_import_2026)
     and c.data_pizza = t.data_entrega
     and c.sem_pizza = false
     and c.excluido = 'N'
    where c.uid is null
  ) then
    raise exception 'Existem entregas sem data correspondente no calendário de pizzas.';
  end if;

  if exists (
    select 1
    from tmp_entregas_planilha_2026 t
    left join pizzafraterna.rotas r
      on r.empresa_uid = (select uid from tmp_empresa_import_2026)
     and r.excluido = 'N'
     and nullif(regexp_replace(r.nome, '[^0-9]', '', 'g'), '')::integer = t.rota_numero
    where r.uid is null
  ) then
    raise exception 'Existe entrega com rota não encontrada pelo número informado na planilha.';
  end if;

  if exists (
    select 1
    from pizzafraterna.calendario_pizzas c
    left join pizzafraterna.precos_vigentes pv
      on pv.empresa_uid = c.empresa_uid
     and pv.uid = c.preco_vigente_uid
     and pv.ativo = 'S'
     and pv.excluido = 'N'
    where c.empresa_uid = (select uid from tmp_empresa_import_2026)
      and c.data_pizza in (select distinct data_entrega from tmp_entregas_planilha_2026)
      and c.sem_pizza = false
      and c.excluido = 'N'
      and pv.uid is null
  ) then
    raise exception 'Existe data de entrega sem preço vigente ativo no calendário.';
  end if;

  if exists (
    select 1
    from tmp_entregas_planilha_2026 t
    join pizzafraterna.pessoas p
      on p.empresa_uid = (select uid from tmp_empresa_import_2026)
     and p.controle = t.controle
     and p.tipo = 'Cliente'
     and p.excluido = 'N'
    join pizzafraterna.entregas e
      on e.empresa_uid = (select uid from tmp_empresa_import_2026)
     and e.cliente_uid = p.uid
     and e.data_entrega = t.data_entrega
     and e.excluido = 'N'
    limit 1
  ) then
    raise exception 'Já existem entregas para pelo menos um cliente/data. Importação cancelada para evitar duplicidade.';
  end if;

end $$;

create temporary table tmp_entregas_importadas_2026 (
  entrega_uid uuid primary key,
  cliente_uid uuid not null,
  data_entrega date not null,
  quantidade_entregue integer not null
) on commit drop;

with origem as (
  select
    t.controle,
    t.data_entrega,
    t.quantidade_entregue,
    p.uid as cliente_uid,
    r.uid as rota_uid,
    c.uid as calendario_uid,
    greatest(coalesce(sum(cp.quantidade), 0), t.quantidade_entregue) as quantidade_solicitada
  from tmp_entregas_planilha_2026 t
  join pizzafraterna.pessoas p
    on p.empresa_uid = (select uid from tmp_empresa_import_2026)
   and p.controle = t.controle
   and p.tipo = 'Cliente'
   and p.excluido = 'N'
  left join pizzafraterna.rotas r
    on r.empresa_uid = (select uid from tmp_empresa_import_2026)
   and r.excluido = 'N'
   and nullif(regexp_replace(r.nome, '[^0-9]', '', 'g'), '')::integer = t.rota_numero
  join pizzafraterna.calendario_pizzas c
    on c.empresa_uid = (select uid from tmp_empresa_import_2026)
   and c.data_pizza = t.data_entrega
   and c.sem_pizza = false
   and c.excluido = 'N'
  left join pizzafraterna.cliente_preferencias_pizza cp
    on cp.empresa_uid = p.empresa_uid
   and cp.cliente_uid = p.uid
   and cp.ativo = 'S'
   and cp.excluido = 'N'
  group by t.controle, t.data_entrega, t.quantidade_entregue, p.uid, r.uid, c.uid
),
inseridas as (
  insert into pizzafraterna.entregas (
    empresa_uid,
    cliente_uid,
    rota_uid,
    calendario_uid,
    data_entrega,
    quantidade_solicitada,
    quantidade_entregue,
    status,
    ativo,
    excluido,
    observacoes
  )
  select
    (select uid from tmp_empresa_import_2026),
    cliente_uid,
    rota_uid,
    calendario_uid,
    data_entrega,
    quantidade_solicitada,
    quantidade_entregue,
    case
      when quantidade_solicitada > 0
       and quantidade_entregue = quantidade_solicitada then 'Entregue'
      else 'Não entregue'
    end,
    'S',
    'N',
    null
  from origem
  returning uid, cliente_uid, data_entrega, quantidade_entregue
)
insert into tmp_entregas_importadas_2026
  (entrega_uid, cliente_uid, data_entrega, quantidade_entregue)
select uid, cliente_uid, data_entrega, quantidade_entregue
from inseridas;

insert into pizzafraterna.entrega_itens (
  empresa_uid,
  entrega_uid,
  sabor_uid,
  quantidade_solicitada,
  quantidade_entregue,
  preco_unitario,
  ativo,
  excluido
)
with base as (
  select
    ei.entrega_uid,
    ei.quantidade_entregue as total_entregue,
    cp.codigo as preferencia_codigo,
    cp.sabor_uid,
    cp.quantidade as quantidade_padrao,
    sum(cp.quantidade) over (partition by ei.entrega_uid) as total_padrao,
    row_number() over (partition by ei.entrega_uid order by cp.codigo) as ordem,
    pv.valor
  from tmp_entregas_importadas_2026 ei
  join pizzafraterna.cliente_preferencias_pizza cp
    on cp.empresa_uid = (select uid from tmp_empresa_import_2026)
   and cp.cliente_uid = ei.cliente_uid
   and cp.ativo = 'S'
   and cp.excluido = 'N'
  join pizzafraterna.entregas e
    on e.uid = ei.entrega_uid
  join pizzafraterna.calendario_pizzas c
    on c.uid = e.calendario_uid
  join pizzafraterna.precos_vigentes pv
    on pv.uid = c.preco_vigente_uid
), ajustada as (
  select
    *,
    quantidade_padrao
      + case when ordem = 1 then greatest(0, total_entregue - total_padrao) else 0 end
      as quantidade_solicitada_item
  from base
), alocada as (
  select
    *,
    coalesce(
      sum(quantidade_solicitada_item) over (
        partition by entrega_uid
        order by preferencia_codigo
        rows between unbounded preceding and 1 preceding
      ),
      0
    ) as quantidade_anterior
  from ajustada
)
select
  (select uid from tmp_empresa_import_2026),
  entrega_uid,
  sabor_uid,
  quantidade_solicitada_item,
  greatest(0, least(quantidade_solicitada_item, total_entregue - quantidade_anterior)),
  valor,
  'S',
  'N'
from alocada;

do $$
declare
  v_entregas integer;
  v_itens integer;
begin
  select count(*) into v_entregas from tmp_entregas_importadas_2026;
  select count(*) into v_itens
  from pizzafraterna.entrega_itens i
  join tmp_entregas_importadas_2026 e on e.entrega_uid = i.entrega_uid;
  raise notice 'Importação concluída: % entregas e % itens de entrega.', v_entregas, v_itens;
end $$;

commit;
