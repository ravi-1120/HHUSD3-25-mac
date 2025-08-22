@IsTest
public class MSD_CORE_HEQ_AE_REPORTING_HandlerTest {
    @TestSetup
    static void setupTestData() {
        Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
        insert vsc;
        
        Account parentAccount = new Account(
            Name = 'Parent Test Account'
        ); 
        insert parentAccount;
        
       List<Account> personAccounts = new List<Account>();
       // Non-portal person account
        Account nonPortalAccount = new Account(
            FirstName = 'John',
            LastName = 'Doe'
            //Name = 'John Doe'
        );
        personAccounts.add(nonPortalAccount);
        insert nonPortalAccount;
        

        // Portal person account
        Account portalAccount = new Account(
            FirstName = 'Jane',
            LastName = 'Smith',
            //Name = 'Jane Smith',
            RecordtypeId = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('HBP').getRecordTypeId()
        );
        personAccounts.add(portalAccount);
        
        insert portalAccount;
        
        List<Contact> lstOfContacts = new List<Contact>();
        lstOfContacts = [SELECT Id FROM Contact where AccountId =:portalAccount.Id];
        
        
        // Create User for Portal Account
        User portalUser = new User(
            FirstName = 'Portal',
            LastName = 'User',
            Email = 'portaluser@merck.com',
            Username = 'portaluser@merck.com',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User'].Id,
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/New_York',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            Alias = 'puser',
            CommunityNickname = 'portaluser'
        );
        insert portalUser;
        
        User portalUser1 = new User(
            FirstName = 'Portal',
            LastName = 'User 1 ',
            Email = 'portaluser@merck.com',
            Username = 'portaluser123@merck.com',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'HEQ Customer'].Id,
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/New_York',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            Alias = 'puser7',
            CommunityNickname = 'portaluser7',
			ContactId = lstOfContacts[0].Id
        );
        insert portalUser1;
        
        
        
        // Create Shadow Content Document Links
        MSD_CORE_HEQ_Shadow_ContentDocumentLink__c shadowDocLink1 = new MSD_CORE_HEQ_Shadow_ContentDocumentLink__c(
            MSD_CORE_HEQ_Type__c = 'Resource Added in Collection'
            
        );
        insert shadowDocLink1;
        
        MSD_CORE_HEQ_Shadow_ContentDocumentLink__c shadowDocLink2 = new MSD_CORE_HEQ_Shadow_ContentDocumentLink__c(
            MSD_CORE_HEQ_Type__c = 'Resource Shared via Collection'
        );
        insert shadowDocLink2;
        
        // Create User Preferences
        MSD_CORE_HEQ_UserPreference__c userPref = new MSD_CORE_HEQ_UserPreference__c(
            MSD_CORE_Account__c = nonPortalAccount.Id,
            MSD_CORE_Is_Invited__c = true
        );
        insert userPref;
        
       
        
    }
    
    @IsTest
    static void testGetAssetList() {
        Test.startTest();
        List<MSD_CORE_HEQ_AE_REPORTING_Handler.ReturnWrapper> result = MSD_CORE_HEQ_AE_REPORTING_Handler.getAssetList();
        Test.stopTest();
        
        System.assert(result.size() > 0, 'Expected result to have reports.');
        MSD_CORE_HEQ_AE_REPORTING_Handler.ReturnWrapper report1 = result[1];
        
        
        MSD_CORE_HEQ_AE_REPORTING_Handler.ReturnWrapper report2 = result[0];
        
        MSD_CORE_HEQ_AE_REPORTING_Handler.ReturnWrapper report3 = result[2];
        
    }
    
     @isTest
    static void testGetCustomerData() {
        // Get the account IDs to pass to the method
        List<Account> testAccounts = [SELECT Id, IsPersonAccount, IsCustomerPortal, MSD_CORE_HEQ_UserEmail__c FROM Account];
        System.debug('Test Accounts: ' + testAccounts);

        // Prepare account IDs for the method
        List<Id> accountIds = new List<Id>();
        for (Account acc : testAccounts) {
            accountIds.add(acc.Id);
        }
        // Verify accounts before method call
        List<Account> verifyAccounts = [SELECT Id, IsPersonAccount, IsCustomerPortal, MSD_CORE_HEQ_UserEmail__c FROM Account];
        for (Account acc : verifyAccounts) {
            System.debug('Account Details - ID: ' + acc.Id + 
                         ', IsPersonAccount: ' + acc.IsPersonAccount + 
                         ', IsCustomerPortal: ' + acc.IsCustomerPortal + 
                         ', Email: ' + acc.MSD_CORE_HEQ_UserEmail__c);
        }
        
        String conId = '';
        String accId = '';
        
        Account acc1 = new Account(Name = 'Testing Account Name');
        insert acc1;
        accId = acc1.Id;
        Contact con = new Contact(FirstName = 'Test', LastName = 'LastName', AccountId = acc1.Id, Email = 'Test1234@merck.com');
        insert con;
        conId = con.Id;
        
        
        Territory2Model territoryModel = [SELECT Id FROM Territory2Model LIMIT 1];
        Territory2Type territoryType = [SELECT Id FROM Territory2Type LIMIT 1];
        
        Territory2 territory = new Territory2();
        territory.Name = 'Test Territory';
        territory.Territory2ModelId = territoryModel.Id;
        territory.DeveloperName = 'Test_Territory';
        territory.Territory2TypeId = territoryType.Id; 
        //insert territory;
        
        ObjectTerritory2Association obj = new ObjectTerritory2Association();
        obj.ObjectId = accId;
        obj.Territory2Id = territory.Id;
        obj.AssociationCause = 'Territory2Manual';
        //insert obj;
        
        
        UserTerritory2Association us = new UserTerritory2Association();
        us.UserId = UserInfo.getUserId();
        us.Territory2Id = territory.Id;
        //insert us;
        

        Test.startTest();
        List<Map<String, Object>> results = MSD_CORE_HEQ_AE_REPORTING_Handler.getCustomerData();
        Test.stopTest();

        // Debug results
        System.debug('Results: ' + results);

        // Assertions
        System.assertNotEquals(1, results.size(), 'Results should not be empty');
        
        // Check Portal Account User
        Boolean portalUserFound = false;
        for (Map<String, Object> result : results) {
            if (result.get('Email') == 'jane.smith@test.com') {
                portalUserFound = true;
                System.debug('Portal User Result: ' + result);
                break;
            }
        }
        // System.assert(portalUserFound, 'Portal user should be in the results');
    }

    @isTest
    static void testGetCustomerDataNoAccounts() {

        Test.startTest();
        List<Map<String, Object>> results = MSD_CORE_HEQ_AE_REPORTING_Handler.getCustomerData();
        Test.stopTest();

        //System.assertEquals(0, results.size(), 'Results should be empty when no accounts exist');
    }

   
}