public class MSD_CORE_HEQ_FailedOrderRetryScheduler implements Schedulable{    
    public void execute(SchedulableContext sc) {
        MSD_CORE_HEQ_Print_Status_SyncHandler handler = new MSD_CORE_HEQ_Print_Status_SyncHandler(); 
        String batchsize = System.Label.MSD_CORE_HEQ_StatusSyncBatchSize;
        Integer batchSizeInt = Integer.valueOf(batchsize);
        Database.executeBatch(handler, batchSizeInt);
    }
}