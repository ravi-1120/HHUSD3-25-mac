trigger MSD_CORE_ProcessGasAlignments on Manual_Territory_Alignment_History_vod__c (after insert) {
    
    /* KRB 3/2024: This code replaces all the Custom Logic that appeared in the Merck Custom GAS 
     * 				That produced the GAS_Alignment_History_vts__c, TSF_vod__c and 
     * 				Update_Account_Request_MRK__c Records
     * 
    */

    List <GAS_Alignment_History_vts__c> gasAlignmentHistoriesToLoad = new List <GAS_Alignment_History_vts__c>();
    Map<String,TSF_vod__c> existingTSFs = new Map<String,TSF_vod__c>();
    List<TSF_vod__c> TSFsToUpdate = new List<TSF_vod__c>();
    List<TSF_vod__c> TSFsToInsert = new List<TSF_vod__c>();
    List<Update_Account_Request_MRK__c> uarToInsert = new List<Update_Account_Request_MRK__c>();
    List<Id> accountIds = new List<Id>();
    GAS_Alignment_History_vts__c history = new GAS_Alignment_History_vts__c();
    TSF_vod__c TSF = new TSF_vod__c();
    
    //End Date Logic
    DateTime now = System.now();
    Integer month = now.month();
    Integer daysToAdd = 1;
    Integer monthsOut = 3;
    Integer nextMonth = now.addMonths(monthsOut + 1).month();
        
    while (month != nextMonth) {
       month = now.addDays(daysToAdd++).month();
    }
 
    // back up to last day
    daysToAdd -= 1;
  
    Date alignmentEndDate = now.addDays((daysToAdd < 0) ? 0 : daysToAdd ).date() -1;
    System.debug('KRB MSD_CORE_ProcessGasAlignments: alignmentEndDate =  ' + alignmentEndDate);
    //End of End Date Logic. 
    
    for (Manual_Territory_Alignment_History_vod__c mtah : trigger.new) {
       if (mtah.Source_vod__c == 'Global_Account_Search_vod' || mtah.Source_vod__c == 'Stakeholder_Navigator_vod' ) {
           System.debug('KRB MSD_CORE_ProcessGasAlignments: Source_vod__c == Global_Account_Search_vod or Stakeholder_Navigator_vod so adding account id = ' + mtah.Account_vod__c);
           System.debug('KRB mtah.Source_vod__c is: ' +  mtah.Source_vod__c);
           accountIds.add(mtah.Account_vod__c);     
       }    
    }
    
    //Lets do a quick exit if we have nothing GAS Related
    if (accountIds.isEmpty()) {
        System.debug('KRB MSD_CORE_ProcessGasAlignments: Nothing GAS Related. exiting');
        return;
    }

    //Get existing TSF
    for (TSF_vod__c t : [SELECT Name, Territory_vod__c, Account_vod__c, 
                                Alignment_Start_Date_MRK__c, External_Id_vod__c,
                                Alignment_End_Date_MRK__c, Call_Deck_Status_MRK__c 
                         FROM   TSF_vod__c 
                         WHERE  Account_vod__c IN :accountIds]) {
       existingTSFs.put(t.External_Id_vod__c,t);
    } 
    
    
    //Lets Create all the necessary Records
    for (Manual_Territory_Alignment_History_vod__c mtah : trigger.new) {
       if (mtah.Source_vod__c == 'Global_Account_Search_vod' || mtah.Source_vod__c == 'Stakeholder_Navigator_vod') {
       
           //Lets create the GAS_Alignment_History_vts__c Record:
           System.debug('KRB MSD_CORE_ProcessGasAlignments: creating the GAS_Alignment_History_vts__c Records');

           for (String ut : mtah.New_Territories_vod__c.split(';')) {
               
              if(!String.isBlank(ut)){               
                 System.debug('KRB MSD_CORE_ProcessGasAlignments: Creating Alignment History Record for Territory: ' + ut);
              
                 history = new GAS_Alignment_History_vts__c();
                 history.Account__c = mtah.Account_vod__c;
                 //history.Account_Territory_Loader__c = atl.Id; Dont Have this. Shouldnt matter...
                 history.End_Date_MRK__c = alignmentEndDate;
                 history.New_Territory__c = ut;
                 history.Old_Territory__c = mtah.Previous_Territories_vod__c;
                 history.Processed_MRK__c = false;
                 history.Source_MRK__c = 'GAS';
                 gasAlignmentHistoriesToLoad.add(history); 
               
                 System.debug('KRB MSD_CORE_ProcessGasAlignments: Just created GAS_Alignment_History_vts__c Record : ' + history);
              }
            }
                
            //Lets create/update the TSF Records:
           for (String ut : mtah.New_Territories_vod__c.split(';')) {
              
              if(!String.isBlank(ut)){  
               
                 System.debug('KRB MSD_CORE_ProcessGasAlignments: Creating/Updating TSF Records: ' + ut);

                 //TSF does not exist, create new...
                 if (!existingTSFs.containsKey(mtah.Account_vod__c + '__' + ut)) {
                    System.debug('KRB MSD_CORE_ProcessGasAlignments: Creating new TSF Record.');

                     TSF = new TSF_vod__c(
                        Name=ut,
                        Territory_vod__c=ut,
                        Account_vod__c=mtah.Account_vod__c,
                        Alignment_Start_Date_MRK__c=System.now().date(),
                        Alignment_End_Date_MRK__c=alignmentEndDate,
                        Call_Deck_Status_MRK__c='Permanent',
                        Approval_Status_MRK__c='Approved',
                        Sync_MRK__c=true 
                     );
 
                     System.debug('KRB MSD_CORE_ProcessGasAlignments: Just created a NEW TSF_vod__c Record : ' + TSF);

                     TSFsToInsert.add(TSF);
               
                  }else{ //TSF Exists, just update
                   
                     System.debug('KRB MSD_CORE_ProcessGasAlignments: Updating an existing TSF Record.');

                      TSF_vod__c eTSF = existingTSFs.get(mtah.Account_vod__c + '__' + ut);
                      eTSF.Alignment_Start_Date_MRK__c=System.now().date();
                      eTSF.Alignment_End_Date_MRK__c=alignmentEndDate;
                      eTSF.Call_Deck_Status_MRK__c='Permanent';
                      eTSF.Approval_Status_MRK__c='Approved';
                      eTSF.Sync_MRK__c=true;
                      System.debug('KRB MSD_CORE_ProcessGasAlignments: Just updated the following TSF Record.' + eTSF);

                      TSFsToUpdate.add(eTSF);   
                  }
              }
           }
           
           //Lets Create all the UAR Records...
           for (String ut : mtah.New_Territories_vod__c.split(';')) {
              if(!String.isBlank(ut)){   
                 System.debug('KRB MSD_CORE_ProcessGasAlignments: Creating an Update_Account_Request_MRK__c Records for Territory: ' + ut);

                 Update_Account_Request_MRK__c uar = new Update_Account_Request_MRK__c();
                 uar.Account_MRK__c= mtah.Account_vod__c;            
                 uar.Alignment_End_Date_MRK__c= alignmentEndDate;
                 uar.Requestor_MRK__c= mtah.User_vod__c;
                 uar.Alignment_Start_Date_MRK__c=System.now().date();
                 uar.Alignment_Request_Type_MRK__c='Permanent';
                 uar.Alignment_Territory_Name_MRK__c= ut;
                 uar.Change_Type_MRK__c= 'Alignment Request';
                 uar.Approval_Status_MRK__c = 'Approved';
                 uar.recordTypeId = [SELECT Id FROM RecordType WHERE DeveloperName = 'MRK_UAR_AR' AND SobjectType = 'Update_account_request_MRK__c'].id;
                 uarToInsert.add(uar);
                 System.debug('KRB MSD_CORE_ProcessGasAlignments: Just created a new Update_Account_Request_MRK__c Record: ' + uar);
              }
           }
           
             
       } //if (mtah.Source_vod__c == 'Global_Account_Search_vod') {   
    }//for (Manual_Territory_Alignment_History_vod__c mtah : trigger.new) {


    try{
          system.debug('KRB MSD_CORE_ProcessGasAlignments: - inserting Gas Alignment Records:');
          
          insert gasAlignmentHistoriesToLoad;
	      insert TSFsToInsert;
          update TSFsToUpdate;
          insert uarToInsert;

        }catch(Exception ex){
            system.debug('KRB MSD_CORE_ProcessGasAlignments: Exception: ' + ex);

            throw ex;
        }
       
}