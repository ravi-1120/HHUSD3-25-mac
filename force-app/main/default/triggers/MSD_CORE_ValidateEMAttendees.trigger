/*
   KRB 3/2025 25R2.0 - An event cannot be Closed if there are Event Attendees that meet any of the below Criteria:
							An Unreconciled Walk-In that is a Non-Prescriber or Prescriber
							An Account that has a Status other than Active/Inactive

	KRB 4/24/2025 25R2.0 - Remove Non-Prescriber from Logic. These types do not need to be Reconciled. 

    KRB 7/8/2025 25R2.0 - Limit the Validation to only Events without Speakers. 
*/

trigger MSD_CORE_ValidateEMAttendees on EM_Event_vod__c (before update) {

   List <Id> eventsClosingIdList = new List <Id>();
   Set <Id> eventsClosingIdSet = new Set <Id>();
   Set <Id> eventsWithWalkInErrorsIdSet = new Set <Id>(); 
   Set <Id> eventsWithAccountErrorsIdSet = new Set <Id>();
   List <EM_Attendee_vod__c> accountPrimaryTypeAttendeeList = new List <EM_Attendee_vod__c>();
   List <EM_Attendee_vod__c> walkInPrimaryTypeAttendeeList = new List <EM_Attendee_vod__c>();
   List <EM_Attendee_vod__c> allAttendeeList = new List <EM_Attendee_vod__c>();
   Map<ID, Account> accountMap = new Map<ID, Account>(); 
   
   //KRB 7/8/2025
   Map<ID, Schema.RecordTypeInfo> eventRtMap = Schema.SObjectType.EM_Event_vod__c.getRecordTypeInfosById();

   //Contains Event Id and the Complete Error Message (Accounts and Walkins)
   Map<ID, String> attendeeErrorMessageMap = new Map<ID, String>();
    
   //First, get a list of all the Events that are being updated to Closed... 
   for (EM_Event_vod__c emEvent : Trigger.new) {
       
      //KRB 7/8/2025 Get the Record Type of the Event
      String eventRtDevName =eventRtMap.get(emEvent.RecordtypeId).getDeveloperName();
      System.debug('KRB: Event Type is: ' + eventRtDevName);  
       
      // Get the old version of the record from Trigger.oldMap
      EM_Event_vod__c oldemEvent = Trigger.oldMap.get(emEvent.Id);
      // Check if the Status field has changed
      // KRB 7/8/2025 - Added Record Type to the Logic...
      if ((emEvent.Status_vod__c != oldemEvent.Status_vod__c) && (emEvent.Status_vod__c == 'Closed_vod') && (eventRtDevName == 'MSD_CORE_Events_Without_Speakers')) {
          System.debug('KRB: Passed the Logic, adding to the list to Process.');  
          eventsClosingIdSet.add(emEvent.Id);
      }
   } 

   //Quick Exit if no Events to Process 
   if(eventsClosingIdSet.isEmpty()){
      System.debug('KRB: No Events to Process. Exiting.');
      return;
   } 
        
   //To Prepare for SOQL 
   for(Id eventId : eventsClosingIdSet ){
      eventsClosingIdList.add(eventId);       
   }
    
   //Get all the Attendees for the Events that are Closing... 
   allAttendeeList = new List<EM_Attendee_vod__c>([SELECT Id, 
                                                          Account_vod__c, 
                                                          Attendee_Type_vod__c, 
                                                          Walk_In_Type_vod__c, 
                                                          Event_vod__c, 
                                                          Attendee_Name_vod__c
                                                  FROM    EM_Attendee_vod__c
                                                  WHERE   Attendee_Type_vod__c in ('Account', 'Walk In' ) 
                                                  AND     Status_vod__c != 'Cleared_Signature_vod'
                                                  AND     Event_vod__c in : eventsClosingIdList ]);   
       
   //Quick Exit if no Attendees to Process...
   if(allAttendeeList.isEmpty()){
      System.debug('KRB: No Attendees to Process. Exiting.');
      return;        
   }
    
   //Sperate the List between Accounts and Walkins to process the seperate logic. 
   for(EM_Attendee_vod__c attdee : allAttendeeList){
       //Now Get a list of all the Attendees that are Primary Type Attendee_Type_vod__c = Account
       if(attdee.Attendee_Type_vod__c == 'Account'){
           accountPrimaryTypeAttendeeList.add(attdee);
       //Now Get a list of all the Attendees that are Primary Type Attendee_Type_vod__c  = Walk In
       } else if (attdee.Attendee_Type_vod__c == 'Walk In'){
           walkInPrimaryTypeAttendeeList.add(attdee);
       }
    }
         
    //Process the WalkIns Validation Logic First. 
    //For All Attendees that have a Primary Type = Walk In - if the Walk-In Type = Prescriber or Non Prescriber throw error
    //Store the Event Ids of the Attendees that fail the Validation
    
    //if we have Walk Ins...
    if(!walkInPrimaryTypeAttendeeList.isEmpty()){
        for(EM_Attendee_vod__c walkin : walkInPrimaryTypeAttendeeList){
            if(walkin.Walk_In_Type_vod__c == 'Prescriber_vod'){
               //eventsWithWalkInErrorsIdSet.add(walkin.Event_vod__c); 
                if(attendeeErrorMessageMap.containsKey(walkin.Event_vod__c)){
                   attendeeErrorMessageMap.put(walkin.Event_vod__c, attendeeErrorMessageMap.get(walkin.Event_vod__c) +  'Reconciliation Required: ' + walkin.Attendee_Name_vod__c  + '\n' );
                }else{
                   attendeeErrorMessageMap.put(walkin.Event_vod__c, 'Reconciliation Required: ' + walkin.Attendee_Name_vod__c  + '\n'); 
                }
               
            }
        }
        
    }
    
    //if we have Accounts...
    if(!accountPrimaryTypeAttendeeList.isEmpty()){
        //We need to query the Account Status to preform the Validation
        //Lets get a list of Account Ids and get a Map of ID, Account
        
        Set <Id> accountIdSet = new Set <Id>();
        List <Id> accountIdList = new List <Id>();
        
        for(EM_Attendee_vod__c accountAttendee : accountPrimaryTypeAttendeeList ){
           accountIdSet.add(accountAttendee.Account_vod__c);
        }
        
        for (Id accountId : accountIdSet){
           accountIdList.add(accountId);  
        }
        
        //Query the Account Records: 
        accountMap = new Map<ID, Account>([SELECT Id, Status_MRK__c FROM Account WHERE Id in :accountIdList]);
        
        
        //Loop though the Account List and create a Set of Event Error Ids: eventsWithAccountErrorsIdSet
        for (EM_Attendee_vod__c accountAttendee : accountPrimaryTypeAttendeeList){
           
           //if the account status is NOT Active, throw an error for the Event.

           //Make sure the Map has the Account in it...
            if(accountMap.containsKey(accountAttendee.Account_vod__c)){
                if((accountMap.get(accountAttendee.Account_vod__c).Status_MRK__c != 'ACTIVE') && (accountMap.get(accountAttendee.Account_vod__c).Status_MRK__c != 'INACTIVE')){  

                   //eventsWithAccountErrorsIdSet.add(accountAttendee.Event_vod__c);
                   if(attendeeErrorMessageMap.containsKey(accountAttendee.Event_vod__c)){
                      attendeeErrorMessageMap.put(accountAttendee.Event_vod__c, attendeeErrorMessageMap.get(accountAttendee.Event_vod__c)  +  'Pending Account Error: ' + accountAttendee.Attendee_Name_vod__c  + '\n' );
                   }else{
                      attendeeErrorMessageMap.put(accountAttendee.Event_vod__c, 'Pending Account Error: ' + accountAttendee.Attendee_Name_vod__c + '\n'); 
                   }
                    
                }
            }
            

        }
        
    }//if(!accountPrimaryTypeAttendeeList.isEmpty()){
    
    //Now loop though and add any errors to the trigger records...
    for (EM_Event_vod__c emEvent : Trigger.new) {
       if(attendeeErrorMessageMap.containsKey(emEvent.id)){
          emEvent.addError(attendeeErrorMessageMap.get(emEvent.id));    
       }
    }
  
}