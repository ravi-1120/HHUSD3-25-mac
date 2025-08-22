public without sharing class MSD_CORE_ResetPasswordController {
   
    @AuraEnabled
    public static string resetPassword(String userId, String newPassword){
        
        String returnval = '';
        try {

            System.setPassword(userId,newPassword);
            returnval = 'Password Set Successfully!';
        } catch (Exception e) {
            System.debug('Error in ResetPassword-->'+e.getMessage());
            returnval = e.getMessage() + '----' +e.getLineNumber();
        }
        return returnval;
    }

    @AuraEnabled
    public static string createPassword(String accountID, String newPassword) {
        try {
            String returnval = '';
            List<User> userData;

            if (String.isNotBlank(accountID)) {
                userData = [
                    SELECT Id, Email FROM User 
                    WHERE AccountId = :accountID 
                    LIMIT 1
                ];
            }

            if (!userData.isEmpty()) {
                System.setPassword(userData[0].Id, newPassword);
                returnval = 'Success!';

                //Update eligibility
                List<MSD_CORE_Eligibility__c> eligList = [
                    SELECT Id FROM MSD_CORE_Eligibility__c 
                    WHERE MSD_CORE_Payor__c = :userData[0].Id 
                    LIMIT 1
                ];

                if (!eligList.isEmpty()) {
                    MSD_CORE_Eligibility__c elig = eligList[0];
                    elig.MSD_CORE_Password_Created__c = true;
                    //elig.PasswordCreatedDate__c = System.now();
                    update elig;
                }
            } else {
                returnval = 'No user found';
            }

            return returnval;

        } catch (Exception e) {
            if (e.getMessage().equals('UNKNOWN_EXCEPTION: invalid repeated password')) {
                return System.label.MSD_CORE_OldPasswordNotUse;
            } else {
                return System.label.MFRGeneralErrorMessage;
            }
        }
    }

    // @AuraEnabled
    // public static string createPassword(String accountID, String newPassword) {
    //     try {
    //         String returnval = '';
    //         List<User> userData;
    //         if (accountID != null && accountID != '') {
    //             userData = [SELECT Id, Name, Email, AccountId, Contact.Name, Contact.FirstName, CreatedDate FROM User WHERE AccountId != null AND AccountId = :accountID LIMIT 1];
    //         } else if (accountID != '') {
    //             userData = [SELECT Id, Name, Email, AccountId, Contact.Name, Contact.FirstName, CreatedDate FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
    //         }

    //         if (userData != null && !userData.isEmpty()) {
    //             System.setPassword(userData[0].Id, newPassword);
    //             returnval = 'Success!';
    //         } else {
    //             returnval = 'No user found';
    //         }
    //         return returnval;
    //     } catch (Exception e) {
    //         if (e.getMessage().equals('UNKNOWN_EXCEPTION: invalid repeated password')) {
    //             return System.label.MSD_CORE_OldPasswordNotUse;
    //         } else {
    //             return System.label.MFRGeneralErrorMessage;
    //         }
    //     }
    // }

    @AuraEnabled
    public static LoginResponseWrapper doLogin(String accountID, String password, String startURLval, String brandId) {
        try {
            String usernm;
            List<User> userData;
            LoginResponseWrapper response = new LoginResponseWrapper();

            if (accountID != null && accountID != '') {
                userData = [SELECT Id, Name, Email, AccountId, Contact.Name, Contact.FirstName, CreatedDate FROM User WHERE AccountId != null AND AccountId = :accountID LIMIT 1];
            } else if (accountID != '') {
                userData = [SELECT Id, Name, Email, AccountId, Contact.Name, Contact.FirstName, CreatedDate FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
            }

            if (userData[0] != null) {
                User usr = [SELECT Id, Name, Username, Email FROM User WHERE Email = :userData[0].Email AND (Profile.Name = 'MRK_Payor_Exec' OR Profile.Name = 'MSD_CORE_Payor_Exec') ORDER BY LastmodifiedDate DESC LIMIT 1];
                usernm = usr.Username;
                response.userId = usr.Id;

                List<MSD_CORE_Eligibility__c> elig = [SELECT Id, MSD_CORE_Organization__r.Name, MSD_CORE_Eligibility_Expired__c FROM MSD_CORE_Eligibility__c WHERE MSD_CORE_Payor__c = :usr.Id];
                startURLval = (elig.size() > 0 && elig[0].MSD_CORE_Eligibility_Expired__c) ? System.label.MSD_CORE_Domain_URL + '/settings?tab=2' : null;

                if(elig.size() > 0) {
                    response.orgName = elig[0].MSD_CORE_Organization__r.Name;
                }

                Id contactid = [SELECT Id, ContactID FROM User WHERE Id =: usr.Id].ContactId;
                response.audience = [SELECT Id, MSD_CORE_Role__c FROM Contact WHERE Id =: contactid].MSD_CORE_Role__c;

            } else {
                response.url = 'Email does not exist!';
                return response;
            }

            if(String.isNotBlank(brandId) && brandId != 'undefined') {
                startURLval = System.label.MSD_CORE_Domain_URL + '/product/productdetail?recordId='+brandId;
            }

            if (startURLval == null) {
                startURLval = System.label.MSD_CORE_Domain_URL + '/dashboard';
            }

            ApexPages.PageReference pageRef = Site.login(usernm, password, startURLval);
            response.url = (pageRef != null) ? pageRef.getUrl() : null;

            return response;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static LoginResponseWrapper doLoginMHEE(String accountID, String password, String portaltype) {
        try {
            String usernm;
            String startURLval = System.label.MSD_CORE_MHEE_Domain_URL; 
            LoginResponseWrapper response = new LoginResponseWrapper();
           
            List<User> userData;
            if (accountID != null && accountID != '') {
                userData = [SELECT Id, Name, Email, AccountId, Contact.Name, Contact.FirstName, CreatedDate FROM User WHERE AccountId != null AND AccountId = :accountID LIMIT 1];
            } else if (accountID != '') {
                userData = [SELECT Id, Name, Email, AccountId, Contact.Name, Contact.FirstName, CreatedDate FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
            }

            if (userData[0] != null) {
                User usr = [SELECT Id, Name, Username, Email FROM User WHERE Email = :userData[0].Email AND (Profile.Name = 'MRK_Payor_Exec' OR Profile.Name = 'MSD_CORE_Payor_Exec') ORDER BY LastmodifiedDate DESC LIMIT 1];
                usernm = usr.Username;
                response.userId = usr.Id;
                
                for(MSD_CORE_Eligibility__c elig : [SELECT Id, MSD_CORE_Organization__r.Name, MSD_CORE_Eligibility_Expired__c FROM MSD_CORE_Eligibility__c WHERE MSD_CORE_Payor__c = :usr.Id]) {
                    response.orgName = elig.MSD_CORE_Organization__r.Name;
                }

                Id contactid = [SELECT Id, ContactID FROM User WHERE Id =: usr.Id].ContactId;
                response.audience = [SELECT Id, MSD_CORE_Role__c FROM Contact WHERE Id =: contactid].MSD_CORE_Role__c;

            } else {
                response.url = 'Email does not exist!';
                return response;
            }
           
            ApexPages.PageReference pageRef = Site.login(usernm, password, startURLval);
            response.url = (pageRef != null) ? pageRef.getUrl() : null;

            return response;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    public class LoginResponseWrapper {
        @AuraEnabled public String userId;
        @AuraEnabled public String orgName;
        @AuraEnabled public String url;
        @AuraEnabled public String audience;
    }
}