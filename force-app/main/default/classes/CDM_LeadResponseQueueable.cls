public class CDM_LeadResponseQueueable implements Queueable, Database.AllowsCallouts {

    private List<Id> leadIds;

    public CDM_LeadResponseQueueable(List<Id> leadIds) {
        this.leadIds = leadIds;
    }

    public void execute(QueueableContext context) {
        CDM_Settings__mdt settings = getSettings();
        if (settings == null) return;

        List<Lead> leads = [
            SELECT Id, FirstName, LastName, Email, Phone, Description
            FROM Lead
            WHERE Id IN :leadIds
            AND Email != null
        ];

        // Collect errors to log after all callouts are complete
        List<Task> errorTasks = new List<Task>();

        for (Lead lead : leads) {
            if (String.isNotBlank(lead.Email)) {
                try {
                    CDM_LeadEmailService.sendWelcomeEmail(
                        lead,
                        settings.Calendly_URL__c,
                        settings.Company_Email__c
                    );
                } catch (Exception e) {
                    errorTasks.add(makeErrorTask(lead.Id, 'Email', e.getMessage()));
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
                } catch (Exception e) {
                    errorTasks.add(makeErrorTask(lead.Id, 'SMS', e.getMessage()));
                }
            }
        }

        // All callouts done — now safe to do DML
        if (!errorTasks.isEmpty()) {
            insert errorTasks;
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

    private static Task makeErrorTask(Id leadId, String channel, String errorMsg) {
        return new Task(
            WhoId = leadId,
            Subject = 'Auto-Response Failed: ' + channel,
            Description = errorMsg,
            Status = 'Completed',
            Priority = 'High',
            ActivityDate = Date.today()
        );
    }
}
