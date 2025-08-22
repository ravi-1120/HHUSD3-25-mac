global class MSD_CORE_HEQ_CreateShadowConDocScheduler implements Schedulable {
    global void execute(SchedulableContext SC) {
      Integer batchSize = 10;

      MSD_CORE_HEQ_Portal_Setting__mdt setting = MSD_CORE_HEQ_Portal_Setting__mdt.getInstance('MSD_CORE_Health_EQ_Portal');

      if (setting != null && setting.MSD_CORE_HEQ_SCD_Sync_Batch_Size__c != null && setting.MSD_CORE_HEQ_SCD_Sync_Batch_Size__c > 0) {
          batchSize = setting.MSD_CORE_HEQ_SCD_Sync_Batch_Size__c.intValue();
      }

      Database.executeBatch(new MSD_CORE_HEQ_CreateShadowContentDocBatch(), batchSize);
    } 
}