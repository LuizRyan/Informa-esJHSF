begin;
alter table cadastro_privado.registros add column if not exists linha_atendimento text;
create or replace function public.salvar_cadastro(codigo text, dados jsonb, pedido uuid)
returns boolean language plpgsql security definer set search_path='' as $$
begin
 if codigo is null and dados is null and pedido is null then return true; end if;
 if not exists(select 1 from cadastro_privado.acesso a where a.hash=sha256(convert_to(codigo,'UTF8'))) then
 raise exception 'Ativação inválida';
 end if;
 if dados is null or jsonb_typeof(dados)<>'object' or octet_length(dados::text)>32000 or not exists(select 1 from jsonb_each_text(dados) where trim(value)<>'') then raise exception 'Dados inválidos'; end if;
 if (dados->>'aparelho') is distinct from 'Corporativo' then
  dados := dados - array['marca','modelo','imei_serial','esim','eid','chip']::text[];
 elsif (dados->>'esim') is distinct from 'Sim' then
  dados := dados - 'eid';
 end if;
 insert into cadastro_privado.registros(pedido,nome,linha_atendimento,telefone,email,empresa,departamento,cargo,gestor,email_gestor,centro_custo,linha_corporativa,aparelho,marca,modelo,imei_serial,esim,eid,chip)
 values ($3,dados->>'nome',dados->>'linha_atendimento',dados->>'telefone',dados->>'email',dados->>'empresa',dados->>'departamento',dados->>'cargo',dados->>'gestor',dados->>'email_gestor',dados->>'centro_custo',dados->>'linha_corporativa',dados->>'aparelho',dados->>'marca',dados->>'modelo',dados->>'imei_serial',dados->>'esim',dados->>'eid',dados->>'chip') on conflict do nothing;
 return true;
end;
$$;
revoke all on function public.salvar_cadastro(text,jsonb,uuid) from public, anon, authenticated;
grant execute on function public.salvar_cadastro(text,jsonb,uuid) to anon;

create or replace function public.salvar_cadastro_v5(codigo text, dados jsonb, pedido uuid)
returns boolean language sql security invoker set search_path='' as $$
 select public.salvar_cadastro($1,$2,$3);
$$;
revoke all on function public.salvar_cadastro_v5(text,jsonb,uuid) from public, anon, authenticated;
grant execute on function public.salvar_cadastro_v5(text,jsonb,uuid) to anon;
notify pgrst, 'reload schema';
commit;
