-- Optional: fresh isolated demo only. Run once; use returned lead IDs in workflow 06.
-- Replace YOUR_TELEGRAM_CHAT_ID before inserting the uncertain delivery fixture.
BEGIN;
INSERT INTO public.leads (submission_key, full_name, email, company_name, service_type,
 estimated_budget, project_description, desired_deadline, source, processing_status, raw_payload)
VALUES (encode(sha256(convert_to('portfolio-ai-fixture-v1','UTF8')),'hex'),
 'Demo AI Lead','fixture.ai@example.com','Example AI Systems','ai_chatbot',6000,
 'Build a chatbot using internal support documentation and transfer complex cases to human operators.',
 CURRENT_DATE + 30,'n8n_form_test','validated','{"test_scenario":"ai_recovery"}');
WITH new_leads AS (
 INSERT INTO public.leads (submission_key,full_name,email,company_name,service_type,estimated_budget,
 project_description,desired_deadline,source,processing_status,raw_payload)
 SELECT encode(sha256(convert_to(k,'UTF8')),'hex'), name,email,company,'api_integration',8000,
 'Integrate the CRM with internal business systems.',CURRENT_DATE+45,'n8n_form_test','qualified',
 jsonb_build_object('test_scenario',scenario)
 FROM (VALUES
 ('portfolio-crm-fixture-v1','Demo CRM Lead','fixture.crm@example.com','Example CRM Systems','crm_recovery'),
 ('portfolio-delivery-fixture-v1','Demo Delivery Lead','fixture.delivery@example.com','Example Delivery Systems','unknown_delivery')
 ) AS v(k,name,email,company,scenario)
 RETURNING id
)
INSERT INTO public.lead_qualifications (lead_id,service_category,customer_needs,ai_summary,urgency,lead_score,priority,
 qualification_status,recommended_next_action,missing_information,ai_result,model_name)
SELECT id,'api_integration','["CRM integration"]','Synthetic test qualification.','medium',85,'high',
 'qualified','Schedule a discovery meeting.','[]','{"test_fixture":true}','test_fixture' FROM new_leads;
INSERT INTO public.notifications (lead_id,channel,event_key,recipient,delivery_status,attempt_count,error_message)
SELECT id,'telegram','manager_new_lead_v1','YOUR_TELEGRAM_CHAT_ID','sending',1,'Simulated uncertain delivery for recovery test'
FROM public.leads WHERE email='fixture.delivery@example.com' AND raw_payload->>'test_scenario'='unknown_delivery';
COMMIT;
SELECT id AS lead_id,email,processing_status FROM public.leads WHERE email IN ('fixture.ai@example.com','fixture.crm@example.com','fixture.delivery@example.com');

-- ONLY after the guard test has failed as expected, and you have confirmed this synthetic
-- notification has never been sent, run the following separately (remove comment markers):
-- UPDATE public.notifications n SET delivery_status='pending',attempt_count=0,error_message=NULL
-- FROM public.leads l WHERE n.lead_id=l.id AND l.email='fixture.delivery@example.com'
-- AND l.source='n8n_form_test' AND l.processing_status='crm_synced'
-- AND l.raw_payload->>'test_scenario'='unknown_delivery' AND n.channel='telegram'
-- AND n.event_key='manager_new_lead_v1' AND n.delivery_status='sending'
-- AND n.external_message_id IS NULL AND n.sent_at IS NULL
-- AND n.error_message='Simulated uncertain delivery for recovery test'
-- RETURNING n.lead_id,n.delivery_status;
