# Current Task

## Active Objective
Integrate Meta Business Suite (Facebook Lead Ads) as the primary lead source into Salesforce, replacing/supplementing the Zapier Gmail pipeline.

## Immediate Next Steps
1. Investigate Meta Business Suite → Salesforce native direct integration (no Zapier)
   - In Meta Business Suite: Settings → Integrations → Leads Access → Assign CRM
   - Zapier is already connected with leads access — a native SF connector may be available
2. Resolve SMS "uncommitted work pending" error — latest fix (batch error tasks after callouts) deployed but not yet confirmed working
3. Fix Gmail blocking auto-response emails (separate from Meta work)
4. Add "Facebook" / "Instagram" to Lead Source picklist once Meta pipeline is live
5. Revisit Zapier filter — currently blocks `noreply` emails but user needs a smarter filter once lead email patterns are known

## Recently Modified Files
- `force-app/main/default/classes/CDM_LeadResponseQueueable.cls` — switched to batch error DML after callouts
- `force-app/main/default/triggers/CDM_LeadTrigger.trigger` — switched from @future to Queueable
- `force-app/main/default/customMetadata/CDM_Settings.CDM_Config.md-meta.xml` — populated with real Twilio + Calendly values

## Active Debugging
- **SMS failing**: "You have uncommitted work pending. Please commit or rollback before calling out" — caused by other org triggers (SDO_Tool_SalesforceRewind_Lead, pi namespace flows) doing DML in same transaction. Fix: moved all error task inserts to after callouts complete. Not yet confirmed working.
- **Email auto-response blocked by Gmail**: Gmail is flagging Salesforce auto-response as spam/blocked. Needs verified sender address setup in Salesforce org.

## Blockers
- SMS not confirmed working end-to-end yet
- Meta → Salesforce native integration path not yet determined
- Twilio trial: can only SMS verified numbers (user's own cell verified)
