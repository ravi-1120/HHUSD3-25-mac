@isTest
public class MSD_CORE_CollabGroupMemberTriggerTest {

    @isTest
    public static void testCollaborationGroupMemberInsert() {
        CollaborationGroup collaborationGroup = new CollaborationGroup(
            Name = 'Test Collaboration Group',
            CollaborationType = 'Private'  
        );
        insert collaborationGroup;

        User testUser = [SELECT Id FROM User WHERE IsActive = TRUE LIMIT 1];

        CollaborationGroupMember cgm = new CollaborationGroupMember(
            CollaborationGroupId = collaborationGroup.Id,
            MemberId = testUser.Id
        );
        
        Test.startTest();
        
        insert cgm;

        System.debug('Inserted record count: ' + [SELECT COUNT() FROM CollaborationGroupMember WHERE CollaborationGroupId = :collaborationGroup.Id]);

        Test.stopTest();

        }

    @isTest
    public static void testCollaborationGroupMemberDelete() {
        CollaborationGroup collaborationGroup = new CollaborationGroup(
            Name = 'Test Collaboration Group',
            CollaborationType = 'Private'  
        );
        insert collaborationGroup;

        User testUser = [SELECT Id FROM User WHERE IsActive = TRUE LIMIT 1];

        CollaborationGroupMember cgm = new CollaborationGroupMember(
            CollaborationGroupId = collaborationGroup.Id,
            MemberId = testUser.Id
        );
        insert cgm;

        Test.startTest();
        
        delete cgm;

        System.debug('Remaining record count after delete: ' + [SELECT COUNT() FROM CollaborationGroupMember WHERE CollaborationGroupId = :collaborationGroup.Id]);

        Test.stopTest();

        }
    
    @isTest
    public static void testTriggerWithMultipleRecords() {
        CollaborationGroup collaborationGroup = new CollaborationGroup(
            Name = 'Test Collaboration Group',
            CollaborationType = 'Private' 
        );
        insert collaborationGroup;

        User testUser1 = [SELECT Id FROM User WHERE IsActive = TRUE LIMIT 1];
        User testUser2 = [SELECT Id FROM User WHERE IsActive = TRUE LIMIT 1 OFFSET 1]; // Fetch another active user

        CollaborationGroupMember cgm1 = new CollaborationGroupMember(
            CollaborationGroupId = collaborationGroup.Id,
            MemberId = testUser1.Id
        );
        
        CollaborationGroupMember cgm2 = new CollaborationGroupMember(
            CollaborationGroupId = collaborationGroup.Id,
            MemberId = testUser2.Id
        );

        Test.startTest();
        
        insert new List<CollaborationGroupMember>{ cgm1, cgm2 };

        System.debug('Inserted record count: ' + [SELECT COUNT() FROM CollaborationGroupMember WHERE CollaborationGroupId = :collaborationGroup.Id]);

        Test.stopTest();

    }
}