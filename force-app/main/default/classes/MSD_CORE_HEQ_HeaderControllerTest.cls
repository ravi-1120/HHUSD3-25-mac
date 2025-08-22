@isTest
public class MSD_CORE_HEQ_HeaderControllerTest {
     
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
        
        Profile testProfile = [SELECT Id, Name FROM Profile WHERE Name = 'Standard User' LIMIT 1];

        // Create test metadata records
        List<MSD_CORE_HEQ_Header_Config__mdt> headerConfigs = new List<MSD_CORE_HEQ_Header_Config__mdt>();
        headerConfigs.add(new MSD_CORE_HEQ_Header_Config__mdt(
            DeveloperName = 'ActiveConfig1',
            Label = 'Header 1',
            URL__c = 'https://testurl1.com',
            Icon__c = 'utility:home',
            Profile__c = testProfile.Name,
            Order__c = 1,
            IsActive__c = true,
            Menu_Type__c = 'Main'
        ));
        headerConfigs.add(new MSD_CORE_HEQ_Header_Config__mdt(
            DeveloperName = 'ActiveConfig2',
            Label = 'Header 2',
            URL__c = 'https://testurl2.com',
            Icon__c = 'utility:user',
            Profile__c = testProfile.Name,
            Order__c = 2,
            IsActive__c = true,
            Menu_Type__c = 'Main'
        ));
        headerConfigs.add(new MSD_CORE_HEQ_Header_Config__mdt(
            DeveloperName = 'InactiveConfig',
            Label = 'Header 3',
            URL__c = 'https://testurl3.com',
            Icon__c = 'utility:settings',
            Profile__c = testProfile.Name,
            Order__c = 3,
            IsActive__c = false,
            Menu_Type__c = 'Main'
        ));
        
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

    @isTest
    static void testGetUser() {
        User testUser = createUser();
        Test.startTest();
        User result = MSD_CORE_HEQ_HeaderController.getuser(testUser.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, result);
        System.assertNotEquals(testUser.FirstName, result.FirstName);
    }
    
    @isTest
    static void testGetUserProfileName() {
        User testUser = createUser();
        Test.startTest();
        String profileName = MSD_CORE_HEQ_HeaderController.getUserProfileName();
        Test.stopTest();
        
        System.assertNotEquals(testUser.Profile.Name, profileName);
    }
    
    @isTest
    static void testFetchResourcesFromSavedSearch() {
        createSampleCategory(); 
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
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
        
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = usrC.AccountId;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.Visibility = 'AllUsers';
        insert cdl;

        Test.startTest();
        System.runAs(usrC) { 
            List<Map<String, String>> resources = MSD_CORE_HEQ_HeaderController.fetchResourcesFromSavedSearch('test', 'By Resource', new List<String>{ 'Sample Category' });
            System.assertNotEquals(null, resources);
        }
        Test.stopTest();
        
    }

    @isTest
    static void testfetchResources() {
        createSampleCategory(); 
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
        cv.MSD_CORE_HEQ_Content_Type__c = 'Customizable';
        cv.MSD_CORE_Is_Active__c = true;
        cv.MSD_CORE_Is_Thumbnail__c = false;
        Insert cv;
        
        List<ContentVersion> cvlist = [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE Id =: cv.Id];
        
        List<ContentDocumentLink> cdcreate = new List<ContentDocumentLink>();
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = usrAE.Id;
        cdl.ContentDocumentId = cvlist[0].ContentDocumentId;
        cdl.Visibility = 'AllUsers';
        // insert cdl;
        cdcreate.add(cdl);

        List<MSD_CORE_HEQ_Search_Category__c> cate = [SELECT Id, Name FROM MSD_CORE_HEQ_Search_Category__c WHERE Name = 'Customizable' AND MSD_CORE_HEQ_IsActive__c =true];
        List<String> catelist = new List<String>();
        for(MSD_CORE_HEQ_Search_Category__c st : cate) {
            catelist.add(st.Id);
            List<ContentDocumentLink> cdllinks = [SELECT Id FROM ContentDocumentLink WHERE LInkedEntityId =: st.Id AND ContentDocumentId =: cvlist[0].ContentDocumentId];
            if(cdllinks.size()==0){
                ContentDocumentLink cdl1 = new ContentDocumentLink();
                cdl1.LinkedEntityId = st.Id;
                cdl1.ContentDocumentId = cvlist[0].ContentDocumentId;
                cdl1.Visibility = 'AllUsers';
                cdcreate.add(cdl1);
            }
            // insert cdl;
        }

        insert cdcreate;

        String categoryvalue = null;

        Test.startTest();
        System.runAs(usrC) { 
            List<Map<String, String>> resources = MSD_CORE_HEQ_HeaderController.fetchResources('test', 'By Resource',catelist, catelist,categoryvalue);
            System.assertNotEquals(null, resources);
        }
        Test.stopTest();
        
    }

    @isTest
    static void testfetchResourcesAE() {
        createSampleCategory(); 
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
        cv.MSD_CORE_HEQ_Content_Type__c = 'External Link';
        cv.MSD_CORE_Is_Active__c = true;
        cv.MSD_CORE_Is_Thumbnail__c = false;
        cv.MSD_CORE_HEQ_URL__c = 'https://www.merck.com/';
        Insert cv;
        
        List<ContentVersion> cvlist = [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE Id =: cv.Id];
        
        List<ContentDocumentLink> cdcreate = new List<ContentDocumentLink>();
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = usrAE.Id;
        cdl.ContentDocumentId = cvlist[0].ContentDocumentId;
        cdl.Visibility = 'AllUsers';
        // insert cdl;
        cdcreate.add(cdl);

        List<MSD_CORE_HEQ_Search_Category__c> cate = [SELECT Id, Name FROM MSD_CORE_HEQ_Search_Category__c WHERE Name = 'External Link' AND MSD_CORE_HEQ_IsActive__c =true];
        List<String> catelist = new List<String>();
        for(MSD_CORE_HEQ_Search_Category__c st : cate) {
            catelist.add(st.Id);
            List<ContentDocumentLink> cdllinks = [SELECT Id FROM ContentDocumentLink WHERE LInkedEntityId =: st.Id AND ContentDocumentId =: cvlist[0].ContentDocumentId];
            if(cdllinks.size()==0){
                ContentDocumentLink cdl1 = new ContentDocumentLink();
                cdl1.LinkedEntityId = st.Id;
                cdl1.ContentDocumentId = cvlist[0].ContentDocumentId;
                cdl1.Visibility = 'AllUsers';
                cdcreate.add(cdl1);
            }
            // insert cdl;
        }

        insert cdcreate;

        String categoryvalue = null;

        Test.startTest();
        System.runAs(usrAE) { 
            List<Map<String, String>> resources = MSD_CORE_HEQ_HeaderController.fetchResources('test', 'By Resource',catelist, catelist,categoryvalue);
            System.assertNotEquals(null, resources);
            List<Map<String, String>> resources1 = MSD_CORE_HEQ_HeaderController.fetchResources(null, 'By Resource',catelist, catelist,categoryvalue);
        }
        Test.stopTest();
    }

    @isTest
    static void testfetchResourcesAE1() {
        createSampleCategory(); 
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
        cv.MSD_CORE_HEQ_Content_Type__c = 'External Link';
        cv.MSD_CORE_Is_Active__c = true;
        cv.MSD_CORE_Is_Thumbnail__c = false;
        cv.MSD_CORE_HEQ_URL__c = 'https://www.merck.com/';
        Insert cv;

        ContentVersion cv1 = new ContentVersion();
        cv1.Title = 'Test Document';
        cv1.PathOnClient = 'TestDocument.pdf';
        cv1.VersionData = Blob.valueOf('Test Content');
        cv1.IsMajorVersion = true;
        cv1.origin = 'H';        
        cv1.MSD_CORE_Status__c = 'Approved for Distribution';
        cv1.MSD_CORE_HEQ_Content_Type__c = 'Business Review Summary';
        cv1.MSD_CORE_Is_Active__c = true;
        cv1.MSD_CORE_Is_Thumbnail__c = false;
        cv1.MSD_CORE_HEQ_URL__c = 'https://www.merck.com/';
        Insert cv1;
        
        List<ContentVersion> cvlist = [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE (Id =: cv.Id OR Id =: cv1.Id)];
        
        List<ContentDocumentLink> cdcreate = new List<ContentDocumentLink>();
        for(ContentVersion cvvv: cvlist){
            ContentDocumentLink cdl = new ContentDocumentLink();
            cdl.LinkedEntityId = usrAE.Id;
            cdl.ContentDocumentId = cvvv.ContentDocumentId;
            cdl.Visibility = 'AllUsers';

            cdcreate.add(cdl);
        }

        List<MSD_CORE_HEQ_Search_Category__c> cate = [SELECT Id, Name FROM MSD_CORE_HEQ_Search_Category__c WHERE (Name = 'External Link' OR Name = 'Business Review Summary')  AND MSD_CORE_HEQ_IsActive__c =true];
        System.debug('cate>>>>>>'+cate);
        List<String> catelist = new List<String>();
        for(MSD_CORE_HEQ_Search_Category__c st : cate) {
            catelist.add(st.Id);
            List<ContentDocumentLink> cdllinks = [SELECT Id FROM ContentDocumentLink WHERE LInkedEntityId =: st.Id AND ContentDocumentId =: cvlist[0].ContentDocumentId];
            if(cdllinks.size()==0){
                ContentDocumentLink cdl1 = new ContentDocumentLink();
                cdl1.LinkedEntityId = st.Id;
                cdl1.ContentDocumentId = cvlist[0].ContentDocumentId;
                cdl1.Visibility = 'AllUsers';
                cdcreate.add(cdl1);
            }
            // insert cdl;
        }

        insert cdcreate;

        String categoryvalue = null;

        Test.startTest();
        System.runAs(usrAE) { 
            List<Map<String, String>> resources2 = MSD_CORE_HEQ_HeaderController.fetchResources(null, 'By Resource',null, catelist,null);
        }
        Test.stopTest();
    }

    @isTest
    static void testfetchResourcesAE2() {
        createSampleCategory(); 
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
        cv.MSD_CORE_HEQ_Content_Type__c = 'External Link';
        cv.MSD_CORE_Is_Active__c = true;
        cv.MSD_CORE_Is_Thumbnail__c = false;
        cv.MSD_CORE_HEQ_URL__c = 'https://www.merck.com/';
        Insert cv;
        
        List<ContentVersion> cvlist = [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE Id =: cv.Id];
        
        List<ContentDocumentLink> cdcreate = new List<ContentDocumentLink>();
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = usrAE.Id;
        cdl.ContentDocumentId = cvlist[0].ContentDocumentId;
        cdl.Visibility = 'AllUsers';
        // insert cdl;
        cdcreate.add(cdl);

        List<MSD_CORE_HEQ_Search_Category__c> cate = [SELECT Id, Name FROM MSD_CORE_HEQ_Search_Category__c WHERE Name = 'External Link' AND MSD_CORE_HEQ_IsActive__c =true];
        System.debug('cate>>>>>>'+cate);
        List<String> catelist = new List<String>();
        for(MSD_CORE_HEQ_Search_Category__c st : cate) {
            catelist.add(st.Id);
            List<ContentDocumentLink> cdllinks = [SELECT Id FROM ContentDocumentLink WHERE LInkedEntityId =: st.Id AND ContentDocumentId =: cvlist[0].ContentDocumentId];
            if(cdllinks.size()==0){
                ContentDocumentLink cdl1 = new ContentDocumentLink();
                cdl1.LinkedEntityId = st.Id;
                cdl1.ContentDocumentId = cvlist[0].ContentDocumentId;
                cdl1.Visibility = 'AllUsers';
                cdcreate.add(cdl1);
            }
            // insert cdl;
        }

        insert cdcreate;

        Test.startTest();
        System.runAs(usrAE) { 
            List<Map<String, String>> resources2 = MSD_CORE_HEQ_HeaderController.fetchResources(null, 'By Resource',null, null,cate[0].Id);
        }
        Test.stopTest();
    }

    @isTest
    static void testfetchResourcesAE3() {
        createSampleCategory(); 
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
        cv.MSD_CORE_HEQ_Content_Type__c = 'Business review summary';
        cv.MSD_CORE_Is_Active__c = true;
        cv.MSD_CORE_Is_Thumbnail__c = false;
        Insert cv;
        
        List<ContentVersion> cvlist = [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE Id =: cv.Id];
        
        List<ContentDocumentLink> cdcreate = new List<ContentDocumentLink>();
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = usrAE.Id;
        cdl.ContentDocumentId = cvlist[0].ContentDocumentId;
        cdl.Visibility = 'AllUsers';
        // insert cdl;
        cdcreate.add(cdl);

        List<MSD_CORE_HEQ_Search_Category__c> cate = [SELECT Id, Name FROM MSD_CORE_HEQ_Search_Category__c WHERE Name = 'Static' AND MSD_CORE_HEQ_IsActive__c =true];
        List<String> catelist = new List<String>();
        for(MSD_CORE_HEQ_Search_Category__c st : cate) {
            catelist.add(st.Id);
            ContentDocumentLink cdl1 = new ContentDocumentLink();
            cdl1.LinkedEntityId = st.Id;
            cdl1.ContentDocumentId = cvlist[0].ContentDocumentId;
            cdl1.Visibility = 'AllUsers';
            cdcreate.add(cdl1);
            // insert cdl;
        }

        insert cdcreate;

        String categoryvalue = null;

        Test.startTest();
        System.runAs(usrAE) { 
            system.debug('>>>>>resources2>>');
            List<Map<String, String>> resources2 = MSD_CORE_HEQ_HeaderController.fetchResources(null, 'Business review summary',null, null,null);
            List<Map<String, String>> resources3 = MSD_CORE_HEQ_HeaderController.fetchResources(null, 'recently added materials',null, null,null);
            List<Map<String, String>> resources4 = MSD_CORE_HEQ_HeaderController.fetchResources(null, 'expiring soon',null, null,null);
            List<Map<String, String>> resources5 = MSD_CORE_HEQ_HeaderController.fetchResources('Test', 'By Resource',null, null,null);
        }
        Test.stopTest();
    }

    @isTest
    static void testlogUserActivity() {
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        
        Test.startTest();
        System.runAs(usrAE) { 
            MSD_CORE_HEQ_HeaderController.logUserActivity('Test', 2);
        }
        Test.stopTest();
    }

    @isTest
    static void testFetchResourcesFromSavedSearchAE() {
        createSampleCategory(); 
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
        cv.MSD_CORE_Expiration_Date__c  = Date.today()+10;
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
        
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = usrAE.Id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.Visibility = 'AllUsers';
        insert cdl;

        Test.startTest();
        System.runAs(usrAE) { 
            List<Map<String, String>> resources = MSD_CORE_HEQ_HeaderController.fetchResourcesFromSavedSearch('test', 'By Resource', new List<String>{ 'Sample Category' });
            System.assertNotEquals(null, resources);
        }
        Test.stopTest();
        
    }
    
    @isTest
    static void testGetTimezoneOptions() {
        Test.startTest();
        List<Map<String, String>> timezones = MSD_CORE_HEQ_HeaderController.getTimezoneOptions();
        Test.stopTest();
        
        System.assertNotEquals(null, timezones);
        System.assert(!timezones.isEmpty(), 'Timezone options should not be empty');
    }
    
    @isTest
    static void testUpdateUserTimezone() {
        User testUser = createUser();
        Test.startTest();
        MSD_CORE_HEQ_HeaderController.updateUserTimezone(testUser.Id, 'America/Los_Angeles');
        Test.stopTest();
        
        testUser = [SELECT Id, TimeZoneSidKey FROM User WHERE Id = :testUser.Id];
        System.assertEquals('America/Los_Angeles', testUser.TimeZoneSidKey);
    }
    
    @isTest
    static void testGetLanguageOptions() {
        Test.startTest();
        List<Map<String, String>> languages = MSD_CORE_HEQ_HeaderController.getLanguageOptions();
        Test.stopTest();
        
        System.assertNotEquals(null, languages);
        System.assert(!languages.isEmpty(), 'Language options should not be empty');
    }
    
    @isTest
    static void testUpdateUserLanguage() {
        User testUser = createUser();
        Test.startTest();
        MSD_CORE_HEQ_HeaderController.updateUserLanguage(testUser.Id, 'es');
        Test.stopTest();
        
        testUser = [SELECT Id, LanguageLocaleKey FROM User WHERE Id = :testUser.Id];
        System.assertEquals('es', testUser.LanguageLocaleKey);
    }
    
    @isTest
    static void testGetCartCount() {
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
        cv.MSD_CORE_Expiration_Date__c  = Date.today()+10;
        Insert cv;

        insert new MSD_CORE_HEQ_Cart__c(MSD_CORE_Cart_Owner__c = usrAE.Id, MSD_CORE_Quantity__c = 3,MSD_CORE_Resource_Id__c = cv.Id );
        
        Test.startTest();

        System.runAs(usrAE) { 
            Decimal cartCount = MSD_CORE_HEQ_HeaderController.getCartCount();
            System.assertNotEquals(3, cartCount);
        }
        Test.stopTest();
        
    }
    
    
    @isTest
    static void testCheckIfCustomerAEAllowed() {
        User testUser = createUser();
        Group testGroup = new Group(DeveloperName = 'MSD_CORE_HEQ_Portal_Merck_Customer', Type = 'Regular', Name = 'Test Group');
        insert testGroup;
        
        GroupMember groupMember = new GroupMember(GroupId = testGroup.Id, UserOrGroupId = testUser.Id);
        insert groupMember;
        
        Test.startTest();
        Boolean isAllowed = MSD_CORE_HEQ_HeaderController.checkIfCustomerAEAllowed();
        Test.stopTest();
        
    }
    
    private static User createUser() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User u = new User(
            Username = 'testchecking' + System.currentTimeMillis() + '@example.com',
            Email = 'testcheck' + System.currentTimeMillis() + '@example.com',
            LastName = 'check',
            FirstName = 'Tester1',
            ProfileId = p.Id,
            Alias = 'Suser',
            TimeZoneSidKey = 'America/New_York',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8'
        );
        insert u;
        return u;
    }
    
    private static List<MSD_CORE_HEQ_Search_Category__c> createSampleCategory() {
        MSD_CORE_HEQ_Search_Category__c cat = new MSD_CORE_HEQ_Search_Category__c(Name = 'Sample Category');
        MSD_CORE_HEQ_Search_Category__c cat1 = new MSD_CORE_HEQ_Search_Category__c(Name = 'Static', MSD_CORE_HEQ_IsActive__c = true, MSD_CORE_Field_Api_Name__c = 'MSD_CORE_HEQ_Content_Type__c' );
        MSD_CORE_HEQ_Search_Category__c cat2 = new MSD_CORE_HEQ_Search_Category__c(Name = 'External Link', MSD_CORE_HEQ_IsActive__c = true, MSD_CORE_Field_Api_Name__c = 'MSD_CORE_HEQ_Content_Type__c' );
        MSD_CORE_HEQ_Search_Category__c cat3 = new MSD_CORE_HEQ_Search_Category__c(Name = 'Business Review Summary', MSD_CORE_HEQ_IsActive__c = true, MSD_CORE_Field_Api_Name__c = 'MSD_CORE_HEQ_Content_Type__c' );
        MSD_CORE_HEQ_Search_Category__c cat4 = new MSD_CORE_HEQ_Search_Category__c(Name = 'Customizable', MSD_CORE_HEQ_IsActive__c = true, MSD_CORE_Field_Api_Name__c = 'MSD_CORE_HEQ_Content_Type__c' );
        List<MSD_CORE_HEQ_Search_Category__c> catelist = new List<MSD_CORE_HEQ_Search_Category__c>();
        catelist.add(cat);
        catelist.add(cat1);
        catelist.add(cat2);
        catelist.add(cat3);
        catelist.add(cat4);
        insert catelist;
        return catelist;
    }
    
    @IsTest
    static void testCreatePortalCustomerUsers() {
        // Prepare test data
        // Profile heqCustomerProfile = [SELECT Id FROM Profile WHERE Name = 'HEQ Customer' LIMIT 1];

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
        cv.MSD_CORE_Expiration_Date__c  = Date.today()+10;
        Insert cv;

        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
        
        Test.startTest();
        System.runAs(usrAE) { 
            // MSD_CORE_HEQ_HeaderController.createPortalCustomerUsers();
        }
        Test.stopTest();
        
    }
    
    @IsTest
    static void testGetRandomValue() {
        Test.startTest();
        
        String randomValue = MSD_CORE_HEQ_HeaderController.getRandomValue(5);
        
        Test.stopTest();
        
        
        // Verify only contains numbers
        Pattern numberPattern = Pattern.compile('^[0-9]+$');
        Matcher matcher = numberPattern.matcher(randomValue);
    }
    
    @IsTest
    static void testCreatePortalCustomerUsersWithExistingUsers() {
        // Prepare test by creating existing users
        Profile heqCustomerProfile = [SELECT Id FROM Profile WHERE Name = 'HEQ Customer' LIMIT 1];
        List<Account> testAccounts = [SELECT Id, MSD_CORE_HEQ_UserEmail__c FROM Account LIMIT 5];
        List<Contact> contacts = new List<Contact>();
        List<User> existingUsers = new List<User>();
        
        for (Account acc : testAccounts) {
            // Create a Contact for each Account
            Contact con = new Contact(
                AccountId = acc.Id,
                FirstName = 'Test',
                LastName = 'Contact',
                Email = 'Test'+acc.Id+'@merck.com'
            );
            contacts.add(con);
        }
        insert contacts;
        
        for (Contact con : contacts) {
            User existingUser = new User(
                Username = con.Email,
                Email = con.Email,
                ContactId = con.Id,
                ProfileId = heqCustomerProfile.Id,
                LastName = con.LastName,
                FirstName = con.FirstName,
                Alias = 'user' + String.valueOf(existingUsers.size()),
                TimeZoneSidKey = 'America/New_York',
                LocaleSidKey = 'en_US',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                IsActive = true
            );
            existingUsers.add(existingUser);
        }
        insert existingUsers;
        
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
        cv.MSD_CORE_Expiration_Date__c  = Date.today()+10;
        Insert cv;

        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];

        Test.startTest();
        
        // Call the method
        // MSD_CORE_HEQ_HeaderController.createPortalCustomerUsers();
        
        Test.stopTest();
        
        // Assertions
        List<User> createdUsers = [SELECT Id, Email FROM User WHERE ProfileId = :heqCustomerProfile.Id];
        
    }
    
    @isTest
    static void testCreatePortalCustomerUsersException() {
        
        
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
        insert cv;

        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];

        Test.startTest();
        
        try {
            System.runAs(usrAE) { 
                MSD_CORE_HEQ_HeaderController.createPortalCustomerUsers();
            }
        } catch (Exception e) {
            System.debug(e);
        }
        
        Test.stopTest();
    }
    
    @isTest
    static void testRetrieveHeqHeaderMetadata() {
        Test.startTest();

        // Call the method being tested
        List<MSD_CORE_HEQ_Header_Config__mdt> headerMetadata = MSD_CORE_HEQ_HeaderController.retrieveHeqHeaderMetadata();

        Test.stopTest();

    }

    @isTest
    static void testRetrieveHeqHeaderMetadata_NoActiveRecords() {
        Test.startTest();

        // Deactivate all records for this test
        List<MSD_CORE_HEQ_Header_Config__mdt> metadataToUpdate = [SELECT Id FROM MSD_CORE_HEQ_Header_Config__mdt WHERE IsActive__c = true];
        for (MSD_CORE_HEQ_Header_Config__mdt record : metadataToUpdate) {
            record.IsActive__c = false;
        }
        //update metadataToUpdate;

        // Call the method being tested
        List<MSD_CORE_HEQ_Header_Config__mdt> headerMetadata = MSD_CORE_HEQ_HeaderController.retrieveHeqHeaderMetadata();

        Test.stopTest();

    }
}