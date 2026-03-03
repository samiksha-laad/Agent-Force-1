public with sharing class KeywordSearchService {
    
    public class Request {
        @InvocableVariable(required=true)
        public String keyword;
    }
    
    public class Response {
        @InvocableVariable
        public String summary;
    }
    
    @InvocableMethod(label='Search Salesforce by Keyword')
    public static List<Response> searchByKeyword(List<Request> requests) {
        
        List<Response> responses = new List<Response>();
        
        for(Request req : requests){
            
            String key = '%' + req.keyword + '%';
            
            List<Call_Interaction__c> callInteractionList = [SELECT Subject__c FROM Call_Interaction__c WHERE Subject__c LIKE :key Limit 1];

            
            String resultText = 'Keyword: ' + req.keyword + '\n';
            
            for(Call_Interaction__c callInt : callInteractionList){
                resultText += 'Call Interaction: ' + callInt.Subject__c + ' (' + callInt.Subject__c + ')\n';
            }
            
            Response res = new Response();
            res.summary = resultText;
            
            responses.add(res);
        }
        
        return responses;
    }
}