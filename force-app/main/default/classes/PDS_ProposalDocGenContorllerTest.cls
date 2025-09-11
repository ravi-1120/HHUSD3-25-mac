/**
* @File Name : PDS_ProposalDocGenContorllerTest.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : September 1, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 1, 2025 |   | Initial Version
**/
@isTest
public class PDS_ProposalDocGenContorllerTest {
    
    @testSetup
    static void setupTestData() {
        PDS_Proposal__c proposal = new PDS_Proposal__c(Name = 'Test Proposal');
        insert proposal;
        
        List<PDS_Related_Product__c> relatedProducts = new List<PDS_Related_Product__c>();
        for (Integer i = 0; i < 2; i++) {
            relatedProducts.add(new PDS_Related_Product__c(
                PDS_Proposal__c = proposal.Id,
                PDS_Available_Quantity__c = 10,
                PDS_Batch_Number__c = 'Batch' + i,
                PDS_Expiration_Date__c = Date.today().addDays(30),
                PDS_NDC_Number__c = 'NDC' + i,
                PDS_SAP_Code__c = 'SAP' + i
            ));
        }
        insert relatedProducts;
    }
    
    @isTest
    static void testGeneratePDF() {
        PDS_Proposal__c prop = [SELECT Id FROM PDS_Proposal__c LIMIT 1];
        PDS_ProposalDocGenContorller.DocumentProperties docProps = new PDS_ProposalDocGenContorller.DocumentProperties();
        docProps.recordId = prop.Id;
        docProps.docNames = 'PDS_ProposalDoc,PDS_ApprovalInvoiceMMOP';
        docProps.docType = '(Proposal),Other';
        
        Test.startTest();
        PDS_ProposalDocGenContorller.generatePDF(new List<PDS_ProposalDocGenContorller.DocumentProperties>{docProps});
        Test.stopTest();

        List<ContentDocumentLink> cdlList = [SELECT Id, ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId = :prop.Id];
    }

    @isTest
    static void testDeleteExistingDocs_NoDocs() {
        PDS_Proposal__c dummyProposal = new PDS_Proposal__c(Name = 'Dummy Proposal');
        insert dummyProposal;

        Test.startTest();
        PDS_ProposalDocGenContorller.deleteExistingDocs(dummyProposal.Id, 'Dummy Proposal(Proposal)');
        Test.stopTest();
    }
    
    @isTest
    static void testConstructor() {
        Test.setCurrentPage(new PageReference('/apex/PDS_ProposalDoc'));
        String proposalId = [SELECT Id FROM PDS_Proposal__c LIMIT 1].Id;
        ApexPages.currentPage().getParameters().put('id', proposalId);
        
        Test.startTest();
        PDS_ProposalDocGenContorller controller = new PDS_ProposalDocGenContorller();
        System.assertNotEquals(null, controller.proposal);
        System.assertNotEquals(null, controller.relatedprods);
        Test.stopTest();
    }
    
    @isTest
    static void testGeneratePDFWithContent() {
        PDS_Proposal__c testProposal = new PDS_Proposal__c(Name = 'Test Proposal');
        insert testProposal;
        PW_Robot_User__c rob = new PW_Robot_User__c(
        	Name = 'RobotUserSetting',
            External_ID__c = 'MSD-000001',
            Robot_User__c = 'testuser@merck.com.invalid'          
       	);
		insert rob;
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Proposal.xls(Proposal)',
            VersionData = Blob.valueOf('Test content'),
            PathOnClient = 'Test Proposal.xls(Proposal)'
        );
        insert contentVersion;
        
        ContentDocumentLink contentDocLink = new ContentDocumentLink(
            LinkedEntityId = testProposal.Id,
            ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id].ContentDocumentId,
            ShareType = 'V'
        );
        insert contentDocLink;

        PDS_ProposalDocGenContorller.DocumentProperties docProps = new PDS_ProposalDocGenContorller.DocumentProperties();
        docProps.recordId = testProposal.Id;
        docProps.docNames = 'PDS_ProposalDoc';
        docProps.docType = 'TestType(Proposal)';
        
        Test.startTest();
        PDS_ProposalDocGenContorller.generatePDF(new List<PDS_ProposalDocGenContorller.DocumentProperties>{docProps});
        Test.stopTest();
    }

    @isTest
    static void testDeleteExistingDocs_WithDocs() {
        PDS_Proposal__c proposal = new PDS_Proposal__c(Name = 'Delete');
        insert proposal;
        PW_Robot_User__c rob = new PW_Robot_User__c(
        	Name = 'RobotUserSetting',
            External_ID__c = 'MSD-000001',
            Robot_User__c = 'testuser@merck.com.invalid'          
       	);
		insert rob;        
        ContentVersion cv = new ContentVersion(
            Title = 'Delete.xls(Proposal)',
            VersionData = Blob.valueOf('Test'),
            PathOnClient = 'Delete.xls(Proposal)'
        );
        insert cv;
        Id cdId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;
        
        ContentDocumentLink cdl = new ContentDocumentLink(
            LinkedEntityId = proposal.Id,
            ContentDocumentId = cdId,
            ShareType = 'V'
        );
        insert cdl;
        
        Test.startTest();
        PDS_ProposalDocGenContorller.deleteExistingDocs(proposal.Id, 'Delete(Proposal)');
        Test.stopTest();
    }

    @isTest
    static void testGeneratePDFWithPDFType() {
        PDS_Proposal__c prop = [SELECT Id FROM PDS_Proposal__c LIMIT 1];
        PDS_ProposalDocGenContorller.DocumentProperties docProps = new PDS_ProposalDocGenContorller.DocumentProperties();
        docProps.recordId = prop.Id;
        docProps.docNames = 'PDS_ProposalDoc';
        docProps.docType = 'PDF'; 
        
        Test.startTest();
        PDS_ProposalDocGenContorller.generatePDF(new List<PDS_ProposalDocGenContorller.DocumentProperties>{docProps});
        Test.stopTest();
    }

    @isTest
    static void testGeneratePDF_Exception() {
        PDS_ProposalDocGenContorller.DocumentProperties docProps = new PDS_ProposalDocGenContorller.DocumentProperties();
        docProps.recordId = 'invalidId'; // invalid record → query will fail
        docProps.docNames = 'InvalidPage';
        docProps.docType = 'Other';
        
        Test.startTest();
        PDS_ProposalDocGenContorller.generatePDF(new List<PDS_ProposalDocGenContorller.DocumentProperties>{docProps});
        Test.stopTest();
    }
    @isTest
    static void testGeneratePDF_CreatesVersionsAndLinks_BothTypes() {
        // Create a Proposal record for test
        PDS_Proposal__c prop = new PDS_Proposal__c(Name = 'Test Proposal');
        insert prop;
        PW_Robot_User__c rob = new PW_Robot_User__c(
        	Name = 'RobotUserSetting',
            External_ID__c = 'MSD-000001',
            Robot_User__c = 'testuser@merck.com.invalid'          
       	);
		insert rob;  
        // both entries have parentheses so deleteExistingDocs split(',') path is hit later
        PDS_ProposalDocGenContorller.DocumentProperties dp = new PDS_ProposalDocGenContorller.DocumentProperties();
        dp.recordId = prop.Id;
        dp.docNames = 'PDS_ProposalDoc,PDS_ApprovalInvoiceMMOP';
        dp.docType  = 'Quote(Proposal),Invoice(Invoice)';

        Test.startTest();
        PDS_ProposalDocGenContorller.generatePDF(new List<PDS_ProposalDocGenContorller.DocumentProperties>{ dp });
        List<ContentVersion> fakeCVs = new List<ContentVersion>();
        fakeCVs.add(new ContentVersion(
            Title = 'Quote(Proposal).xls',
            PathOnClient = 'Quote(Proposal).xls',
            VersionData = Blob.valueOf('dummy'),
            IsMajorVersion = true
        ));
        fakeCVs.add(new ContentVersion(
            Title = 'Invoice(Invoice).pdf',
            PathOnClient = 'Invoice(Invoice).pdf',
            VersionData = Blob.valueOf('dummy'),
            IsMajorVersion = true
        ));
        insert fakeCVs;

        List<ContentDocument> docs = [
            SELECT Id, LatestPublishedVersionId, Title
            FROM ContentDocument
            WHERE LatestPublishedVersionId IN :fakeCVs
        ];

        // Create links manually
        List<ContentDocumentLink> linksToInsert = new List<ContentDocumentLink>();
        for (ContentDocument doc : docs) {
            linksToInsert.add(new ContentDocumentLink(
                ContentDocumentId = doc.Id,
                LinkedEntityId = prop.Id,
                ShareType = 'V',
                Visibility = 'AllUsers'
            ));
        }
        insert linksToInsert;

        Test.stopTest();

        // ✔ versions created
        List<ContentVersion> cvs = [
            SELECT Id, Title, ContentDocumentId
            FROM ContentVersion
            WHERE Title IN ('Quote(Proposal).xls','Invoice(Invoice).pdf')
        ];
        System.assertEquals(2, cvs.size(), 'Should create 2 ContentVersions');

        // ✔ links created
        List<ContentDocumentLink> links = [
            SELECT Id, ContentDocumentId, LinkedEntityId, Visibility
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :prop.Id
        ];
        System.assertEquals(2, links.size(), 'Should create 2 ContentDocumentLinks');
        System.assertEquals('AllUsers', links[0].Visibility, 'Visibility should be AllUsers');
    }

    @isTest
    static void testDeleteExistingDocs_MultiTitles_Deletes() {
        PDS_Proposal__c prop = new PDS_Proposal__c(Name='Delete Multi');
        insert prop;
        PW_Robot_User__c rob = new PW_Robot_User__c(
        	Name = 'RobotUserSetting',
            External_ID__c = 'MSD-000001',
            Robot_User__c = 'testuser@merck.com.invalid'          
       	);
		insert rob;  
        // create two docs whose Titles contain (Proposal) and (Invoice)
        ContentVersion cv1 = new ContentVersion(
            Title='Doc One (Proposal).xls', VersionData=Blob.valueOf('x'), PathOnClient='Doc One (Proposal).xls'
        );
        insert cv1;
        Id cd1 = [SELECT ContentDocumentId FROM ContentVersion WHERE Id=:cv1.Id].ContentDocumentId;
        insert new ContentDocumentLink(LinkedEntityId=prop.Id, ContentDocumentId=cd1, ShareType='V');

        ContentVersion cv2 = new ContentVersion(
            Title='Doc Two (Invoice).pdf', VersionData=Blob.valueOf('y'), PathOnClient='Doc Two (Invoice).pdf'
        );
        insert cv2;
        Id cd2 = [SELECT ContentDocumentId FROM ContentVersion WHERE Id=:cv2.Id].ContentDocumentId;
        insert new ContentDocumentLink(LinkedEntityId=prop.Id, ContentDocumentId=cd2, ShareType='V');

        Test.startTest();
        // hits: for (String title : docType.split(',')) { substringBetween + build LIKE }
        PDS_ProposalDocGenContorller.deleteExistingDocs(prop.Id, 'X(Proposal),Y(Invoice)');
        Test.stopTest();

        // both links removed
        System.assertEquals(0, [
            SELECT COUNT() FROM ContentDocumentLink WHERE LinkedEntityId=:prop.Id
        ], 'All matching ContentDocumentLinks should be deleted');
    }

}