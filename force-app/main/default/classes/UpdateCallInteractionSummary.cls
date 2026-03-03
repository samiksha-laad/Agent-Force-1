public with sharing class UpdateCallInteractionSummary {

    @InvocableMethod(
        label='Update Call Interaction Summary'
        description='Updates the generated call summary on Call Interaction record'
    )
    public static void updateSummary(List<Request> requests) {

        List<Call_Interaction__c> recordsToUpdate = new List<Call_Interaction__c>();

        for (Request req : requests) {
            if (req.recordId != null && String.isNotBlank(req.summary)) {
                recordsToUpdate.add(new Call_Interaction__c(
                    Id = req.recordId,
                    Call_Summary__c = req.summary
                ));
            }
        }

        if (!recordsToUpdate.isEmpty()) {
            update recordsToUpdate;
        }
    }

    public class Request {
        @InvocableVariable(required=true)
        public Id recordId;

        @InvocableVariable(required=true)
        public String summary;
    }
}