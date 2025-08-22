/*
   KRB 25R2.0 5/2025 - This is a Copy of the Global Account Search (GAS) Code. 
	This Class is used by the DCR Rejected Matched Master ID Alignment Process.
	It is called by trigger MSD_CORE_ProcessMatchedMasterIdAlignment on Data_Change_Request_vod__c (after update)

    25R2.0 6/2025 - updated to populate Employee Merck ID on the UAR. 
*/
public class MSD_CORE_ProcessMtchdMstrIdAligntHelper {

   public static Boolean processRequestedAlignment(String accountId , String alignmentType, Id userId){
 
            Boolean result = false;
            
            //Determine first if the Account in inactive. User cannot align an Inactive Account.
            Account a = [SELECT Status_MRK__c FROM Account WHERE Id = :accountId];
            
            Boolean isActive = false;
            if (a.Status_MRK__c == '' || a.Status_MRK__c == null || a.Status_MRK__c == 'ACTIVE') {
                 isActive = true;
            }
            if (!isActive){
                //ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'An Alignment Request cannot be processed on an Inactive or Pending Account.'));
                System.debug('KRB: An Alignment Request cannot be processed on an Inactive or Pending Account.');
                result = false;
            }

            if (isActive){
               
                Savepoint sp = Database.setSavepoint();   

               try {
                  System.debug('About to call: createAlignmentUARObject');
                   
                  System.debug('KRB: Calling createAlignmentUARObject.');
 
                  AlignmentUARRecord rec = createAlignmentUARObject(accountId, alignmentType, userId);
                  
                  System.debug('KRB: Calling addToTerritory');
                  addToTerritory(accountId, alignmentType, rec, userId );                  
                  
                  System.debug('KRB: Calling insertTSFRecord');
                  insertTSFRecord(rec);
                   
                  System.debug('KRB: Calling insertAlignmentUARRecord');
                  insertAlignmentUARRecord(rec);

                  System.debug('KRB: Alignment Request finished Processing.');
                  
                  result = true;
                  
               } catch (Exception ex) {
                  System.debug('KRB: Alignment Request aborted.');
                  Database.rollback(sp);   
                  result =false;
               }
            }
            
           return result;
        }
    
    
   public Static AlignmentUARRecord createAlignmentUARObject(Id accountId, String alignmentType, Id userId) {
        System.debug('KRB: Entered: createAlignmentUARObject');
       
        AlignmentUARRecord rec; 
                
        try{
           List<UserTerritory2Association> utList = [select Territory2Id 
                                                     from UserTerritory2Association 
                                                     where UserId = :userId 
                                                     AND IsActive = true
                                                     AND Territory2.Territory2Model.state ='Active'];           
           
           User user = [SELECT Id, Merck_Employee_ID_MRK__c FROM User WHERE ID = :userId];    
            
           rec = new AlignmentUARRecord();

           rec.territoryName = [select Name from Territory2 where Id = :utList[0].Territory2Id].Name;  
           System.debug('KRB: Territory Name: ' + rec.territoryName);           
           rec.userId = userId;
           rec.changeType = 'Alignment Request';
           rec.accountId = accountId;
           rec.requestDate = System.now().date();
           rec.alignmentType = alignmentType;
           rec.alignmentStartDate = System.now().date();
           rec.approvalStatus = 'Approved';
           
           //25R2.0 KRB End Date should be 30 days from today.
           //rec.alignmentEndDate = lastDayOfXMonthsOut(3);
           rec.alignmentEndDate = getDate30DaysFromToday();

           rec.source = 'GAS';
           rec.employeeMerckId = user.Merck_Employee_ID_MRK__c;
                
            
           System.debug('KRB: About to leave: createAlignmentUARObject');
        }catch(Exception ex){
           System.debug('KRB:Exception in : createAlignmentUARObject ' + ex.getMessage());
           throw ex;
        }    
        
        return rec;     
               
    }

   public Static void addToTerritory(String acctId, String alignmentType, AlignmentUARRecord rec, Id userId) {

        System.debug('KRB: starting addToTerritory.');
         
        String newAcctId  = '';

       // Find the selected Account
        //jk - adding passed account id as opposed to finding selected  
        newAcctId = acctId;
       
        if (newAcctId == '') {
            System.debug('KRB: newAcctID is null. Exiting..');
            
            return;
        }

        // Get the territory for the user
        //jkelso - 8/12/13 - build list of multiple territories and territory Ids
        
         List<UserTerritory2Association> utList = new List<UserTerritory2Association>();

        List<Id> utIds = new List<Id>();
        
        for (UserTerritory2Association ut :[select Territory2Id 
                                            from UserTerritory2Association 
                                            where UserId = :userId 
                                            AND IsActive = true
                                            AND Territory2.Territory2Model.state ='Active']) { 
                                                
            system.debug(LoggingLevel.Info,'ut: ' + ut);
            utList.add(ut);
            utIds.add(ut.Territory2Id);
        }
        system.debug('KRB: utList: ' + utList);
       
        GAS_Hierarchical_Setting__c gasSettings = GAS_Hierarchical_Setting__c.getInstance();
 	    Boolean GAS_ALIGN_MULTIPLE = gasSettings.Align_Multiple_Territory__c;
        system.debug('KRB: GAS_ALIGN_MULTIPLE' + GAS_ALIGN_MULTIPLE);
       
       
        if (utList.size() == 0) {
            System.debug('KRB: severity.ERROR,GAS_NOTALGN.');
            return;
        }
      
        //jkelso - 8/12/13 - new custom setting to allow align of multiple territory
        else if (utList.size() > 1 && !GAS_ALIGN_MULTIPLE) {
            System.Debug('KRB: You are currently aligned in more than one territory. Returning');
            return;
        }
        // Get the name of the Territory
        List<String> userTerrNames = new List<String>();
        String terrString = '';
        //jkelso - 8/12/13 - build string of multiple territories
        system.debug('KRB: utIds: ' + utIds);
     
        for (Territory2 t : [SELECT Name FROM Territory2 WHERE ID IN :utIds]) {    
            userTerrNames.add(t.Name);
            terrString += t.Name + ';';
        }
        terrString  = terrString.Substring(0,terrString.length()-1);
        system.debug('KRB: terrString after building territories: ' + terrString);
        
        //KRB - TODO
        // Now check for existing territories for the Account
        List <AccountShare> asList = [select AccountId,UserOrGroupId, RowCause 
                                      from AccountShare 
                                      where AccountId =  :newAcctId //and RowCause in ('TerritoryManual') - mnaidu;04/28/13 - check for any kinds of alignment
                                      ] ;
        if (asList.size() > 0) {
            // Get all the UserOrGroupIds, and store in a List
            List<Id> idlist1 = new List<Id> () ;
            Set<Id> manuallyAssignedGrpIDs = new Set<ID>();//mnaidu - 4/28/13 - capture what's manually assigned
            Set<Id> manuallyAssignedTerrIDs = new Set<ID>();//mnaidu - 4/28/13 - capture what's manually assigned
            for (AccountShare ash : asList) {
                idlist1.add(ash.UserOrGroupId) ;
                
                if(ash.RowCause=='TerritoryManual' || ash.RowCause == 'Territory2AssociationManual'){    

                    manuallyAssignedGrpIDs.add(ash.UserOrGroupId);   //mnaidu - 4/28/13 - capture what's manually assigned              
                }
            }
            // Now let's get the IDs of the Territories
            List<Id> idlist2 = new List<Id> () ;
            List<Group> groupList = [select RelatedId from group where Id in :idlist1] ;
            for (Group g : groupList) {
                idlist2.add(g.RelatedId) ;
                if(manuallyAssignedGrpIDs.contains(g.Id)){
                    manuallyAssignedTerrIDs.add(g.RelatedId); //mnaidu - 4/28/13 - capture what's manually assigned
                }
            }
            // Finally, get the names
            
            List <Territory2> terrList = [select Id, Name from Territory2 where Id in :idlist2] ;
            for (Territory2 t : terrList) {
                // If the Territory is already there, output a warning and exit
                for (String utn : userTerrNames) {
                    if (t.Name == utn) {
                        
                        System.Debug('KRB: ' + gasSettings.GAS_Message_INTERR__c);
                        //ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,GAS_INTERR));
                        //jk - throwing exception here so that UAR and TSF are not created
                        throw new TriggerException(gasSettings.GAS_Message_INTERR__c);
                        //KRB 2/7/20 - bad code /compile error with new API 47 Version (coming from version 26...)
                        //return;
                    }
                }
                if(manuallyAssignedTerrIDs.contains(t.Id)){ //mnaidu - 4/28/13 - only add to the terrString if this is Manually already assigned
                    terrString = terrString + ';' + t.Name ;                    
                }
            }
        }
        
        system.debug('KRB: - terrString: ' + terrString);
        
        List <GAS_Alignment_History_vts__c> histories = new List <GAS_Alignment_History_vts__c>();
        GAS_Alignment_History_vts__c history = new GAS_Alignment_History_vts__c();
        
        try{
            
            // Now let's see if the Account Territory Loader already exists
            List <Account_Territory_Loader_vod__c> atlList = [select Id, Territory_vod__c from Account_Territory_Loader_vod__c where Account_vod__c = :newAcctId] ;
            if (atlList.size() == 1) {
                Account_Territory_Loader_vod__c atl = atlList[0] ;
                
                //track that Account to be aligned
                //in this case we are creating one history record for every territory
                for (String ut : userTerrNames) {
                    history = new GAS_Alignment_History_vts__c();
                    history.Account__c = newAcctId;
                    history.Account_Territory_Loader__c = atl.Id;
                    history.End_Date_MRK__c = rec.alignmentEndDate;
                    history.New_Territory__c = ut;
                    history.Old_Territory__c = atl.Territory_vod__c;
                    history.Processed_MRK__c = false;
                    history.Source_MRK__c = rec.source;
                    histories.add(history);           
                }
                
                //set new ATL territory
                atl.Territory_vod__c = terrString ;
                
                System.debug('KRB: ATL Already Existed. Before updating the ATL reco: ' +  atl.Territory_vod__c);
                system.debug(Logginglevel.INFO,'jk - updating ATL:' + atl);
                update (atl) ;
 
                 System.debug('KRB: ATL Already Existed. After updating the ATL reco: ' +  atl.Territory_vod__c);
 
                GAS_Hierarchical_Setting__c   gas = GAS_Hierarchical_Setting__c.getInstance();
                boolean trackAlignmentHistory  = gas.Track_Alignment_History__c;
                
                //insert history record
                system.debug('KRB: - trackAlignmentHistory: ' + trackAlignmentHistory);
                
                
                if (trackAlignmentHistory) {
                    system.debug(Logginglevel.INFO,'KRB: - inserting history:' + history);

                     system.debug('KRB: - Inserting GAS_Alignment_History_vts__c Record : ' + trackAlignmentHistory);

                    insert history;
                }
                
            }
            else {
                
                system.debug('KRB: - ATL did not exist, Creating New...');

                Account_Territory_Loader_vod__c atl = new Account_Territory_Loader_vod__c(Account_vod__c=newAcctId,External_ID_vod__c=newAcctId,Territory_vod__c=terrString);
                system.debug('KRB: - inserting new ATL:' + atl);
                insert (atl) ;
                
                //track history
                //in this case we are creating one history record for every territory
                for (String ut : userTerrNames) {
                    history = new GAS_Alignment_History_vts__c();
                    history.Account__c = newAcctId;
                    history.Account_Territory_Loader__c = atl.Id;
                    history.End_Date_MRK__c = rec.alignmentEndDate;
                    history.New_Territory__c = ut;
                    history.Processed_MRK__c = false;
                    history.Source_MRK__c = rec.source;
                    histories.add(history);           
                }
                system.debug(Logginglevel.INFO,'jk - inserting history:' + histories);
                system.debug('KRB: - inserting history:' + histories);

                insert histories;
                
            }
            
            //ApexPages.addmessage(new ApexPages.message(ApexPages.severity.INFO,GAS_SUCCESS));
            System.debug('KRB: ' + gasSettings.GAS_Message_SUCCESS__c );
        }
        catch(DmlException ex){
            //ApexPages.addMessages(ex);
            System.debug('KRB: ' + ex );           
        }
        return;
    }
    
   
   public static void insertTSFRecord(AlignmentUARRecord rec) {
        //TODO: jk - check for existing TSF and update
        system.debug('KRB: - inserting TSF_vod__c Record');

        List<TSF_vod__c> existingTSFs = new List<TSF_vod__c>();
        String externalId = rec.accountId +'__' + rec.territoryName;
        existingTSFs = [SELECT Name, Territory_vod__c, Account_vod__c, 
                              Alignment_Start_Date_MRK__c, Alignment_End_Date_MRK__c, Call_Deck_Status_MRK__c
                       FROM TSF_vod__c
                       WHERE External_Id_vod__c = :externalId];
        
        if (!existingTSFs.IsEmpty()) {
            
            system.debug('KRB: - There is an existing TSF for this account. Updating existing...');

            //There is an existing TSF for this account. Update
            for (TSF_vod__c tsf : existingTSFs) {
                tsf.Alignment_Start_Date_MRK__c=rec.alignmentStartDate;
                tsf.Alignment_End_Date_MRK__c=rec.alignmentEndDate;
                tsf.Call_Deck_Status_MRK__c=rec.alignmentType;
                tsf.Approval_Status_MRK__c=rec.approvalStatus;
                tsf.Sync_MRK__c=true;
            }
            try {
                system.debug(Logginglevel.INFO,'jk - updating TSF:' + existingTSFs);
                system.debug('KRB: - updating TSF:' + existingTSFs);

                update existingTSFs;
            } catch (Exception ex) {
                system.debug(Logginglevel.INFO,'jk - updating TSF ERROR:' + ex);
                //ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'TSF Record Update Failed.'));
                system.debug('KRB: TSF Record Update Failed:' + ex);
                throw ex;
            }
        } else {
            system.debug('KRB: - no existing TSF. Create a new one...');

            //no existing TSF. Create a new one
            // create new TSF record
            TSF_vod__c tsf = new TSF_vod__c(
                Name=rec.territoryName,
                Territory_vod__c=rec.territoryName,
                Account_vod__c=rec.accountId,
                Alignment_Start_Date_MRK__c=rec.alignmentStartDate,
                Alignment_End_Date_MRK__c=rec.alignmentEndDate,
                Call_Deck_Status_MRK__c=rec.alignmentType,
                //TODO: if temp of perm set approval status = approved
                Approval_Status_MRK__c=rec.approvalStatus,
                Sync_MRK__c=true 
            );
            try{
                system.debug(Logginglevel.INFO,'jk - inserting TSF:' + tsf);
                system.debug('KRB: - inserting TSF:' + tsf);

                insert tsf;
            }catch(Exception ex){
               //ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'TSF Record Insert Failed.'));
               system.debug('KRB: TSF Record Insert Failed.');
               throw ex;
            }
        }
    }   
    
public Static void insertAlignmentUARRecord(AlignmentUARRecord rec) {
    
       system.debug('KRB: - inserting Update_Account_Request_MRK__c Record');

       try{
            Update_Account_Request_MRK__c uar = new Update_Account_Request_MRK__c();
            uar.Merck_Employee_ID_MRK__c = rec.employeeMerckId;
            uar.Account_MRK__c=rec.accountId;            
            uar.Alignment_End_Date_MRK__c=rec.alignmentEndDate;
            uar.Requestor_MRK__c=rec.userId;
            uar.Alignment_Start_Date_MRK__c=rec.alignmentStartDate;
            uar.Alignment_Request_Type_MRK__c=rec.alignmentType;
            uar.Alignment_Territory_Name_MRK__c=rec.territoryName;
            uar.Change_Type_MRK__c=rec.changeType;
            uar.Approval_Status_MRK__c = rec.approvalStatus;
            uar.recordTypeId = [SELECT Id FROM RecordType WHERE DeveloperName = 'MRK_UAR_AR' AND SobjectType = 'Update_account_request_MRK__c'].id;
            system.debug('KRB: - inserting UAR:' + uar);
            insert uar;
        }catch(Exception ex){
           System.debug('KRB: -Exception thrown in insertAlignmentUARRecord:' + ex.getMessage());
           throw ex;
        }
    }
     

    //KRB 25R2.0 - Alignment End Dates for Temp and Perm should now be 30 from date of Alignment
    public Static Date getDate30DaysFromToday(){
       
       //Add 30 Days to today's Date
       return Date.today().addDays(30);
          
    }
   
    public Static Date lastDayOfXMonthsOut(Integer monthsOut){
        
        DateTime now = System.now();
        Integer month = now.month(),
                daysToAdd = 1,
                nextMonth = now.addMonths(monthsOut + 1).month();
        while (month != nextMonth) {
            month = now.addDays(daysToAdd++).month();
        }
 
        // back up to last day
        daysToAdd -= 1;
        
        return now.addDays((daysToAdd < 0) ? 0 : daysToAdd ).date() -1;
 
    }
    
    
     public class AlignmentUARRecord {
        public String territoryName {get;set;}
        public String changeType {get;set;}
        public String source {get;set;}
        public Id userId {get;set;}
        public Id accountId {get;set;}
        public Date requestDate {get;set;}
        public String alignmentType  {get;set;}
        public Date alignmentStartDate {get;set;} // will be set to current day
        public Date alignmentEndDate {get;set;} // set to the last day of the month for six months from current day
        public String approvalStatus {get;set;}
        public String employeeMerckId {get;set;}
    }

    public class TriggerException extends Exception {}
    
}