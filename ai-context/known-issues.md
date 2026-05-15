# Known Issues

## 🔴 SMS "Uncommitted Work Pending" Error
**Status:** Fix deployed, not yet confirmed working  
**Error:** `You have uncommitted work pending. Please commit or rollback before calling out`  
**Root cause:** Pre-existing org triggers (SDO_Tool_SalesforceRewind_Lead, pi/Pardot namespace flows) perform DML on Lead insert, polluting the transaction context before our Twilio callout  
**Fix applied:** Moved all `Task` error inserts to after the callout loop in CDM_LeadResponseQueueable  
**Test:** Send email to cdmcoatings@gmail.com with phone number in body → check if SMS arrives AND no error task created on Lead  

## 🔴 Gmail Blocking Auto-Response Emails
**Status:** Unresolved  
**Symptom:** Gmail marks/blocks auto-response emails sent from Salesforce to customers  
**Likely cause:** Salesforce sending domain not verified with Gmail/SPF/DKIM  
**Fix needed:** Set up verified sender address in Salesforce org (Setup → Email → Organization-Wide Addresses) or configure SendGrid/custom SMTP  

## 🟡 CDM_Project_Description__c SOQL Cache Lag
**Status:** Fields exist in org (confirmed via Tooling API), not yet queryable in SOQL  
**Workaround:** Using standard `Description` field for project info  
**Test to verify resolved:** `sf data query --query "SELECT CDM_Project_Description__c FROM Lead LIMIT 1" --target-org cdm-dev`  
**When resolved:** Update CDM_LeadEmailService and CDM_LeadResponseQueueable to use CDM_Project_Description__c  

## 🟡 Twilio Trial Account Restrictions
**Status:** Ongoing until account upgraded  
**Limitation:** Can only send SMS to verified phone numbers  
**Impact:** Cannot send SMS to real customer numbers until Twilio trial is upgraded to paid  
**Fix:** Add customer numbers to Twilio Verified Caller IDs, OR upgrade to paid Twilio account before go-live  

## 🟡 Lead Last Name Mangled by Zapier
**Status:** Partially fixed  
**Symptom:** Last Name field shows concatenated email + name e.g. `madduxsage@gmail.comsage maddux`  
**Root cause:** Zapier fallback mapping for Last Name used both From Email and From Name  
**Fix:** Removed fallback, Last Name maps to From Name only. If From Name is blank, Last Name will be blank (Lead creation may fail if Company also blank)  

## 🟡 Zapier Filter Too Broad
**Status:** Temporary workaround in place  
**Current filter:** Blocks emails where From Email contains `noreply` or `no-reply`  
**Problem:** cdmcoatings@gmail.com receives non-lead emails (receipts, notifications) that still create Leads  
**Fix needed:** User needs to identify consistent pattern in real lead emails (subject line, sender domain, etc.) to build a proper filter  

## 🟡 CDM_LeadResponseOrchestrator is Dead Code
**Status:** Tech debt  
**Description:** Old @future orchestrator class still deployed but no longer called (replaced by Queueable)  
**Risk:** Low — just clutter. Should be deleted before production deployment  

## 🟢 Email Service Address Not Verified with Gmail
**Status:** Resolved via Zapier workaround  
**Original issue:** Gmail refused to forward to apex.salesforce.com domain  
**Resolution:** Switched to Zapier Gmail trigger  
