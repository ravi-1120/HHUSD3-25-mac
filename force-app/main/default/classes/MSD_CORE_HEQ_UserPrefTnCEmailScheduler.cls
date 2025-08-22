/**
* @File Name : MSD_CORE_HEQ_UserPrefTnCEmailScheduler.cls
* @Description : Scheduler class for triggering TnC Acceptance email to customer
* @Author : Ambadas Joshi
* @Last Modified By :
* @Last Modified On : January 23, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | January 23, 2025 |   | Initial Version
**/

global class MSD_CORE_HEQ_UserPrefTnCEmailScheduler implements Schedulable {
    global void execute(SchedulableContext sc) {
        Database.executeBatch(new MSD_CORE_HEQ_UserPrefTnCEmailBatch(), 200);
    }
}