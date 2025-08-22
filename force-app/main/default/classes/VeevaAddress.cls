public with sharing class VeevaAddress {
    @AuraEnabled
    public static Map<Id, List<Address_vod__c>> getAllAddresses(List<Id> accountIds, String territoryName, String[] fieldNames, String orderBy, Boolean duplicateRawAddressFields) {
        return VeevaAddressQueryService.getAllAddresses(accountIds, territoryName, fieldNames, orderBy, duplicateRawAddressFields);
    }

    @AuraEnabled
    public static Map<Id, Address_vod__c> getPrimaryAddresses(List<Id> accountIds, String territoryName, String[] fieldNames, Boolean duplicateRawAddressFields) {
        return VeevaAddressQueryService.getPrimaryAddresses(accountIds, territoryName, fieldNames, duplicateRawAddressFields);
    }
}