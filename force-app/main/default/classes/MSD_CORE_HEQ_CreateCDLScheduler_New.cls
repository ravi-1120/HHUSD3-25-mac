/**
* @File Name : MSD_CORE_HEQ_CreateCDLScheduler.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : January 29, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | January 29, 2025 |   | Initial Version
**/

public class MSD_CORE_HEQ_CreateCDLScheduler_New implements Schedulable {
	
	public void execute(SchedulableContext SC) {
        MSD_CORE_HEQ_CreateCDLBatch_New batchInstance = new MSD_CORE_HEQ_CreateCDLBatch_New();
        Integer batchSize = Integer.valueOf(System.Label.MSD_CORE_HEQ_Batch_Size);
        Database.executeBatch(batchInstance, batchSize);
    }

    public static void scheduleBatch() {
        System.schedule('MSD_CORE_HEQ_CreateCDLBatch_New 1',  '0 00 * * * ?', new MSD_CORE_HEQ_CreateCDLScheduler_New());
        System.schedule('MSD_CORE_HEQ_CreateCDLBatch_New 2',  '0 15 * * * ?', new MSD_CORE_HEQ_CreateCDLScheduler_New());
        System.schedule('MSD_CORE_HEQ_CreateCDLBatch_New 3',  '0 30 * * * ?', new MSD_CORE_HEQ_CreateCDLScheduler_New());
        System.schedule('MSD_CORE_HEQ_CreateCDLBatch_New 4',  '0 45 * * * ?', new MSD_CORE_HEQ_CreateCDLScheduler_New());
    }
}