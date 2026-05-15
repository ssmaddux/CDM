# Deployment Notes

## Target Org
- **Alias:** cdm-dev
- **Username:** sageadmin@sf.com
- **Org ID:** 00DgL00000RXSikUAH
- **Instance:** https://storm-db808a658434cc.my.salesforce.com
- **API Version:** 66.0 (org), 65.0 (project sourceApiVersion — update sfdx-project.json before prod deploy)

## Authentication
```bash
sf org login web --instance-url https://storm-db808a658434cc.my.salesforce.com --alias cdm-dev
sf org list  # verify Connected status
```

## Deploy Everything
```bash
sf project deploy start --source-dir force-app --target-org cdm-dev
```

## Deploy Specific Components
```bash
# Single class
sf project deploy start --metadata "ApexClass:CDM_LeadResponseQueueable" --target-org cdm-dev

# Single trigger
sf project deploy start --metadata "ApexTrigger:CDM_LeadTrigger" --target-org cdm-dev

# Custom metadata record (credentials)
sf project deploy start --metadata "CustomMetadata:CDM_Settings.CDM_Config" --target-org cdm-dev

# Layout
sf project deploy start --metadata "Layout:Lead-CDM Coatings Lead Layout" --target-org cdm-dev

# Lead custom fields
sf project deploy start \
  --metadata "CustomField:Lead.CDM_Project_Description__c" \
  --metadata "CustomField:Lead.CDM_Email_Sent__c" \
  --metadata "CustomField:Lead.CDM_SMS_Sent__c" \
  --metadata "CustomField:Lead.CDM_Auto_Response_Sent__c" \
  --target-org cdm-dev
```

## Check Deploy Status
```bash
sf project deploy report --job-id <DEPLOY_ID> --target-org cdm-dev
```

## Query Recent Leads
```bash
sf data query --query "SELECT Id, FirstName, LastName, Email, Phone, Description, CreatedDate FROM Lead ORDER BY CreatedDate DESC LIMIT 5" --target-org cdm-dev
```

## Check Custom Metadata Values
```bash
sf data query --query "SELECT Twilio_Account_SID__c, Calendly_URL__c, Company_Email__c FROM CDM_Settings__mdt LIMIT 1" --target-org cdm-dev
```

## Run Anonymous Apex (test email handler)
```bash
sf apex run --target-org cdm-dev <<'EOF'
Messaging.InboundEmail email = new Messaging.InboundEmail();
email.subject = 'Test Lead';
email.plainTextBody = 'Name: John Smith\nPhone: 512-555-1234\nProject: 20x20 garage floor';
email.fromName = 'John Smith';
Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
env.fromAddress = 'test@example.com';
CDM_InboundLeadEmailHandler handler = new CDM_InboundLeadEmailHandler();
Messaging.InboundEmailResult result = handler.handleInboundEmail(email, env);
System.debug('Success: ' + result.success + ' | Message: ' + result.message);
EOF
```

## Open Org Pages
```bash
sf org open --target-org cdm-dev  # home
sf org open --target-org cdm-dev --path "/lightning/o/Lead/list?filterName=All_Leads"  # leads list
sf org open --target-org cdm-dev --path "/lightning/setup/CustomMetadata/home"  # custom metadata
sf org open --target-org cdm-dev --path "/lightning/setup/EmailToApexFunction/home"  # email services
```

## Common Deployment Problems

### "admin operation already in progress"
Wait 30-60 seconds and retry. Org is processing a previous metadata change.

### "Cannot use field:Street in a layout"
Use `Address` (compound field) instead of `Street`, `City`, `State`, `PostalCode` individually in layout XML.

### Custom metadata Email field validation
Must be a valid email format. Use real placeholder like `leads@cdmcoatings.com` not `REPLACE_WITH_EMAIL`.

### Custom metadata Text field too long
Placeholder values like `REPLACE_WITH_TWILIO_PHONE_NUMBER` exceed field length limits. Use short placeholders like `+10000000000`.

### SOQL "No such column" on CDM custom fields
SOQL cache lag — fields exist (verify with Tooling API) but aren't queryable yet. Wait or use standard fields as fallback.

## Production Deployment Checklist
- [ ] Update `sourceApiVersion` in sfdx-project.json to match prod org API version
- [ ] Delete CDM_LeadResponseOrchestrator (dead code, replaced by Queueable)
- [ ] Upgrade Twilio trial to paid account
- [ ] Set up Salesforce verified sender for email deliverability
- [ ] Update CDM_Settings.CDM_Config with production Twilio credentials if different
- [ ] Assign CDM Coatings Lead Layout to all relevant profiles
- [ ] Add "Facebook", "Instagram", "Email" to Lead Source picklist values
