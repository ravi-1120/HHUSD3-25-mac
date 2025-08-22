global class MSD_CORE_HEQ_CreateShadowContentDocBatch implements Database.Batchable<sObject>, Database.Stateful{

    private Id metadataRecordId;
    private Integer totalProcessed = 0;
    private Datetime jobStartTime;

    global Database.QueryLocator start(Database.BatchableContext BC) {
        jobStartTime = Datetime.now();

        MSD_CORE_HEQ_Portal_Setting__mdt metadata = [
            SELECT Id, MSD_CORE_HEQ_Sync_Where_Clause__c, MSD_CORE_HEQ_Last_Sync_Time__c 
            FROM MSD_CORE_HEQ_Portal_Setting__mdt 
            WHERE DeveloperName = 'MSD_CORE_Health_EQ_Portal'
            LIMIT 1
        ];
        metadataRecordId = metadata.Id;

        String baseQuery = 'SELECT Id, LatestPublishedVersionId, LastModifiedDate FROM ContentDocument';
        List<String> filters = new List<String>();

        if (metadata.MSD_CORE_HEQ_Last_Sync_Time__c != null) {
            Datetime syncThreshold = metadata.MSD_CORE_HEQ_Last_Sync_Time__c.addMinutes(-10);
            filters.add('LastModifiedDate >= ' + formatDatetimeForSOQL(syncThreshold));
        }

        if (String.isNotBlank(metadata.MSD_CORE_HEQ_Sync_Where_Clause__c)) {
            filters.add(metadata.MSD_CORE_HEQ_Sync_Where_Clause__c.trim());
        }

        String finalQuery = baseQuery + (filters.isEmpty() ? '' : ' WHERE ' + String.join(filters, ' AND '));
        return Database.getQueryLocator(finalQuery);
    }

    global void execute(Database.BatchableContext BC, List<sObject> scope) {
        List<ContentDocument> docs = (List<ContentDocument>) scope;
        totalProcessed += docs.size();
        MSD_CORE_HEQ_ReportingDataModelHelper.upsertShadowContentDocument(docs);
    }

    global void finish(Database.BatchableContext BC) {
        if (metadataRecordId != null) {
            updateLastSyncTime();
        }

        /*try {
            Datetime endTime = Datetime.now();
            String logMessage = 'Job: CreateShadowContentDocBatch' +
                                ' | Records Processed: ' + totalProcessed +
                                ' | Start: ' + jobStartTime.format('yyyy-MM-dd HH:mm:ss') +
                                ' | End: ' + endTime.format('yyyy-MM-dd HH:mm:ss');
            systemLogger(logMessage);
        } catch (Exception e) {
            System.debug('Failed to log batch details: ' + e.getMessage());
        }*/
    }

    private static void systemLogger(String logMessage){
        MSD_CORE_HEQ_System_Logger__c log = new MSD_CORE_HEQ_System_Logger__c();
        log.MSD_CORE_HEQ_Payload__c = logMessage;
        log.MSD_CORE_HEQ_Functionality__c = 'SCD Sync';
        log.MSD_CORE_HEQ_Status__c = 'Success';
        log.Executing_User__c = UserInfo.getUserId();
        insert log;
    }

    private String formatDatetimeForSOQL(Datetime dt) {
        return dt.format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'');
    }

    private static void updateLastSyncTime() {
        try {
            Metadata.CustomMetadata md = new Metadata.CustomMetadata();
            md.label = 'Health EQ Portal Settings';
            md.fullName = 'MSD_CORE_HEQ_Portal_Setting.MSD_CORE_Health_EQ_Portal';

            Metadata.CustomMetadataValue syncField = new Metadata.CustomMetadataValue();
            syncField.field = 'MSD_CORE_HEQ_Last_Sync_Time__c';
            syncField.value = Datetime.now();

            md.values.add(syncField);

            Metadata.DeployContainer mdContainer = new Metadata.DeployContainer();
            mdContainer.addMetadata(md);

            system.debug('mdContainer***'+mdContainer);
            Id jobId = Metadata.Operations.enqueueDeployment(mdContainer, null);
            system.debug('jobId***'+jobId);

        } catch (Exception e) {
            System.debug('Failed to update sync time: ' + e.getMessage());
        }
    }
}