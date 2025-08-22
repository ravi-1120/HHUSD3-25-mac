public class MSD_CORE_HEQ_OrderSyncScheduler implements Schedulable{
    public void execute(SchedulableContext sc) {
        MSD_CORE_HEQ_Failed_Order_RetryHandler handler = new MSD_CORE_HEQ_Failed_Order_RetryHandler(); 
        Database.executeBatch(handler, 100);
    }
}