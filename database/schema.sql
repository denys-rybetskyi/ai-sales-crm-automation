-- NovaFlow AI portfolio demo: reconstructed from the project schema and workflow contracts.
-- Run ONCE in a fresh dedicated Supabase project. Do not apply to an existing production database.
BEGIN;
CREATE TABLE public.leads (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  submission_key text NOT NULL UNIQUE,
  full_name text, email text, company_name text, phone_number text, service_type text,
  estimated_budget numeric(12,2) CHECK (estimated_budget >= 0),
  currency text NOT NULL DEFAULT 'USD', project_description text, desired_deadline date,
  source text NOT NULL DEFAULT 'n8n_form', raw_payload jsonb NOT NULL DEFAULT '{}'::jsonb,
  processing_status text NOT NULL DEFAULT 'received' CHECK (processing_status IN ('received','validated','qualified','crm_synced','completed','needs_review','failed')),
  hubspot_contact_id text, hubspot_company_id text, hubspot_deal_id text UNIQUE,
  created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.lead_qualifications (
  lead_id uuid PRIMARY KEY REFERENCES public.leads(id),
  service_category text, customer_needs jsonb, ai_summary text, urgency text,
  lead_score integer NOT NULL CHECK (lead_score BETWEEN 0 AND 100),
  priority text NOT NULL CHECK (priority IN ('high','medium','low')),
  qualification_status text NOT NULL, recommended_next_action text, missing_information jsonb,
  ai_result jsonb NOT NULL, model_name text, scoring_version text NOT NULL DEFAULT 'v1',
  created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.processing_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), lead_id uuid REFERENCES public.leads(id),
  workflow_name text NOT NULL, execution_id text, step_name text,
  status text NOT NULL CHECK (status IN ('started','success','warning','failed')),
  error_code text, error_message text, metadata jsonb, created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), lead_id uuid NOT NULL REFERENCES public.leads(id),
  channel text NOT NULL CHECK (channel IN ('telegram','email')), event_key text NOT NULL,
  recipient text, delivery_status text NOT NULL DEFAULT 'pending' CHECK (delivery_status IN ('pending','sending','sent','failed','unknown','cancelled')),
  attempt_count integer NOT NULL DEFAULT 0 CHECK (attempt_count >= 0),
  external_message_id text, error_message text, scheduled_at timestamptz, sent_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(), UNIQUE (lead_id,channel,event_key)
);
CREATE INDEX leads_email_idx ON public.leads(email);
CREATE INDEX leads_status_idx ON public.leads(processing_status);
CREATE INDEX processing_logs_lead_idx ON public.processing_logs(lead_id);
CREATE INDEX notifications_due_idx ON public.notifications(delivery_status,scheduled_at);
CREATE OR REPLACE FUNCTION public.set_updated_at() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN NEW.updated_at = now(); RETURN NEW; END; $$;
CREATE TRIGGER leads_set_updated_at BEFORE UPDATE ON public.leads FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER qualifications_set_updated_at BEFORE UPDATE ON public.lead_qualifications FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
ALTER TABLE public.leads ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lead_qualifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.processing_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.leads, public.lead_qualifications, public.processing_logs, public.notifications FROM PUBLIC, anon, authenticated;
GRANT SELECT, INSERT, UPDATE ON public.leads, public.lead_qualifications, public.processing_logs, public.notifications TO service_role;
COMMIT;
