/*
 * KRB 9/2024 24R3.1 - Used to process Chat Transcripts
 * 					 - Updated to use Salesforce Attachments instead of Salesforce Files. 
 */

public with sharing class MSD_CORE_GeneratePDFTranscriptQueueable  implements Queueable, Database.AllowsCallouts {

    private List<Event> eventList;
    private List<String> caseIds;
    private Map<String, Case> casesMap;

    public MSD_CORE_GeneratePDFTranscriptQueueable(List<Event> events) {
        this.eventList = events;
    }

    public void execute(QueueableContext param1) {

       for (Event e : eventList) {
          //Visualforce Page used to translate the Chat to a PDF. 
          PageReference pageRef = Page.MSD_CORE_GeneratePDFChatTranscript;
          pageRef.getParameters().put('id', e.Id);
          pageRef.setRedirect(false);
                
          //Generate and Insert the Chat Attachment
          Attachment a = new Attachment();
          a.ParentId = e.WhatId;
          a.Name = e.WhatId + '-' + 'Chat_Transcript.pdf';
          a.Body = pageRef.getContentAsPDF();
          insert a;
                
       }
    }
}