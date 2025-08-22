/**
* Component Name:      MSD_CORE_HEQ_UserPreferenceTest
* Created By:          Shravan (Focal CXM)
* Created Date:        05/11/2024
* @description:        Test class of MSD_CORE_HEQ_UserPreferenceController
*/

@isTest
private class MSD_CORE_HEQ_UserPreferenceTest {
    
    @testSetup
    static void setup() {
        MSD_CORE_HEQ_Terms_and_Condition__c termsAndConditions = new MSD_CORE_HEQ_Terms_and_Condition__c(
            MSD_CORE_Header__c = 'Header',
            MSD_CORE_Content__c = 'Content',
            MSD_CORE_Footer__c = 'Footer'
        );
        insert termsAndConditions;
    }
    
    @isTest
    static void testGetUserPreference_NewUser() {
        Test.startTest();
        MSD_CORE_HEQ_UserPreference__c userPreference = MSD_CORE_HEQ_UserPreferenceController.getUserPreference();
        Test.stopTest();
        
        System.assertNotEquals(null, userPreference, 'User preference record should be created.');
        System.assertEquals(UserInfo.getUserId(), userPreference.MSD_CORE_User__c, 'User ID should match the current user.');
    }
    
    @isTest
    static void testGetUserPreference_ExistingUser() {
        MSD_CORE_HEQ_UserPreference__c userPreference = new MSD_CORE_HEQ_UserPreference__c(
            MSD_CORE_User__c = UserInfo.getUserId(),
            MSD_CORE_Accepted_T_C__c = true
        );
        insert userPreference;
        
        Test.startTest();
        MSD_CORE_HEQ_UserPreference__c fetchedUserPreference = MSD_CORE_HEQ_UserPreferenceController.getUserPreference();
        Test.stopTest();
        
        System.assertNotEquals(null, fetchedUserPreference, 'User preference record should be retrieved.');
        System.assertEquals(userPreference.Id, fetchedUserPreference.Id, 'Fetched User Preference ID should match the inserted record.');
    }
    
    @isTest
    static void testUpdateUserPreference_NewUser() {
        Boolean acceptedTC = true;
        
        Test.startTest();
        MSD_CORE_HEQ_UserPreferenceController.updateUserPreference(acceptedTC);
        Test.stopTest();
        
        MSD_CORE_HEQ_UserPreference__c userPreference = [
            SELECT MSD_CORE_User__c, MSD_CORE_Accepted_T_C__c, MSD_CORE_Accepted_T_C_Date__c
            FROM MSD_CORE_HEQ_UserPreference__c
            WHERE MSD_CORE_User__c = :UserInfo.getUserId()
            LIMIT 1
        ];
        
        System.assertEquals(UserInfo.getUserId(), userPreference.MSD_CORE_User__c, 'User ID should match the current user.');
        System.assertEquals(acceptedTC, userPreference.MSD_CORE_Accepted_T_C__c, 'Accepted T&C should match the input value.');
        System.assertEquals(System.today(), userPreference.MSD_CORE_Accepted_T_C_Date__c, 'Accepted T&C Date should be today.');
    }
    
    @isTest
    static void testUpdateUserPreference_ExistingUser() {
        MSD_CORE_HEQ_UserPreference__c userPreference = new MSD_CORE_HEQ_UserPreference__c(
            MSD_CORE_User__c = UserInfo.getUserId(),
            MSD_CORE_Accepted_T_C__c = false
        );
        insert userPreference;
        
        Boolean acceptedTC = true;
        
        Test.startTest();
        MSD_CORE_HEQ_UserPreferenceController.updateUserPreference(acceptedTC);
        Test.stopTest();
        
        MSD_CORE_HEQ_UserPreference__c updatedUserPreference = [
            SELECT MSD_CORE_Accepted_T_C__c, MSD_CORE_Accepted_T_C_Date__c
            FROM MSD_CORE_HEQ_UserPreference__c
            WHERE Id = :userPreference.Id
            LIMIT 1
        ];
        
        System.assertEquals(acceptedTC, updatedUserPreference.MSD_CORE_Accepted_T_C__c, 'Accepted T&C should match the input value.');
        System.assertEquals(System.today(), updatedUserPreference.MSD_CORE_Accepted_T_C_Date__c, 'Accepted T&C Date should be today.');
    }
    
    @isTest
    static void testGetTermsAndConditions() {
        Test.startTest();
        MSD_CORE_HEQ_Terms_and_Condition__c termsAndConditions = MSD_CORE_HEQ_UserPreferenceController.getTermsAndConditions();
        Test.stopTest();
        
        System.assertNotEquals(null, termsAndConditions, 'Terms and Conditions record should be retrieved.');
        System.assertEquals('Header', termsAndConditions.MSD_CORE_Header__c, 'Header should match the test setup value.');
        System.assertEquals('Content', termsAndConditions.MSD_CORE_Content__c, 'Content should match the test setup value.');
        System.assertEquals('Footer', termsAndConditions.MSD_CORE_Footer__c, 'Footer should match the test setup value.');
    }
}