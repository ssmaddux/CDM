# Architectural Decisions

## Use Queueable instead of @future for async processing
**Decision:** CDM_LeadResponseQueueable implements Queueable + Database.AllowsCallouts  
**Why:** This org (demo/trial org) has many pre-existing triggers and flows (SDO_Tool_SalesforceRewind_Lead, pi namespace Pardot flows) that perform DML operations on Lead insert. This causes "uncommitted work pending" errors when attempting HTTP callouts. Queueable gives a clean async execution context.  
**Rejected:** @future(callout=true) — same DML conflict issue, less control  

## Batch error task inserts after all callouts
**Decision:** Collect Task error records in a list, insert all after callout loop completes  
**Why:** Any DML before a callout causes governor error. Salesforce requires all callouts to complete before any DML in the same transaction.  

## Custom Metadata Type for configuration
**Decision:** CDM_Settings__mdt stores all credentials and URLs  
**Why:** Deployable across orgs without code changes. Values update without redeployment in prod. No hardcoded secrets in Apex.  
**Tradeoff:** Cannot be updated via DML — requires metadata deployment or Setup UI to change values  

## Description field over CDM_Project_Description__c
**Decision:** Email handler and email service use standard `Description` field  
**Why:** CDM_Project_Description__c deployed successfully but SOQL cache lag in this org prevented it from being queryable. Standard Description field works immediately.  
**Future:** Wire CDM_Project_Description__c back in once SOQL cache resolves (verify with: `SELECT CDM_Project_Description__c FROM Lead LIMIT 1`)  

## Zapier for Gmail → Salesforce pipeline
**Decision:** Use Zapier (free tier) instead of Gmail forwarding to Salesforce Email Service  
**Why:** Gmail blocks forwarding to `apex.salesforce.com` domain with "Invalid forwarding address" error. Zapier OAuth integration bypasses this.  
**Tradeoff:** Zapier free tier = 100 tasks/month. Sufficient for current lead volume.  
**Fallback:** CDM_InboundLeadEmailHandler still active for direct-to-SF-address emails  

## Keep Gmail pipeline as fallback
**Decision:** Gmail Zap stays active alongside Meta integration  
**Why:** CDM receives both web/email inquiries and paid ad leads. Different sources, different data quality. Email catches organic leads.  

## Zapier phone extraction via Formatter step
**Decision:** Use Zapier's "Format Phone Number" transformer before Salesforce step  
**Why:** Email body is free text — phone number buried in body. Zapier Formatter extracts and normalizes it before mapping to Lead.Phone field.  
**Note:** Map the nested `Output` value from Formatter, not the top-level object, to avoid `{"output": "..."}` JSON in the Phone field  
