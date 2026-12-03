-- Financeiro (receita/contas do EVO) passa a atualizar todo dia às 04:00–04:58 (Brasília), não só segunda
select cron.unschedule(jobid) from cron.job where jobname in ('evo-fin-semanal','evo-fin-diario','evo-leads-hora');
select cron.schedule('evo-fin-diario', '0-58/2 7 * * *', $$
  select net.http_post(
    url := 'https://bmbcdqcjeignydehwmhg.supabase.co/functions/v1/evo-sync',
    headers := jsonb_build_object('Content-Type','application/json','x-cron',(select valor from public.sistema_segredos where nome='cron')),
    body := '{"modo":"fin"}'::jsonb, timeout_milliseconds := 150000);
$$);
-- Leads de hora em hora, das 9h às 21h (horário de Brasília = 12h a 00h UTC)
select cron.schedule('evo-leads-hora', '7 0,12-23 * * *', $$
  select net.http_post(
    url := 'https://bmbcdqcjeignydehwmhg.supabase.co/functions/v1/evo-sync',
    headers := jsonb_build_object('Content-Type','application/json','x-cron',(select valor from public.sistema_segredos where nome='cron')),
    body := '{"modo":"leads"}'::jsonb, timeout_milliseconds := 120000);
$$);
select jobname, schedule, active from cron.job order by jobname;
