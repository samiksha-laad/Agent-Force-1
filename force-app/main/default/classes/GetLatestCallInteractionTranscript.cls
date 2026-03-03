public with sharing class GetLatestCallInteractionTranscript {

    @InvocableMethod(
        label='Get Latest Call Interaction Transcript'
        description='Fetches the most recently updated Call Interaction record with a transcript'
    )
    public static List<Response> fetchLatestTranscript(List<Request> requests) {

        List<Response> responses = new List<Response>();

        List<Call_Interaction__c> interactions = [
            SELECT Id, Call_Transcript__c 
            FROM Call_Interaction__c
            ORDER BY LastModifiedDate DESC
            LIMIT 1
        ];

        if (!interactions.isEmpty()) {
            Call_Interaction__c latestInteraction = interactions[0];

            Response res = new Response();
            res.recordId = latestInteraction.Id;
            res.transcript = latestInteraction.Call_Transcript__c ;

            responses.add(res);
        }

        return responses;
    }

    public class Request {
        @InvocableVariable
        public String input;
    }

    public class Response {
        @InvocableVariable
        public Id recordId;

        @InvocableVariable
        public String transcript;
    }
}