public with sharing class PostCallCRMSuggestionService {

    public class Request {
        @InvocableVariable(required=true)
        public Id callRecordId;
    }

    public class Response {
        @InvocableVariable
        public String suggestions;
    }

    @InvocableMethod(label='Generate Post-Call CRM Suggestions'
                     description='Generates suggested CRM updates from call transcript and summary')
   
    public static List<Response> generateSuggestions(List<Request> requests) {

        List<Response> responses = new List<Response>();
        if (requests == null || requests.isEmpty()) {
            return responses;
        }

        Call_Interaction__c callRec = [
            SELECT Call_Summary__c, Call_Transcript__c
            FROM Call_Interaction__c
            WHERE Id = :requests[0].callRecordId
            LIMIT 1
        ];

        String suggestionText =
            'Suggested CRM Updates:\n' +
            '- Review Contact title if discussed\n' +
            '- Update Opportunity amount if pricing mentioned\n' +
            '- Update Opportunity stage if deal progress discussed\n' +
            '- Create follow-up tasks from next steps\n\n' +
            'Call Summary:\n' + callRec.Call_Summary__c;

        for (Request req : requests) {
            Response res = new Response();
            res.suggestions = suggestionText;
            responses.add(res);
        }

        return responses;
    }
}