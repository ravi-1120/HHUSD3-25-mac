@isTest
public class MSD_CORE_HEQ_BusinessRuleHandlerTest {
    @testSetup
    static void setupTestData() {
        // Insert non-setup object: PW_Robot_User__c
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
 
        // Insert a test user
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Alias = 'tuser',
            Email = 'testuser@merck.com',
            Username = 'testuser@test.com.hhusd4',
            CommunityNickname = 'testuser',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        insert testUser;

        // Insert ContentVersion
        ContentVersion testContentVersion = new ContentVersion(
            Title = 'Test Resource',
            PathOnClient = 'test.pdf',
            VersionData = Blob.valueOf('Test content'),
            MSD_CORE_Resource_Type__c = 'Action Plan',
            MSD_CORE_HEQ_URL__c = 'https://test.com/resource'
        );
        insert testContentVersion;

        // Insert setup object: Group and GroupMember within a runAs block
        System.runAs(new User(Id = UserInfo.getUserId())) {
            // Create Public Group
            Group testGroup = new Group(
                Name = 'Test Public Group',
                DeveloperName = 'Test_Public_Group',
                Type = 'Regular'
            );
            insert testGroup;

            // Add the current user to the Public Group
            GroupMember testGroupMember = new GroupMember(
                GroupId = testGroup.Id,
                UserOrGroupId = UserInfo.getUserId()
            );
            insert testGroupMember;
        }

        // Create Business Rule Metadata
        Business_Rule__mdt testBusinessRule = new Business_Rule__mdt(
            DeveloperName = 'Test_Business_Rule',
            MSD_CORE_HEQ_Add_To_Collection__c = true,
            MSD_CORE_HEQ_Customize__c = true,
            MSD_CORE_HEQ_Download__c = true,
            MSD_CORE_HEQ_Email_To_Customer__c = true,
            MSD_CORE_HEQ_Open__c = true,
            MSD_CORE_HEQ_Preview_and_Details__c = true,
            MSD_CORE_HEQ_Print_To_Customer__c = true,
            MSD_CORE_HEQ_Shared_Group_API_Name__c = 'Test_Public_Group',
            Resource_Type__c = 'TestType'
        );
        // Metadata inserts must be handled via appropriate tools or omitted in standard tests.
    }

    @isTest
    static void testGetOptions() {
        User testUser = [SELECT Id FROM User WHERE Email = 'testuser@merck.com' LIMIT 1];
        List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptionsMain> options =
            MSD_CORE_HEQ_BusinessRuleHandler.getResourceOptions();
        MSD_CORE_HEQ_BusinessRuleHandler.getOptions(testUser.Id);
    }

    @isTest
    static void testGetResourceOptions1() {
        Test.startTest();
        ContentVersion cv = [SELECT Id FROM ContentVersion LIMIT 1];
        List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions> options =
            MSD_CORE_HEQ_BusinessRuleHandler.getResourceOptions1(cv.Id, 'Business review summary');
        options = MSD_CORE_HEQ_BusinessRuleHandler.getResourceOptions1(cv.Id, 'Customizable');
        options = MSD_CORE_HEQ_BusinessRuleHandler.getResourceOptions1(cv.Id, 'External link');
        options = MSD_CORE_HEQ_BusinessRuleHandler.getResourceOptions1(cv.Id, 'Static');
        options = MSD_CORE_HEQ_BusinessRuleHandler.getResourceOptions1(cv.Id, 'Video');
        options = MSD_CORE_HEQ_BusinessRuleHandler.getResourceOptions1(cv.Id, 'Collections');
        options = MSD_CORE_HEQ_BusinessRuleHandler.getResourceOptions1(cv.Id, 'Artbank');
        options = MSD_CORE_HEQ_BusinessRuleHandler.getResourceOptions1(cv.Id, 'Customizable');
        
        Test.stopTest();
    }

    @isTest
    static void testGetMenuOption() {
        Test.startTest();
        List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions> menuOptions =
            MSD_CORE_HEQ_BusinessRuleHandler.getMenuOption();
        
        Test.stopTest();
    }

    @isTest
    static void testGetTBTredirectValues() {
        Test.startTest();
        
        // Create a mock template record and get its ID
        ContentVersion mockTemplate = new ContentVersion(
            Title = 'Mock Template',
            PathOnClient = 'mockTemplate.pdf',
            VersionData = Blob.valueOf('Mock content')
        );
        insert mockTemplate;
        
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        
		
        MSD_CORE_HEQ_Design_Metadata__c testDesign = new MSD_CORE_HEQ_Design_Metadata__c(
            MSD_CORE_Job_Code__c = 'TEST001',
            MSD_CORE_User_Id__c = 'USER123',
            Name = 'Test Design',
            MSD_CORE_Thumbnail__c = 'http://example.com/thumb.jpg',
            MSD_CORE_HEQ_Template_Type__c = 'Picklist',
            MSD_CORE_HEQ_Language__c = 'English',
            MSD_CORE_Status__c = 'IN_USE'
        );
        
        insert testDesign;
        
        MSD_CORE_HEQ_Template_File_Metadata__c newTemplate = new MSD_CORE_HEQ_Template_File_Metadata__c();
        newTemplate.MSD_CORE_Job_Code__c = 'JOB_CODE_TEST_1';
        newTemplate.MSD_CORE_HEQ_Type__c = 'Cloned';
        newTemplate.MSD_CORE_HEQ_Design_Metadata__c = testDesign.Id;
        newTemplate.Name = 'Template_Test_name';
        newTemplate.MSD_CORE_HEQ_Resource_Status__c = 'DRAFT';
        newTemplate.MSD_CORE_HEQ_Template_Language__c = 'English';
        newTemplate.MSD_CORE_HEQ_Comments__c = 'Test_Coments';
        newTemplate.MSD_CORE_Thumbnail_URL__c = 'https://www.fb.com';
        newTemplate.MSD_CORE_HEQ_Template_Type__c = 'Picklist';
        newTemplate.MSD_CORE_Template_State__c = 'State';
        
        INSERT newTemplate;
        
        // Create a ContentVersion and link it to the ContentWorkspace
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'TestDocument.pdf';
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        cv.origin = 'H';        
        cv.MSD_CORE_HEQ_Associated_Template__c = newTemplate.Id;
        Insert cv;
        
        // Call the method being tested
        MSD_CORE_HEQ_BusinessRuleHandler.TBTValues values = MSD_CORE_HEQ_BusinessRuleHandler.getTBTredirectValues(cv.Id);
        
        Test.stopTest();
    }

    @isTest
    static void testExceptionHandling() {
        Test.startTest();
        try {
            MSD_CORE_HEQ_BusinessRuleHandler.getTBTredirectValues('InvalidId');
        } catch (Exception e) {
            System.debug(e);
        }
        Test.stopTest();
    }
}