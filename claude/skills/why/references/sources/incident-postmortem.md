# Incident & Postmortem Context

Not a separate source, a **cross-cutting angle**. Incidents often motivate defensive code ("we added this check after the X outage"), so if the target looks defensive (null checks, retry logic, timeout handling, rate limiting, feature flags), specifically hunt for incident history across every available source:

- **Long-form docs** (Confluence, Notion): search for postmortems mentioning the target file, feature, or error string
- **Issue tracker** (Jira, Linear): look for tickets labeled `incident`, `sev-*`, `postmortem-action-item`, `reliability`
- **Chat** (Slack): search `#sev-*` and `#incident-*` channels around the dates the target code was added
- **Git**: commits with messages like "fix for incident", "add defensive check", "revert" followed by "re-apply with..." are strong signals
- **Observability** (Datadog): formal incident records with timelines; dashboards and monitors created as postmortem action items
- **Error tracking** (Sentry): issues whose first-seen/last-seen window aligns with the target's ship date; stack traces through the target
- **Analytics** (Databricks): error-classifying events that spike during an incident window and drop after the target ships

If you find an incident link, fetch the full postmortem. Postmortems typically have an "Action Items" section that ties directly to code changes. When multiple sources corroborate (an incident ID appears in a ticket, a postmortem, a chat thread and the PR that changed the target), the evidence is especially strong.

Worth spending time on when the code's defensive character makes an incident-driven origin plausible. Skip it for code that doesn't look defensive.
