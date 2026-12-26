-- BLDR Admin (weaqnuktoyhvfcwzgnav) — PROPOSTA, aplicar só com autorização.
-- Causa: public.feedback.protocolo tem default nextval('feedback_protocolo_seq'),
-- mas service_role (usado pelo send-feedback) não tem USAGE na sequência →
-- todo insert falha com "permission denied for sequence".
-- Impacto: só libera a geração do protocolo para service_role; não altera
-- tabela, dados, RLS nem outras permissões.
grant usage, select on sequence public.feedback_protocolo_seq to service_role;

-- Verificação (read-only):
-- select has_sequence_privilege('service_role','public.feedback_protocolo_seq','USAGE'); -- true

-- Rollback:
-- revoke usage, select on sequence public.feedback_protocolo_seq from service_role;
