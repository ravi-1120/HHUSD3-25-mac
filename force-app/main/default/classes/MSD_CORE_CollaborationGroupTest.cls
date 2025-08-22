@isTest
public class MSD_CORE_CollaborationGroupTest {

    @isTest
    static void testCollaborationGroupBeforeDelete() {
        CollaborationGroup collabGroup = new CollaborationGroup(
            Name = 'Test Collaboration Group',
            CollaborationType = 'Public'  
        );
        
        insert collabGroup; 
        
        Test.startTest();
        delete collabGroup;
        Test.stopTest();

        List<CollaborationGroup> deletedGroups = [SELECT Id, Name FROM CollaborationGroup WHERE Id = :collabGroup.Id LIMIT 1];
        
        System.assertEquals(0, deletedGroups.size(), 'The CollaborationGroup record should be deleted.');
    }
}