# Scratchpad

## Meta → Salesforce Integration Options (investigating)

### Option A: Native Meta CRM Connector
- In Meta Business Suite: Settings → Integrations → Leads Access → Assign CRM
- Salesforce may appear as a native option
- Would push leads directly to SF Lead object
- No Zapier needed
- Status: User has access, not yet explored

### Option B: Zapier Facebook Lead Ads Trigger
- Zapier already has leads access to CDM Coatings Meta account
- Trigger: Facebook Lead Ads → New Lead
- Action: Salesforce → Create Record (Lead)
- Fields map cleanly: full name, phone, email as discrete fields (no parsing needed)
- No Formatter step needed — Meta provides structured data
- Status: Not yet built

### Option C: Meta Conversions API / Webhook
- More complex, requires custom Apex endpoint
- Overkill for current needs

**Recommendation:** Try Option A first (5 min). Fall back to Option B if native connector not available.

## SMS Debugging History
- Attempt 1: @future(callout=true) — failed, "uncommitted work pending"
- Attempt 2: Queueable — still failed, same error (logError Task insert was before callout in error path)
- Attempt 3: Batch error tasks after all callouts — deployed, NOT YET TESTED

## Phone Field Issues Seen
- `{"output": "361-920-4500"}` — Zapier mapping used top-level Formatter object not nested Output
- `3619204500` — Clean number, correct mapping, most recent lead
- Fix: In Zapier Salesforce step → Phone field → select `3. Format Phone Number - Output` (nested)

## CDM_Project_Description__c Cache Issue
- Tooling API confirms field exists: `SELECT QualifiedApiName FROM FieldDefinition WHERE EntityDefinition.QualifiedApiName = 'Lead' AND QualifiedApiName LIKE 'CDM_%'`
- SOQL rejects it: "No such column CDM_Project_Description__c on entity Lead"
- Workaround: using Description field
- Test resolution: `sf data query --query "SELECT CDM_Project_Description__c FROM Lead LIMIT 1" --target-org cdm-dev`

## Email Deliverability Ideas
- Salesforce Setup → Email → Organization-Wide Addresses → add cdmcoatings@gmail.com as verified sender
- OR: Use SendGrid integration for reliable delivery
- Gmail blocks SF automated emails because SF's sending domain isn't in CDM's SPF record
