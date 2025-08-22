public inherited sharing class VeevaDocumentedInterestTriggerHandler extends VeevaTriggerHandler {
    private List<Documented_Interest_vod__c> newDocumentedInterests;
    private List<Documented_Interest_vod__c> oldDocumentedInterests;
    private Map<ID, Documented_Interest_vod__c> newDocumentedInterestsMap;
    private Map<ID, Documented_Interest_vod__c> oldDocumentedInterestsMap;

    protected override void preTrigger(
        List<SObject> triggerNew,
        List<SObject> triggerOld,
        Map<ID, SObject> triggerNewMap,
        Map<ID, SObject> triggerOldMap
    ) {
        newDocumentedInterests = (List<Documented_Interest_vod__c>) triggerNew;
        oldDocumentedInterests = (List<Documented_Interest_vod__c>) triggerOld;
        newDocumentedInterestsMap = (Map<ID, Documented_Interest_vod__c>) triggerNewMap;
        oldDocumentedInterestsMap = (Map<ID, Documented_Interest_vod__c>) triggerOldMap;
    }

    protected override String sObjectType() {
        return 'Documented_Interest_vod__c';
    }

    protected override void beforeInsert() {
        for (Documented_Interest_vod__c newRecord : this.newDocumentedInterests) {
            newRecord.Expiration_Date_vod__c = newRecord.Calculated_Expiration_Date_vod__c;
            newRecord.Status_vod__c = 'Submitted_vod';
            newRecord.Lock_vod__c = true;
        }
    }

    protected override void beforeUpdate() {
        String errorCannotUpdateSubmitted = VeevaMessageController.getMsgWithDefault('NOT_ALLOWED_TO_EDIT', 'Common', 'You do not have permission to edit this record.');
        
        for (Documented_Interest_vod__c updatedRecord : this.newDocumentedInterests) {
            Documented_Interest_vod__c oldRecord = this.oldDocumentedInterestsMap.get(updatedRecord.Id);

            if (oldRecord.Lock_vod__c && !updatedRecord.Lock_vod__c) { /* Admin unlocking record for editing */
                updatedRecord.Status_vod__c = 'Saved_vod';
            } else if (updatedRecord.Lock_vod__c && ((!updatedRecord.Override_Lock_vod__c && hasInvalidFieldUpdate(oldRecord, updatedRecord)) 
                        || (updatedRecord.Override_Lock_vod__c && !VOD_Utils.canModifyAllData()))) {
                updatedRecord.addError(errorCannotUpdateSubmitted);
            } else {
                if (oldRecord.Scientific_Interest_vod__c != null && updatedRecord.Scientific_Interest_vod__c == null) {
                    updatedRecord.Expiration_Date_vod__c = null;
                }

                updatedRecord.Status_vod__c = 'Submitted_vod';
                updatedRecord.Lock_vod__c = true;
                updatedRecord.Override_Lock_vod__c = false;
            }
        }
    }

    protected override void beforeDelete() {
        String errorCannotDeleteSubmitted = VeevaMessageController.getMsgWithDefault('NOT_ALLOWED_TO_DELETE', 'Common', 'You do not have permission to delete this record.');

        for (Documented_Interest_vod__c record: this.oldDocumentedInterests) {
            if (record.Lock_vod__c || record.Status_vod__c == 'Submitted_vod') {
                record.addError(errorCannotDeleteSubmitted);
            }
        }
    }

    private boolean hasInvalidFieldUpdate(Documented_Interest_vod__c oldRecord, Documented_Interest_vod__c newRecord) {
        // When a record is Submitted/Locked, only the Expiration_Date_vod__c field can be edited
        List<String> fieldsToIgnore = new List<String>{'expiration_date_vod__c', 'mobile_id_vod__c', 'mobile_created_datetime_vod__c', 'expired_vod__c'};

        Schema.DescribeSObjectResult docInterestDescribe = Documented_Interest_vod__c.sObjectType.getDescribe();
        Map<String, Schema.SObjectField> fieldMap = docInterestDescribe.fields.getMap();
        
        for (String key : fieldMap.keySet()) { 
            Schema.DescribeFieldResult field = fieldMap.get(key).getDescribe();
            String lowercaseKey = key.toLowerCase();
            if (field.isCustom() && !fieldsToIgnore.contains(lowercaseKey) && fieldHasChanged(key, oldRecord, newRecord)) {
                return true;
            }
        }

        return false;
    }

    private boolean fieldHasChanged(String fieldName, Documented_Interest_vod__c oldRecord, Documented_Interest_vod__c newRecord) {
        return oldRecord.get(fieldName) != newRecord.get(fieldName);
    }
}