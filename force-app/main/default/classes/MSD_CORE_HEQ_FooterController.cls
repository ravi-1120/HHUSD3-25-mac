/**
* Component Name:      MSD_CORE_HEQ_FooterController
* Created By:          Shravan (Focal CXM)
* Created Date:        7th Sep 2024
* @description:        This class fetches the footer configuration data and returns back to HealthEQ portal
* Test Class:          MSD_CORE_HEQ_FooterControllerTest
*/ 

public with sharing class MSD_CORE_HEQ_FooterController {

    @AuraEnabled(cacheable=true)
    public static FooterDataWrapper getFooterConfig() {
        try {
            List<MSD_CORE_HEQ_Footer_Config__mdt> footerConfigs = [
                SELECT DeveloperName, Label, MSD_CORE_Display_On_UI__c, MSD_CORE_Footer_Type__c, MSD_CORE_IsActive__c, MSD_CORE_URL__c, MSD_CORE_Order__c, MSD_CORE_Custom_Label__c, MSD_CORE_InterstitialPopup__c
                FROM MSD_CORE_HEQ_Footer_Config__mdt
                WHERE MSD_CORE_IsActive__c = true AND MSD_CORE_Display_On_UI__c = true ORDER BY MSD_CORE_Order__c ASC
            ];

            List<FooterLinkWrapper> footerLinks = new List<FooterLinkWrapper>();
            List<FooterLinkWrapper> additionalMerckSites = new List<FooterLinkWrapper>();

            for (MSD_CORE_HEQ_Footer_Config__mdt footer : footerConfigs) {
                String customLabel = System.Label.get('', footer.MSD_CORE_Custom_Label__c, '');
                FooterLinkWrapper wrapper = new FooterLinkWrapper(footer.DeveloperName, customLabel, footer.MSD_CORE_URL__c, footer.MSD_CORE_Footer_Type__c, footer.MSD_CORE_InterstitialPopup__c);
                if (footer.MSD_CORE_Footer_Type__c == 'Footer Links') {
                    footerLinks.add(wrapper);
                } else if (footer.MSD_CORE_Footer_Type__c == 'Additional Merck sites') {
                    additionalMerckSites.add(wrapper);
                }
            }
            return new FooterDataWrapper(footerLinks, additionalMerckSites);

        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving footer config: ' + e.getMessage());
        }
    }
    
    public class FooterLinkWrapper {
        @AuraEnabled public String developerName;
        @AuraEnabled public String label;
        @AuraEnabled public String url;
        @AuraEnabled public String footerType;
        @AuraEnabled public Boolean interstitialPopup;

        public FooterLinkWrapper(String developerName, String label, String url, String footerType, Boolean interstitialPopup) {
            this.developerName = developerName;
            this.label = label;
            this.url = url;
            this.footerType = footerType;
            this.interstitialPopup = interstitialPopup;
        }
    }

    public class FooterDataWrapper {
        @AuraEnabled public List<FooterLinkWrapper> footerLinks;
        @AuraEnabled public List<FooterLinkWrapper> additionalMerckSites;

        public FooterDataWrapper(List<FooterLinkWrapper> footerLinks, List<FooterLinkWrapper> additionalMerckSites) {
            this.footerLinks = footerLinks;
            this.additionalMerckSites = additionalMerckSites;
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<HelpLinkWrapper> getHelpLinks() {
        try {
            Id userId = UserInfo.getUserId();
            
            /* Call the helper method to get the list of matching group names */
            List<String> matchingGroupNames = MSD_CORE_HEQ_Utility.getMatchingGroupNames(userId);
            
            /* Return an empty list if there are no matching groups */
            if (matchingGroupNames.isEmpty()) {
                return new List<HelpLinkWrapper>();
            }

            /* Query help link configurations based on active and display conditions, filtered by user group */
            List<MSD_CORE_HEQ_HelpLinks_Config__mdt> helpLinksConfig = [
                SELECT DeveloperName, Label, MSD_CORE_Display_On_UI__c, MSD_CORE_IsActive__c, 
                    MSD_CORE_URL__c, MSD_CORE_Order__c, MSD_CORE_Custom_Label__c, 
                    MSD_CORE_InterstitialPopup__c, MSD_CORE_User_Group__c
                FROM MSD_CORE_HEQ_HelpLinks_Config__mdt
                WHERE MSD_CORE_IsActive__c = true
                AND MSD_CORE_Display_On_UI__c = true
                AND MSD_CORE_User_Group__c IN :matchingGroupNames
                ORDER BY MSD_CORE_Order__c ASC
            ];

            /* Create a list to store the help links to be returned */
            List<HelpLinkWrapper> helpLinks = new List<HelpLinkWrapper>();

            /* Populate the help link wrapper list with custom label and URL */
            for (MSD_CORE_HEQ_HelpLinks_Config__mdt linkConfig : helpLinksConfig) {
                String customLabel = System.Label.get('', linkConfig.MSD_CORE_Custom_Label__c, '');
                helpLinks.add(new HelpLinkWrapper(customLabel, linkConfig.MSD_CORE_URL__c, linkConfig.MSD_CORE_InterstitialPopup__c));
            }

            return helpLinks;

        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving help links: ' + e.getMessage());
        }
    }


    public class HelpLinkWrapper {
        @AuraEnabled public String name;
        @AuraEnabled public String url;
        @AuraEnabled public Boolean interstitialPopup;

        public HelpLinkWrapper(String name, String url, Boolean interstitialPopup) {
            this.name = name;
            this.url = url;
            this.interstitialPopup = interstitialPopup;
        }
    }


@AuraEnabled
public static String getCopyrightLabel(){
    Integer testYear = System.today().year(); 
    List<String> params = new List<String>{String.valueOf(testYear)};
    String result = String.format(System.label.MSD_CORE_HEQ_Copyright_Text1, params);
    return result;
}

}