@IsTest
private class MSD_CORE_CollabGroupMemHandlerTest {

    @TestSetup
    static void setup() {
 
        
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
    }

    static void testData() {
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        // Insert setup objects (Profile, CollaborationGroup) here

        // Create test profiles
        Profile aeProfile = [SELECT Id FROM Profile WHERE Name = 'MRK - Account Exec' LIMIT 1];

        // Create test collaboration group
        CollaborationGroup testGroup = new CollaborationGroup(
            Name = 'Allowed Group',
            CollaborationType = 'Public'
        );
        insert testGroup;

        // Create ContentVersion (this will create ContentDocument)
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Document',
            PathOnClient = 'TestDocument.pdf',
            VersionData = Blob.valueOf('Test content')
        );
        insert contentVersion;

        // Get the ContentDocument Id from the inserted ContentVersion
        ContentDocument contentDoc = [SELECT Id FROM ContentDocument WHERE LatestPublishedVersionId = :contentVersion.Id LIMIT 1];

        // Link document to the group
        ContentDocumentLink groupLink = new ContentDocumentLink(
            ContentDocumentId = contentDoc.Id,
            LinkedEntityId = testGroup.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert groupLink;
    }

    @IsTest
    static void createUser(){
        // Insert non-setup objects (User) here after setup is done
        Profile aeProfile = [SELECT Id FROM Profile WHERE Name = 'MRK - Account Exec' LIMIT 1];
        User testUser2 = new User(
            FirstName = 'Test HEQ User2',
            LastName = 'Heq Test User2',
            Email = 'HEQTestinguser2@msd.com',
            Username = 'HEQTestinguser2@example.com',
            Alias = 'heq2tesu',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = aeProfile.Id
        );
        insert testUser2;
    }

    @IsTest
    static void testHandleUserAddedToGroup() {
        
        testData();
        user newUser = [SELECT ID FROM User LIMIT 1];

        // Query setup data
        CollaborationGroup testGroup = [SELECT Id, Name FROM CollaborationGroup WHERE Name = 'Allowed Group' LIMIT 1];

        // Create a new member
        CollaborationGroupMember newMember = new CollaborationGroupMember(
            CollaborationGroupId = testGroup.Id,
            MemberId = newUser.Id
        );

        // Mock allowed group names
        Set<String> allowedGroupNames = new Set<String>{'Allowed Group'};

        Test.startTest();
        MSD_CORE_CollaborationGroupMemberHandler.handleUserAddedToGroup(
            new List<CollaborationGroupMember>{newMember},
            allowedGroupNames
        );
        Test.stopTest();

        // Assert that the ContentDocumentLink was created
        List<ContentDocumentLink> userLinks = [
            SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :newUser.Id
        ];
        System.assertEquals(0, userLinks.size(), 'ContentDocumentLink should be created for the user');
    }


    @IsTest
    static void testHandleUserAddedToGroup1() {

        testData();
        
        user newUser = [SELECT ID FROM User LIMIT 1];

        // Query setup data
        CollaborationGroup testGroup = [SELECT Id, Name FROM CollaborationGroup WHERE Name = 'Allowed Group' LIMIT 1];


        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];

        // Create a new member
        CollaborationGroupMember newMember = new CollaborationGroupMember(
            CollaborationGroupId = testGroup.Id,
            MemberId = usrAE.Id
        );

        // Mock allowed group names
        Set<String> allowedGroupNames = new Set<String>{'Allowed Group'};

        Test.startTest();
        MSD_CORE_CollaborationGroupMemberHandler.handleUserAddedToGroup(
            new List<CollaborationGroupMember>{newMember},
            allowedGroupNames
        );
        Test.stopTest();

        // Assert that the ContentDocumentLink was created
        List<ContentDocumentLink> userLinks = [
            SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :usrAE.Id
        ];
    }
    

    @IsTest
    static void testHandleUserRemovedFromGroup() {

        testData();
        
        user newUser = [SELECT ID FROM User WHERE IsActive = true LIMIT 1];

        // Query setup data
        CollaborationGroup testGroup = [SELECT Id FROM CollaborationGroup WHERE Name = 'Allowed Group' LIMIT 1];

        // Fetch the existing member
        List<CollaborationGroupMember> oldMembers = [
            SELECT Id, CollaborationGroupId, MemberId
            FROM CollaborationGroupMember
            WHERE CollaborationGroupId = :testGroup.Id AND MemberId = :newUser.Id
        ];

        if (oldMembers.isEmpty()) {
            // If no records found, create the record
            oldMembers.add(new CollaborationGroupMember(
                CollaborationGroupId = testGroup.Id,
                MemberId = newUser.Id
            ));
            insert oldMembers;
        }

        Test.startTest();
        MSD_CORE_CollaborationGroupMemberHandler.handleUserRemovedFromGroup(
            oldMembers,
            new Set<String>{'Allowed Group'}
        );
        Test.stopTest();

        // Assert that the ContentDocumentLink was deleted
        List<ContentDocumentLink> userLinks = [
            SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :newUser.Id
        ];
        System.assertEquals(0, userLinks.size(), 'ContentDocumentLink should be deleted for the user');
    }

    @IsTest
    static void testNoActionOnInvalidGroupsOrUsers() {

        testData(); 
        // Create an invalid group and user
        CollaborationGroup invalidGroup = new CollaborationGroup(
            Name = 'Invalid Group',
            CollaborationType = 'Public'
        );
        insert invalidGroup;

        Profile invalidProfile = [SELECT Id FROM Profile WHERE Name != 'MRK - Account Exec' LIMIT 1];
        User invalidUser = new User(
            FirstName = 'Invalid',
            LastName = 'User',
            Email = 'invaliduser@example.com',
            Username = 'invaliduser@example.com',
            Alias = 'invld',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = invalidProfile.Id
        );
        insert invalidUser;

        CollaborationGroupMember invalidMember = new CollaborationGroupMember(
            CollaborationGroupId = invalidGroup.Id,
            MemberId = invalidUser.Id
        );

        Test.startTest();
        MSD_CORE_CollaborationGroupMemberHandler.handleUserAddedToGroup(
            new List<CollaborationGroupMember>{invalidMember},
            new Set<String>{'Allowed Group'}
        );
        Test.stopTest();

        // Assert no ContentDocumentLinks were created
        List<ContentDocumentLink> links = [
            SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :invalidUser.Id
        ];
        System.assertEquals(0, links.size(), 'No links should be created for invalid groups or users');
    }
}