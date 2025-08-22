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

public class MSD_CORE_HEQ_CreateCDLScheduler implements Schedulable {
	
	public void execute(SchedulableContext SC) {
        MSD_CORE_HEQ_CreateCDLBatch batchInstance = new MSD_CORE_HEQ_CreateCDLBatch();
        Integer batchSize = Integer.valueOf(System.Label.MSD_CORE_HEQ_Batch_Size);
        Database.executeBatch(batchInstance, batchSize);
    }

    public static void scheduleBatch() {
        System.schedule('MSD_CORE_HEQ_CreateCDLBatch 1',  '0 00 * * * ?', new MSD_CORE_HEQ_CreateCDLScheduler());
        System.schedule('MSD_CORE_HEQ_CreateCDLBatch 2',  '0 20 * * * ?', new MSD_CORE_HEQ_CreateCDLScheduler());
        System.schedule('MSD_CORE_HEQ_CreateCDLBatch 3',  '0 40 * * * ?', new MSD_CORE_HEQ_CreateCDLScheduler());
        System.schedule('MSD_CORE_HEQ_CreateCDLBatch 4',  '0 60 * * * ?', new MSD_CORE_HEQ_CreateCDLScheduler());
    }
}