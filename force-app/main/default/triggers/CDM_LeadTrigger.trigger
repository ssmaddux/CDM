trigger CDM_LeadTrigger on Lead (after insert) {
    List<Id> newLeadIds = new List<Id>();
    for (Lead lead : Trigger.new) {
        if (String.isNotBlank(lead.Email)) {
            newLeadIds.add(lead.Id);
        }
    }
    if (!newLeadIds.isEmpty()) {
        System.enqueueJob(new CDM_LeadResponseQueueable(newLeadIds));
    }
}
