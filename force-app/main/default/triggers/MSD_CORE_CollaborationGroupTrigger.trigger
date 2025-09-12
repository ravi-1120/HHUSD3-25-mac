/**
* @File Name : MSD_CORE_CollaborationGroupTrigger.apxt
* @Author : Gopi Chintamaneni (Focal CXM)
* @Last Modified By : Gopi Chintamaneni
* @Last Modified On : November 11, 2024
**/
trigger MSD_CORE_CollaborationGroupTrigger on CollaborationGroup (before delete, after insert) {
    
    if (Trigger.isBefore && Trigger.isDelete) {
        MSD_CORE_CollaborationGroupHandler.handleGroupDeletion(Trigger.old);
    }
    
    if (Trigger.isAfter && Trigger.isInsert) {
        MSD_CORE_CollaborationGroupHandler.handleGroupCreation(Trigger.newMap);
    }
    
    
}