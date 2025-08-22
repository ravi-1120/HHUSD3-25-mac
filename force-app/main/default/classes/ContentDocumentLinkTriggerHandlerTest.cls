/**
* Component Name:      ContentDocumentLinkTriggerHandlerTest
* Created By:          Ravi Modi (Focal CXM)
* @Description ContentDocumentLinkTriggerHandlerTest is Test Class for ContentDocumentLinkTriggerHandler and ContentDocumentLinkTrigger
*/
 
@isTest
public class ContentDocumentLinkTriggerHandlerTest {
    
    @testSetup
    static void setupTestData() {
        ContentWorkspace cw = new ContentWorkspace();
        cw.Name = 'Test Workspace';
        insert cw;
        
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
        
        createUser();
    }
    
    static void testdata() {
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        
        // Create collaboration group (Chatter group)
        CollaborationGroup cGroup = new CollaborationGroup(
            Name = 'HEQT',
            CollaborationType = 'Private',
            Description = 'Test Chatter group for IAM Infusion'
        );
        insert cGroup;
        
        // Add AE user to the collaboration group
        CollaborationGroupMember groupMember = new CollaborationGroupMember(
            CollaborationGroupId = cGroup.Id,
            MemberId = usrAE.Id
        );
        insert groupMember;

        User adminusr = [SELECT Id, Name FROM User WHERE Profile.Name = 'System Administrator' AND IsActive = true LIMIT 1];
        System.runAs(adminusr) {
            
            CollaborationGroup cg = [SELECT Id FROM CollaborationGroup];
            User usr = [SELECT Id FROM User WHERE UserName =: LABEL.MSD_CORE_HEQ_Integration_Username LIMIT 1];
        }
    }
    
    /**
* @description testUpdateUserVisibility is Test nmethod for UpdateUserVisibility method
* @return Void
*/
    @isTest static void testUpdateUserVisibility() {
        
        MSD_CORE_Study_detail__c sd = new MSD_CORE_Study_detail__c(
            Name = 'Test Study',
            MSD_CORE_Phase__c = 'Phase2',
            MSD_CORE_Therapeutic__c = 'Oncology',
            MSD_CORE_Clinical_Links__c = 'Test Clinical Links',
            MSD_CORE_Clinical_URL__c = 'http://testclinicalurl.com',
            MSD_CORE_Compound__c = 'Investigational Product',
            MSD_CORE_Compound_Warning__c = 'This information concerns investigational products. The safety and effectiveness of these investigational products has not been established.'
        );
        insert sd;
        String recordId = sd.Id;
        
        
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
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
        
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = sd.Id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.Visibility = 'AllUsers';
        insert cdl;
        
        System.assert([SELECT Visibility FROM ContentDocumentLink WHERE Id = :cdl.Id].Visibility == 'AllUsers', 'All Users not associated before test');
        
        
        
        test.startTest();
        
        cdl.Visibility = 'InternalUsers';
        update cdl;
        System.assert([SELECT Visibility FROM ContentDocumentLink WHERE Id = :cdl.Id].Visibility == 'InternalUsers', 'Internal Users association Failed');
        delete cdl;
        
        System.assert([SELECT COUNT() FROM ContentDocumentLink WHERE Id = :cdl.Id] == 0, 'Content Document Link deletion failed.');
        test.stopTest();
    }
    
    @isTest static void testmethod1() { 
                
        ContentWorkspace contentWorkspace = [SELECT Id, Name FROM ContentWorkspace WHERE Name = 'Test Workspace' LIMIT 1];
        
                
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
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
        
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = contentWorkspace.Id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.Visibility = 'AllUsers';
        insert cdl;
        
    }
    
    public static User createUser() {
        User user = new User(LastName = 'Userton',
                           FirstName='User',
                           Alias = 'usus',
                           Email = 'user.test@merck.com',
                           Username = Math.random() + '@' + Math.random(),
                           ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1].Id,
                           UserRoleId = [SELECT Id FROM UserRole WHERE Name = 'System Administrator' LIMIT 1].Id,
                           TimeZoneSidKey = 'GMT',
                           LanguageLocaleKey = 'en_US',
                           EmailEncodingKey = 'UTF-8',
                           LocaleSidKey = 'en_US'
        );
        insert user;
        return user;
    }
    
    
    @isTest static void testMethod2() {
        MSD_CORE_HEQ_Design_Metadata__c designMetadata = new MSD_CORE_HEQ_Design_Metadata__c(
            MSD_CORE_Status__c = 'IN_USE',
            MSD_CORE_Job_Code__c = 'US-NON-2911'
        );
        insert designMetadata;

        User usr = [SELECT Id FROM User LIMIT 1];
        
        MSD_CORE_HEQ_Template_File_Metadata__c templateFileMetadata = new MSD_CORE_HEQ_Template_File_Metadata__c(
            MSD_CORE_HEQ_Design_Metadata__c = designMetadata.Id,
            MSD_CORE_Status__c = 'PUBLISHED',
            MSD_CORE_HEQ_Type__c = 'MASTER',
            MSD_CORE_HEQ_Cloned_User__c = usr.Id
        );
        insert templateFileMetadata;

        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        
        test.startTest();
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'TestDocument.pdf';
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        cv.origin = 'H';        
        cv.MSD_CORE_HEQ_Associated_Template__c = templateFileMetadata.Id;
        Insert cv;
        test.stopTest();
    }
    
    @isTest static void testMethod3() {
        MSD_CORE_HEQ_Design_Metadata__c designMetadata = new MSD_CORE_HEQ_Design_Metadata__c(
            MSD_CORE_Status__c = 'IN_USE',
            MSD_CORE_Job_Code__c = 'US-NON-2911'
        );
        insert designMetadata;

        User usr = [SELECT Id FROM User WHERE UserName =: LABEL.MSD_CORE_HEQ_Integration_Username LIMIT 1];
        System.debug('usr>>'+usr);
        MSD_CORE_HEQ_Template_File_Metadata__c templateFileMetadata = new MSD_CORE_HEQ_Template_File_Metadata__c(
            MSD_CORE_HEQ_Design_Metadata__c = designMetadata.Id,
            MSD_CORE_Status__c = 'PUBLISHED',
            MSD_CORE_HEQ_Type__c = 'MASTER',
            MSD_CORE_HEQ_Cloned_User__c = usr.Id
        );
        insert templateFileMetadata;

        System.runAs(usr) {

            testdata();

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
            cv.MSD_CORE_HEQ_Associated_Template__c = templateFileMetadata.Id;
            Insert cv;
        }
    }

    @isTest static void testMethod4() {
        MSD_CORE_HEQ_Design_Metadata__c designMetadata = new MSD_CORE_HEQ_Design_Metadata__c(
            MSD_CORE_Status__c = 'IN_USE',
            MSD_CORE_Job_Code__c = 'US-NON-2911'
        );
        insert designMetadata;

        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        

        ContentWorkspace cw = [SELECT Id, Name FROM ContentWorkspace WHERE  Name = 'Test Workspace'];

        MSD_CORE_HEQ_Template_File_Metadata__c templateFileMetadata = new MSD_CORE_HEQ_Template_File_Metadata__c(
            MSD_CORE_HEQ_Design_Metadata__c = designMetadata.Id,
            MSD_CORE_Status__c = 'PUBLISHED',
            MSD_CORE_HEQ_Type__c = 'MASTER',
            MSD_CORE_HEQ_Cloned_User__c = usrAE.Id
        );
        insert templateFileMetadata;

        MSD_CORE_HEQ_Template_File_Metadata__c templateFileMetadata1 = new MSD_CORE_HEQ_Template_File_Metadata__c(
            MSD_CORE_HEQ_Design_Metadata__c = designMetadata.Id,
            MSD_CORE_Status__c = 'PUBLISHED',
            MSD_CORE_HEQ_Type__c = 'MASTER',
            MSD_CORE_HEQ_Cloned_User__c = usrC.Id
        );
        insert templateFileMetadata1;

        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000002';
        rob.Robot_User__c = 'testuser2@merck.com.invalid';
        insert rob;

        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'TestDocument.pdf';
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        cv.origin = 'H';        
        cv.MSD_CORE_HEQ_Associated_Template__c = templateFileMetadata.Id;
        Insert cv;

        ContentVersion cv1 = new ContentVersion();
        cv1.Title = 'Test Document';
        cv1.PathOnClient = 'TestDocument.pdf';
        cv1.VersionData = Blob.valueOf('Test Content');
        cv1.IsMajorVersion = true;
        cv1.origin = 'H';        
        cv1.MSD_CORE_HEQ_Associated_Template__c = templateFileMetadata1.Id;
        Insert cv1;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
        
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = cw.Id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.Visibility = 'AllUsers';
        insert cdl;
    }


    @isTest static void testMethod5() {
        MSD_CORE_HEQ_Design_Metadata__c designMetadata = new MSD_CORE_HEQ_Design_Metadata__c(
            MSD_CORE_Status__c = 'IN_USE',
            MSD_CORE_Job_Code__c = 'US-NON-2911'
        );
        insert designMetadata;

        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        User usr = [SELECT Id FROM User WHERE UserName =: LABEL.MSD_CORE_HEQ_Integration_Username LIMIT 1];

        ContentWorkspace cw = [SELECT Id, Name FROM ContentWorkspace WHERE  Name = 'Test Workspace'];

        System.runAs(usr) {

            testdata();

            MSD_CORE_HEQ_Template_File_Metadata__c templateFileMetadata = new MSD_CORE_HEQ_Template_File_Metadata__c(
                MSD_CORE_HEQ_Design_Metadata__c = designMetadata.Id,
                MSD_CORE_Status__c = 'PUBLISHED',
                MSD_CORE_HEQ_Type__c = 'MASTER',
                MSD_CORE_HEQ_Cloned_User__c = usrAE.Id
            );
            insert templateFileMetadata;

            MSD_CORE_HEQ_Template_File_Metadata__c templateFileMetadata1 = new MSD_CORE_HEQ_Template_File_Metadata__c(
                MSD_CORE_HEQ_Design_Metadata__c = designMetadata.Id,
                MSD_CORE_Status__c = 'PUBLISHED',
                MSD_CORE_HEQ_Type__c = 'MASTER',
                MSD_CORE_HEQ_Cloned_User__c = usrC.Id
            );
            insert templateFileMetadata1;

            PW_Robot_User__c rob = new PW_Robot_User__c();
            rob.Name = 'RobotUserSetting';
            rob.External_ID__c = 'MSD-000002';
            rob.Robot_User__c = 'testuser2@merck.com.invalid';
            insert rob;

            ContentVersion cv = new ContentVersion();
            cv.Title = 'Test Document';
            cv.PathOnClient = 'TestDocument.pdf';
            cv.VersionData = Blob.valueOf('Test Content');
            cv.IsMajorVersion = true;
            cv.origin = 'H';        
            cv.MSD_CORE_HEQ_Associated_Template__c = templateFileMetadata.Id;
            Insert cv;

            ContentVersion cv1 = new ContentVersion();
            cv1.Title = 'Test Document';
            cv1.PathOnClient = 'TestDocument.pdf';
            cv1.VersionData = Blob.valueOf('Test Content');
            cv1.IsMajorVersion = true;
            cv1.origin = 'H';        
            cv1.MSD_CORE_HEQ_Associated_Template__c = templateFileMetadata1.Id;
            Insert cv1;
            
        }
    }
        
    public static ContentDocumentLink createTestContentDocumentLink(Id parentId, Id contentDocumentId) {
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = parentId;
        cdl.ContentDocumentId = contentDocumentId;
        cdl.Visibility = 'AllUsers'; // Set visibility as needed
        return cdl;
    }
    
    //     static testMethod void testHandleAfterInsert_Positive() {
    
    //         MSD_CORE_Disease_Information__c diseaseInfo = new MSD_CORE_Disease_Information__c();
    //             diseaseInfo.Name = 'Test Disease'; 
    //             insert diseaseInfo;
    
    //         ContentVersion cv = new ContentVersion();
    //             cv.Title = 'Test Document';
    //             cv.PathOnClient = 'TestDocument.pdf';
    //             cv.VersionData = Blob.valueOf('Test Content');
    //             cv.IsMajorVersion = true;
    //             Insert cv;
    
    //         Id conDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cv.Id].ContentDocumentId;
    
    //         PW_Robot_User__c rob = new PW_Robot_User__c();
    //             rob.Name = 'RobotUserSetting';
    //             rob.External_ID__c = 'MSD-000001';
    //             rob.Robot_User__c = 'testuser@merck.com.invalid';
    //             insert rob;
    
    //         ContentDocumentLink cdl = New ContentDocumentLink();
    //             cdl.LinkedEntityId = rob.Id;
    //             cdl.ContentDocumentId = conDocId;
    //             cdl.shareType = 'V';
    //             Insert cdl;
    
    //         ContentDistribution testContentDistribution = new ContentDistribution();
    //             testContentDistribution.Name = 'Test Distribution';
    //             testContentDistribution.ContentVersionId = cv.Id;
    //             testContentDistribution.PreferencesAllowViewInBrowser = true;
    //             insert testContentDistribution;
    
    //         list<ContentDocumentLink> testCDL = new list<ContentDocumentLink> ();
    //             testCDL.add(cdl);
    
    
    //         Test.startTest();
    //             ContentDocumentLinkTriggerHandler trghandl = new ContentDocumentLinkTriggerHandler(testCDL, true); 
    //         Test.stopTest();
    // }
    
    static testMethod void testHandleAfterInsert_Positive() {
        
        MSD_CORE_Disease_Information__c diseaseInfo = new MSD_CORE_Disease_Information__c();
        diseaseInfo.Name = 'Test Disease'; 
        insert diseaseInfo;
        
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
        Insert cv;
        
        Id conDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cv.Id].ContentDocumentId;
        
        
        
        ContentDocumentLink cdl = New ContentDocumentLink();
        cdl.LinkedEntityId = diseaseInfo.Id;
        cdl.ContentDocumentId = conDocId;
        cdl.shareType = 'V';
        Insert cdl;
        
        /* ContentDocumentLink cdl1 = New ContentDocumentLink();
        cdl1.LinkedEntityId = diseaseInfo.Id;
        cdl1.ContentDocumentId = conDocId;
        cdl1.shareType = 'V';
        Insert cdl1;*/
        
        ContentDistribution testContentDistribution = new ContentDistribution();
        testContentDistribution.Name = 'Test Distribution';
        testContentDistribution.ContentVersionId = cv.Id;
        testContentDistribution.PreferencesAllowViewInBrowser = true;
        //insert testContentDistribution;
        
        list<ContentDocumentLink> testCDL = new list<ContentDocumentLink> ();
        testCDL.add(cdl);
    }
    
}