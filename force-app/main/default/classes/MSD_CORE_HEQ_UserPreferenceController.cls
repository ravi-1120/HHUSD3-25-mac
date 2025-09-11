public without sharing class MSD_CORE_HEQ_UserPreferenceController {
    
    @AuraEnabled
    public static MSD_CORE_HEQ_UserPreference__c getUserPreference() {
        Id userId = UserInfo.getUserId();
        Id accountId;

        user cUser = [SELECT Id, Name, AccountId FROM User WHERE Id = :UserInfo.getUserId()];
        if(cUser != null){
            accountId = cUser.AccountId;
        }
        
        MSD_CORE_HEQ_UserPreference__c returnuserPreference = new MSD_CORE_HEQ_UserPreference__c();
        
        List<MSD_CORE_HEQ_UserPreference__c> userPreferencelist = [
            SELECT Id, MSD_CORE_Accepted_T_C__c 
            FROM MSD_CORE_HEQ_UserPreference__c 
            WHERE MSD_CORE_Account__c = :accountId
        ];

        if(userPreferencelist.size() > 0){
            userPreferencelist[0].MSD_CORE_User__c = userId;
            update userPreferencelist;
            returnuserPreference = userPreferencelist[0];
        }

        return returnuserPreference;
    }
    
    @AuraEnabled
    public static void updateUserPreference(Boolean acceptedTC) {
        Id userId = UserInfo.getUserId();
        Id accountId;
        user cUser = [SELECT Id, Name, AccountId FROM User WHERE Id = :UserInfo.getUserId()];
        if(cUser != null){
            accountId = cUser.AccountId;
        }
        List<MSD_CORE_HEQ_UserPreference__c> userPreferenceList = [
            SELECT Id, MSD_CORE_Accepted_T_C__c, MSD_CORE_Accepted_T_C_Date__c
            FROM MSD_CORE_HEQ_UserPreference__c 
            WHERE MSD_CORE_Account__c = :accountId
            LIMIT 1
        ];
        
        MSD_CORE_HEQ_UserPreference__c userPreference;
        if (userPreferenceList.isEmpty()) {
            userPreference = new MSD_CORE_HEQ_UserPreference__c(
                MSD_CORE_User__c = userId,
                MSD_CORE_Accepted_T_C__c = acceptedTC,
                MSD_CORE_Account__c = accountId,
                MSD_CORE_Accepted_T_C_Date__c = acceptedTC ? System.today() : null
            );
            insert userPreference;
        } else {
            userPreference = userPreferenceList[0];
            userPreference.MSD_CORE_Accepted_T_C__c = acceptedTC;
            userPreference.MSD_CORE_Accepted_T_C_Date__c = acceptedTC ? System.today() : null;
            update userPreference;
        }

        List<MSD_CORE_HEQ_Order__c> orderList = [SELECT Id, MSD_CORE_Integration_Status__c, MSD_CORE_Order_Failure_Reason__c FROM MSD_CORE_HEQ_Order__c WHERE MSD_CORE_Customer__c =: userId AND MSD_CORE_Integration_Status__c = 'T&C acceptance pending'];
        System.debug('orderList>>>'+orderList);
        List<Id> lstOrderId = new List<Id>();
        // Collect order IDs and update the integration status field
        if (orderList != NULL && orderList.size() > 0) {
            for (MSD_CORE_HEQ_Order__c order : orderList) {
                System.debug('In Order Loop');
                order.MSD_CORE_Integration_Status__c = 'T&C accepted';
                order.MSD_CORE_Order_Failure_Reason__c = null;
                lstOrderId.add(order.Id);
            }
            
            // Update the orders with the new status
            update orderList;
            
            // Submit the orders
            System.debug('orderIdList???>>>>'+lstOrderId);
            if(lstOrderId.size()>0){
                System.debug('GRRR Inside IFFFFFFFFFFFFFFFFFFFFFF');
                MSD_CORE_HEQ_Print_IntegrationHandler.submitOrder(lstOrderId);
            }
        }
    }
    
    @AuraEnabled
    public static MSD_CORE_HEQ_Terms_and_Condition__c getTermsAndConditions() {
        return [
            SELECT MSD_CORE_Header__c, MSD_CORE_Content__c, MSD_CORE_Footer__c 
            FROM MSD_CORE_HEQ_Terms_and_Condition__c 
            LIMIT 1
        ];
    }
    
    @AuraEnabled
    public static String sendTandCConfirmationEmail(String userEmail) {
        try {
            // Fetch the Email Template
            EmailTemplate emailTemplate = [SELECT Id, Body, Subject, HtmlValue 
                                           FROM EmailTemplate 
                                           WHERE Name = 'HEQ T&C acceptance confirmation to customer' 
                                           LIMIT 1];
            if (emailTemplate == null) {
                return 'Email template not found.';
            }

            List<MSD_CORE_HEQ_UserPreference__c> userpref = [SELECT Id, Name, MSD_CORE_User__c, MSD_CORE_Invited_By__c, MSD_CORE_Invited_By__r.FirstName, MSD_CORE_Invited_By__r.LastName  FROM MSD_CORE_HEQ_UserPreference__c WHERE MSD_CORE_User__c = :UserInfo.getUserId() LIMIT 1];
            String invitedBy = (userpref.size() > 0 && userpref[0].MSD_CORE_Invited_By__c != null) ? userpref[0].MSD_CORE_Invited_By__r.FirstName  + ' ' +userpref[0].MSD_CORE_Invited_By__r.LastName : '';
            
            // Customize the Email Body
            String emailBody = emailTemplate.HtmlValue
                .replace('{privacyLink}', '<a href="' + System.Label.MSD_CORE_HEQ_PrivacyLink + '">Merck Privacy Statement.</a>')
                .replace('{aeName}', invitedBy);
            
            String formattedSubject = emailTemplate.Subject;
            
            // Prepare the Email
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(new String[] { userEmail });
            email.setHtmlBody(emailBody);
            email.setSubject(formattedSubject);
            email.setSaveAsActivity(false);

            // Fetch Org Wide Email Address
            MSD_CORE_HEQ_Portal_Setting__mdt[] heqSettings = [SELECT Id, MSD_CORE_HEQ_ORG_Wide_Address__c, MSD_CORE_Expiry_Days__c
                                                              FROM MSD_CORE_HEQ_Portal_Setting__mdt 
                                                              WHERE DeveloperName='MSD_CORE_Health_EQ_Portal'];
            if (heqSettings.isEmpty()) {
                return 'Organization-wide email address setting not found.';
            }
            String orgwideadd = heqSettings[0].MSD_CORE_HEQ_ORG_Wide_Address__c;
            
            OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :orgwideadd LIMIT 1];
                if (!owea.isEmpty()) {
                    email.setOrgWideEmailAddressId(owea[0].Id);
                }
            
            // Send the Email
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
            
            return 'Email sent successfully.';
        } catch (Exception e) {
            return 'Error sending email: ' + e.getMessage() + ' (Line: ' + e.getLineNumber() + ')';
        }
    }

   @AuraEnabled
public static String AEsendTandCConfirmationEmail(String userId, String FirstName, String LastName) {
    try {
        // Fetch the Email Template
        EmailTemplate emailTemplate = [SELECT Id, Body, Subject, HtmlValue 
                                       FROM EmailTemplate 
                                       WHERE Name = 'HEQ T&C acceptance confirmation to AE' 
                                       LIMIT 1];
        if (emailTemplate == null) {
            return 'Email template not found.';
        }
        
        // Query the user's Email
        MSD_CORE_HEQ_UserPreference__c userPreference = [SELECT Id, MSD_CORE_Accepted_T_C__c, MSD_CORE_Accepted_T_C_Date__c, 
                                                        MSD_CORE_Invited_By__r.Email 
                                                        FROM MSD_CORE_HEQ_UserPreference__c 
                                                        WHERE MSD_CORE_User__c = :userId 
                                                        LIMIT 1];
        if (userPreference == null || userPreference.MSD_CORE_Invited_By__r == null) {
            return 'User email not found.';
        }

        // Get the user's email
        String userEmail = userPreference.MSD_CORE_Invited_By__r.Email;
        String requestorFirstName = userPreference.MSD_CORE_Invited_By__r.FirstName != null ? userPreference.MSD_CORE_Invited_By__r.FirstName : '';
        String requestorLastName = userPreference.MSD_CORE_Invited_By__r.LastName != null ? userPreference.MSD_CORE_Invited_By__r.LastName : '';

        // Customize the Email Body
        String emailBody = emailTemplate.HtmlValue
            .replace('{privacyLink}', '<a href="' + System.Label.MSD_CORE_HEQ_PrivacyLink + '">Merck Privacy Statement.</a>')
            .replace('{customerName}', FirstName + ' ' + LastName)
            .replace('{aeName}', requestorFirstName + ' ' + requestorLastName);
        
        String formattedSubject = emailTemplate.Subject;
        formattedSubject = formattedSubject.replace('{CustomerName}', FirstName + ' ' + LastName);
        
        // Prepare the Email
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setToAddresses(new String[] { userEmail });
        email.setHtmlBody(emailBody);
        email.setSubject(formattedSubject);
        email.setSaveAsActivity(false);

        // Fetch Org Wide Email Address
        MSD_CORE_HEQ_Portal_Setting__mdt[] heqSettings = [SELECT Id, MSD_CORE_HEQ_ORG_Wide_Address__c, MSD_CORE_Expiry_Days__c
                                                          FROM MSD_CORE_HEQ_Portal_Setting__mdt 
                                                          WHERE DeveloperName='MSD_CORE_Health_EQ_Portal'];
        if (heqSettings.isEmpty()) {
            return 'Organization-wide email address setting not found.';
        }
        String orgwideadd = heqSettings[0].MSD_CORE_HEQ_ORG_Wide_Address__c;
        
        OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :orgwideadd LIMIT 1];
        if (!owea.isEmpty()) {
            email.setOrgWideEmailAddressId(owea[0].Id);
        }
        
        // Send the Email
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
        
        return 'Email sent successfully.';
    } catch (Exception e) {
        return 'Error sending email: ' + e.getMessage() + ' (Line: ' + e.getLineNumber() + ')';
    }
}

    
    
}