# README.md — ngpp-1ppc-karate-test

Karate integration test suite for Kroger's **1PPC (1 Price Promo Customer)** pricing system. Tests validate that pricing events are correctly stored in Cassandra (`store_prices` table) and delivered to the DESP Kafka topic.

## Tech Stack

- Java 21, Maven
- Karate `2026.1.1` via `karate-central-framework`
- Cassandra (`store_prices` table), MSSQL
- Kafka (DESP consumer topic)
- ReportPortal (test reporting), QMetry (test case management)
- Azure AD (`msal4j`) for auth

## Project Structure

```
src/test/java/com/krogerqa/oneppc/
  common/                               # Shared features used by all tests
    cassandra-db.feature
    desp-consumer.feature
    mappings.feature                    # Shared helpers: special_date_parser, format_price
    payload-generator.feature
    test-data-generator.feature
    msql-db.feature
    store-prices-spa-validator.feature
  nonposh/
    spa/                                # SPA events
    epc/                                # EPC events
    rem/                                # REM events
  posh/                                 # POSH/POS pricing events (UPSERT_PRICE_INFO, LINKED_OFFER, etc.)
  regional/                             # REGIONAL events
  basket/                               # Basket service (DISABLED)
  pricing/                              # Pricing service
ht/                                     # Harris Teeter events
  supportmetrics/
  utils/                                # Java helpers: CassandraUtility, DespConsumer, DateUtility, etc.
```

## Test Runners

| Runner | Application             |
|---|-------------------------|
| `SpaTestRunner` | SPA events (NON-POSH)   |
| `EpcTestRunner` | EPC events (NON-POSH)   |
| `NonPoshTestRunner` | ALL NON-POSH            |
| `PoshTestRunner` | POSH events             |
| `RemTestRunner` | REM events (NON-POSH)   |
| `RegionalTestRunner` | Regional events         |
| `BasketTestRunner` | Basket service          |
| `PricingTestRunner` | Pricing service         |
| `HtTestRunner` | Harris Teeter events    |
| `AllAppsRunner` | All events and services |

## Maven Commands

```bash
# Build without running tests
mvn clean install -Dmaven.test.skip=true -f pom.xml

# Run a specific runner (supply DB credentials)
mvn clean test --settings settings.xml \
  -DLOG_CONSOLE_LEVEL=OFF \                                     # Log toggle ON/OFF/DEBUG (Default:ON)
  -Dtest=SmokeTestRunner \                                      # Runner class to execute (i.e. SmokeTestRunner)
  -Dkarate.env=stage \                                          # Environment (stage only supported for now)
  "-Dkarate.options=--tags @regression --tags ~@maintenance" \  # Tags to include/exclude (Tags: @smoke and @regression)
  -Dkarate.cassandra_username= \
  -Dkarate.cassandra_password= \
  -Dkarate.msqlserver_username= \
  -Dkarate.msqlserver_password= \
  -Dkarate.msqlserver_username= \ 
  -Dkarate.msqlserver_password= \ 
  -DschemaRegistryPwd="$DESP_SCHEMA_REGISTRY_PWD_REF"
  -Dkarate.basket_clientId= \                                   # Basket api token generation endpoint        
  -Dkarate.basket_clientSecret= \
  -Dkarate.basket_scope= \
  -Dkarate.ht_token_url= \                                      # Harris Teeter api token generation endpoint    
  -Dkarate.ht_client_id= \
  -Dkarate.ht_client_secret= \
  -Dkarate.ht_scope= \
  -Dkarate.spa_consumer_access_token_url= \                     # SPA api token generation endpoint
  -Dkarate.spa_consumer_client_id= \                            # SPA api token generation endpoint
  -Dkarate.spa_consumer_client_secret= \                        # SPA api token generation endpoint     
  -Dkarate.spa_consumer_scope= \                                # SPA api token generation endpoint
  -Dreportportal=true \                                         # ReportPortal toggle (Default:false)        
  "-Drp.attributes=RunDate:${{ steps.date.outputs.formattedTime }};Suite:${{ github.event.inputs.groups }};Git:manual;Environment:${{ github.event.inputs.env }};App:${{ github.event.inputs.application }}"
  -f pom.xml

# QMetry import
mvn exec:java
```

## Conventions

### Tags
Only the below tags are supported:

- `@smoke` — standard smoke tests
- `@regression` — standard regression tests
- `@maintenance` — maintenance/edge-case scenarios (excluded from runners with `~@maintenance`)

## GitHub Workflows

| Workflow Name | File Name | Type | Schedule (UTC) |
|---|---|---|---|
| API Karate Test - Manual | `Karate_Automation-manual.yml` | On-demand | N/A - Manual trigger (`workflow_dispatch`) |
| QA Karate API - Pull req & Schedule Trigger | `Karate_PR_Trigger.yml` | PR | N/A - Triggered on pull_request to main branch |
| 1PPC - POSH Consumer Regression Test | `Karate_scheduled_regression_posh.yml` | Scheduled | Every Monday at 06:00 UTC (`0 6 * * 1`) |
| 1PPC - NON-POSH Consumer Regression Test | `Karate_scheduled_regression_non-posh.yml` | Scheduled | Every Tuesday at 06:00 UTC (`0 6 * * 2`) |
| 1PPC - Pricing Service Regression Test | `Karate_scheduled_regression_pricing.yml` | Scheduled | Every Wednesday at 06:00 UTC (`0 6 * * 3`) |
| 1PPC - Regional Consumer Regression Test | `Karate_scheduled_regression_regional.yml` | Scheduled | Every Thursday at 06:00 UTC (`0 6 * * 4`) |
| 1PPC - Basket Service Regression Test | `Karate_scheduled_regression_basket.yml` | Scheduled | Every Friday at 06:00 UTC (`0 6 * * 5`) |
| 1PPC - HT Producer Regression Test | `Karate_scheduled_regression_ht.yml` | Scheduled | Every Saturday at 06:00 UTC (`0 6 * * 6`) |

### Workflow Type Definitions

- **PR** — Triggered automatically on Pull Requests to the main branch
- **Scheduled** — Runs on a scheduled cron expression (all at 06:00 UTC daily)
- **On-demand** — Manually triggered via GitHub Actions workflow_dispatch

## Pull Request (PR) Process

### PR Requirements

1. **Automated Tests** — `Karate_PR_Trigger.yml` automatically runs on all pull requests to the `main` branch
2. **Code Reviews** — **Minimum 2 approvals required** before merge
3. **Status Checks** — All GitHub Actions tests must pass before merge is allowed

### PR Naming Convention

Pull request titles should follow this naming convention (enforced by `Karate_PR_Trigger.yml`):

```
[JIRA_TICKET(s)] | [Author Name] | [Description]
```

#### Naming Rules

1. **JIRA Ticket(s)**:
   - Single ticket: `MART-0000`
   - Multiple tickets: `MART-0000, MART-1111` (comma-separated)
   - No JIRA ticket: Use `NOJIRA` or `nojira`
   - Case-insensitive (MART or mart)

2. **First Pipe Separator**: `|` (pipe with spaces before and after)

3. **Author Name**: Your name or username

4. **Second Pipe Separator**: `|` (pipe with spaces before and after)

5. **Description**:
   - Brief message describing the changes
   - Can contain any characters (letters, numbers, special characters)

#### Naming Format (Regex Pattern)

The PR title must match this regex pattern:
```
^((((MART|mart)-[0-9]+\,*\s*)+)|(NOJIRA|nojira))(\s*\|(\s*[\w|\W])*){2}
```

#### Branch Types

| Type | Purpose | Example |
|---|---|---|
| `feature/` | New functionality or enhancements | `feature/MART-1234/add-spa-validation` |
| `fix/` | Bug fixes and patches | `fix/MART-5678/date-parsing-issue` |
| `refactor/` | Code restructuring and improvements | `refactor/MART-2222/consolidate-test-utils` |
| `test/` | Test improvements and new test cases | `test/MART-3333/add-linked-offer-tests` |
| `chore/` | Maintenance, dependencies, configuration | `chore/MART-4444/update-karate-framework` |
| `docs/` | Documentation updates | `docs/NOJIRA/update-claude-md` |
| `hotfix/` | Critical production fixes | `hotfix/MART-0000/fix-kafka-consumer-leak` |

#### Naming Rules

1. **Type Prefix**: Use lowercase type with forward slash
3. **Short Description**:
   - Use kebab-case (lowercase with hyphens)
   - Keep it brief (2-4 words max)
   - Use imperative mood when possible
   - No spaces or special characters (except hyphens)

### PR Merge Checklist

- ✅ PR title follows naming convention
- ✅ All GitHub Actions tests pass (`Karate_PR_Trigger.yml`)
- ✅ Minimum 2 approvals received
- ✅ All conversations resolved
- ✅ Branch is up-to-date with `main`
- ✅ CLAUDE.md updated if applicable (new paths, runners, workflows)
- ✅ Commit messages are clear and descriptive

