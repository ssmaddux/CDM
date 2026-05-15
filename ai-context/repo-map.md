# Repository Map

## Directory Structure
```
CDM/
├── ai-context/              # Engineering context for Claude sessions
├── force-app/
│   └── main/
│       └── default/
│           ├── classes/     # Apex classes
│           ├── triggers/    # Apex triggers
│           ├── objects/     # Custom objects and fields
│           ├── layouts/     # Page layouts
│           ├── customMetadata/  # Configuration records
│           └── remoteSiteSettings/  # Allowed callout domains
├── config/                  # SFDX project config
├── scripts/                 # Utility scripts
├── sfdx-project.json        # Project manifest
└── ai-context/              # This documentation
```

## Apex Classes

| File | Role |
|------|------|
| `CDM_LeadTrigger.trigger` | Entry point — enqueues Queueable on Lead insert |
| `CDM_LeadResponseQueueable.cls` | **Primary** async processor — email + SMS on new leads |
| `CDM_LeadEmailService.cls` | Sends HTML welcome email via SF Messaging API |
| `CDM_TwilioSMSService.cls` | HTTP callout to Twilio REST API for SMS |
| `CDM_InboundLeadEmailHandler.cls` | Parses inbound emails → creates Leads |
| `CDM_LeadResponseOrchestrator.cls` | **DEAD CODE** — old @future version, no longer called |

## Objects & Fields

### Lead (standard object — extended)
| Field | API Name | Type |
|-------|----------|------|
| Project Description | CDM_Project_Description__c | TextArea |
| Auto-Email Sent | CDM_Email_Sent__c | Checkbox |
| Auto-SMS Sent | CDM_SMS_Sent__c | Checkbox |
| Auto-Response Sent | CDM_Auto_Response_Sent__c | Checkbox |

### CDM_Settings__mdt (custom metadata type)
| Field | API Name | Current Value |
|-------|----------|---------------|
| Twilio Account SID | Twilio_Account_SID__c | [redacted — stored in CDM_Settings.CDM_Config.md-meta.xml] |
| Twilio Auth Token | Twilio_Auth_Token__c | [redacted] |
| Twilio From Number | Twilio_From_Number__c | +18303106247 |
| Calendly URL | Calendly_URL__c | https://calendly.com/cdmcoatings/new-meeting |
| Company Email | Company_Email__c | cdmcoatings@gmail.com |

## Layouts
| File | Purpose |
|------|---------|
| `Lead-CDM Coatings Lead Layout` | Clean layout for CDM use: Lead Info, Project Details, Auto-Response Tracking |
| `Lead-Lead Layout` | Standard org layout (retrieved for reference) |

## Integrations Map
```
cdmcoatings@gmail.com
        │
        ▼
    [Zapier]  ←── OAuth connected, Formatter step extracts phone
        │           Filter: blocks noreply/no-reply senders
        ▼
[Salesforce Lead]
        │
        ▼
[CDM_LeadTrigger]
        │
        ▼
[CDM_LeadResponseQueueable]
        ├── [CDM_LeadEmailService] → SF Messaging → Customer inbox
        └── [CDM_TwilioSMSService] → api.twilio.com → Customer phone
                                         (from: +18303106247)

Meta Business Suite (Facebook Lead Ads)
        │
        └── [TBD: Native SF integration or Zapier Facebook Lead Ads trigger]
```

## Remote Sites
| Name | URL | Purpose |
|------|-----|---------|
| Twilio_API | https://api.twilio.com | Outbound SMS callouts |

## Email Services
| Name | Class | Address |
|------|-------|---------|
| CDM Inbound Lead Service | CDM_InboundLeadEmailHandler | cdm_inbound_lead_service@1hfbx19izaihw1flyuhp9l57lw4w6gsfr7hj5ng99flgjwoihv.gl-rxsikuah.can98.apex.salesforce.com |
