/**
* @File Name : MSD_CORE_HEQ_SystemLoggerService.cls
* @Description :
* @Author : Gopi Chintamaneni (Focal CXM)
* @Last Modified By :
* @Last Modified On : May 15, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | May 4, 2025 |   | Initial Version
* 1.1 | May 15, 2025 |   | Modified logEvent method to be @future
**/

public without sharing class MSD_CORE_HEQ_SystemLoggerService {
    /**
     * Logs a system event to the MSD CORE HEQ System Logger object.
     *
     * @param functionality     'Print' or 'Sync'
     * @param logType           'Request', 'Response', or 'Error'
     * @param status            'Success', 'Failed', 'In Progress', etc.
     * @param payload           Optional status or error message
     * @param integrationSystem    Optional integration system 
     */
    @future
    public static void logEvent(
        String functionality,
        String logType,
        String status,
        String payload,
        String integrationSystem
    ) {
        if (String.isBlank(payload)) {
            System.debug('HEQLoggerService: Insufficient data, skipping log.');
            return;
        }

        try {
            // Create a new log entry
            MSD_CORE_HEQ_System_Logger__c log = new MSD_CORE_HEQ_System_Logger__c();
            log.MSD_CORE_HEQ_Functionality__c = functionality;
            log.MSD_CORE_HEQ_Log_Type__c = logType;
            log.MSD_CORE_HEQ_Status__c = status;
            log.Executing_User__c = UserInfo.getUserId();
            log.MSD_CORE_HEQ_Payload__c = truncateToFieldLimit(payload, MSD_CORE_HEQ_System_Logger__c.MSD_CORE_HEQ_Payload__c);
            log.MSD_CORE_HEQ_Integration_System__c = truncateToFieldLimit(integrationSystem, MSD_CORE_HEQ_System_Logger__c.MSD_CORE_HEQ_Integration_System__c);

            insert log;

            if(status == 'Failed' && String.isNotBlank(System.Label.HEQ_Error_Logger_Email) && (functionality == 'Share Collection - shareCollectionMethod' || functionality == 'Share Collection - sendRegistrationInvite')) {
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setToAddresses(new String[] { System.Label.HEQ_Error_Logger_Email });
                email.setSaveAsActivity(false);
                email.setSubject('Error occurred while sharing the Collection');
                email.setHtmlBody('Hi Team, </br> An Error occured when user '+UserInfo.getUserId()+' was sharing the collection. Please check the logs '+log.id+'. </br> Thanks');
                Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{email});
            }

        } catch (DmlException dmlEx) {
            System.debug('HEQLoggerService DML Error: ' + dmlEx.getMessage());
        } catch (Exception ex) {
            System.debug('HEQLoggerService Unexpected Error: ' + ex.getMessage());
        }
    }

    /**
     * Truncates input string to the max length defined by the field's metadata.
     */
    private static String truncateToFieldLimit(String input, SObjectField field) {
        if (String.isBlank(input)) return null;
        Integer maxLength = field.getDescribe().getLength();
        return input.length() > maxLength ? input.substring(0, maxLength) : input;
    }
}