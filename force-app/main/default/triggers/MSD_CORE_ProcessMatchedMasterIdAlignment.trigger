/* KRB 5/16/2025 - This Trigger Aligns the Account indicated in the Matched Master Id Field of the DCR to the User that created the DCR. 
 * Special Note: it was aggreed that this trigger would not be Bulkified, as it needs to mimic exactly what GAS is doing...handling Single Transactions
 * If more than one record enters this trigger, only processing the first record that meets our Criteria - Other records will not be processed. 
 * Also, in the Future, any changes to GAS will need to be done to this Code too: class MSD_CORE_ProcessMtchdMstrIdAligntHelper. 
 * We will be asking Veeva for an enhancement to their DCR process to allow for this type of Alignments, at which point we can remove this Process. 
 * These were know risks discussed with the BA/PM on 5/12/2025 at 10:00am meeting. 
 * 
 * Enter Criteria for the Alignment Process:
 * 		Must be an Update to an existing DCR
 * 		Matched Master Id (MSD_CORE_MtchdMstrID__c) must be populated
 * 		Matched Master Id UAR Processed Indicator (MSD_CORE_MMIDUARPrcd__c) must be false
 * 		DCR Status (MSD_CORE_DCR_Status__c) must be 'Rejected'
 * 		DCR Request Type (MSD_CORE_Request_Type__c) must be 'Account'
 * 		DCR Type (Type_vod__c) must be 'New_vod'
 * 		The Matched Master Id must be a Master Id associated to an Account
 * 		User that created the DCR must have an Active Territory assigned to the User Record
 * 
*/

trigger MSD_CORE_ProcessMatchedMasterIdAlignment on Data_Change_Request_vod__c (after update) {
   
    List<Account> matchedAccountRecList = new List<Account>();
    Data_Change_Request_vod__c dcrRecord = new Data_Change_Request_vod__c(); 
    
    //We are only processing the first record that we get a hit where the following is true: 
    //(NOTE: When the Data Steward fills in the Matched Master Id and hits the Rejected Button, 
    //Several "Updates" follow through this Trigger for the same Record at once...More than one record..
    //We only want to process the first record that hits this Criteria...)
    //MSD_CORE_MtchdMstrID__c is populated &&
    //MSD_CORE_MMIDUARPrcd__c == false && 
    //MSD_CORE_DCR_Status__c == 'Rejected' &&
    //MSD_CORE_Request_Type__c == 'Account' &&
    //Type_vod__c == 'New_vod'
    
    boolean quickExit = true;
    
    for (Data_Change_Request_vod__c rec : Trigger.new ){
        
       System.Debug('KRB: rec.MSD_CORE_MtchdMstrID__c: ' + rec.MSD_CORE_MtchdMstrID__c );
       System.Debug('KRB: rec.MSD_CORE_MMIDUARPrcd__c: ' + rec.MSD_CORE_MMIDUARPrcd__c );
       System.Debug('KRB: rec.MSD_CORE_DCR_Status__c: ' + rec.MSD_CORE_DCR_Status__c ); 
       System.Debug('KRB: rec.MSD_CORE_Request_Type__c: ' + rec.MSD_CORE_Request_Type__c );         
       System.Debug('KRB: rec.Type_vod__c: ' + rec.Type_vod__c );         
        
       if(!String.isBlank(rec.MSD_CORE_MtchdMstrID__c) && 
          rec.MSD_CORE_MMIDUARPrcd__c == false && 
          rec.MSD_CORE_DCR_Status__c == 'Rejected' &&
          rec.MSD_CORE_Request_Type__c == 'Account' &&
          rec.Type_vod__c == 'New_vod'
       ){
         	dcrRecord = rec;
           	quickExit = false;
        }
  
    }
  
 	//Exiting Early if no Records meet the Criteria
    
    if (quickExit){
        System.debug('KRB: Exiting the MSD_CORE_ProcessMatchedMasterIdAlignment Trigger. No Record meets the Criteria for Processing.');
        return;
    }
    
    //Lets make sure we can find the Account based on the Matched Master Id. If we can't, do a Quick Exit.
    
    //retrieve the Matched Account:
    matchedAccountRecList = 
             [SELECT Id
              FROM   Account 
              WHERE  Merck_Id_MRK__c = :dcrRecord.MSD_CORE_MtchdMstrID__c ];

    //quick exit if we did not find the associated Account Record. 
    if(matchedAccountRecList.isEmpty()){
        System.debug('KRB:Exiting the MSD_CORE_ProcessMatchedMasterIdAlignment trigger. No Account Records found for assoicated DCR Matched Master Id...');
        return;
    }
    
    List<UserTerritory2Association> utList = [select Territory2Id 
                                              from UserTerritory2Association 
                                              where UserId = :dcrRecord.CreatedById 
                                              AND IsActive = true
                                              AND Territory2.Territory2Model.state ='Active'];           
 
    //quick exit if we did not find an Active Territory for the CreatedBy User Id. 
    if(utList.isEmpty()){
        System.debug('KRB:Exiting the MSD_CORE_ProcessMatchedMasterIdAlignment trigger. The User that created the DCR does not have an Active Territory...');
        return;
    }
    
    String accountId = matchedAccountRecList[0].Id;
    Id CreatedById = dcrRecord.CreatedById;
    
    System.debug('KRB: Found the matching Account Id: ' + accountId);
    System.debug('KRB: User Id using: ' + CreatedById);

    
    //Now Process the Record... (Note, the Code below is from Veeva GAS to process the Alignment...)
    boolean successful =  MSD_CORE_ProcessMtchdMstrIdAligntHelper.processRequestedAlignment(accountId , 'Temporary', CreatedById);
    
    if(successful){
        //Update the DCR record to reflect we processed the Alignment: 
        List<Data_Change_Request_vod__c> recordsToUpdate = new List<Data_Change_Request_vod__c>();
        
        Data_Change_Request_vod__c dcrRecordUpdate = new Data_Change_Request_vod__c(
           Id = dcrRecord.id,
           MSD_CORE_MMIDUARPrcd__c = true
        );
            
        recordsToUpdate.add(dcrRecordUpdate); 
        
        update recordsToUpdate;
    }
       
}