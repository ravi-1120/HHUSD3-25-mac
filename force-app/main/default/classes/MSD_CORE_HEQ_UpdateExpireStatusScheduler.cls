/**
* @File Name : MSD_CORE_HEQ_UpdateExpireStatusScheduler.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : March 14, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | March 14, 2025 |   | Initial Version
**/

global class MSD_CORE_HEQ_UpdateExpireStatusScheduler implements Schedulable {
    global void execute(SchedulableContext SC) {
        Integer batchSize = Integer.valueOf(System.Label.MSD_CORE_HEQ_ExipreBatchSize);
        Database.executeBatch(new MSD_CORE_HEQ_UpdateExpireStatus(), batchSize);
    }
}