# Garmin Rev 2.5 — comunicações para a Garmin (prontas, NÃO enviadas)

Destino: `connect-support@developer.garmin.com`. Envio exclusivo do
responsável pelo BLDR. Anexar as capturas de aparelho do QA físico
(`GARMIN_FINAL_RELEASE.md` §9 item 19); até lá, as capturas renderizadas em
`garmin_rev25_shots/GARMIN_REV25/` servem de mockup.

Enviar A e B juntos, em uma única mensagem, ou separados: A dispara o prazo de
30 dias do card (§6.6); B pede a autorização escrita para IA (§15.11 /
§4.1).

---

## A. Notice of new user interfaces (Section 6.6)

**Subject:** BLDR — 30-day notice of new Garmin data displays (Section 6.6, FRM-0952 Rev.H)

Hello Garmin Connect Developer Program team,

In accordance with Section 6.6 of the Garmin Connect Developer Program
Agreement (FRM-0952 Rev.H), BLDR (BLDR FITNESS SOLUTIONS LTDA, app "BLDR
Fitness", iOS and Android) gives notice of the following planned user
interfaces that display Garmin Device Sourced Data and Garmin Brand Features.
We plan to release them no earlier than 30 days after this notice.

1. **Home screen Garmin card.** Shows Body Battery, resting heart rate and
   Sleep Score from the Health API, using the official Garmin Tag logo
   (unaltered asset, original colors, no recoloring) whenever Garmin data is
   on screen, and the attribution line "Garmin data · updated at HH:MM".
   Missing values are shown as "--", never as zero. States: active, partial,
   awaiting first sync, stale, temporary error, sharing turned off,
   reconnect required.
2. **Garmin management screen.** Shows connection status, the data
   categories shared, disconnect, and a separate opt-in for AI processing
   (see our second message).
3. **Activities.** Garmin activities appear in BLDR's activity list with
   attribution "Garmin [device model]".

Attached: screenshots of each state. We believe these uses comply with the
Garmin API Brand Guidelines; we would appreciate any feedback before
release.

Best regards,
[Name], [Title] — BLDR
[contact email]

---

## B. Request for written confirmation — AI processing (Sections 4.1, 15.10, 15.11)

**Subject:** BLDR — request for written confirmation of AI processing architecture (Sections 4.1, 15.10, 15.11)

Hello Garmin Connect Developer Program team,

BLDR requests your express written confirmation that the architecture
below is compatible with the Garmin Connect Developer Program Agreement
(FRM-0952 Rev.H), in particular Sections 4.1, 5.2(o), 15.10 and 15.11. We
will not enable it with real Garmin data until we receive your answer.

**What BLDR is.** A fitness app (training, nutrition, progress) for iOS and
Android, operated by BLDR FITNESS SOLUTIONS LTDA (Brazil). Garmin data is
received only by server-to-server PUSH (Health and Activity APIs, Starter
access).

**BLDR Analytics Engine (BAE).** BLDR's own deterministic engine. It
computes averages, min/max, trends and descriptive correlations over the
user's own Garmin daily summaries (resting HR, stress level, steps, Sleep
Score, sleep duration, Body Battery) and activity summaries. No AI is
involved in these computations.

**HAVOK.** BLDR's in-app AI assistant. When the user asks a question (for
example, "how has my sleep affected my recovery this week?"), HAVOK sends a
large language model the minimum BAE summary needed to answer that single
request, to produce personalized training and wellness guidance for that
same user. No medical diagnoses.

**Processing architecture.**
- The model is Anthropic's commercial API (Claude), acting as BLDR's
  processor. Under Anthropic's commercial terms, API inputs and outputs are
  not used to train its models. Anthropic deletes API inputs and outputs
  within 30 days, except content flagged by its safety systems (up to 2
  years). [If obtained: BLDR has a zero data retention agreement.]
- Only aggregated, minimized context is sent: no raw payloads, GPS, device
  identifiers or Garmin user IDs.
- A centralized, fail-closed compliance gate checks, on every request: user
  identity, an active Garmin connection with the required permission,
  explicit AI consent for the current policy version, an allowed AI
  provider, the single permitted purpose (personalized inference), and
  feature flags, including a flag reserved for your written authorization.
- **No training or model development:** Garmin data and any derived
  prompts, responses or summaries are never used to train, test, evaluate,
  benchmark, fine-tune or improve any model, and are never included in any
  dataset. Conversations that used Garmin data do not create long-term AI
  memory, and no AI knowledge base is built from Garmin data.
- **Consent (Section 15.10):** separate from the Garmin connection, explicit,
  with a clear explanation of the data, purpose, third-party processor and
  how to withdraw; published in our AI Transparency Statement.
- **Withdrawal and deletion:** users can withdraw in one tap; access stops on
  the next request. Disconnecting revokes the registration at Garmin and
  deletes tokens; account deletion erases all Garmin-derived data, including
  the consent record.
- **Retention:** Garmin data is kept while the user's account exists or until
  a deletion request. The model provider applies only its limited
  safety/abuse retention.

**Questions.**
1. Is this personalized, per-request inference through a third-party AI
   processor permitted under Sections 4.1 and 5.2(o), or does it require
   your written approval?
2. Do you confirm that the measures above satisfy Section 15.11, including
   the treatment of prompts and responses as Garmin Device Sourced Data?
3. Is any additional supplement or condition applicable to our account?

Best regards,
[Name], [Title] — BLDR
[contact email]
