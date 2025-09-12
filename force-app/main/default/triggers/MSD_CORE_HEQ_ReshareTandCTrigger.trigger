/**
* Component Name:      MSD_CORE_HEQ_ReshareTandCTrigger
* Created By:          Shravan (Focal CXM)
* Created Date:        5th Oct 2024
* @description:        This trigger is used to reshare the terms and conditions popup to customers.
* Test Class:          MSD_CORE_HEQ_ReshareTandCTriggerTest
*/

trigger MSD_CORE_HEQ_ReshareTandCTrigger on MSD_CORE_HEQ_Terms_and_Condition__c (after insert, after update) {
    List<MSD_CORE_HEQ_UserPreference__c> userPreferencesToUpdate = new List<MSD_CORE_HEQ_UserPreference__c>();
    // List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
    
    // EmailTemplate emailTemplate = [SELECT Id, Body, Subject, HtmlValue 
    //                                FROM EmailTemplate 
    //                                WHERE DeveloperName = 'HEQ_Request_to_accept_Terms_and_Conditions_1728126003306' 
    //                                LIMIT 1];
    
    // if (emailTemplate != null) {
    //     System.debug('Email Template fetched: ' + emailTemplate.Subject);
    // } else {
    //     System.debug('Email template not found.');
    //     return; // Exit if template not found
    // }
    
    // Fetch the Org-Wide Email Address
    MSD_CORE_HEQ_Portal_Setting__mdt[] heqSettings = [SELECT Id, MSD_CORE_HEQ_ORG_Wide_Address__c 
                                                      FROM MSD_CORE_HEQ_Portal_Setting__mdt 
                                                      WHERE DeveloperName='MSD_CORE_Health_EQ_Portal'];
    
    String orgwideadd = '';
    if (!heqSettings.isEmpty()) {
        orgwideadd = heqSettings[0].MSD_CORE_HEQ_ORG_Wide_Address__c;
        System.debug('Org-Wide Email Address fetched: ' + orgwideadd);
    } else {
        System.debug('Organization-wide email address setting not found.');
    }
    
    for (MSD_CORE_HEQ_Terms_and_Condition__c terms : Trigger.new) {
        System.debug('Processing Terms and Conditions record: ' + terms.Id);
        if (terms.MSD_CORE_HEQ_Reshare__c == true) {
            System.debug('MSD_CORE_HEQ_Reshare__c is true for record: ' + terms.Id);
            
            List<MSD_CORE_HEQ_UserPreference__c> userPreferences = [
                SELECT Id, MSD_CORE_Accepted_T_C__c, MSD_CORE_Accepted_T_C_Date__c
                FROM MSD_CORE_HEQ_UserPreference__c
                WHERE MSD_CORE_Accepted_T_C__c = true
            ];
            
            System.debug('User Preferences to update: ' + userPreferences.size());
            
            for (MSD_CORE_HEQ_UserPreference__c userPref : userPreferences) {
                userPref.MSD_CORE_Accepted_T_C__c = false;
                userPref.MSD_CORE_Accepted_T_C_Date__c = null; // Clear the date field
                userPreferencesToUpdate.add(userPref);
            }
            
            if (!userPreferencesToUpdate.isEmpty()) {
                update userPreferencesToUpdate;
                System.debug('User Preferences updated successfully.');
            } else {
                System.debug('No User Preferences to update.');
            }
            
            // Send emails to registered customers
            /*
List<Account> registeredCustomers = [
SELECT Id, Name, FirstName, MSD_CORE_HEQ_Email__c 
FROM Account 
WHERE IsCustomerPortal = true AND MSD_CORE_HEQ_Email__c != null
];

System.debug('Registered customers fetched: ' + registeredCustomers.size());

for (Account account : registeredCustomers) {
if (String.isNotBlank(account.MSD_CORE_HEQ_Email__c)) {
Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();

String emailBody = emailTemplate.HtmlValue
.replace('{privacyLink}', '<a href="' + System.Label.MSD_CORE_HEQ_PrivacyLink + '">Merck Privacy Statement</a>');

email.setToAddresses(new String[] { account.MSD_CORE_HEQ_Email__c });
email.setSubject(emailTemplate.Subject);
email.setHtmlBody(emailBody); 
email.setSaveAsActivity(false);

OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :orgwideadd LIMIT 1];
if (!owea.isEmpty()) {
email.setOrgWideEmailAddressId(owea[0].Id);
System.debug('Org-wide email address set for the email: ' + owea[0].Id);
}

emailsToSend.add(email);
System.debug('Email prepared for customer: ' + account.MSD_CORE_HEQ_Email__c);
} else {
System.debug('Skipping customer with no email: ' + account.Name);
}
}

if (!emailsToSend.isEmpty()) {
Messaging.sendEmail(emailsToSend);
System.debug('Emails sent successfully. Total emails sent: ' + emailsToSend.size());
} else {
System.debug('No emails to send.');
}
*/
        }
    }
}