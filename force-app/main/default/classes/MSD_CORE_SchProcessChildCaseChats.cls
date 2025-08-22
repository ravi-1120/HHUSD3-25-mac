/*
 * KRB 9/20/2024 24R3.1 - This Class will replicate Chat Transcripts from the Interaction to the Child Cases. 
 * 				          Chat Transcripts are now stored as Attachments. 
*/

global class MSD_CORE_SchProcessChildCaseChats implements Schedulable {
    global void execute(SchedulableContext SC) {
        MSD_CORE_ProcessChildCaseChats childCaseChatsProcessor = new MSD_CORE_ProcessChildCaseChats();
        childCaseChatsProcessor.processChildCaseChats();
    }

}

/*
 * Note: Should the Process ever get unscheduled, below is the script to run to reschedule:
 * It runs every 5 minutes, 7 days a week. 
 * Run the below in the Debug -> Open Execute Anonymous Window in the Developer Console
 * Then, check to make sure the processes are scheduled in the Salesforce UI
 
System.schedule('Service Cloud Chat Transcript Attachment Processor: at 00 mins', '0 0 * * * ?', new MSD_CORE_SchProcessChildCaseChats());
System.schedule('Service Cloud Chat Transcript Attachment Processor: at 05 mins', '0 5 * * * ?', new MSD_CORE_SchProcessChildCaseChats());
System.schedule('Service Cloud Chat Transcript Attachment Processor: at 10 mins', '0 10 * * * ?', new MSD_CORE_SchProcessChildCaseChats());
System.schedule('Service Cloud Chat Transcript Attachment Processor: at 15 mins', '0 15 * * * ?', new MSD_CORE_SchProcessChildCaseChats());
System.schedule('Service Cloud Chat Transcript Attachment Processor: at 20 mins', '0 20 * * * ?', new MSD_CORE_SchProcessChildCaseChats());
System.schedule('Service Cloud Chat Transcript Attachment Processor: at 25 mins', '0 25 * * * ?', new MSD_CORE_SchProcessChildCaseChats());
System.schedule('Service Cloud Chat Transcript Attachment Processor: at 30 mins', '0 30 * * * ?', new MSD_CORE_SchProcessChildCaseChats());
System.schedule('Service Cloud Chat Transcript Attachment Processor: at 35 mins', '0 35 * * * ?', new MSD_CORE_SchProcessChildCaseChats());
System.schedule('Service Cloud Chat Transcript Attachment Processor: at 40 mins', '0 40 * * * ?', new MSD_CORE_SchProcessChildCaseChats());
System.schedule('Service Cloud Chat Transcript Attachment Processor: at 45 mins', '0 45 * * * ?', new MSD_CORE_SchProcessChildCaseChats());
System.schedule('Service Cloud Chat Transcript Attachment Processor: at 50 mins', '0 50 * * * ?', new MSD_CORE_SchProcessChildCaseChats());
System.schedule('Service Cloud Chat Transcript Attachment Processor: at 55 mins', '0 55 * * * ?', new MSD_CORE_SchProcessChildCaseChats());

 */