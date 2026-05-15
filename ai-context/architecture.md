# System Architecture

## Overview
CDM Coatings inbound lead auto-response system built on Salesforce. Captures leads from multiple sources, creates Lead records, and immediately fires email + SMS outreach with qualifying questions and a Calendly booking link.

## Data Flow

```
[Gmail / Meta Ads]
       │
       ▼
[Zapier (Gmail trigger)]  ←── fallback channel, currently active
       │
       ▼
[Salesforce Lead Object]
       │
       ▼
[CDM_LeadTrigger] (after insert)
       │
       ▼
[CDM_LeadResponseQueueable] (async, allows callouts)
       ├──► CDM_LeadEmailService → Salesforce Messaging API → Customer Email
       └──► CDM_TwilioSMSService → Twilio REST API → Customer SMS
```

## Lead Sources
| Source | Status | Method |
|--------|--------|--------|
| Gmail (cdmcoatings@gmail.com) | Active (fallback) | Zapier → Salesforce Create Lead |
| Meta Business Suite (Facebook Lead Ads) | In progress | Native integration TBD |
| Direct email to SF address | Active (secondary) | CDM_InboundLeadEmailHandler |

## Components

### CDM_LeadTrigger
- Fires: `after insert` on Lead
- Action: Enqueues `CDM_LeadResponseQueueable` for all leads with an email address

### CDM_LeadResponseQueueable
- Pattern: `Queueable + Database.AllowsCallouts`
- Reads config from `CDM_Settings__mdt`
- Sends email via `CDM_LeadEmailService`
- Sends SMS via `CDM_TwilioSMSService` (only if Phone field populated)
- Error tasks inserted AFTER all callouts to avoid DML-before-callout governor error

### CDM_LeadEmailService
- Sends HTML welcome email via `Messaging.SingleEmailMessage`
- Personalizes with lead's first name and Description field
- Includes Calendly link from CDM_Settings__mdt
- Saved as Activity on Lead record

### CDM_TwilioSMSService
- HTTP POST to `https://api.twilio.com/2010-04-01/Accounts/{SID}/Messages.json`
- Basic Auth: base64(SID:token)
- Normalizes phone to E.164 format (+1XXXXXXXXXX)
- Throws `TwilioException` on non-201 response

### CDM_InboundLeadEmailHandler
- Handles emails sent directly to Salesforce Email Service address
- Parses: name (from sender), phone (regex), address (labeled or street number pattern), project description (subject/body)
- Stores full body in `Description` field as fallback

### CDM_Settings__mdt (CDM Config record)
- Twilio Account SID, Auth Token, From Number
- Calendly URL: `https://calendly.com/cdmcoatings/new-meeting`
- Company Email: `cdmcoatings@gmail.com`

## Integrations
| Service | Purpose | Auth Method |
|---------|---------|------------|
| Twilio | Outbound SMS | Basic Auth (SID:Token) |
| Calendly | Booking link in messages | URL only (no API) |
| Zapier | Gmail → Lead creation | OAuth (connected to cdmcoatings@gmail.com) |
| Meta Business Suite | Lead Ads (in progress) | Native CRM connector |

## Remote Sites
- `https://api.twilio.com` — allowed for callouts

## Key Design Decisions
- **Custom Metadata** for config: allows deployment across orgs without code changes
- **Queueable over @future**: avoids DML-before-callout errors from other org triggers
- **Description field** instead of `CDM_Project_Description__c`: SOQL cache lag on custom field prevented use; using standard Description as primary
