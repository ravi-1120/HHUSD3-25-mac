/**
* Component Name:      MSD_CORE_HEQ_PreviewControllerTest
* Created By:          Ravi Modi (Focal CXM)
* Created Date:        01st Aug 2024
* @description:        Test class of MSD_CORE_HEQ_PreviewController
*/

@isTest
public class MSD_CORE_HEQ_PreviewControllerTest {

    @testSetup
    static void setup() {
        User adminuser = new User(LastName = 'Userton',
                             FirstName='User',
                             Alias = 'usus',
                             Email = 'user.test@merck.com',
                             Username = Math.random() + '@' + Math.random(),
                             ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1].Id,
                             UserRoleId = [SELECT Id FROM UserRole WHERE Name = 'System Administrator' LIMIT 1].Id,
                             TimeZoneSidKey = 'GMT',
                             LanguageLocaleKey = 'en_US',
                             EmailEncodingKey = 'UTF-8',
                             LocaleSidKey = 'en_US',
                             ISActive = true
                            );
    	insert adminuser;
        
        User user1 = new User(
            FirstName='Test',
            LastName = 'AEUserrr',
            Alias = 'ndeb2e', 
            Email = 'test123@merck.com',
            Username = 'test1'+String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','')+'@merck.com',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'MRK - Account Exec'].Id,
            TimeZoneSidKey = 'GMT',
            LanguageLocaleKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LocaleSidKey = 'en_US'
        );
        insert user1;
        
    	String conId = '';
        String accId = '';
        System.runAs(adminuser) {
            Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
            insert vsc;
            Account acc1 = new Account(Name = 'Testing Account Name');
            insert acc1;
            Account acc = new Account(Name = 'Test Account');
            insert acc;
            accId = acc1.Id;
            Contact con = new Contact(FirstName = 'Test', LastName = 'LastName', AccountId = acc.Id, Email = 'Test1234@merck.com');
            insert con;
            conId = con.Id;
            
            
            Territory2Model territoryModel = [SELECT Id FROM Territory2Model LIMIT 1];
            Territory2Type territoryType = [SELECT Id FROM Territory2Type LIMIT 1];
            
            Territory2 territory = new Territory2();
            territory.Name = 'Test Territory';
            territory.Territory2ModelId = territoryModel.Id;
            territory.DeveloperName = 'Test_Territory';
            territory.Territory2TypeId = territoryType.Id; 
            insert territory;
            
            ObjectTerritory2Association obj = new ObjectTerritory2Association();
            obj.ObjectId = accId;
            obj.Territory2Id = territory.Id;
            obj.AssociationCause = 'Territory2Manual';
            insert obj;
            
            
            UserTerritory2Association us = new UserTerritory2Association();
            us.UserId = user1.Id;
            us.Territory2Id = territory.Id;
            insert us;
        }
        User userr = new User(
            FirstName='Test',
            LastName = 'User1234',
            Alias = 'ndebe',
            Email = 'test1234@merck.com',
            Username = 'test'+String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','')+'@merck.com',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'HEQ Customer'].Id,
            TimeZoneSidKey = 'GMT',
            LanguageLocaleKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LocaleSidKey = 'en_US',
            ContactId = conId
        );
        insert userr;


        PermissionSet permSet = [SELECT Id, Name FROM PermissionSet WHERE Name = 'MSD_CORE_HEQ_AE_Permissions_Set' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment(
            AssigneeId = user1.Id,
            PermissionSetId = permSet.Id
        );
        insert psa;
    }


    /**
    * @description: Cover getResourceData method
    * @return: void
    */
    @isTest
    static void testgetResourceData() {
        
        MSD_CORE_HEQ_Search_Category__c cat = new MSD_CORE_HEQ_Search_Category__c();
        cat.Name = 'Test';
        cat.MSD_CORE_HEQ_Order__c = 1;
        insert cat;
        
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];


        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'TestDocument.pdf';
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        cv.origin = 'H';
        cv.MSD_CORE_Status__c = 'Approved for Distribution';
        cv.MSD_CORE_Is_Active__c = true; 
        cv.MSD_CORE_Is_Thumbnail__c = false;
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
        
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = cat.Id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.Visibility = 'AllUsers';
        insert cdl;

        ContentDocumentLink cdl1 = new ContentDocumentLink();
        cdl1.LinkedEntityId = usrAE.Id;
        cdl1.ContentDocumentId = documents[0].Id;
        cdl1.Visibility = 'AllUsers';
        insert cdl1;

        ContentDocumentLink cdl2 = new ContentDocumentLink();
        cdl2.LinkedEntityId = usrC.AccountId;
        cdl2.ContentDocumentId = documents[0].Id;
        cdl2.Visibility = 'AllUsers';
        insert cdl2;
        
        Test.startTest();
        System.runAs(usrAE) { 
            MSD_CORE_HEQ_PreviewController.ResourceDataWrapper result = MSD_CORE_HEQ_PreviewController.getResourceData(cv.id);
            MSD_CORE_HEQ_PreviewController.ResourceDataWrapper result1 = MSD_CORE_HEQ_PreviewController.getResourceData(null);
            System.assertNotEquals(null, result, 'Result should not be null');
        }
        System.runAs(usrC) { 
            MSD_CORE_HEQ_PreviewController.ResourceDataWrapper result2 = MSD_CORE_HEQ_PreviewController.getResourceData(cv.id);
            System.assertNotEquals(null, result2, 'Result should not be null');
        }
        Test.stopTest();
    }
    
    /**
* @description: Cover getVersionData method
* @return: void
*/
    @isTest
    static void testGetVersionData() {
        MSD_CORE_HEQ_PreviewController controller = new MSD_CORE_HEQ_PreviewController();
        
        Test.startTest();
        String result = controller.getVersionData();
        Test.stopTest();
        
        System.assertEquals(null, result, 'Version data should be null or some expected value based on the logic');
    }
    
    /**
* @description: Helper method to create an Account for the test
*/
    
    static Account createAccount() {
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        
        Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
        insert vsc;
        
        Account account = new Account(Name = 'Test Account');
        insert account;
        return account;
    }
    
    /**
* @description: Test getContentVersionsByJobCode method for different user profiles
*/
    @isTest
    static void testGetContentVersionsByJobCode() {
        
        // Setup a customer profile user

        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];

        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;

        // Create ContentVersion records associated with the ContentDocument
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'TestDocument.pdf';
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        cv.origin = 'H';        
        cv.MSD_CORE_Status__c = 'Approved for Distribution';
        cv.MSD_CORE_Is_Active__c = true;
        Insert cv;

         // Create ContentVersion records associated with the ContentDocument
        ContentVersion cv1 = new ContentVersion();
        cv1.Title = 'Test Document';
        cv1.PathOnClient = 'TestDocument.pdf';
        cv1.VersionData = Blob.valueOf('Test Content');
        cv1.IsMajorVersion = true;
        cv1.origin = 'H';        
        cv1.MSD_CORE_Status__c = 'Approved for Distribution';
        cv1.MSD_CORE_Is_Active__c = true;
        Insert cv1;
        
        
        // Test as customer profile user
        System.runAs(usrC) {
            List<ContentVersion> versions = MSD_CORE_HEQ_PreviewController.getContentVersionsByJobCode('JobCode123');
        }

        // Test as AE profile user
        System.runAs(usrAE) {
            List<ContentVersion> aeVersions = MSD_CORE_HEQ_PreviewController.getContentVersionsByJobCode('JobCode123');
        }
    }
    
    /**
* @description: Test getContentVersionsByJobCode when no records are found
*/
    @isTest
    static void testGetContentVersionsByJobCodeNoRecords() {
        
        // Setup an AE profile user with no content versions
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        
        // Test as AE profile user with no content versions
        System.runAs(usrAE) {
            List<ContentVersion> versions = MSD_CORE_HEQ_PreviewController.getContentVersionsByJobCode('NonExistentJobCode');
            System.assertEquals(0, versions.size(), 'ContentVersions should be empty for non-existent job code');
        }
    }


    @isTest
    static void testGetDocumentToken() {
        // Setup mock data for the custom setting
        MSD_CORE_HEQ_Integration_Creds__c settingRecord = new MSD_CORE_HEQ_Integration_Creds__c(
            MSD_CORE_HEQ_Setting_Name__c = 'VVPM',
            MSD_CORE_HEQ_User_Name__c = 'dummyUser',
            MSD_CORE_HEQ_Password__c = 'dummyPassword',
            MSD_CORE_HEQ_Endpoint_URL__c = 'https://dummyapi.com'
        );
        insert settingRecord;

        // Test the actual method
        Test.startTest();
        
        // String documentId = '12345';
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;

        // Create ContentVersion records associated with the ContentDocument
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'TestDocument.pdf';
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        cv.origin = 'H';        
        cv.MSD_CORE_Status__c = 'Approved for Distribution';
        cv.MSD_CORE_Is_Active__c = true;
        cv.MSD_CORE_Doc_Id__c = '093849';
        Insert cv;

        try {
            String documentToken = MSD_CORE_HEQ_PreviewController.getDocumentToken(cv.MSD_CORE_Doc_Id__c);
            System.assertEquals('dummy_token_123', documentToken, 'The document token should match the expected value');
        } catch(Exception e) {
            System.debug('e>>>>'+e.getMessage() +'---' +e.getLineNumber());
        }

        
        Test.stopTest();

        // Assert the returned token
    }

    @isTest
    static void testgetSessionId() {
        // Set up the mock response for successful auth and document token retrieval

        MSD_CORE_HEQ_Integration_Creds__c settingRecord = new MSD_CORE_HEQ_Integration_Creds__c(
            MSD_CORE_HEQ_Setting_Name__c = 'AWS Presigned',
            MSD_CORE_HEQ_User_Name__c = 'dummyUser@merck.com',
            MSD_CORE_HEQ_Password__c = 'dummyPassword',
            MSD_CORE_HEQ_Endpoint_URL__c = 'https://test.salesforce.com/services/Soap/u/58.0'
        );
        insert settingRecord;

        // String documentId = '12345';
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;

        // Create ContentVersion records associated with the ContentDocument
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'TestDocument.pdf';
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        cv.origin = 'H';        
        cv.MSD_CORE_Status__c = 'Approved for Distribution';
        cv.MSD_CORE_Is_Active__c = true;
        cv.MSD_CORE_Doc_Id__c = '093849';
        Insert cv;

        Test.setMock(HttpCalloutMock.class, new HttpMockGenerateAuthTokenPreview());

        // Call the method to test
        Test.startTest();
        String result = MSD_CORE_HEQ_PreviewController.getSessionId();
        Test.stopTest();
    }

    @isTest
    static void testGetDocumentToken1() {
        // Set up the mock response for successful auth and document token retrieval

        MSD_CORE_HEQ_Integration_Creds__c settingRecord = new MSD_CORE_HEQ_Integration_Creds__c(
            MSD_CORE_HEQ_Setting_Name__c = 'VVPM',
            MSD_CORE_HEQ_User_Name__c = 'dummyUser@msd.com',
            MSD_CORE_HEQ_Password__c = 'dummyPassword',
            MSD_CORE_HEQ_Endpoint_URL__c = 'https://sb-msd-promomats.veevavault.com/api/v20.3'
        );
        insert settingRecord;

        // String documentId = '12345';
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;

        // Create ContentVersion records associated with the ContentDocument
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'TestDocument.pdf';
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        cv.origin = 'H';        
        cv.MSD_CORE_Status__c = 'Approved for Distribution';
        cv.MSD_CORE_Is_Active__c = true;
        cv.MSD_CORE_Doc_Id__c = '093849';
        Insert cv;

        Test.setMock(HttpCalloutMock.class, new HttpMockGenerateAuthTokenPreview());

        // Call the method to test
        Test.startTest();
        String result = MSD_CORE_HEQ_PreviewController.getDocumentToken(cv.MSD_CORE_Doc_Id__c);
        Test.stopTest();
    }

    private class HttpMockGenerateAuthTokenPreview implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            // Simulating a successful response for the auth token request
            if (req.getEndpoint().contains('/auth')) {
                // Simulate a successful session retrieval
                String jsonResponse = '{"responseStatus": "SUCCESS", "sessionId": "dummy_session_id_123"}';
                HttpResponse mockResponse = new HttpResponse();
                mockResponse.setStatusCode(200);
                mockResponse.setBody(jsonResponse);
                return mockResponse;
            }
            
            // Simulate a successful response for the document token request
            if (req.getEndpoint().contains('/objects/documents/tokens')) {
                String jsonResponse = '{"responseStatus": "SUCCESS", "tokens": [{"token__v": "dummy_token_123"}]}';
                HttpResponse mockResponse = new HttpResponse();
                mockResponse.setStatusCode(200);
                mockResponse.setBody(jsonResponse);
                return mockResponse;
            }

            // Default failure response
            HttpResponse failureResponse = new HttpResponse();
            failureResponse.setStatusCode(500);
            failureResponse.setBody('Internal Server Error');
            return failureResponse;
        }
    }

    // Simulate a failure response for the auth token request
    private class HttpMockGenerateAuthTokenFailure implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            if (req.getEndpoint().contains('/auth')) {
                String jsonResponse = '{"responseStatus": "FAILURE", "responseMessage": "Invalid credentials"}';
                HttpResponse mockResponse = new HttpResponse();
                mockResponse.setStatusCode(200);
                mockResponse.setBody(jsonResponse);
                return mockResponse;
            }
            
            return new HttpResponse();
        }
    }

}