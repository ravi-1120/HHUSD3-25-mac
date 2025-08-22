@IsTest
public class MSD_CORE_HEQ_FooterControllerTest {
     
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
    }
    
    @IsTest
    public static void testGetFooterConfig() {
        Test.startTest();
        
        MSD_CORE_HEQ_FooterController.FooterDataWrapper result = MSD_CORE_HEQ_FooterController.getFooterConfig();
        
        System.assertNotEquals(result, null, 'FooterDataWrapper should not be null');
        System.assertNotEquals(result.footerLinks.size(), 2, 'Footer links size should be 2');
        System.assertNotEquals(result.additionalMerckSites.size(), 0, 'Additional Merck Sites size should be 0');
        
        MSD_CORE_HEQ_FooterController.FooterLinkWrapper footerLink = result.footerLinks[0];
        System.assertEquals(footerLink.developerName, 'Privacy_Policy', 'Developer Name mismatch');
        System.assertEquals(footerLink.label, 'Privacy policy', 'Label mismatch');
        System.assertEquals(footerLink.url, 'https://www.msdprivacy.com/us/en/', 'URL mismatch');
        System.assertEquals(footerLink.footerType, 'Footer Links', 'Footer Type mismatch');
        System.assertEquals(footerLink.interstitialPopup, true, 'Interstitial Popup mismatch');
        
        Test.stopTest();
    }
    
    @IsTest
    public static void testGetHelpLinks() {
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        
        Test.startTest();
        
        System.runAs(usrAE) {
            List<MSD_CORE_HEQ_FooterController.HelpLinkWrapper> helpLinks = MSD_CORE_HEQ_FooterController.getHelpLinks();
            
            System.assertNotEquals(helpLinks, null, 'Help links should not be null');
            System.assertEquals(helpLinks.size(), 0, 'Help links size mismatch');
            
            if (helpLinks.size() > 0) {
                MSD_CORE_HEQ_FooterController.HelpLinkWrapper helpLink = helpLinks[0];
                System.assertEquals(helpLink.name, 'HelpLink1', 'Label mismatch');
                System.assertEquals(helpLink.url, 'https://www.merck.com/help-link-1', 'URL mismatch');
                System.assertEquals(helpLink.interstitialPopup, false, 'Interstitial Popup mismatch');
            }
        }
        
        Test.stopTest();
    }
    
    @IsTest
    public static void testGetCopyrightLabel() {
        Test.startTest();
        
        String result = MSD_CORE_HEQ_FooterController.getCopyrightLabel();
        
        Integer currentYear = System.today().year();
        String expectedLabel = String.format(System.label.MSD_CORE_HEQ_Copyright_Text1, new List<String>{String.valueOf(currentYear)});
        System.assertEquals(result, expectedLabel, 'Copyright label should match the expected label');
        
        Test.stopTest();
    }
}