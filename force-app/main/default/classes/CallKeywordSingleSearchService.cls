public with sharing class CallKeywordSingleSearchService {

    public class Request {
        @InvocableVariable(required=true)
        public String keyword;
    }

    public class Response {
        @InvocableVariable
        public String summary;
    }

    @InvocableMethod(label='Search Latest Call Summary by Keyword')
    public static List<Response> searchLatestCall(List<Request> requests) {

        List<Response> responses = new List<Response>();

        if (requests == null || requests.isEmpty()) {
            return responses;
        }

        List<String> keywords = new List<String>();
        for (Request req : requests) {
            if (String.isNotBlank(req.keyword)) {
                keywords.add(req.keyword.toLowerCase());
            }
        }

        if (keywords.isEmpty()) {
            for (Request req : requests) {
                Response res = new Response();
                res.summary = 'No keyword provided.';
                responses.add(res);
            }
            return responses;
        }

        List<Call_Interaction__c> recentCalls = [
            SELECT Id, Call_Summary__c, CreatedDate
            FROM Call_Interaction__c
            ORDER BY CreatedDate DESC
            LIMIT 100
        ];

        for (Request req : requests) {

            String keywordLower = req.keyword != null
                ? req.keyword.toLowerCase()
                : '';

            Call_Interaction__c matchedCall;

            for (Call_Interaction__c call : recentCalls) {

                if (call.Call_Summary__c != null &&
                    call.Call_Summary__c.toLowerCase().contains(keywordLower)) {

                    matchedCall = call;
                    break; 
                }
            }

            Response res = new Response();

            if (matchedCall != null) {
                res.summary =
                    'Date: ' + matchedCall.CreatedDate.format() +
                    '\nSummary: ' + matchedCall.Call_Summary__c;
            } else {
                res.summary =
                    'No call summary found for keyword: ' + req.keyword;
            }

            responses.add(res);
        }

        return responses;
    }
}