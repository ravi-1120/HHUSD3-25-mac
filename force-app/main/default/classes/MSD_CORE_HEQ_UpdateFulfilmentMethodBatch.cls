/**
* @File Name : MSD_CORE_HEQ_UpdateFulfilmentMethodBatch.cls
* @Description : This class is used to update fulfilment methods of personalized resources post customization
* @Author : FocalCXM
* @Last Modified By : Gopi Chintamaneni
* @Last Modified On : July 15, 2025
* @Modification Log :
**/
public class MSD_CORE_HEQ_UpdateFulfilmentMethodBatch implements Database.Batchable<sObject>, Database.Stateful {

    private Map<Id, String> cvIdToFulfillmentMethodMap;
    private List<String> failureMessages = new List<String>();
    private Set<Id> failedRecordIds = new Set<Id>();
    private Datetime startTime;
    private Integer totalProcessed = 0;

    public MSD_CORE_HEQ_UpdateFulfilmentMethodBatch(Map<Id, String> inputMap) {
        this.cvIdToFulfillmentMethodMap = inputMap;
        this.startTime = Datetime.now();
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, MSD_CORE_HEQ_Parent_Template_Id__c, MSD_CORE_Fulfillment_Method__c
            FROM ContentVersion
            WHERE Id IN :cvIdToFulfillmentMethodMap.keySet()
        ]);
    }

    public void execute(Database.BatchableContext bc, List<ContentVersion> scope) {
        totalProcessed += scope.size();

        for (ContentVersion cv : scope) {
            if (cvIdToFulfillmentMethodMap.containsKey(cv.Id)) {
                cv.MSD_CORE_Fulfillment_Method__c = cvIdToFulfillmentMethodMap.get(cv.Id);
            }
        }

        Database.SaveResult[] results = Database.update(scope, false);
        for (Integer i = 0; i < results.size(); i++) {
            if (!results[i].isSuccess()) {
                ContentVersion failedCV = scope[i];
                failedRecordIds.add(failedCV.Id);
                for (Database.Error err : results[i].getErrors()) {
                    failureMessages.add('Record Id: ' + failedCV.Id + ' - Error: ' + err.getMessage());
                }
            }
        }
    }

    public void finish(Database.BatchableContext bc) {
        Datetime endTime = Datetime.now();

        Integer totalFailed = failedRecordIds.size();
        String status = (totalFailed > 0) ? 'Failed' : 'Success';

        String logMessage = 
            'ContentVersion Fulfillment Update Batch Log\n' +
            '----------------------------------------------\n' +
            'Start Time: ' + String.valueOf(startTime) + '\n' +
            'End Time: ' + String.valueOf(endTime) + '\n' +
            'Total Records Processed: ' + totalProcessed + '\n' +
            'Total Failed Records: ' + totalFailed + '\n';

        if (totalFailed > 0) {
            List<String> failedIdStrings = new List<String>();
			for (Id recordId : failedRecordIds) {
				failedIdStrings.add(String.valueOf(recordId));
			}
			logMessage += 'Failed Record IDs:\n' + String.join(failedIdStrings, ', ') + '\n\n';
            logMessage += 'Detailed Errors:\n' + String.join(failureMessages, '\n');
        } else {
            logMessage += 'All records updated successfully.';
        }

		try {
			MSD_CORE_HEQ_System_Logger__c log = new MSD_CORE_HEQ_System_Logger__c();
			log.MSD_CORE_HEQ_Payload__c = logMessage;
			log.MSD_CORE_HEQ_Functionality__c = 'Update Fulfillment Method';
			log.MSD_CORE_HEQ_Status__c = status;
			log.Executing_User__c = UserInfo.getUserId();
			insert log;
		} catch (Exception ex) {
			System.debug('Failed to insert system log: ' + ex.getMessage());
		}
    }
}