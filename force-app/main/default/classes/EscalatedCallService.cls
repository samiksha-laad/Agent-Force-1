public with sharing class EscalatedCallService {

    // 👇 Dummy input to satisfy Agentforce
    public class Request {
        @InvocableVariable(required=false)
        public String dummyInput;
    }

    public class Response {
        @InvocableVariable(label='Escalated Call Count')
        public Integer escalatedCount;
    }

    @InvocableMethod(label='Get Escalated Call Count')
    public static List<Response> getEscalatedCalls(List<Request> requests) {

        Integer countResult = [
            SELECT COUNT()
            FROM Call_Interaction__c
            WHERE Customer_Esclation__c = true
        ];

        Response res = new Response();
        res.escalatedCount = countResult;

        return new List<Response>{ res };
    }
}