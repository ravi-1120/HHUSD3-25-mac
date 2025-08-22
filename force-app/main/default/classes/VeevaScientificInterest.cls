public without sharing class VeevaScientificInterest {
    @AuraEnabled (cacheable = false)
    public static Boolean isInUse(Id scientificInterestId) {
        List<Documented_Interest_vod__c> documentedInterests = [SELECT Id FROM Documented_Interest_vod__c WHERE Scientific_Interest_vod__c = :scientificInterestId];
        return documentedInterests != null && documentedInterests.size() > 0;
    }

    @AuraEnabled(cacheable = false)
    public static List<Scientific_Interest_vod__c> getActiveScientificInterests() {
        return [SELECT Id, Name, DI_Expiration_Duration_vod__c FROM Scientific_Interest_vod__c WHERE Active_vod__c = true WITH SECURITY_ENFORCED];
    }
}