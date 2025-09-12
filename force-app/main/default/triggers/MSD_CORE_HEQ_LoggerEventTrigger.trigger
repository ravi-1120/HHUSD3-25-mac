trigger MSD_CORE_HEQ_LoggerEventTrigger on MSD_CORE_HEQ_LoggerEvent__e (after insert) {
	
    for(MSD_CORE_HEQ_LoggerEvent__e loggerevent: Trigger.new){
        
        MSD_CORE_HEQ_SystemLoggerService.logEvent(
                    loggerevent.MSD_CORE_Functionality__c,
                    loggerevent.MSD_CORE_Log_Type_c__c,
                    loggerevent.MSD_CORE_Status__c,
                    loggerevent.MSD_CORE_Payload__c,
                    loggerevent.MSD_CORE_Integration_System__c
                );
    }
}