public class CDM_LeadResponseOrchestrator {

    @future(callout=true)
    public static void processNewLeads(List<Id> leadIds) {
        CDM_Settings__mdt settings = getSettings();
        if (settings == null) return;

        List<Lead> leads = [
            SELECT Id, FirstName, LastName, Email, Phone, Description
            FROM Lead
            WHERE Id IN :leadIds
            AND Email != null
        ];

        List<Lead> toUpdate = new List<Lead>();

        for (Lead lead : leads) {
            Boolean emailSent = false;
            Boolean smsSent = false;

            if (String.isNotBlank(lead.Email)) {
                try {
                    CDM_LeadEmailService.sendWelcomeEmail(
                        lead,
                        settings.Calendly_URL__c,
                        settings.Company_Email__c
                    );
                    emailSent = true;
                } catch (Exception e) {
                    logError(lead.Id, 'Email', e.getMessage());
                }
            }

            if (String.isNotBlank(lead.Phone)) {
                try {
                    String smsBody = CDM_TwilioSMSService.buildSMSMessage(
                        lead.FirstName,
                        settings.Calendly_URL__c
                    );
                    CDM_TwilioSMSService.sendSMS(
                        lead.Phone,
                        smsBody,
                        settings.Twilio_Account_SID__c,
                        settings.Twilio_Auth_Token__c,
                        settings.Twilio_From_Number__c
                    );
                    smsSent = true;
                } catch (Exception e) {
                    logError(lead.Id, 'SMS', e.getMessage());
                }
            }

            toUpdate.add(new Lead(
                Id = lead.Id
            ));
        }

        if (!toUpdate.isEmpty()) {
            update toUpdate;
        }
    }

    private static CDM_Settings__mdt getSettings() {
        List<CDM_Settings__mdt> records = [
            SELECT Twilio_Account_SID__c, Twilio_Auth_Token__c, Twilio_From_Number__c,
                   Calendly_URL__c, Company_Email__c
            FROM CDM_Settings__mdt
            LIMIT 1
        ];
        return records.isEmpty() ? null : records[0];
    }

    private static void logError(Id leadId, String channel, String errorMsg) {
        Task errorTask = new Task(
            WhoId = leadId,
            Subject = 'Auto-Response Failed: ' + channel,
            Description = errorMsg,
            Status = 'Completed',
            Priority = 'High',
            ActivityDate = Date.today()
        );
        insert errorTask;
    }
}
