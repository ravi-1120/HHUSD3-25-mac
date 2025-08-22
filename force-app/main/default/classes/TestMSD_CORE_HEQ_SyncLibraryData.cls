@isTest
public class TestMSD_CORE_HEQ_SyncLibraryData {
    
 /*   @testSetup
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
        
        
        ContentWorkspace cw = new ContentWorkspace(Name = 'Test Library');
        insert cw;
        
        
        
        // Create a default permission for the workspace
        ContentWorkspacePermission cwPermission = new ContentWorkspacePermission(
            
        );
        insert cwPermission;
        
    }
    
   @isTest
    static void testSyncResourceSuccess() {
        

        ContentWorkspace cw = [SELECT Id, Name FROM ContentWorkspace LIMIT 1];
            System.debug('cw<>>>>'+cw);
        ContentWorkspaceMember cwm = [SELECT Id, MemberId FROM ContentWorkspaceMember WHERE ContentWorkspaceId =: cw.Id];
		System.debug('cwm<>>>>'+cwm);
        
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;

        // Create a ContentVersion and link it to the ContentWorkspace
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'TestDocument.pdf';
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        cv.origin = 'H';        
        Insert cv;

        // Fetch the ContentDocumentId
        Id contentDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;
        
        List<ContentDocumentLink> cdlink = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =: cw.Id];
        System.debug('cdlink>>>'+cdlink);

        Test.startTest();
        // Call the syncResource method
        String result = MSD_CORE_HEQ_SyncLibraryData.syncResource();
        System.assertEquals('Success', result);

        Test.stopTest();
    }
    
    @isTest
    static void testSyncResourceWithNoWorkspaces() {
        Test.startTest();
        
        // Ensure no ContentWorkspaces exist for the test
        String result = MSD_CORE_HEQ_SyncLibraryData.syncResource();
        System.assertEquals('Success', result);
        
        Test.stopTest();
    }
    
    @isTest
    static void testSyncResourceForException() {
        Test.startTest();
        
        // Simulate an exception by using invalid data
        try {
            String result = MSD_CORE_HEQ_SyncLibraryData.syncResource();
            
        } catch (Exception ex) {
            System.debug(ex);
        }
        
        Test.stopTest();
    }
    @isTest
    static void testSyncResourceNoWorkspaces() {
        // Define profile names for admins with no workspaces created
        List<String> adminProfileNames = LABEL.MSD_CORE_HEQ_AdminProfile.split(';');
        
        // Mock empty ContentWorkspace data
        List<ContentWorkspace> cwList = new List<ContentWorkspace>();
        
        
        // Call the syncResource method
        String result = MSD_CORE_HEQ_SyncLibraryData.syncResource();
        
        // Assert no work to be done
        System.assertEquals('Success', result);
    }
    
    @isTest
    static void testSyncResourceException() {
        
        String result = MSD_CORE_HEQ_SyncLibraryData.syncResource();
        
    }*/
    
}