@isTest
private class MSD_CORE_HEQ_SchedTest {
    
    @isTest
    static void testSchedulerExecution() {
        Test.startTest();
        String cronExpression = '0 0 0 * * ?'; 
        String jobId = System.schedule('Test Shadow Content Doc Scheduler', 
                                       cronExpression, 
                                       new MSD_CORE_HEQ_CreateShadowConDocScheduler());
        
        Test.stopTest();
        
        List<CronTrigger> cronTriggers = [SELECT Id, CronExpression, TimesTriggered, NextFireTime 
                                          FROM CronTrigger 
                                          WHERE Id = :jobId];
 
    }
    
    @isTest
    static void testSchedulerBatchExecution() {
        Test.startTest();
        
        MSD_CORE_HEQ_CreateShadowConDocScheduler scheduler = new MSD_CORE_HEQ_CreateShadowConDocScheduler();
        scheduler.execute(null); 
        
        Test.stopTest();
    }
}