@isTest
public class MSD_CORE_HEQ_ReshareTandCTriggerTest {

    @isTest
    static void testMSD_CORE_HEQ_ReshareTandCTrigger() {
        MSD_CORE_HEQ_Terms_and_Condition__c terms = new MSD_CORE_HEQ_Terms_and_Condition__c(
            Name = 'Test Terms and Conditions',
            MSD_CORE_HEQ_Reshare__c = true  
        );
        insert terms;

        List<MSD_CORE_HEQ_UserPreference__c> userPreferences = new List<MSD_CORE_HEQ_UserPreference__c>();

        for (Integer i = 0; i < 5; i++) {
            userPreferences.add(new MSD_CORE_HEQ_UserPreference__c(
                MSD_CORE_Accepted_T_C__c = true, 
                MSD_CORE_Accepted_T_C_Date__c = Date.today().addDays(-5) 
            ));
        }
        insert userPreferences;

        System.assertEquals(5, [SELECT COUNT() FROM MSD_CORE_HEQ_UserPreference__c]);

        terms.MSD_CORE_HEQ_Reshare__c = true;
        update terms;

        List<MSD_CORE_HEQ_UserPreference__c> updatedUserPreferences = [SELECT Id, MSD_CORE_Accepted_T_C__c, MSD_CORE_Accepted_T_C_Date__c FROM MSD_CORE_HEQ_UserPreference__c];

        for (MSD_CORE_HEQ_UserPreference__c userPref : updatedUserPreferences) {
            System.assertEquals(false, userPref.MSD_CORE_Accepted_T_C__c, 'Accepted T&C should be set to false');
            System.assertEquals(null, userPref.MSD_CORE_Accepted_T_C_Date__c, 'Accepted T&C Date should be null');
        }
    }

    @isTest
    static void testNoUpdateWhenReshareIsFalse() {
        MSD_CORE_HEQ_Terms_and_Condition__c terms = new MSD_CORE_HEQ_Terms_and_Condition__c(
            Name = 'Test Terms and Conditions',
            MSD_CORE_HEQ_Reshare__c = false 
        );
        insert terms;

        List<MSD_CORE_HEQ_UserPreference__c> userPreferences = new List<MSD_CORE_HEQ_UserPreference__c>();

        for (Integer i = 0; i < 5; i++) {
            userPreferences.add(new MSD_CORE_HEQ_UserPreference__c(
                MSD_CORE_Accepted_T_C__c = true, 
                MSD_CORE_Accepted_T_C_Date__c = Date.today().addDays(-5) 
            ));
        }
        insert userPreferences;

        terms.MSD_CORE_HEQ_Reshare__c = false;
        update terms;

        List<MSD_CORE_HEQ_UserPreference__c> updatedUserPreferences = [SELECT Id, MSD_CORE_Accepted_T_C__c, MSD_CORE_Accepted_T_C_Date__c FROM MSD_CORE_HEQ_UserPreference__c];

        for (MSD_CORE_HEQ_UserPreference__c userPref : updatedUserPreferences) {
            System.assertEquals(true, userPref.MSD_CORE_Accepted_T_C__c, 'Accepted T&C should not be changed');
            System.assertNotEquals(null, userPref.MSD_CORE_Accepted_T_C_Date__c, 'Accepted T&C Date should not be null');
        }
    }
}