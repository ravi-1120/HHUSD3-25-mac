global class MSD_CORE_HEQ_CreatePortalUserBatch implements Database.Batchable<sObject>
{
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        String query = 'SELECT Id, Name, MSD_CORE_HEQ_Email__c, FirstName, LastName FROM Account WHERE IsPersonAccount = TRUE  AND MSD_CORE_HEQ_Portal_User_To_Be_Created__c = true';
        return Database.getQueryLocator(query);
    } 
    
    global void execute(Database.BatchableContext BC, List<Account> accounts) {
        
        try {
            Set<String> lstOfAccountIds = new Set<String>();
            Map<Id, Account> mapOfIdAndAccount = new Map<Id, Account>();
            
            List<MSD_CORE_HEQ_DIH_Mapping__c> lstOfUserMappingRecord = new List<MSD_CORE_HEQ_DIH_Mapping__c>();           
            
            if (!accounts.isEmpty()) {
                
                for(Account rec : accounts) {
                    lstOfAccountIds.add(rec.Id);
                    mapOfIdAndAccount.put(rec.Id, rec);
                }
                
                Profile userProfile = [SELECT Id FROM Profile WHERE Name = 'HEQ Customer' LIMIT 1];
                List<User> existingUsers = [SELECT Id FROM User WHERE Email IN :lstOfAccountIds AND Profile.Name = 'HEQ Customer' AND IsActive = true LIMIT 1];
                
                for(User rec : existingUsers) {
                    mapOfIdAndAccount.remove(rec.Id);
                }
                List<MSD_CORE_HEQ_UserPreference__c> userPreferenceListToBeUpdated = new List<MSD_CORE_HEQ_UserPreference__c>();
                List<MSD_CORE_HEQ_UserPreference__c> userPreferenceList = new List<MSD_CORE_HEQ_UserPreference__c>();
                Map<Id, MSD_CORE_HEQ_UserPreference__c> mapOfUserPrefernce = new Map<Id, MSD_CORE_HEQ_UserPreference__c>();
                
                userPreferenceList = [SELECT Id, MSD_CORE_Account__c 
                                      FROM MSD_CORE_HEQ_UserPreference__c
                                      WHERE MSD_CORE_Account__c IN :lstOfAccountIds
                                      AND MSD_CORE_Is_Active__c = true
                                     ];
                
                for(MSD_CORE_HEQ_UserPreference__c rec : userPreferenceList) {
                    mapOfUserPrefernce.put(rec.MSD_CORE_Account__c, rec);
                }
                
                String userNameStr = '';
                List<Organization> lstOfOrg = new List<Organization>();
                lstOfOrg = [select IsSandbox from Organization];
                if(lstOfOrg.size()>0 && lstOfOrg[0].IsSandbox) {
                    userNameStr = '.sandbox.heqPortal';
                } else {
                    userNameStr = '.heqPortal';
                }
                
                
                for(Account rec : mapOfIdAndAccount.values()) {
                    
                    User newUser = new User();                    
                    String password = MSD_CORE_HEQ_AuthController.generateRandomPassword(10);
                    newUser.Email = rec.MSD_CORE_HEQ_Email__c;
                    newUser.Username = rec.MSD_CORE_HEQ_Email__c+userNameStr+getRandomValue(5);
                    newUser.FirstName = rec.firstName;
                    newUser.LastName = rec.lastName;
                    newUser.CommunityNickname = 'user'+String.valueOf(Datetime.now());
                    newUser.ProfileId = userProfile.Id;
                    
                    /* Create customer user for the given account */
                    Id newUserId = Site.createExternalUser(newUser, rec.Id, password, false);
                    
                    MSD_CORE_HEQ_DIH_Mapping__c userMappingRecord = new MSD_CORE_HEQ_DIH_Mapping__c();
                    userMappingRecord.Name = rec.firstName + ' ' + rec.lastName;
                    userMappingRecord.MSD_CORE_Username__c = newUser.Username;
                    userMappingRecord.MSD_CORE_Password__c = MSD_CORE_HEQ_AuthController.aesEncryption(password);
                    //userMappingRecord.MSD_CORE_UUID__c = uuid;
                    userMappingRecord.MSD_CORE_User__c = newUserId;
                    lstOfUserMappingRecord.add(userMappingRecord);
                    
                    
                    if(mapOfUserPrefernce.get(rec.Id) != null){
                        MSD_CORE_HEQ_UserPreference__c recToBeupdated = mapOfUserPrefernce.get(rec.Id);
                        recToBeupdated.MSD_CORE_Invited_Date__c = null;
                        userPreferenceListToBeUpdated.add(recToBeupdated);
                        
                    }                    
                }
                
                INSERT lstOfUserMappingRecord;
                UPDATE userPreferenceListToBeUpdated;                
            }
            
            
        } catch (Site.ExternalUserCreateException e) {
            
            System.debug('User creation failed: ' + e.getMessage());
            throw e;
            
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        
    }
    
    public static String getRandomValue(Integer length) {
        final String chars = '1234567890';
        String randStr = '';
        while (randStr.length() < length) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            randStr += chars.substring(idx, idx+1);
        }
        return randStr; 
    }
}