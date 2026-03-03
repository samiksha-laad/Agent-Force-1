public with sharing class CallSentimentSummaryService {

    /* ===============================
       Request Wrapper (future-ready)
       =============================== */
    public class Request {
        @InvocableVariable
        public Date fromDate;

        @InvocableVariable
        public Date toDate;
    }

    /* ===============================
       Response Wrapper
       =============================== */
    public class Response {
        @InvocableVariable
        public Integer positiveCount;

        @InvocableVariable
        public Integer neutralCount;

        @InvocableVariable
        public Integer negativeCount;

        @InvocableVariable
        public List<String> positiveSubjects;

        @InvocableVariable
        public List<String> negativeSubjects;
    }

    /* ===============================
       Invocable Method (Agentforce)
       =============================== */
    @InvocableMethod(label='Get Call Sentiment Summary')
    public static List<Response> getSentimentSummary(List<Request> requests) {

        Response res = new Response();
        res.positiveCount = 0;
        res.neutralCount  = 0;
        res.negativeCount = 0;
        res.positiveSubjects = new List<String>();
        res.negativeSubjects = new List<String>();

        // Optional date filters
        Date fromDate;
        Date toDate;

        if (requests != null && !requests.isEmpty()) {
            fromDate = requests[0].fromDate;
            toDate   = requests[0].toDate;
        }

        /* ===============================
           1️⃣ Aggregate counts (efficient)
           =============================== */
        String countQuery =
            'SELECT Call_Sentiment_Status__c sentiment, COUNT(Id) total ' +
            'FROM Call_Interaction__c ' +
            'WHERE Call_Sentiment_Status__c IN (\'Positive\', \'Neutral\', \'Negative\')';

        if (fromDate != null) {
            countQuery += ' AND CreatedDate >= :fromDate';
        }
        if (toDate != null) {
            countQuery += ' AND CreatedDate <= :toDate';
        }

        countQuery += ' GROUP BY Call_Sentiment_Status__c';

        for (AggregateResult ar : Database.query(countQuery)) {
            String sentiment = (String) ar.get('sentiment');
            Integer total    = (Integer) ar.get('total');

            if (sentiment == 'Positive') {
                res.positiveCount = total;
            } else if (sentiment == 'Neutral') {
                res.neutralCount = total;
            } else if (sentiment == 'Negative') {
                res.negativeCount = total;
            }
        }

        /* ===============================
           2️⃣ Fetch subjects (limited)
           =============================== */
        List<Call_Interaction__c> calls = [
            SELECT Subject__c, Call_Sentiment_Status__c
            FROM Call_Interaction__c
            WHERE Call_Sentiment_Status__c IN ('Positive', 'Negative')
            AND Subject__c != null
            ORDER BY CreatedDate DESC
            LIMIT 200
        ];

        for (Call_Interaction__c c : calls) {
            if (c.Call_Sentiment_Status__c == 'Positive') {
                res.positiveSubjects.add(c.Subject__c);
            } else if (c.Call_Sentiment_Status__c == 'Negative') {
                res.negativeSubjects.add(c.Subject__c);
            }
        }

        return new List<Response>{ res };
    }
}