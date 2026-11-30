-- Step 10b read-only operational checks. Run in the dev SQL Editor.

select status,count(*)
from public.notification_deliveries
group by status
order by status;

select attempts,status,count(*)
from public.notification_deliveries
group by attempts,status
order by attempts,status;

select jobid,jobname,schedule,active
from cron.job
where jobname='send-push-notifications-dev';

select status_code,timed_out,error_msg,created
from net._http_response
order by created desc
limit 20;

select status,start_time,end_time,return_message
from cron.job_run_details
where jobid=(
  select jobid from cron.job where jobname='send-push-notifications-dev'
)
order by start_time desc
limit 20;
