/**
* @File Name : PDS_EntityDonationControllerTest.cls
* @Description :
* @Author : 
* @Last Modified By :
* @Last Modified On : April 8, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | October 8, 2024 |   | Initial Version
**/
@isTest
public class PDS_EntityDonationControllerTest {
  @isTest
    static void testGetLoginUrl() {
        Test.startTest();
        String result = PDS_EntityDonationController.getLoginUrl();
        Test.stopTest();
        System.debug('Login URL: ' + result);
        System.assertNotEquals(null, result, 'The login URL should not be null');
        System.assert(result.contains('client_id='), 'The URL should contain client_id');
        System.assert(result.contains('redirect_uri='), 'The URL should contain redirect_uri');
    }
    @isTest
    static void testGetPingFedConfig() {
        Test.startTest();
        MEDs_Pingfed_Config__mdt config = PDS_EntityDonationController.getPingFedConfig();
        Test.stopTest();

        System.debug('PingFed Config: ' + config);

        System.assertNotEquals(null, config, 'PingFed Config should not be null');
        System.assertNotEquals(null, config.Login_Service_URL__c, 'Login Service URL should not be null');
        System.assertNotEquals(null, config.Client_Id__c, 'Client ID should not be null');
        System.assertNotEquals(null, config.Redirect_URL__c, 'Redirect URL should not be null');
    }
    @isTest
    static void testFetchMetadataByRegion_ValidRegion() {
        String testRegion = 'NorthAmerica';
        Test.startTest();
        List<Entity__mdt> result = PDS_EntityDonationController.fetchMetadataByRegion(testRegion);
        Test.stopTest();
    }
    @IsTest
    static void testFetchMetadataByRegion_blankRegion() {
        Boolean exceptionThrown = false;
        try {
            PDS_EntityDonationController.fetchMetadataByRegion(null);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        System.assertEquals(true, exceptionThrown, 'Expected AuraHandledException to be thrown');
    }
  @IsTest
    static void testFetchMetadataByRegion_triggerExceptionForCatchBlock() {
        Boolean caught = false;
        try {
            Test.startTest();
            PDS_EntityDonationController.fetchMetadataByRegion('\uD83D\uDE80'); // 🚀
            Test.stopTest();
        } catch (AuraHandledException e) {
            caught = true;
        }
    }
    @isTest
    static void testParseDate() {
        
        String dateString1 = '12/31/2023';
        Date expectedDate1 = Date.newInstance(2023, 12, 31);
        Date parsedDate1 = PDS_EntityDonationController.parseDate(dateString1);
        
        String dateString2 = '2023-12-31';
        Date expectedDate2 = Date.newInstance(2023, 12, 31);
        Date parsedDate2 = PDS_EntityDonationController.parseDate(dateString2);
        
        String invalidDateString = 'invalid-date';
        Date parsedInvalidDate = PDS_EntityDonationController.parseDate(invalidDateString);
    }
 
   @isTest
    static void testSubmitDonationRequestWithAttachments() {
        User testUser = [SELECT Id, Username FROM User WHERE IsActive = true LIMIT 1];
        String recordTypeName = 'EDP';
        RecordType donationRequestRecordType = new RecordType(
            SObjectType = 'PDS_Donation_Request__c',
            DeveloperName = recordTypeName,
            Name = recordTypeName
        );
        
        RecordType lineItemRecordType = new RecordType(
            SObjectType = 'PDS_Product_Line_Item__c',
            DeveloperName = recordTypeName,
            Name = recordTypeName
        );
        // Step 1: Create a real Donation Request
        PDS_Donation_Request__c donationRequest = new PDS_Donation_Request__c(
            PDS_Donation_Request_Status__c = 'Draft'
        );
        insert donationRequest;

        // Mock file content
        //String mockFileContent = EncodingUtil.base64Encode(Blob.valueOf('This is a test file.'));
        
        // Step 2: Construct PDSDonationRequest object and serialize to JSON
        PDSDonationRequest req = new PDSDonationRequest();
        req.recordTypeName = 'EDP';
        req.reviewer = testUser.Username;
        req.approver = testUser.Username;
        req.donationReqId = donationRequest.Id; // Use the actual donation request ID
        req.department = 'Marketing';
        req.contactPerson = 'John Doe';
        req.contactPersonEmail = 'john.doe@example.com';
        req.donationRecepient = 'Test Recipient';
        req.country = 'India';
        req.orgType = 'Other';
        req.legalApp = 'Yes';
        req.comApp = 'Yes';
        req.influenceCheck = 'true';
        req.sponsoringDivisionCheckbox = 'true';
        req.prodHandling = 'Handling Info';
        req.pharmaco = 'I acknowledge and understand';
        req.dueDiligence = 'true';
        req.mdApp = 'Yes';
        req.mdApprover = testUser.Id;
        req.legalApprover = testUser.Id;
        req.compliance = testUser.Id;
        req.allApprovers = 'Yes';
        req.comments = 'Test Comments';
        req.uploadCompliance = 'VGhpcyBpcyBNRCBmaWxlLg==';  // Add mock file content here
        req.uploadCompliancename = 'compliance.pdf';  // Add mock file content here
        req.mdFile = 'TGVnYWwgZmlsZQ==';  // Add mock file content here
        req.mdFilename = 'md.pdf'; // Add mock file content here
        req.uploadLegal = 'TGVnYWwgZmlsZQ==';
        req.uploadLegalname = 'legal.pdf';
        req.uploadOtherFile = 'TGVnYWwgZmlsZQ==';
        req.uploadOtherFilename = 'other.pdf';
          List<PDSDonationRequest.ProductLineItem> productLineItems = new List<PDSDonationRequest.ProductLineItem>();
            PDSDonationRequest.ProductLineItem item = new PDSDonationRequest.ProductLineItem();
            item.name = 'Test Product';
            item.marketValue = '100';
            item.quantity = '2';
        	item.lineItemId = '';
        	item.size = '100Ms';
        	item.expirationDate = '2023-02-01';
            productLineItems.add(item);
        req.productLineItems = productLineItems;
        PDSDonationRequest.UserDetails userDetails = new PDSDonationRequest.UserDetails();
        userDetails.userEmail = 'test@example.com';
        userDetails.userName = 'Test User';
        req.userDetails = userDetails;

        String requestString = JSON.serialize(req);

	Test.startTest();
    PDS_EntityDonationController.submitDonationRequest(requestString);
	Test.stopTest();

	//Query to validate attachments.
	List<ContentDocumentLink> attachedFiles = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId=:donationRequest.Id];
	System.assertEquals(0,attachedFiles.size(),'Expected files not attached');
    }

}