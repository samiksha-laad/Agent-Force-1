public with sharing class CallSubjectSearchService {

    public class Request {
        @InvocableVariable(required=true)
        public String subject;
    }

    public class Response {
        @InvocableVariable
        public String summary;
    }

    @InvocableMethod(label='Search Call Summary By Subject')
    public static List<Response> searchBySubject(List<Request> requests) {

        List<Response> responses = new List<Response>();

        for(Request req : requests){

            Response res = new Response();

            if(String.isBlank(req.subject)){
                res.summary = 'Please provide a valid subject.';
                responses.add(res);
                continue;
            }

            List<Call_Interaction__c> calls = [
                SELECT Subject__c, Call_Summary__c, CreatedDate
                FROM Call_Interaction__c
                WHERE Subject__c = :req.subject
                ORDER BY CreatedDate DESC
                LIMIT 1
            ];

            if(!calls.isEmpty()){
                res.summary =
                    'Subject: ' + calls[0].Subject__c +
                    '\nDate: ' + calls[0].CreatedDate.format() +
                    '\nSummary: ' + calls[0].Call_Summary__c;
            } else {
                res.summary = 'No call found with subject: ' + req.subject;
            }

            responses.add(res);
        }

        return responses;
    }
}