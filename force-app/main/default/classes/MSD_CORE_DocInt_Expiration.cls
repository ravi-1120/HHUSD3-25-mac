/** 
 * Batch Apex Name : MSD_CORE_DocInt_Expiration
 * This Batch Apex Class sets the Expiration Date of the Documented Interest if it is used in the Medical Inquiry.  
 * @version        1.0
 * @author         Ankur Mehrotra 
 */

global class MSD_CORE_DocInt_Expiration implements Database.Batchable<sObject> {

    global Database.QueryLocator start(Database.BatchableContext BC) {
       String query = 'SELECT Id,Documented_Interest_vod__c,createddate FROM Medical_Inquiry_vod__c where createddate = today and Documented_Interest_vod__c != null';       
        return Database.getQueryLocator(query);
    }
   
    global void execute(Database.BatchableContext BC, List<Medical_Inquiry_vod__c> scope) {
        
         System.debug('Testing scope'  +  scope);
         //List to hold Documented Interest records
         List<Documented_Interest_vod__c> intereststoUpdate = new List<Documented_Interest_vod__c>();
                               
         for(Medical_Inquiry_vod__c Inquiry : scope)
         {    
              Documented_Interest_vod__c interest = new Documented_Interest_vod__c();
              interest.Id = Inquiry.Documented_Interest_vod__c;
              interest.Expiration_Date_vod__c = Date.ValueOf(Inquiry.createddate);
              intereststoUpdate.add(interest);
           }

         
         System.debug('Testing intereststoUpdate'  +  intereststoUpdate);
         
         
          if(!intereststoUpdate.isEmpty()){
          update intereststoUpdate;
          }
         
         
    }   
    
        
    global void finish(Database.BatchableContext BC) {
    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
 
//mail.setToAddresses(new String[] {email});
String[] toAddresses = new String[] {'ankur.mehrotra2@merck.com'};
mail.setToAddresses(toAddresses);
mail.setReplyTo('ankur.mehrotra2@merck.com');
mail.setSenderDisplayName('Documented Interest Expiration Date Update');
mail.setSubject('Batch Process Completed');
mail.setPlainTextBody('Batch Processing to update Documented Interest Expiration Date has been completed');
 
Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
}