public class MSD_CORE_MailboxNameFinderEmail2Case {
    /**
    @InvocableMethod(label='Get Mailbox Name' description='Returns the mailbox name for a given email address')
    public static List<String> getMailboxName(List<String> emailAddresses) {
        List<String> mailboxNames = new List<String>();
        
        for(String email : emailAddresses) {
            // Query to find the corresponding mailbox
            List<Email_Service_Mailbox__mdt> mailboxes = [SELECT Mailbox_Name__c 
                                                          FROM Email_Service_Mailbox__mdt 
                                                          WHERE Email_Address__c = :email];
            
            // Check if any records were found
            if (!mailboxes.isEmpty()) {
                mailboxNames.add(mailboxes[0].Mailbox_Name__c); // Add found mailbox name
            } else {
                mailboxNames.add(''); // Add empty string if no record found
            }
        }
        
        return mailboxNames;
    }
    **/
}