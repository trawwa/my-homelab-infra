# Infrastructure Reliability Kit — service offer (EN)

> Demand-validation draft. Prices are test hypotheses, not a public offer. Recheck tax/VAT, payment fees, currency conversion and local contracting requirements before publishing or quoting.

## Who it is for

Small web agencies maintaining client websites and Linux/VPS applications that need reliable operational basics but do not need (or cannot justify) a full-time DevOps hire.

## Problems addressed

- Availability issues are discovered late.
- Backups exist, but nobody has tested whether they can be restored.
- There is no concise runbook for common failures.
- Developers spend time on repetitive infrastructure checks.

## 14-day paid pilot — Base

**Indicative test price: €199 / $219.** Up to 8 engineering hours in total, including communication and documentation.

Included:

- Up to 2 Linux VPS belonging to one client.
- Up to 5 agreed services or endpoints.
- Basic availability and agreed CPU/RAM/disk monitoring where technically available.
- Up to 2 alert scenarios, such as service unavailability and critically low disk space.
- Automated backup for one agreed dataset/workload, subject to a supported backup method and sufficient storage.
- One controlled restore test in a test environment or an approved maintenance window.
- A short service map, runbook, restore-test result and prioritized risk notes.

## Deliverables

1. Inventory of agreed services and checks.
2. Configured basic monitoring and alerts.
3. Backup of the agreed dataset.
4. One restore-test result, including measured duration and observations.
5. Short operational notes and prioritized recommendations.

## Exclusions

- 24/7 on-call, human round-the-clock monitoring or guaranteed incident resolution.
- Uptime SLA for the application, VPS, hosting provider, network or third-party APIs.
- Unlimited hosts, services, alerts or configuration changes.
- Application development, refactoring, major migrations or unscoped emergency work.
- Forensics, complex security incident response or compliance certification audits.
- Cloud, license, paid monitoring, storage and third-party traffic costs.
- Production restore without an agreed change window and explicit system-owner approval.

Additional work requires a separate estimate and written approval before it starts.

## Support boundaries

- Channel: agreed email or messenger.
- Business days, 10:00–18:00 in the provider's time zone.
- Initial response within one business day. This means acknowledgement and initial assessment, not a resolution-time guarantee.
- Planned work takes place in an agreed window.
- Requests outside business hours are handled on the next business day.
- No 24/7 coverage.

## After the pilot: Care

**Indicative Base price: €99 / $109 per month.**

- Check the agreed monitoring checks and alert delivery.
- Review the status of recent backup jobs and perform limited error checks.
- Monthly health summary and recommendations.
- Up to 1 planned engineering hour per month.
- Initial response within one business day during the agreed support window.

Unused time does not roll over. Incidents and changes beyond the monthly allowance are estimated separately. The subscription does not include on-call coverage.

## Security and responsibilities

- Production remains on the client's infrastructure or separately agreed commercial infrastructure.
- A home lab is used for development and demonstration only.
- Access is limited to the minimum required permissions and agreed period.
- Secrets are not committed to Git or included in reports.
- The client remains responsible for system ownership, lawful data processing, selecting backup data and approving restore-test windows.
- RPO/RTO are documented only after the scenario is selected and measured; they are not an SLA.

## Next step

A short qualification to confirm server count, services, current backup process, availability of a test environment, system criticality and the main operational pain. If the scope or risk is unsuitable for this pilot, the work will not be proposed.

## Other test tiers

| Tier | Audit | 14-day Pilot | Care / month | Pilot limit |
|---|---:|---:|---:|---|
| Entry | €59 / $69 | €149 / $169 | €69 / $79 | 1 VPS, 3 services, up to 5 h |
| Base | €79 / $89 | €199 / $219 | €99 / $109 | 2 VPS, 5 services, up to 8 h |
| Plus | €99 / $109 | €299 / $329 | €149 / $169 | 3 VPS, 8 services, up to 12 h |

Base is the current control hypothesis. Entry and Plus are alternatives for testing willingness to pay against scope. None of the tiers includes 24/7 support.

