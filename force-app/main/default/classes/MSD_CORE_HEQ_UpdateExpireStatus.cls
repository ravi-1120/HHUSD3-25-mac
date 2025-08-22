/**
* @File Name : MSD_CORE_HEQ_UpdateExpireStatus.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : March 14, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | March 14, 2025 |   | Initial Version
**/

global class MSD_CORE_HEQ_UpdateExpireStatus implements Database.Batchable<SObject> {
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        String labelValues = System.Label.MSD_CORE_HEQ_ExpirationResource;  
        String idValues = System.Label.MSD_CORE_HEQ_ExpirationResourceId;  
        String integrationusername = System.Label.MSD_CORE_HEQ_Integration_Username;
        
        List<String> expirationTypes = new List<String>();
        List<String> expirationIds = new List<String>();
        for (String type : labelValues.split(',')) {
            expirationTypes.add('\'' + type.trim() + '\'');
        }

        for (String type : idValues.split(',')) {
            expirationIds.add('\'' + type.trim() + '\'');
        }
        
        String formattedValues = String.join(expirationTypes, ',');
        String formattedIdValues = String.join(expirationIds, ',');

        String query = 'SELECT Id, MSD_CORE_Status__c, MSD_CORE_Expiration_Date__c, MSD_CORE_Is_Active__c, ContentDocumentId' +
                       ' FROM ContentVersion ' +
                       ' WHERE MSD_CORE_Expiration_Date__c <= TODAY AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Status__c = \'Approved for Distribution\'' +
                       ' AND MSD_CORE_HEQ_Content_Type__c IN (' + formattedValues + ') ' +
                       ' AND CreatedBy.Username != \'' +integrationusername+ '\' ';
        
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<ContentVersion> records) {
        for (ContentVersion cv : records) {
            cv.MSD_CORE_Status__c = 'Expired';
            cv.MSD_CORE_Is_Active__c = false;
        }
        System.debug('records>>'+records);
        if (!records.isEmpty()) {
            Database.update(records, false);
        }
    }

    global void finish(Database.BatchableContext BC) {
        System.debug('Batch Job Completed.');
    }
}