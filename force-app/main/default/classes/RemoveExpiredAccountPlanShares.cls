global class RemoveExpiredAccountPlanShares implements Database.Batchable<SObject>, Database.Stateful {

    // Start method for querying the relevant records
    global Database.QueryLocator start(Database.BatchableContext BC) {
        // Get the current date
        Date today = Date.today();

        // Query for Account_Plan_vod__c records where the End_Date_vod__c has passed
        return Database.getQueryLocator(
            'SELECT Id FROM Account_Plan_vod__c WHERE End_Date_MRK__c <= :today'
        );
    }

    // Execute method to handle each batch of records
    global void execute(Database.BatchableContext BC, List<SObject> scope) {
        List<Id> accountPlanIds = new List<Id>();

        // Collect the IDs of the Account_Plan_vod__c records
        for (SObject obj : scope) {
            accountPlanIds.add((Id)obj.get('Id'));
        }

        // Remove Account_Plan_Share records
        List<Account_Plan_vod__Share> sharesToDelete = [
            SELECT Id
            FROM Account_Plan_vod__Share
            WHERE RowCause = 'Veeva_Account_Plan_Sharing_vod__c' 
            AND ParentId IN :accountPlanIds
        ];
        
        if (!sharesToDelete.isEmpty()) {
            delete sharesToDelete;
        }

        // Clear Access_vod__c field in Account_Team_Member__c records
        List<Account_Team_Member_vod__c> teamMembersToUpdate = [
            SELECT Id, Access_vod__c
            FROM Account_Team_Member_vod__c
            WHERE Account_Plan_vod__c IN :accountPlanIds
        ];

        for (Account_Team_Member_vod__c member : teamMembersToUpdate) {
            member.Access_vod__c = null; // Clear the Access_vod__c field
        }

        if (!teamMembersToUpdate.isEmpty()) {
            update teamMembersToUpdate;
        }
    }

    // Finish method for post-processing
    global void finish(Database.BatchableContext BC) {
        // Optionally, send an email notification or log the completion
        // Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        // mail.setSubject('Batch Process Completed');
        // mail.setPlainTextBody('The batch process for clearing expired Account Plan Shares is complete.');
        // Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
}