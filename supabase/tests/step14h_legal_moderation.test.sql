-- pgTAP coverage for Step 14h Stage 1 moderation.
begin;
select * from no_plan();

select has_table('public','legal_content_reports','Legal reports table exists');
select has_table('public','legal_moderation_audit','Legal moderation audit exists');
select ok(c.relrowsecurity,'RLS enabled on '||c.relname)
from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid=c.relnamespace
where n.nspname='public' and c.relname in ('legal_content_reports','legal_moderation_audit');
select ok(not has_table_privilege('anon','public.legal_content_reports','select,insert,update,delete'),'Anon cannot access legal reports');
select ok(not has_table_privilege('authenticated','public.legal_content_reports','select,insert,update,delete'),'Clients cannot access report rows directly');
select ok(not has_table_privilege('authenticated','public.legal_moderation_audit','select,insert,update,delete'),'Clients cannot access moderation audit');
select ok(not has_function_privilege('anon','public.report_legal_content(text,uuid,text)','execute'),'Anon cannot report content');
select ok(has_function_privilege('authenticated','public.report_legal_content(text,uuid,text)','execute'),'Authenticated users may report through RPC');
select ok(not has_function_privilege('anon','public.admin_list_legal_reports(integer,timestamptz,uuid)','execute'),'Anon cannot list reports');
select ok(not has_function_privilege('anon','public.admin_resolve_legal_report(uuid,text)','execute'),'Anon cannot resolve reports');
select ok(not has_function_privilege('anon','public.admin_set_consultant_suspension(uuid,boolean)','execute'),'Anon cannot suspend consultants');
select ok(exists(select 1 from pg_indexes where schemaname='public' and indexname='uq_legal_reports_reporter_target_open'),'One open report per reporter and target');
select like((select pg_get_constraintdef(oid) from pg_constraint where conname like 'legal_content_reports_reason_code_check' limit 1),'%spam%','Report reason codes are fixed');
select ok(not exists(select 1 from pg_proc p join pg_namespace n on n.oid=p.pronamespace,
 lateral aclexplode(coalesce(p.proacl,acldefault('f',p.proowner))) a
 where n.nspname='public' and p.proname in ('report_legal_content','admin_list_legal_reports','admin_resolve_legal_report','admin_set_consultant_suspension')
 and a.grantee=0 and a.privilege_type='EXECUTE'),'PUBLIC executes no moderation RPC');

set local role authenticated;
set local "request.jwt.claims"='{"role":"authenticated"}';
select throws_ok($$select public.report_legal_content('review','00000000-0000-4000-8000-000000000001','spam')$$,null,'unauthorized','Missing subject is unauthorized');
select throws_ok($$select public.admin_list_legal_reports()$$,null,'forbidden','Normal authenticated user cannot list reports');
select throws_ok($$select public.admin_resolve_legal_report('00000000-0000-4000-8000-000000000001','dismiss')$$,null,'forbidden','Normal authenticated user cannot resolve reports');
select throws_ok($$select public.admin_set_consultant_suspension('00000000-0000-4000-8000-000000000001',true)$$,null,'forbidden','Normal authenticated user cannot suspend consultants');

select * from finish();
rollback;
