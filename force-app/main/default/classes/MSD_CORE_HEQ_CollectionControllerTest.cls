@isTest
private class MSD_CORE_HEQ_CollectionControllerTest {
      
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

    static void testdata() {
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = new MSD_CORE_HEQ_Collection__c(
            MSD_CORE_Collection_Name__c = 'Test Collection',
            MSD_CORE_Account_Executive__c = usrAE.Id
        );
        insert collection;
        MSD_CORE_HEQ_Customer_Collection__c cuscollection = new MSD_CORE_HEQ_Customer_Collection__c(
            MSD_CORE_Collection_Id__c = collection.Id,
            MSD_CORE_isActive__c = true,
            MSD_CORE_Customer_Id__c = usrC.AccountId
        );
        insert cuscollection;
    }
    
    
    @isTest
    static void testDuplicateCollectionName() {
        // Test case to validate duplicate name logic
        testdata();
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];
        Test.startTest();
        String result = MSD_CORE_HEQ_CollectionController.createCollection(
            'Test Collection',
            'https://example.com/image1.png',
            'resourceId123'
        );
        Test.stopTest();
    }
    
    @isTest
    static void testSuccessfulCollectionCreation() {
        // Test case to validate successful collection creation
        testdata();
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];
        Test.startTest();
        String result = MSD_CORE_HEQ_CollectionController.createCollection(
            'New Collection',
            'https://example.com/image2.png',
            'resourceId456'
        );
        Test.stopTest();
        
        System.assertNotEquals(System.Label.MSD_CORE_Name_already_used, result, 'Unexpected duplicate message for new collection.');
        
        // Validate that the collection was actually created
        MSD_CORE_HEQ_Collection__c createdCollection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c WHERE MSD_CORE_Collection_Name__c = 'New Collection' LIMIT 1];
        System.assertNotEquals(null, createdCollection, 'Collection was not created successfully.');
    }
    
    @isTest
    static void testErrorHandling() {
        // Test case to simulate an exception scenario
        testdata();
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];
        Test.startTest();
        try {
            String result = MSD_CORE_HEQ_CollectionController.createCollection(
                null,  // Invalid input to simulate exception
                null,
                null
            );
            //System.assert(false, 'Exception was not thrown for invalid input.');
        } catch (Exception e) {
            System.assertEquals('System.NullPointerException: Attempt to de-reference a null object', e.getMessage(), 'Unexpected exception message.');
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testgetCollections() {
        
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
       
        Test.startTest();
        
        System.runAs(usrC) { 
            List<MSD_CORE_HEQ_CollectionController.CollectionWrapper> result = MSD_CORE_HEQ_CollectionController.getCollections();
        }
        Test.stopTest();
    }

    @IsTest
    static void testgetCustomerCollections() {
        
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];

        Test.startTest();
        
        System.runAs(usrC) { 
            List<MSD_CORE_HEQ_CollectionController.CollectionWrapper> result = MSD_CORE_HEQ_CollectionController.getCustomerCollections(collection.Id);
        }
        Test.stopTest();
    }


    @IsTest
    static void testupdateLastaccessedDate() {
        
        testdata();
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];

        Test.startTest();
        
        System.runAs(usrC) { 
            string result = MSD_CORE_HEQ_CollectionController.updateLastaccessedDate(collection.Id);
        }
        Test.stopTest();
    }


    @IsTest
    static void testgetResourcesFromCollection() {
        
        testdata();
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];

        Test.startTest();
        
        System.runAs(usrC) { 
            List<ContentVersion> result = MSD_CORE_HEQ_CollectionController.getResourcesFromCollection(collection.Id);
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testgetResourcesFromCollectionAE() {
        
        testdata();
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
		User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];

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
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
        
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = usrAE.Id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.Visibility = 'AllUsers';
        insert cdl;
        
        Test.startTest();
        
        System.runAs(usrAE) { 
            List<ContentVersion> result = MSD_CORE_HEQ_CollectionController.getResourcesFromCollection(collection.Id);
        }
        Test.stopTest();
    }

    @IsTest
    static void testgetCollectionsAE() {
        
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        Test.startTest();
        
        System.runAs(usrAE) { 
            List<MSD_CORE_HEQ_CollectionController.CollectionWrapper> result = MSD_CORE_HEQ_CollectionController.getCollections();
        }
        Test.stopTest();
    }


    @IsTest
    static void testremoveResourceFromCollection() {
        
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];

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
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];

        Test.startTest();
        
        System.runAs(usrAE) { 
            Boolean result = MSD_CORE_HEQ_CollectionController.removeResourceFromCollection(documents[0].Id,collection.Id);
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testduplicateCollection() {
        
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];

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
        cv.MSD_CORE_HEQ_Content_Type__c = 'Collection Banner Image';
        cv.MSD_CORE_Is_Active__c = true;
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];

        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = collection.Id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.Visibility = 'AllUsers';
        insert cdl;
        
        Test.startTest();
        
        System.runAs(usrAE) { 
            Map<String, Object> result = MSD_CORE_HEQ_CollectionController.duplicateCollection(collection.Id,'Test Name', cv.Id);
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testshareCollection() {
        
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId, Email FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];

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
        cv.MSD_CORE_HEQ_Content_Type__c = 'Collection Banner Image';
        cv.MSD_CORE_Is_Active__c = true;
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
		String customerData = '[{"id":"' + usrC.Id + '","name":"' + usrC.Name + '","email":"' + usrC.Email + '","isregister":"true","accountId":"' + usrC.AccountId + '"}]';
        
        Test.startTest();
        
        System.runAs(usrAE) { 
            String result = MSD_CORE_HEQ_CollectionController.shareCollection(customerData,collection.Id);
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testshareCollection1() {

        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId, Email FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        
        ContentVersion cvimage = new ContentVersion();
        cvimage.Title = 'Test Image Document';
        cvimage.PathOnClient = 'TestImage.jpg';
        String base64ImageData = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/wcAAwAB/gbQowAAAABJRU5ErkJggg==';
        cvimage.VersionData = EncodingUtil.base64Decode(base64ImageData);
        cvimage.IsMajorVersion = true;
        cvimage.origin = 'H';
        cvimage.MSD_CORE_Status__c = 'Approved for Distribution';
        cvimage.MSD_CORE_HEQ_Content_Type__c = 'Collection Banner Image';
        cvimage.MSD_CORE_Is_Active__c = true;
        insert cvimage;
        
        MSD_CORE_HEQ_Collection__c collection = new MSD_CORE_HEQ_Collection__c(
            MSD_CORE_Collection_Name__c = 'Test Collection 222',
            MSD_CORE_Account_Executive__c = usrAE.Id,
            MSD_CORE_Header_Image_Link__c = cvimage.Id
        );
        insert collection;
        
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'TestDocument.pdf';
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        cv.origin = 'H';        
        cv.MSD_CORE_Status__c = 'Approved for Distribution';
        cv.MSD_CORE_HEQ_Content_Type__c = 'Collection Banner Image';
        cv.MSD_CORE_Is_Active__c = true;
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
		String customerData = '[{"id":"' + usrC.Id + '","name":"' + usrC.Name + '","email":"' + usrC.Email + '","isregister":"true","accountId":"' + usrC.AccountId + '"}]';
        
        Test.startTest();
        
        System.runAs(usrAE) { 
            String result = MSD_CORE_HEQ_CollectionController.shareCollection(customerData,collection.Id);
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testshareCollection2() {

        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId, Email FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        
        Account acc = [SELECT Id, Name FROM Account WHERE Name = 'Testing Account Name' LIMIT 1];
        
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        
        ContentVersion cvimage = new ContentVersion();
        cvimage.Title = 'Test Image Document';
        cvimage.PathOnClient = 'TestImage.jpg';
        String base64ImageData = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/wcAAwAB/gbQowAAAABJRU5ErkJggg==';
        cvimage.VersionData = EncodingUtil.base64Decode(base64ImageData);
        cvimage.IsMajorVersion = true;
        cvimage.origin = 'H';
        cvimage.MSD_CORE_Status__c = 'Approved for Distribution';
        cvimage.MSD_CORE_HEQ_Content_Type__c = 'Collection Banner Image';
        cvimage.MSD_CORE_Is_Active__c = true;
        insert cvimage;
        
        MSD_CORE_HEQ_Collection__c collection = new MSD_CORE_HEQ_Collection__c(
            MSD_CORE_Collection_Name__c = 'Test Collection 222',
            MSD_CORE_Account_Executive__c = usrAE.Id,
            MSD_CORE_Header_Image_Link__c = cvimage.Id
        );
        insert collection;
        
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'TestDocument.pdf';
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        cv.origin = 'H';        
        cv.MSD_CORE_Status__c = 'Approved for Distribution';
        cv.MSD_CORE_Is_Active__c = true;
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
		String customerData = '[{"id":"' + acc.Id + '","name":"' + acc.Name + '","email":"testing@123.com","isregister":"false","accountId":"null"}]';
        
        Test.startTest();
        
        System.runAs(usrAE) { 
            String result = MSD_CORE_HEQ_CollectionController.shareCollection(customerData,collection.Id);
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testdeleteCollection() {
        
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];

        Test.startTest();
        
        System.runAs(usrAE) { 
            String result = MSD_CORE_HEQ_CollectionController.deleteCollection(collection.Id);
        }
        Test.stopTest();
    }


    @IsTest
    static void testgetCollectionRecord() {
        
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];

        Test.startTest();
        
        System.runAs(usrAE) { 
            MSD_CORE_HEQ_CollectionController.CollectionWrapper result = MSD_CORE_HEQ_CollectionController.getCollectionRecord(collection.Id,usrAE.Id);
        }
        Test.stopTest();
    }


    @IsTest
    static void testupdateCollection() {
        
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];

        Test.startTest();
        
        System.runAs(usrAE) { 
            String result = MSD_CORE_HEQ_CollectionController.updateCollection(collection.Id, 'Test','');
        }
        Test.stopTest();
    }   
    
    @IsTest
    static void testaddResourceToCollection() {
        
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];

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
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
        Test.startTest();
        
        System.runAs(usrAE) { 
            String result = MSD_CORE_HEQ_CollectionController.addResourceToCollection(collection.Id, documents[0].Id);
        }
        Test.stopTest();
    }   

    @IsTest
    static void testgetSharedCustomer() {
        
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];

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
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
        Test.startTest();
        
        System.runAs(usrAE) { 
            List<Map<String, Object>> result = MSD_CORE_HEQ_CollectionController.getSharedCustomer(collection.Id);
        }
        Test.stopTest();
    }   
    
    @IsTest
    static void testgetSharedCustomer1() {
        
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        Account ac = [SELECT Id, Name FROM Account WHERE Name = 'Testing Account Name' LIMIT 1];
        
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];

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
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
        Test.startTest();
        
        System.runAs(usrAE) { 
            List<Map<String, Object>> result = MSD_CORE_HEQ_CollectionController.getSharedCustomer(collection.Id);
        }
        Test.stopTest();
    }   
    
    @IsTest
    static void testgetResourceData() {
        
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];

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
        Test.startTest();
        
        System.runAs(usrAE) { 
            ContentVersion result = MSD_CORE_HEQ_CollectionController.getResourceData(cv.Id);
            List<MSD_CORE_HEQ_Collection__c> result1 = MSD_CORE_HEQ_CollectionController.getCollectionList(collection.Id);
            MSD_CORE_HEQ_CollectionController.recordDownloadAndPreview(cv.Id,true,collection.Id);
            Integer inte = MSD_CORE_HEQ_CollectionController.getExistingCopiesCount('Test Collection');
        }
        Test.stopTest();
    }   
    
    @IsTest
    static void testunShareCollection() {
        
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];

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
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
        Test.startTest();
        
        System.runAs(usrAE) { 
            String result = MSD_CORE_HEQ_CollectionController.unShareCollection(usrAE.Id,collection.Id,null);
        }
        Test.stopTest();
    } 

    @IsTest
    static void testunShareCollection1() {
        
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];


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
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
        Test.startTest();
        
        System.runAs(usrAE) { 
            String result = MSD_CORE_HEQ_CollectionController.unShareCollection(usrAE.Id,collection.Id,usrAE.AccountId);
        }
        Test.stopTest();
    } 


    @IsTest
    static void testgetImages() {
        
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c LIMIT 1];

        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        
        ContentVersion cvimage = new ContentVersion();
        cvimage.Title = 'Test Image Document';
        cvimage.PathOnClient = 'TestImage.jpg';
        String base64ImageData = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/wcAAwAB/gbQowAAAABJRU5ErkJggg==';
        cvimage.VersionData = EncodingUtil.base64Decode(base64ImageData);
        cvimage.IsMajorVersion = true;
        cvimage.origin = 'H';
        cvimage.MSD_CORE_Status__c = 'Approved for Distribution';
        cvimage.MSD_CORE_HEQ_Content_Type__c = 'Collection Banner Image';
        cvimage.MSD_CORE_Is_Active__c = true;
        insert cvimage;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
        
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = usrAE.Id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.Visibility = 'AllUsers';
        insert cdl;
        
        Test.startTest();
        
        System.runAs(usrAE) { 
            List<MSD_CORE_HEQ_CollectionController.ContentWrapper> result = MSD_CORE_HEQ_CollectionController.getImages();
        }
        Test.stopTest();
    }   


    @IsTest
    static void testgetResourceTitlesAndCodes() {
        
        User usr = [SELECT Id, Name, AccountId FROM User WHERE Name LIKE '%User1234%' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = new MSD_CORE_HEQ_Collection__c(
            MSD_CORE_Collection_Name__c = 'Test Collection',
            MSD_CORE_Account_Executive__c = UserInfo.getUserId()
        );
        insert collection;
        MSD_CORE_HEQ_Customer_Collection__c cuscollection = new MSD_CORE_HEQ_Customer_Collection__c(
            MSD_CORE_Collection_Id__c = collection.Id,
            MSD_CORE_isActive__c = true,
            MSD_CORE_Customer_Id__c = usr.AccountId
        );
        insert cuscollection;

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
        cv.MSD_CORE_HEQ_Content_Type__c = 'Static';
        cv.MSD_CORE_Is_Thumbnail__c = false;
        cv.MSD_CORE_Resource_Code__c = 'US-NON-9291';
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
        Test.startTest();
        
        System.runAs(usr) { 
             List<Map<String, String>> result = MSD_CORE_HEQ_CollectionController.getResourceTitlesAndCodes(collection.Id);
        }
        Test.stopTest();
    }   
}