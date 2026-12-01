-- Trava do Grok (pedido da Juliana em 01/12/2026: ela cancelou o Grok).
-- O Grok entrava pelo servidor MCP oficial do Supabase, com uma autorização OAuth
-- da conta Supabase (aparece nas consultas como "-- user: oauth:b61823ae-...").
-- Essa autorização só pode ser revogada pela Juliana no painel do Supabase; enquanto isso,
-- este gatilho recusa qualquer gravação feita por ela nas tabelas do Segundo Cérebro.
-- Claude, ChatGPT (cerebro-mcp), o app e o plugin do Obsidian não são afetados.
create or replace function public.bloquear_grok() returns trigger
language plpgsql as $$
begin
  if coalesce(current_query(), '') like '%user: oauth:b61823ae-0309-4d45-8928-bb6fd275611c%' then
    raise exception 'Acesso do Grok ao Segundo Cérebro foi revogado (01/12/2026).' using errcode = '42501';
  end if;
  return coalesce(new, old);
end $$;

do $$
declare t text;
begin
  foreach t in array array['pedidos_vault', 'memorias', 'notas', 'confirmacoes_vault', 'recusas_mcp'] loop
    execute format('drop trigger if exists trava_grok on public.%I', t);
    execute format('create trigger trava_grok before insert or update or delete on public.%I for each row execute function public.bloquear_grok()', t);
  end loop;
end $$;
