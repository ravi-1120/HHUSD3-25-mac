/*
 * KRB 9/20/2024 24R3.1 - This Class will replicate Keytrudra Chat Transcript Attachments from the Interaction to the Child Cases. 
 * 				          Chat Transcripts are now stored as Attachments (as opposed to Salesforce Files). 
 * 						  This class is scheduled to run every 5 minutes via the MSD_CORE_SchProcessChildCaseChats Class
 * 						  Please see the MSD_CORE_SchProcessChildCaseChats class for scheduling scripts. 
 * 
 * To Test this Class in isolation, outside of the scheduled process, 
 * run the following in the Debug -> Open Execute Anonymous Window in the Developer Console:
 * 
 * 
   MSD_CORE_ProcessChildCaseChats chatAttachentProcessor = new MSD_CORE_ProcessChildCaseChats();
        chatAttachentProcessor.processChildCaseChats();
 * 
*/
public class MSD_CORE_ProcessChildCaseChats {
    Public void processChildCaseChats(){
        
       System.debug('KRB-CHAT:Starting MSD_CORE_ProcessChildCaseChats.processChildCaseChats() ... '); 
       List<Attachment> attachmentsToLoad = new List<Attachment>();
       List<Attachment> att = new List<Attachment>();
       List<Attachment> parentCaseChatAttachmentList = new List<Attachment>();
        
       List<Case> childCasesToProcessList = new List<Case>();
       List<Id> casesToProcessIdList = new List<Id>();
       List<Case> casesForAttachmentProcessedFieldUpdateList = new List<Case>();
       
       //Lets get the Id of the Active DTC Keytrudra Source...
       List<MSD_CORE_Source__c> DTCKeytrudaSourceIdList = new List<MSD_CORE_Source__c>();
       Id DTCKeytrudaSourceId;
    
       DTCKeytrudaSourceIdList = new List<MSD_CORE_Source__c>([SELECT Id FROM MSD_CORE_Source__c WHERE Name = 'DTC KEYTRUDA' and MSD_CORE_Active__c = true]);
       if(!DTCKeytrudaSourceIdList.isEmpty()){
          DTCKeytrudaSourceId = DTCKeytrudaSourceIdList[0].Id; 
          System.debug('KRB-CHAT:DTCKeytrudaSourceId: ' + DTCKeytrudaSourceId );
       }
    
       //Lets get the Id of the Active Keytruda Campaign...
       List<Campaign> KeytrudaCampaignIdList = new List<Campaign>();
       Id KeytrudaCampaignId;
    
       KeytrudaCampaignIdList = new List<Campaign>([SELECT Id FROM Campaign WHERE Name = 'Keytruda Campaign' AND IsActive = true]);

       if(!KeytrudaCampaignIdList.isEmpty()){
          KeytrudaCampaignId = KeytrudaCampaignIdList[0].Id;
          System.debug('KRB-CHAT:KeytrudaCampaignId: ' + KeytrudaCampaignId );

       }

       childCasesToProcessList = new List<Case>(
           								        [SELECT Id, MSD_CORE_ChatAttProcd__c, ParentId
                                                 FROM   Case
                                                 WHERE  ParentId != null   //only if it is a Child Case
                                                 AND    Origin = 'Chat'    //only if it is a Chat Origin Child Case
                                                 AND    MSD_CORE_Source__c =: DTCKeytrudaSourceId //Only DTC Keytruda Source Cases
                                                 AND    MSD_CORE_Campaign__c =: KeytrudaCampaignId //Only Keytruda Campaign Related Cases
                                                 AND    MSD_CORE_ChatAttProcd__c = FALSE  //We haven't processed yet...
                                                ]
                                               ); 
       
       //-- ---------------------------------------------------------------------------------
       //If the Parent has an Attachment WHERE Attachment.name like '%Chat_Transcript%' 
       //Then Good....use it to create the new Attachment for the Child
       //-- ---------------------------------------------------------------------------------
       System.debug('KRB-CHAT:childCasesToProcessList count: ' + childCasesToProcessList.size() );

       //Get the Parent Case Id of all the Child Cases
       if(!childCasesToProcessList.isEmpty()){   

          Set<Id>   parentCaseIdSet = new Set<Id>();
          List<Id> parentCaseIdList = new List<Id>();

          System.debug('KRB-CHAT: Getting Parent Ids from the Child Cases returned... ');

          //Dedupe
          for(Case childCase: childCasesToProcessList){
             System.debug('KRB-CHAT: Adding the following Parent Id to the Set: ' + childCase.ParentId);
             parentCaseIdSet.add(childCase.ParentId);
          }
       
          //Get ready for SOQL
          for(Id parentCaseId : parentCaseIdSet){
             System.debug('KRB-CHAT: Adding the following Parent Id to the List: ' + parentCaseId);
             parentCaseIdList.add(parentCaseId);  
          }
        
          parentCaseChatAttachmentList = new List<Attachment>([SELECT ParentId, Name, Body
                                                               FROM   Attachment 
                                                               WHERE  Name like '%Chat_Transcript%' 
                                                               AND    ParentId in :parentCaseIdList ]);       

         System.debug('KRB-CHAT: parentCaseChatAttachmentList count: ' + parentCaseChatAttachmentList.size());           
           
          //Loop through all the Child Cases to Process: 
          //   If we have a match on Parent Attachment Parent Id 
          //   and Child Case Parent Id, create a record for the Attachment Object for the Child Case. 
       
          if(!parentCaseChatAttachmentList.isEmpty()){
            
             for(Case childCase: childCasesToProcessList){
                boolean matchFound = false;
                Attachment attRec = new Attachment();
          
                for(Attachment parentAttchmnt : parentCaseChatAttachmentList){
                   if(parentAttchmnt.ParentId == childCase.ParentId){ //we have a match, create a new Attachment
                      matchFound = true;
                      attRec = parentAttchmnt;
                      System.debug('KRB-CHAT: Match Found, Breaking out of Loop...');
                      break;
                   }
                }
           
                if (matchFound){  //we have a match, create a new Attachment for the Child Case
                   System.debug('KRB-CHAT: Creating New Attachment Record for the Child Case: ' + childCase.Id);

                   Attachment newChildAttachment = new Attachment();
                   newChildAttachment.ParentId = childCase.Id;
                   newChildAttachment.Name = childCase.ParentId + '-' +'Chat_Transcript.pdf';
                   System.debug('KRB-CHAT: Attachment name: ' +  newChildAttachment.Name);
                   newChildAttachment.Body = attRec.Body;
                   attachmentsToLoad.add(newChildAttachment);
                    
                   childCase.MSD_CORE_ChatAttProcd__c = TRUE; 
                   casesForAttachmentProcessedFieldUpdateList.add(childCase);
                    
                } 
             }
          }

          //Load in the Child Attachment Records and 
          //update the associated Child Cases Chat Att Proc Field to True
          //so that it is not picked up in the next run of this logic. 
          
          if(!attachmentsToLoad.isEmpty()){
             System.debug('KRB-CHAT: Inserting the Child Attachments...');
             insert attachmentsToLoad;  
             System.debug('KRB-CHAT: Updating the childCase.MSD_CORE_ChatAttProcd__c to TRUE...');
             update casesForAttachmentProcessedFieldUpdateList;
          }
        
       } 
        
    }
}