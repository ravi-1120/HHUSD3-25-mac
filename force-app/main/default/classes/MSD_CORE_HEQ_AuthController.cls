/**
* @File Name : MSD_CORE_HEQ_AuthController.cls
* @Description : This class is responsible for managing customer invitation workflows, including sending registration invites, handling user registration, and managing login processes.
* @Author : Gopi Chintamaneni (Focal CXM)
* @Last Modified By : Gopi Chintamaneni
* @Last Modified On : May 30, 2025
**/
 
public without sharing class MSD_CORE_HEQ_AuthController {

    @AuraEnabled
    public static String sendRegistrationInvite(String accountId) {
        try {
            User aeUser;
            System.debug('AccountId>>>>: ' + accountId);

            /* Fetch Account and User data */
            Account userAccount = [SELECT Id, Name, MSD_CORE_HEQ_Email__c FROM Account WHERE Id = :accountId LIMIT 1];
            if (userAccount == null || String.isBlank(userAccount.MSD_CORE_HEQ_Email__c)) {
                throw new AuraHandledException('Account not found or missing email address.');
                //return 'Account not found or missing email address.';
            }

            /* Fetch or create User Preference */
            MSD_CORE_HEQ_UserPreference__c userPreference;
            Boolean registrationStatus = false;
            List<MSD_CORE_HEQ_UserPreference__c> userPreferenceList = [SELECT Id, MSD_CORE_Is_Invited__c, MSD_CORE_Invited_By__c
                                                                        FROM MSD_CORE_HEQ_UserPreference__c 
                                                                        WHERE MSD_CORE_Account__c = :accountId AND MSD_CORE_Is_Active__c = true
                                                                        LIMIT 1];

            System.debug('userPreferenceList>>>'+userPreferenceList);

            if (userPreferenceList.isEmpty()) {
                userPreference = new MSD_CORE_HEQ_UserPreference__c();
                userPreference.MSD_CORE_Account__c = accountId;
                userPreference.MSD_CORE_Invited_By__c = UserInfo.getUserId();
                userPreference.MSD_CORE_Invited_Date__c = System.now();
                userPreference.MSD_CORE_Is_Active__c = true;
                aeUser = [SELECT Id, Name, FirstName, LastName FROM User WHERE Id = :UserInfo.getUserId()];
            } else {
                userPreference = userPreferenceList[0];
                registrationStatus = userPreference.MSD_CORE_Is_Invited__c;
                aeUser = [SELECT Id, Name, FirstName, LastName FROM User WHERE Id = :userPreference.MSD_CORE_Invited_By__c];
            }

            /* Fetch Health EQ Application Settings */
            MSD_CORE_HEQ_Portal_Setting__mdt[] heqSettings = [select id, MSD_CORE_HEQ_ORG_Wide_Address__c, DeveloperName from MSD_CORE_HEQ_Portal_Setting__mdt where DeveloperName='MSD_CORE_Health_EQ_Portal'];
            String orgwideadd = heqSettings[0].MSD_CORE_HEQ_ORG_Wide_Address__c;

            /* Fetch Email Template */
            String templateName = registrationStatus ? 'MSD_CORE_HEQ_Invitation_Reminder_Customer' : 'MSD_CORE_HEQ_Invite_Customer';
            System.debug('templateName>>>>>'+templateName);
            EmailTemplate emailTemplate = [SELECT Id, Body, Subject, HtmlValue FROM EmailTemplate WHERE DeveloperName = :templateName LIMIT 1];
            System.debug('emailTemplate>>>>>>'+emailTemplate);
            if (emailTemplate == null) {
                throw new AuraHandledException('Email template not found.');
                // return 'Email template not found.';
            }

            /* Customize Email Body and Subject */
            String emailBody = emailTemplate.HtmlValue
                .replace('{aeName}', aeUser.FirstName + ' ' + aeuser.LastName)
                // .replace('{registerBtn}', '<a href="' + System.Label.MSD_CORE_HEQ_RegisterLink + '?uid=' + EncodingUtil.urlEncode(userAccount.MSD_CORE_HEQ_Email__c, 'UTF-8') + '" style="display: inline-block; color: #FFFFFF; text-decoration: none; font-size: 14px; font-weight: 700; line-height: 20px; text-align: center; background-color: #00857C; padding: 8px 16px; border-radius: 5px; font-family: Arial, sans-serif; margin-bottom:15px;">REGISTER</a>')
                .replace('{registerBtn}', 
                    '<table role="presentation" border="0" cellpadding="0" cellspacing="0" align="center" style="margin-bottom:15px;">' +
                    '<tr>' +
                        '<td align="center" bgcolor="#00857C" style="border-radius: 5px;">' +
                        '<table role="presentation" border="0" cellpadding="0" cellspacing="0">' +
                            '<tr>' +
                            '<td align="center" style="padding: 8px 16px;">' +
                                '<a href="' + System.Label.MSD_CORE_HEQ_RegisterLink + '?uid=' 
                                    + EncodingUtil.urlEncode(userAccount.MSD_CORE_HEQ_Email__c, 'UTF-8') 
                                    + '" style="font-family: Arial, sans-serif; font-size: 14px; font-weight: bold; line-height: 20px; text-decoration: none; color: #ffffff; display: block;">' 
                                    + 'REGISTER' +
                                '</a>' +
                            '</td>' +
                            '</tr>' +
                        '</table>' +
                        '</td>' +
                    '</tr>' +
                    '</table>'
                )
                .replace('{privacyLink}', '<a href="' + System.Label.MSD_CORE_HEQ_PrivacyLink + '"> Merck Privacy Statement. </a>');

            String formattedSubject = emailTemplate.Subject.replace('{aeName}', aeUser.FirstName + ' ' + aeuser.LastName);

            System.debug('userAccount.MSD_CORE_HEQ_Email__c>>>>>'+userAccount.MSD_CORE_HEQ_Email__c);

            /* Send the email */
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(new String[] {userAccount.MSD_CORE_HEQ_Email__c});
            email.setSubject(formattedSubject);
            email.setHtmlBody(emailBody);
            email.setSaveAsActivity(false);

            OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :orgwideadd LIMIT 1];
            if (!owea.isEmpty()) {
                email.setOrgWideEmailAddressId(owea[0].Id);
            }

            Messaging.sendEmail(new Messaging.SingleEmailMessage[] {email});

            /* Update or create User Preference */
            userPreference.MSD_CORE_Is_Invited__c = true;
            userPreference.MSD_CORE_Invited_Date__c =  System.now();
            if (userPreference.Id == null) {
                insert userPreference;
            } else {
                update userPreference;
            }

            //General Request Logger
            String payload = 
            '=== Request LOG ===\n' +
            'Timestamp: ' + String.valueOf(Datetime.now()) + '\n' +
            'Functionality   : Share Collection - sendRegistrationInvite()\n' +
            'Account ID: ' + accountId + '\n' +
            'User Preference List: ' + userPreferenceList + '\n'
            + '==================';

            MSD_CORE_HEQ_SystemLoggerService.logEvent('Share Collection - sendRegistrationInvite', 'Request', 'Success', payload, '');

            return 'Success';
        } catch (Exception e) {
            String logMessage = ''
                + '=== ERROR LOG ===\n'
                + 'Timestamp       : ' + String.valueOf(Datetime.now()) + '\n'
                + 'Functionality   : Share Collection - sendRegistrationInvite()\n'
                + 'Error Message   : ' + e.getMessage() + '\n'
                + 'Account ID: ' + accountId + '\n'
                + 'Line Number     : ' + String.valueOf(e.getLineNumber()) + '\n'
                + 'Exception Type  : ' + e.getTypeName() + '\n'
                + 'Stack Trace     : ' + e.getStackTraceString() + '\n'
                + '==================';
            MSD_CORE_HEQ_SystemLoggerService.logEvent('Share Collection - sendRegistrationInvite', 'Error', 'Failed', logMessage, '');

            return 'Error sending email: ' + e.getMessage();
        }
    }

    @InvocableMethod(label = 'HEQ Customer Invitation Reminder'
                     description = 'Sends reminder email to customer')
    public static void sendReminderInvite(List < EmailProperties > emailPropertiesList) {
        try{
            MSD_CORE_HEQ_UserPreference__c userPreferenceList = [SELECT Id, MSD_CORE_Account__c FROM MSD_CORE_HEQ_UserPreference__c
                                                                        WHERE Id = :emailPropertiesList[0].recordId AND MSD_CORE_Is_Active__c = true
                                                                        LIMIT 1];
            MSD_CORE_HEQ_AuthController.sendRegistrationInvite(userPreferenceList.MSD_CORE_Account__c);
        } catch(Exception e){
            System.debug('Error sending reminder Invitation: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static Id createCustomerPortalUser1(String email, String firstName, String lastName, String uuid) {
        try {
            List<Account> accounts = [SELECT Id, MSD_CORE_HEQ_Email__c FROM Account WHERE MSD_CORE_HEQ_Email__c = :email AND IsPersonAccount = TRUE LIMIT 1];
            String password;
            String accountId;
            Id newUserId;
            User newUser = new User();

            if (!accounts.isEmpty()) {
                accountId = accounts[0].Id;
                String accountEmail = accounts[0].MSD_CORE_HEQ_Email__c;

                List<User> existingUsers = [SELECT Id FROM User WHERE Email = :accountEmail AND Profile.Name = 'HEQ Customer' AND IsActive = true LIMIT 1];

                if (existingUsers.isEmpty()) {
                    Profile userProfile = [SELECT Id FROM Profile WHERE Name = 'HEQ Customer' LIMIT 1];

                    password = MSD_CORE_HEQ_AuthController.generateRandomPassword(10);

                    newUser.Email = accountEmail;
                    newUser.Username = accountEmail+'.heqPortal';
                    newUser.FirstName = firstName;
                    newUser.LastName = lastName;
                    newUser.CommunityNickname = 'user'+String.valueOf(Datetime.now());
                    newUser.ProfileId = userProfile.Id;

                    /* Create customer user for the given account */
                    newUserId = Site.createExternalUser(newUser, accountId, password, false);

                    /* Create DIH Mapping record for current user */
                    MSD_CORE_HEQ_DIH_Mapping__c userMappingRecord = new MSD_CORE_HEQ_DIH_Mapping__c();
                    userMappingRecord.Name = firstName + ' ' + lastName;
                    userMappingRecord.MSD_CORE_Username__c = newUser.Username;
                    userMappingRecord.MSD_CORE_Password__c = MSD_CORE_HEQ_AuthController.aesEncryption(password);
                    userMappingRecord.MSD_CORE_UUID__c = uuid;
                    userMappingRecord.MSD_CORE_User__c = newUserId;
                    insert userMappingRecord;

                    /* Set user invitation status to registered */
                    MSD_CORE_HEQ_UserPreference__c userPreferenceList = [SELECT Id, MSD_CORE_Account__c FROM MSD_CORE_HEQ_UserPreference__c
                                                                        WHERE MSD_CORE_Account__c = :accountId AND MSD_CORE_Is_Active__c = true
                                                                        LIMIT 1];
                    if(userPreferenceList != null){
                        userPreferenceList.MSD_CORE_Invited_Date__c = null;
                        update userPreferenceList;
                    }
                } else {
                    newUserId = '005cW000001cnn7QAA'; // added for testing can be removed
                }
            }
            return newUserId;
        } catch (Site.ExternalUserCreateException e) {
            System.debug('User creation failed: ' + e.getMessage());
            throw e;
        }
    }

    @AuraEnabled
    public static Id createCustomerPortalUser(String email, String firstName, String lastName, String uuid) {
        try {
            List<Account> accounts = [SELECT Id, MSD_CORE_HEQ_Email__c FROM Account WHERE MSD_CORE_HEQ_Email__c = :email AND IsPersonAccount = TRUE LIMIT 1];
            
            if (!accounts.isEmpty()) {
                String accountId = accounts[0].Id;
                String accountEmail = accounts[0].MSD_CORE_HEQ_Email__c;

                Profile userProfile = [SELECT Id FROM Profile WHERE Name = 'HEQ Customer' LIMIT 1];

                String password = MSD_CORE_HEQ_AuthController.generateRandomPassword(10);
                User newUser = new User();
                newUser.Email = accountEmail;
                newUser.Username = accountEmail + '.heqPortal';
                newUser.FirstName = firstName;
                newUser.LastName = lastName;
                newUser.CommunityNickname = 'user' + String.valueOf(Datetime.now());
                newUser.ProfileId = userProfile.Id;

                // Create the external user
                Id newUserId = Site.createExternalUser(newUser, accountId, password, false);

                // Create DIH Mapping record for the user
                MSD_CORE_HEQ_DIH_Mapping__c userMappingRecord = new MSD_CORE_HEQ_DIH_Mapping__c();
                userMappingRecord.Name = firstName + ' ' + lastName;
                userMappingRecord.MSD_CORE_Username__c = newUser.Username;
                userMappingRecord.MSD_CORE_Password__c = MSD_CORE_HEQ_AuthController.aesEncryption(password);
                userMappingRecord.MSD_CORE_UUID__c = uuid;
                userMappingRecord.MSD_CORE_User__c = newUserId;
                insert userMappingRecord;

                // Update the user preference status to registered
                MSD_CORE_HEQ_UserPreference__c userPreferenceList = [SELECT Id, MSD_CORE_Account__c FROM MSD_CORE_HEQ_UserPreference__c
                                                                    WHERE MSD_CORE_Account__c = :accountId AND MSD_CORE_Is_Active__c = true
                                                                    LIMIT 1];
                if(userPreferenceList != null){
                    userPreferenceList.MSD_CORE_Invited_Date__c = null;
                    update userPreferenceList;
                }

                return newUserId;
            }

            return null;
        } catch (Site.ExternalUserCreateException e) {
            System.debug('User creation failed: ' + e.getMessage());
            throw e;
        }
    }

    public static String aesEncryption(String token) {
        String encryptedToken = null;

        try {
            Blob key = Blob.valueOf(System.Label.MSD_CORE_HEQ_Encryption_Key);//rethink if this can be stored in custom metadata instead.
            Blob tokenBlob = Blob.valueOf(token);

            Blob encryptedBlob = Crypto.encryptWithManagedIV('AES256', key, tokenBlob);

            encryptedToken = EncodingUtil.base64Encode(encryptedBlob);
        } catch (Exception e) {
            System.debug('aesEncryption failed: ' + e.getMessage());
        }

        return encryptedToken;
    }

    public static String aesDecryption(String encryptedToken) {
        String decryptedToken = null;

        try {
            Blob key = Blob.valueOf(System.Label.MSD_CORE_HEQ_Encryption_Key);
            Blob encryptedBlob = EncodingUtil.base64Decode(encryptedToken);

            Blob decryptedBlob = Crypto.decryptWithManagedIV('AES256', key, encryptedBlob);

            decryptedToken = decryptedBlob.toString();
        } catch (Exception e) {
            System.debug('aesDecryption failed: ' + e.getMessage());
        }

        return decryptedToken;
    }

    public static String generateRandomPassword(Integer length) {
        final String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdefghijklmnopqrstuvwxyz@#$^&*()_!';
        String randStr = '';
        while (randStr.length() < length) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            randStr += chars.substring(idx, idx+1);
        }
        return randStr+'@Aa12'; 
    }

    @AuraEnabled
    public static LoginResult dihUserLogin(String email, String firstName, String lastName, String uuid) {
        if (String.isBlank(uuid)) {
            return new LoginResult(false, 'UUID is required', null);
        }

        try {
            List<MSD_CORE_HEQ_DIH_Mapping__c> mappings = [
                SELECT Id, MSD_CORE_Username__c, MSD_CORE_Password__c, MSD_CORE_User__c,
                    MSD_CORE_User__r.Email
                FROM MSD_CORE_HEQ_DIH_Mapping__c
                WHERE MSD_CORE_UUID__c = :uuid
                LIMIT 1
            ];

            if (!mappings.isEmpty()) {
                MSD_CORE_HEQ_DIH_Mapping__c mapping = mappings[0];
                String username = mapping.MSD_CORE_Username__c;
                String encryptedPassword = mapping.MSD_CORE_Password__c;
                Id userId = mapping.MSD_CORE_User__c;

                if (String.isBlank(username) || String.isBlank(encryptedPassword)) {
                    return new LoginResult(false, 'Username or Password is missing in the mapping', null);
                }

                updateUserAndAccountEmail(userId, email, firstName, lastName);

                try {
                    String decryptedPassword = MSD_CORE_HEQ_AuthController.aesDecryption(encryptedPassword);
                    ApexPages.PageReference loginPage = Site.login(username, decryptedPassword, '');
                    if (loginPage != null) {
                        return new LoginResult(true, 'Login successful', loginPage.getUrl());
                    } else {
                        return new LoginResult(false, 'Login failed', null);
                    }
                } catch (Exception loginEx) {
                    System.debug('Login failed: ' + loginEx.getMessage());
                    return new LoginResult(false, 'Login failed', null);
                }

            } else {
                if (String.isBlank(email) || String.isBlank(firstName) || String.isBlank(lastName)) {
                    return new LoginResult(false, 'Missing required parameters', null);
                }

                List<Account> accounts = [
                    SELECT Id, PersonEmail, MSD_CORE_HEQ_Email__c FROM Account
                    WHERE MSD_CORE_HEQ_Email__c = :email AND IsPersonAccount = true
                    LIMIT 1
                ];

                if (accounts.isEmpty()) {
                    return new LoginResult(false, 'User is not authorized (Account not found)', null);
                }

                Account account = accounts[0];

                List<User> existingUsers = [
                    SELECT Id FROM User
                    WHERE Email = :email AND Profile.Name = 'HEQ Customer'
                    LIMIT 1
                ];

                if (!existingUsers.isEmpty()) {
                    return new LoginResult(false, 'User already exists', null);
                }

                Id newUserId = MSD_CORE_HEQ_AuthController.createCustomerPortalUser(email, firstName, lastName, uuid);
                if (newUserId == null) {
                    return new LoginResult(false, 'User registration failed', null);
                }

                List<MSD_CORE_HEQ_DIH_Mapping__c> newMappings = [
                    SELECT MSD_CORE_Username__c, MSD_CORE_Password__c
                    FROM MSD_CORE_HEQ_DIH_Mapping__c
                    WHERE MSD_CORE_UUID__c = :uuid
                    LIMIT 1
                ];

                if (!newMappings.isEmpty()) {
                    MSD_CORE_HEQ_DIH_Mapping__c newMapping = newMappings[0];
                    if (!String.isBlank(newMapping.MSD_CORE_Username__c) && !String.isBlank(newMapping.MSD_CORE_Password__c)) {
                        try {
                            String decryptedPassword = MSD_CORE_HEQ_AuthController.aesDecryption(newMapping.MSD_CORE_Password__c);
                            ApexPages.PageReference loginPage = Site.login(newMapping.MSD_CORE_Username__c, decryptedPassword, '');
                            if (loginPage != null) {
                                return new LoginResult(true, 'User registered and logged in successfully', loginPage.getUrl());
                            } else {
                                return new LoginResult(false, 'Login failed after registration', null);
                            }
                        } catch (Exception loginEx) {
                            System.debug('Login failed after registration: ' + loginEx.getMessage());
                            return new LoginResult(false, 'Login failed after registration', null);
                        }
                    }
                }

                return new LoginResult(true, 'User registered successfully, but login credentials not found', null);
            }

        } catch (Exception e) {
            System.debug('Unhandled exception in dihUserLogin: ' + e.getMessage());
            return new LoginResult(false, 'An unexpected error occurred', null);
        }
    }

    public static void updateUserAndAccountEmail(String userId, String newEmail, String firstName, String lastName) {

        try {
            User userToUpdate = [SELECT Id, Email, AccountId, FirstName, LastName FROM User WHERE Id = :userId LIMIT 1];

            Boolean shouldUpdate = !userToUpdate.Email.equalsIgnoreCase(newEmail) || userToUpdate.FirstName != firstName || userToUpdate.LastName != lastName;

            if (shouldUpdate) {
                userToUpdate.Email = newEmail;
                userToUpdate.FirstName = firstName;
                userToUpdate.LastName = lastName;
                List<SObject> updates = new List<SObject>{ userToUpdate };

                if (userToUpdate.AccountId != null) {
                    updates.add(new Account(
                        Id = userToUpdate.AccountId,
                        MSD_CORE_HEQ_Email__c = newEmail
                    ));
                }

                Database.SaveResult[] results = Database.update(updates, false);
            }
        } catch (Exception ex) {
            System.debug('Error: ' + ex.getMessage());
        }
    }

    @AuraEnabled
    public static String autoLoginUser() {
        String result = '';
        try {
            // Get credentials from custom labels
            String username = System.Label.MSD_CORE_HEQ_AutoLoginEmail;
            String password = System.Label.MSD_CORE_HEQ_AutoLoginPassword;

            if (String.isNotBlank(username) && String.isNotBlank(password)) {
                try {
                    // Perform login
                    ApexPages.PageReference userLogin = Site.login(username, password, '');
                    result = (userLogin != null) ? userLogin.getUrl() : 'Error';
                } catch (Exception e) {
                    System.debug('Login failed: ' + e.getMessage());
                    result = 'Login failed';
                }
            } else {
                System.debug('Username or Password is missing.');
                result = 'Username or Password is missing';
            }
        } catch (Exception e) {
            System.debug('Exception occurred: ' + e.getMessage());
            result = 'Error during login';
        }
        return result;
    }

    @AuraEnabled
    public static Boolean isUserImpersonated() {
        try{
            String currentSessionJson = JSON.serialize(Auth.SessionManagement.getCurrentSession());
            Map<String, Object> currentSessionMap = (Map<String, Object>)JSON.deserializeUntyped(currentSessionJson);
            String loginType = (String)currentSessionMap.get('LoginType');
            if (loginType == 'Unknown') {
                return true;
            }
        }catch (Exception e){
            System.debug('Exception occurred in isUserImpersonated: ' + e.getMessage());
            throw e;
        }
        return false;
    }

    public class EmailProperties {
        @InvocableVariable(label = 'RecordId'
                           description = 'Id of the triggering record'
                           required = true)
        public String recordId;
    }

    public class LoginResult {
        @AuraEnabled public Boolean success;
        @AuraEnabled public String message;
        @AuraEnabled public String redirectUrl;

        public LoginResult(Boolean success, String message, String redirectUrl) {
            this.success = success;
            this.message = message;
            this.redirectUrl = redirectUrl;
        }
    }

}