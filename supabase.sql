begin;
create schema if not exists cadastro_privado;
revoke all on schema cadastro_privado from public, anon, authenticated;
create table if not exists cadastro_privado.registros (
 pedido uuid primary key, criado_em timestamptz default now(),
 nome text,
 telefone text,
 email text,
 empresa text,
 departamento text,
 cargo text,
 gestor text,
 email_gestor text,
 centro_custo text,
 linha_corporativa text,
 aparelho text,
 marca text,
 modelo text,
 imei_serial text,
 esim text,
 eid text,
 chip text
);
create table if not exists cadastro_privado.acesso (id boolean primary key check(id), hash bytea not null);
revoke all on all tables in schema cadastro_privado from public, anon, authenticated;
alter table cadastro_privado.registros enable row level security;
alter table cadastro_privado.acesso enable row level security;
create or replace function public.salvar_cadastro(codigo text, dados jsonb, pedido uuid)
returns boolean language plpgsql security definer set search_path='' as $$
begin
 if codigo is null and dados is null and pedido is null then return true; end if;
 if not exists(select 1 from cadastro_privado.acesso a where a.hash=sha256(convert_to(codigo,'UTF8'))) then
 raise exception 'Ativação inválida';
 end if;
 if dados is null or jsonb_typeof(dados)<>'object' or octet_length(dados::text)>32000 or not exists(select 1 from jsonb_each_text(dados) where trim(value)<>'') then raise exception 'Dados inválidos'; end if;
 insert into cadastro_privado.registros(pedido,nome,telefone,email,empresa,departamento,cargo,gestor,email_gestor,centro_custo,linha_corporativa,aparelho,marca,modelo,imei_serial,esim,eid,chip)
 values ($3,dados->>'nome',dados->>'telefone',dados->>'email',dados->>'empresa',dados->>'departamento',dados->>'cargo',dados->>'gestor',dados->>'email_gestor',dados->>'centro_custo',dados->>'linha_corporativa',dados->>'aparelho',dados->>'marca',dados->>'modelo',dados->>'imei_serial',dados->>'esim',dados->>'eid',dados->>'chip') on conflict do nothing;
 return true;
end;
$$;
revoke all on function public.salvar_cadastro(text,jsonb,uuid) from public, anon, authenticated;
grant execute on function public.salvar_cadastro(text,jsonb,uuid) to anon;
notify pgrst, 'reload schema';
commit;
-- Executar novamente troca o código e desativa os anteriores.
with novo as materialized (select gen_random_uuid()::text as codigo),
gravado as (insert into cadastro_privado.acesso values(true,sha256(convert_to((select codigo from novo),'UTF8')))
 on conflict(id) do update set hash=excluded.hash returning id)
select codigo as codigo_de_ativacao from novo, gravado;
