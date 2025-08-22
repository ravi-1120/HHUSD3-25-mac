public class MSD_CORE_HEQ_InventorySyncScheduler implements Schedulable{
    public void execute(SchedulableContext sc) {
        MSD_CORE_HEQ_Print_Inventory_SyncHandler handler = new MSD_CORE_HEQ_Print_Inventory_SyncHandler(); 
        Database.executeBatch(handler);
    }
}