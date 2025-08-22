@IsTest
public class MSD_CORE_CollaborationGroupHandlerTest {
    
    @TestSetup
    static void setupTestData() {
        // Create Robot User Setting
        PW_Robot_User__c rob = new PW_Robot_User__c(
            Name = 'RobotUserSetting',
            External_ID__c = 'MSD-000001',
            Robot_User__c = 'testuser@merck.com.invalid'
        );
         insert rob;
    }
    
    // Existing helper method to create test user
    private static User createTestUser(String uniqueSuffix, String profileName) {
        Profile testProfile = [SELECT Id FROM Profile WHERE Name = :profileName LIMIT 1];
        
        User testUser = new User(
            Username = 'tesHEQusr' + uniqueSuffix + '@example.com',
            LastName = 'tesHEQusr' + uniqueSuffix,
            Email = 'tesHEQusr' + uniqueSuffix + '@msd.com',
            ProfileId = testProfile.Id,
            Alias = 'test' + uniqueSuffix,
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            IsActive = true
        );
        insert testUser;
        return testUser;
    }
    
    
    @IsTest
    static void testHandleGroupDeletionWithNoHEUsers() {
        
        
        // Create test group
        CollaborationGroup testGroup = new CollaborationGroup(
            Name = 'Test Group',
            CollaborationType = 'Public' 
        );
        insert testGroup;
        
        // Create users with standard profile
        User u1 = createTestUser('1', 'Standard User');
        User u2 = createTestUser('2', 'Standard User');
        
        // Create group members
        CollaborationGroupMember member1 = new CollaborationGroupMember(
            CollaborationGroupId = testGroup.Id, 
            MemberId = u1.Id
        );
        CollaborationGroupMember member2 = new CollaborationGroupMember(
            CollaborationGroupId = testGroup.Id, 
            MemberId = u2.Id
        );
        insert new List<CollaborationGroupMember>{member1, member2};
            
            // Create content version
            ContentVersion cv = new ContentVersion(
                Title = 'Test Document',
                PathOnClient = 'TestDocument.pdf',
                VersionData = Blob.valueOf('Test Content'),
                IsMajorVersion = true,
                Origin = 'H'
            );
        insert cv;  
        
        // Get content document
        ContentDocument cd = [
            SELECT Id, Title 
            FROM ContentDocument 
            WHERE LatestPublishedVersionId = :cv.Id 
            LIMIT 1
        ];
        
        // Create content document links
        List<ContentDocumentLink> links = new List<ContentDocumentLink>{
            new ContentDocumentLink(
                LinkedEntityId = testGroup.Id, 
                ContentDocumentId = cd.Id,
                Visibility = 'AllUsers'
            ),
                new ContentDocumentLink(
                    LinkedEntityId = u1.Id,  
                    ContentDocumentId = cd.Id,
                    Visibility = 'AllUsers'
                ),
                new ContentDocumentLink(
                    LinkedEntityId = u2.Id,  
                    ContentDocumentId = cd.Id,
                    Visibility = 'AllUsers'
                )
                };
                    insert links;
        
        Test.startTest();
        MSD_CORE_CollaborationGroupHandler.handleGroupDeletion(new List<CollaborationGroup>{ testGroup });
        Test.stopTest();
        
        // Verify no content document links are deleted
        List<ContentDocumentLink> remainingLinks = [
            SELECT Id 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId IN (:testGroup.Id, :u1.Id, :u2.Id)
        ];
        System.assertEquals(3, remainingLinks.size(), 'No ContentDocumentLinks should be deleted.');
    }
    
    @IsTest
    static void testHandleGroupDeletion() {
        // Create test group
        CollaborationGroup testGroup = new CollaborationGroup(
            Name = 'Test Group',
            CollaborationType = 'Public' 
        );
        insert testGroup;
        
        // Create test users
        User u1 = new User(
            Username = 'tesHEQusr@example.com',
            LastName = 'tesHEQusr1',
            Email = 'tesHEQusr@msd.com',
            ProfileId = UserInfo.getProfileId(),
            Alias = 'tesHEQus',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            IsActive = true
        );
        insert u1;
        
        User u2 = new User(
            Username = 'tesHEQusr2@example.com',
            LastName = 'tesHEQusr2',
            Email = 'tesHEQusr2@msd.com',
            ProfileId = UserInfo.getProfileId(),
            Alias = 'tesHEQu2',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            IsActive = true
        );
        insert u2;
        
        // Create group members
        CollaborationGroupMember member1 = new CollaborationGroupMember(
            CollaborationGroupId = testGroup.Id, 
            MemberId = u1.Id
        );
        insert member1;
        
        CollaborationGroupMember member2 = new CollaborationGroupMember(
            CollaborationGroupId = testGroup.Id, 
            MemberId = u2.Id
        );
        insert member2;
        
        // Create content version
        ContentVersion cv = new ContentVersion(
            Title = 'Test Document',
            PathOnClient = 'TestDocument.pdf',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true,
            Origin = 'H'
        );
        insert cv;  
        
        // Get content document
        ContentDocument cd = [
            SELECT Id, Title 
            FROM ContentDocument 
            WHERE LatestPublishedVersionId = :cv.Id 
            LIMIT 1
        ];
        
        // Create content document links
        List<ContentDocumentLink> links = new List<ContentDocumentLink>{
            new ContentDocumentLink(
                LinkedEntityId = testGroup.Id, 
                ContentDocumentId = cd.Id,
                Visibility = 'AllUsers'
            ),
                new ContentDocumentLink(
                    LinkedEntityId = u1.Id,  
                    ContentDocumentId = cd.Id,
                    Visibility = 'AllUsers'
                ),
                new ContentDocumentLink(
                    LinkedEntityId = u2.Id,  
                    ContentDocumentId = cd.Id,
                    Visibility = 'AllUsers'
                )
                };
                    insert links;
        
        Test.startTest();
        MSD_CORE_CollaborationGroupHandler.handleGroupDeletion(new List<CollaborationGroup>{ testGroup });
        Test.stopTest();
        
        // Verify content document links are deleted
        Set<Id> idsToCheck = new Set<Id>{testGroup.Id, u1.Id, u2.Id};
            List<ContentDocumentLink> remainingLinks = [
                SELECT Id 
                FROM ContentDocumentLink 
                WHERE LinkedEntityId IN :idsToCheck
            ];
        System.assertEquals(3, remainingLinks.size(), 'ContentDocumentLinks should be deleted for group and members.');
        
        // Verify content document is not deleted
        List<ContentDocument> docs = [
            SELECT Id 
            FROM ContentDocument 
            WHERE Id = :cd.Id
        ];
        System.assertNotEquals(0, docs.size(), 'ContentDocument should not be deleted.');
    }
    
    @IsTest
    static void testGroupNotAllowed() {
        // Create group with non-allowed name
        CollaborationGroup testGroup = new CollaborationGroup(
            Name = 'NonAllowed Group',
            CollaborationType = 'Public'  
        );
        insert testGroup;
        
        Test.startTest();
        MSD_CORE_CollaborationGroupHandler.handleGroupDeletion(new List<CollaborationGroup>{ testGroup });
        Test.stopTest();
        
        // Verify no content document links are deleted
        List<ContentDocumentLink> remainingLinks = [
            SELECT Id 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId = :testGroup.Id
        ];
        System.assertEquals(0, remainingLinks.size(), 'No ContentDocumentLinks should be deleted for non-allowed group.');
    }
    
    @IsTest
    static void testNoContentDocumentLink() {
        // Create group with no links
        CollaborationGroup testGroup = new CollaborationGroup(
            Name = 'GroupWithNoLinks',
            CollaborationType = 'Private'  
        );
        insert testGroup;
        
        Test.startTest();
        MSD_CORE_CollaborationGroupHandler.handleGroupDeletion(new List<CollaborationGroup>{ testGroup });
        Test.stopTest();
        
        // Verify no content document links exist
        List<ContentDocumentLink> remainingLinks = [
            SELECT Id 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId = :testGroup.Id
        ];
        System.assertEquals(0, remainingLinks.size(), 'No ContentDocumentLinks should be found for group without links.');
    }
    
    @IsTest
    static void testNullOrEmptyInput() {
        Test.startTest();
        // Test null input
        MSD_CORE_CollaborationGroupHandler.handleGroupDeletion(null);
        
        // Test empty list
        MSD_CORE_CollaborationGroupHandler.handleGroupDeletion(new List<CollaborationGroup>());
        Test.stopTest();
        
    }
}