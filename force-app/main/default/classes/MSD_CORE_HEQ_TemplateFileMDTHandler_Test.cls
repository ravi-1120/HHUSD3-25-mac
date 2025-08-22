@isTest
private class MSD_CORE_HEQ_TemplateFileMDTHandler_Test {
    @testSetup
    static void setupTestData() {
        // Retrieve an existing email template
        List<EmailTemplate> emailTemplates = [
            SELECT Id, DeveloperName FROM EmailTemplate LIMIT 1
        ]; 
        if (!emailTemplates.isEmpty()) {
            System.debug('Test Email Template found: ' + emailTemplates[0].DeveloperName);
        } else {
            System.debug('No existing Email Templates available for testing.');
        }

        // Retrieve an existing Org-Wide Email Address
        List<OrgWideEmailAddress> orgWideEmails = [
            SELECT Id, Address FROM OrgWideEmailAddress LIMIT 1
        ];
        if (!orgWideEmails.isEmpty()) {
            System.debug('Test Org-Wide Email found: ' + orgWideEmails[0].Address);
        } else {
            System.debug('No existing Org-Wide Emails available for testing.');
        }
    }

   /* @isTest
    static void testSendEmail() {
        // Ensure setup retrieved valid metadata
        List<EmailTemplate> emailTemplates = [SELECT Id, DeveloperName FROM EmailTemplate LIMIT 1];
        System.assert(!emailTemplates.isEmpty(), 'At least one email template should exist for testing.');
        
        List<OrgWideEmailAddress> orgWideEmails = [SELECT Id, Address FROM OrgWideEmailAddress LIMIT 1];
        System.assert(!orgWideEmails.isEmpty(), 'At least one Org-Wide Email Address should exist for testing.');

        // Use retrieved metadata IDs
        String templateId = emailTemplates[0].DeveloperName;
        String orgWideEmail = orgWideEmails[0].Address;

        // Test context
        MSD_CORE_HEQ_TemplateFileMDTHandler handler = new MSD_CORE_HEQ_TemplateFileMDTHandler();
        Test.startTest();
        
        handler.sendEmail(
            '123', // template_id
            'JOB001', // job_code
            templateId, // emailTemplateName
            orgWideEmail, // userEmail
            'Approved' // status
        );
        
        Test.stopTest();
    }*/
    
   /* @isTest
    static void testOnAfterUpdate() {
        
        
        MSD_CORE_HEQ_Design_Metadata__c designMetadata = new MSD_CORE_HEQ_Design_Metadata__c(
            Name = 'Test Design Metadata',
            MSD_CORE_Job_Code__c = 'US-10486'
        );
        insert designMetadata;

        MSD_CORE_HEQ_Template_File_Metadata__c tempFileMetadata = new MSD_CORE_HEQ_Template_File_Metadata__c(
            MSD_CORE_HEQ_Design_Metadata__c = designMetadata.Id,
            MSD_CORE_HEQ_Type__c = 'MASTER'
        );
        insert tempFileMetadata;

        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Content'
        );
       // insert contentVersion;

        designMetadata.MSD_CORE_Status__c = 'EXPIRED';
        update designMetadata;

        Test.startTest();

        Map<Id, MSD_CORE_HEQ_Design_Metadata__c> oldMap = new Map<Id, MSD_CORE_HEQ_Design_Metadata__c>();
        oldMap.put(designMetadata.Id, new MSD_CORE_HEQ_Design_Metadata__c(
            Id = designMetadata.Id
        ));

        Map<Id, MSD_CORE_HEQ_Design_Metadata__c> newMap = new Map<Id, MSD_CORE_HEQ_Design_Metadata__c>();
        newMap.put(designMetadata.Id, designMetadata);

        MSD_CORE_HEQ_DesignMetadataHandler.onAfterUpdate(oldMap, newMap);

        Test.stopTest();

        MSD_CORE_HEQ_Template_File_Metadata__c updatedTempFileMetadata = [
            SELECT Id, MSD_CORE_Status__c FROM MSD_CORE_HEQ_Template_File_Metadata__c WHERE Id = :tempFileMetadata.Id
        ];
        System.assertEquals('EXPIRED', updatedTempFileMetadata.MSD_CORE_Status__c, 'Template File Metadata status should be updated to EXPIRED.');

        // Verify that the Content Version record has been updated to 'Expired'
        //ContentVersion updatedContentVersion = [
        //    SELECT Id, MSD_CORE_Status__c FROM ContentVersion WHERE Id = :contentVersion.Id
        //];
        //System.assertEquals('Expired', updatedContentVersion.MSD_CORE_Status__c, 'Content Version status should be updated to Expired.');
    }*/
}