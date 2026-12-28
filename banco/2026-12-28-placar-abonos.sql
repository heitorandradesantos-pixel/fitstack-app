-- Placar: gerente também grava os abonos (WhatsApp bloqueado de um turno em diante)
create or replace function public.placar_pode(a uuid, c text, d text, atual jsonb) returns boolean
language sql stable security definer set search_path = public as $$
  select case c
    when 'registros' then public.pode(a,'placar_gestao')
      or (public.pode(a,'placar') and coalesce((atual->>'enviado')::boolean,false) = false
                                  and coalesce((atual->>'conferido')::boolean,false) = false)
    when 'conf'   then public.pode(a,'placar_gestao')
    when 'config' then public.meu_papel(a) = 'admin' or (d in ('metas','abonos') and public.pode(a,'placar_gestao'))
    else public.meu_papel(a) = 'admin' end
$$;
