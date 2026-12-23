# Source playbooks

The why skill spawns one investigator per available evidence category, each reading a single source-specific playbook below. Adapt a playbook for a different MCP in the same category.

| Category | Playbook | Example MCP it documents |
|---|---|---|
| Source control history | [`code-archaeology.md`](./sources/code-archaeology.md) | git, `gh`, `glab` |
| Issue / ticket tracker | [`jira.md`](./sources/jira.md), [`linear.md`](./sources/linear.md) | Jira (Atlassian MCP), Linear |
| Long-form documents | [`confluence.md`](./sources/confluence.md), [`notion.md`](./sources/notion.md) | Confluence (Atlassian MCP), Notion |
| Real-time team chat | [`slack.md`](./sources/slack.md) | Slack (adapt for Discord, Microsoft Teams, Mattermost) |
| Infrastructure observability | [`datadog.md`](./sources/datadog.md) | Datadog (adapt for New Relic, Honeycomb, Grafana, Splunk) |
| Error / exception tracking | [`sentry.md`](./sources/sentry.md) | Sentry (adapt for Rollbar, Bugsnag, Airbrake) |
| Product analytics warehouse | [`databricks.md`](./sources/databricks.md) | Databricks SQL (adapt for Snowflake, BigQuery, ClickHouse, dbt) |

Cross-cutting:

- [`incident-postmortem.md`](./sources/incident-postmortem.md). Add this if the target code looks defensive (null checks, retry, timeout, rate limit, feature flag, egress guard, OOM handler).
