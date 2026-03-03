public with sharing class PreCallContextService {

    /**
     * Wrapper class used by Agentforce
     */
    public class PreCallContextWrapper {
        @AuraEnabled public String contactName;
        @AuraEnabled public String contactTitle;
        @AuraEnabled public String contactEmail;
        @AuraEnabled public String accountName;

        @AuraEnabled public List<String> openOpportunities;
        @AuraEnabled public List<String> openCases;
        @AuraEnabled public List<String> recentActivities;
    }

    /**
     * Agentforce Action method
     */
    @AuraEnabled
    public static PreCallContextWrapper fetchPreCallContext(Id contactId) {

        PreCallContextWrapper result = new PreCallContextWrapper();

        // ---- Contact & Account ----
        Contact c = [
            SELECT Name, Title, Email, AccountId, Account.Name
            FROM Contact
            WHERE Id = :contactId
            LIMIT 1
        ];

        result.contactName  = c.Name;
        result.contactTitle = c.Title;
        result.contactEmail = c.Email;
        result.accountName  = c.Account != null ? c.Account.Name : null;

        // ---- Open Opportunities ----
        result.openOpportunities = new List<String>();
        if (c.AccountId != null) {
            for (Opportunity o : [
                SELECT Name, StageName, Amount, CloseDate
                FROM Opportunity
                WHERE AccountId = :c.AccountId
                AND IsClosed = false
                ORDER BY CloseDate ASC
                LIMIT 3
            ]) {
                result.openOpportunities.add(
                    o.Name + ' | Stage: ' + o.StageName + ' | Amount: $' + o.Amount
                );
            }
        }

        // ---- Open Cases ----
        result.openCases = new List<String>();
        for (Case cs : [
            SELECT Subject, Status, Priority
            FROM Case
            WHERE ContactId = :contactId
            AND Status != 'Closed'
            ORDER BY CreatedDate DESC
            LIMIT 3
        ]) {
            result.openCases.add(
                cs.Subject + ' | Status: ' + cs.Status
            );
        }

        // ---- Recent Activities ----
        result.recentActivities = new List<String>();
        for (Task t : [
            SELECT Subject, ActivityDate, Type
            FROM Task
            WHERE WhoId = :contactId
            ORDER BY ActivityDate DESC
            LIMIT 5
        ]) {
            result.recentActivities.add(
                t.Subject + ' | ' + String.valueOf(t.ActivityDate)
            );
        }

        return result;
    }
}