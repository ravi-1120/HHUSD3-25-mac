public class MSD_CORE_VeevaDocumentScheduler implements Schedulable {

    public void execute(SchedulableContext sc) {
        List<MSD_CORE_Veeva_MedComms_Config__mdt> medcommsConfig = [SELECT Id, MSD_CORE_Inactive__c
                                                                    FROM MSD_CORE_Veeva_MedComms_Config__mdt 
                                                                    LIMIT 1];
        
        if(medcommsConfig.size() > 0 && medcommsConfig[0].MSD_CORE_Inactive__c == false) {
            MSD_CORE_VeevaDocumentService.getVeevaDocuments();
        }
    }
}