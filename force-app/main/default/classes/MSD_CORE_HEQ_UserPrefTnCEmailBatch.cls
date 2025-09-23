/**
* @File Name : MSD_CORE_HEQ_UserPrefTnCEmailBatch.cls
* @Description : Batch class for triggering TnC Acceptance email to customer
* @Author :
* @Last Modified By :
* @Last Modified On : January 23, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | January 23, 2025 |   | Initial Version
**/

global class MSD_CORE_HEQ_UserPrefTnCEmailBatch implements Database.Batchable<SObject>, Database.Stateful {
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        // Query records where the boolean field MSD_CORE_Accepted_T_C__c is false
        return Database.getQueryLocator([
            SELECT Id, createddate, LastModifiedDate, MSD_CORE_User__c, MSD_CORE_User__r.Email, MSD_CORE_HEQ_MailSent__c
            FROM MSD_CORE_HEQ_UserPreference__c
            WHERE MSD_CORE_Accepted_T_C__c = false AND MSD_CORE_User__c != null
        ]);
    }
    
    global void execute(Database.BatchableContext bc, List<MSD_CORE_HEQ_UserPreference__c> scope) {
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        Set<Id> setOfCustomerIds = new Set<Id>();
        Set<Id> setOfUserPreferenceIds = new Set<Id>();
        for (MSD_CORE_HEQ_UserPreference__c userPref : scope) {
            setOfUserPreferenceIds.add(userPref.Id);
            setOfCustomerIds.add(userPref.MSD_CORE_User__c);
            Date dtLastModifiedDate = userPref.LastModifiedDate.Date();
            Integer daysDiff = Date.today().daysBetween(dtLastModifiedDate);
            if(daysDiff > Integer.valueOf(LABEL.MSD_CORE_T_C_Reminder1_Limit)){
                if (userPref.MSD_CORE_User__r.Email != null && !userPref.MSD_CORE_HEQ_MailSent__c ) { 
                    setOfUserPreferenceIds.add(userPref.Id);
                }
            } 
        }
        customerTandCReminder(setOfUserPreferenceIds);
        
        List<MSD_CORE_HEQ_Order__c> lstOfOrders = new List<MSD_CORE_HEQ_Order__c>();
        lstOfOrders = [SELECT Id, MSD_CORE_Order_Status__c, createddate, MSD_CORE_Integration_Status__c From MSD_CORE_HEQ_Order__c where MSD_CORE_Customer__c IN: setOfCustomerIds AND MSD_CORE_Integration_Status__c = 'T&C acceptance pending'];
        for(MSD_CORE_HEQ_Order__c rec : lstOfOrders) {
            Date dtCreatedDate = rec.createddate.Date();
            Integer daysDiff = Date.today().daysBetween(dtCreatedDate);
            if(daysDiff > Integer.valueOf(LABEL.MSD_CORE_Order_Expiry_Limit)){
                rec.MSD_CORE_Integration_Status__c = 'Expired';
            }             
        }
        Database.Update(lstOfOrders, false);
        
    }
    
    global void finish(Database.BatchableContext bc) {
        // Optional: Add any post-processing logic if needed
    }
    
    public static void customerTandCReminder(Set<Id> setOfUserPreferenceIds) {
        
        // Query the email template
        EmailTemplate aeTemplate = [
            SELECT Id, HtmlValue, Subject 
            FROM EmailTemplate 
            WHERE Name = 'HEQ Request to accept T&C reminder to customer' 
            LIMIT 1
        ];
        
        MSD_CORE_HEQ_Portal_Setting__mdt[] heqSettings = [select id, MSD_CORE_HEQ_ORG_Wide_Address__c, DeveloperName from MSD_CORE_HEQ_Portal_Setting__mdt where DeveloperName='MSD_CORE_Health_EQ_Portal'];
        String orgwideadd = heqSettings[0].MSD_CORE_HEQ_ORG_Wide_Address__c;
        
        String btnname = 'Review Attestation';
        
        List<MSD_CORE_HEQ_UserPreference__c> userPreferences = [
            SELECT Id, 
            MSD_CORE_Account__c,
            MSD_CORE_Invited_By__r.Name, 
            MSD_CORE_Invited_By__r.Email, 
            Name, 
            MSD_CORE_Accepted_T_C_Date__c, 
            MSD_CORE_Accepted_T_C__c, 
            MSD_CORE_User__r.Email 
            FROM MSD_CORE_HEQ_UserPreference__c 
            WHERE ID in: setOfUserPreferenceIds
        ];
		
		List<Messaging.SingleEmailMessage> lstOfEmailsToBeSent = new List<Messaging.SingleEmailMessage>();
        
        for (MSD_CORE_HEQ_UserPreference__c userPref : userPreferences) {
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            
            // String orderNumber = [SELECT Id, Name, MSD_CORE_Customer__c FROM MSD_CORE_HEQ_Order__c WHERE MSD_CORE_Account__c =: userPref.MSD_CORE_Account__c  AND MSD_CORE_Integration_Status__c = 'T&C acceptance pending' ORDER BY lastmodifieddate DESC LIMIT 1].Name;
            MSD_CORE_HEQ_Order__c orderdetail = [SELECT Id, Name, MSD_CORE_Customer__c FROM MSD_CORE_HEQ_Order__c WHERE MSD_CORE_Account__c =: userPref.MSD_CORE_Account__c  AND MSD_CORE_Integration_Status__c = 'T&C acceptance pending' ORDER BY lastmodifieddate DESC LIMIT 1];
            String orderNumber = orderdetail.Name;

            email.setToAddresses(new String[] { userPref.MSD_CORE_User__r.Email });
            
            String aeName = userPref.MSD_CORE_Invited_By__r.Name;
            String aeEmail = userPref.MSD_CORE_Invited_By__r.Email;
            
            String emailBody = aeTemplate.HtmlValue;
            emailBody = emailBody.replace('{AcceptBtn}', 
                                        //   (String.isNotBlank(System.Label.MSD_CORE_HEQ_Customer_Button) 
                                        //    ? '<a href="' + System.Label.MSD_CORE_HEQ_Customer_Button + '" style="display: inline-block; color: #FFFFFF; text-decoration: none; font-size: 14px; font-weight: 700; line-height: 20px; text-align: center; background-color: #00857C; padding: 8px 16px; border-radius: 5px; font-family: Arial, sans-serif;">' + btnname + '</a>' 
                                        //    : ''))
                                        // ('<a href="' + System.Label.MSD_CORE_HEQ_Site_URL + '/unregistered-terms-and-conditions?Id=' 
                                        // + EncodingUtil.urlEncode(MSD_CORE_HEQ_UnregisteredCustomerHandler.getEncryptedAccountId(String.valueOf(userPref.MSD_CORE_Account__c)), 'UTF-8')
                                        // + '&orderId=' + EncodingUtil.urlEncode(String.valueOf(orderdetail.Id), 'UTF-8') 
                                        // + '" style="display: inline-block; color: #FFFFFF; text-decoration: none; font-size: 14px; font-weight: 700; line-height: 20px; text-align: center; background-color: #00857C; padding: 8px 16px; border-radius: 5px; font-family: Arial, sans-serif;">' 
                                        // + 'Review Attestation' + '</a>'))
                                        '<table role="presentation" border="0" cellpadding="0" cellspacing="0" align="center">' +
                                        '<tr>' +
                                            '<td align="center" bgcolor="#00857C" style="border-radius: 5px;">' +
                                            '<table role="presentation" border="0" cellpadding="0" cellspacing="0">' +
                                                '<tr>' +
                                                '<td align="center" style="padding: 8px 16px;">' +
                                                    '<a href="' + System.Label.MSD_CORE_HEQ_Site_URL + '/unregistered-terms-and-conditions?Id=' 
                                                        + EncodingUtil.urlEncode(MSD_CORE_HEQ_UnregisteredCustomerHandler.getEncryptedAccountId(String.valueOf(userPref.MSD_CORE_Account__c)), 'UTF-8')
                                                        + '&orderId=' + EncodingUtil.urlEncode(String.valueOf(orderdetail.Id), 'UTF-8') 
                                                        + '" style="font-family: Arial, sans-serif; font-size: 14px; font-weight: bold; line-height: 20px; text-decoration: none; color: #ffffff; display: block;">' 
                                                        + 'Review Attestation' +
                                                    '</a>' +
                                                '</td>' +
                                                '</tr>' +
                                            '</table>' +
                                            '</td>' +
                                        '</tr>' +
                                        '</table>')
                .replace('{aeName}', aeName)
                .replace('{orderNum}', orderNumber)
                .replace('{aeEmail}', aeEmail)
                .replace('{privacyLink}', '<a href="' + System.Label.MSD_CORE_HEQ_PrivacyLink + '"> Merck Privacy Statement</a>');
            
            String emailSubject = aeTemplate.Subject;

            
            emailSubject = emailSubject.replace('{aeName}', aeName);
            
            email.setSubject(emailSubject);
            email.setHtmlBody(emailBody);
            email.setSaveAsActivity(false);
            OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :orgwideadd LIMIT 1];
            if (!owea.isEmpty()) {
                email.setOrgWideEmailAddressId(owea[0].Id);
            }
            lstOfEmailsToBeSent.add(email);            
        }
        
            MSD_CORE_HEQ_OrderStatusHandler.sendEmailBulkified(lstOfEmailsToBeSent);
    }
    
}