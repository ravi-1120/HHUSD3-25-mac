@isTest
public class MSD_CORE_HEQ_DesignMetadataTest {

    @isTest
    static void testOnAfterUpdate() {
        // Setup test data
        MSD_CORE_HEQ_Design_Metadata__c designMetadata = new MSD_CORE_HEQ_Design_Metadata__c(
            MSD_CORE_Status__c = 'PUBLISHED'
        );
        insert designMetadata;

        MSD_CORE_HEQ_Template_File_Metadata__c templateFileMetadata = new MSD_CORE_HEQ_Template_File_Metadata__c(
            MSD_CORE_Parent_Template__c = designMetadata.Id,
            MSD_CORE_HEQ_Design_Metadata__c = designMetadata.Id,
            MSD_CORE_Status__c = 'PUBLISHED',
            MSD_CORE_HEQ_Type__c = 'MASTER'
        );
        insert templateFileMetadata;

        ContentVersion contentVersion = new ContentVersion(
            MSD_CORE_HEQ_Associated_Template__c = templateFileMetadata.Id,
            MSD_CORE_Status__c = 'PUBLISHED'
        );
        insert contentVersion;

        // Prepare old and new maps for update simulation
        MSD_CORE_HEQ_Design_Metadata__c updatedDesignMetadata = [SELECT Id, MSD_CORE_Status__c FROM MSD_CORE_HEQ_Design_Metadata__c WHERE Id = :designMetadata.Id LIMIT 1];
        updatedDesignMetadata.MSD_CORE_Status__c = 'EXPIRED';
        update updatedDesignMetadata;

        // Call the trigger method
        Test.startTest();
        MSD_CORE_HEQ_DesignMetadataHandler.onAfterUpdate(
            new Map<Id, MSD_CORE_HEQ_Design_Metadata__c>{ designMetadata.Id => designMetadata },
            new Map<Id, MSD_CORE_HEQ_Design_Metadata__c>{ updatedDesignMetadata.Id => updatedDesignMetadata }
        );
        Test.stopTest();

        // Assertions
        MSD_CORE_HEQ_Template_File_Metadata__c updatedTemplateFileMetadata = [SELECT MSD_CORE_Status__c FROM MSD_CORE_HEQ_Template_File_Metadata__c WHERE Id = :templateFileMetadata.Id LIMIT 1];
        System.assertEquals('EXPIRED', updatedTemplateFileMetadata.MSD_CORE_Status__c, 'The template file metadata status should be updated to EXPIRED');

        ContentVersion updatedContentVersion = [SELECT MSD_CORE_Status__c FROM ContentVersion WHERE Id = :contentVersion.Id LIMIT 1];
        System.assertEquals('Expired', updatedContentVersion.MSD_CORE_Status__c, 'The content version status should be updated to Expired');
    }
}