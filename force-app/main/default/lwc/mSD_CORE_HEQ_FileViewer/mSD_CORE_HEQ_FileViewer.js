import { LightningElement, track } from 'lwc';
import userId from '@salesforce/user/Id';
import communityPath from '@salesforce/community/basePath';

//Apex Classes
import getUser from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getuser';

//Static Resources
import aeFaq from '@salesforce/resourceUrl/MSD_CORE_HEQ_FAQ_AE';
import custFaq from '@salesforce/resourceUrl/MSD_CORE_HEQ_FAQ_Cust';
import aeQuickguide from '@salesforce/resourceUrl/MSD_CORE_HEQ_Quickguide_AE';
import custQuickguide from '@salesforce/resourceUrl/MSD_CORE_HEQ_Quickguide_Cust';

//Custom Labels
import customerProfileName from '@salesforce/label/c.MSD_CORE_HEQ_CustomerProfile';
import FAQ from '@salesforce/label/c.MSD_CORE_HEQ_FAQs_Title';
import UserGuide from '@salesforce/label/c.MSD_CORE_HEQ_User_guide_Title';
// import helplink2 from '@salesforce/label/c.MSD_CORE_HEQ_HelpLink2';
// import helplink1 from '@salesforce/label/c.MSD_CORE_HEQ_HelpLink1';
// import helpCust from '@salesforce/label/c.MSD_CORE_HEQ_HelpLink1_Cus';
// import quickGuidesCust from '@salesforce/label/c.MSD_CORE_HEQ_HelpLink2_Cus';

export default class MSD_CORE_HEQ_FileViewer extends LightningElement {

    @track profileName;
    @track pageName;
    @track iframeURL;

    connectedCallback() {
         this.pageName = this.getUrlParamValue(window.location.href, 'page');
         let siteResource = communityPath + '/sfsites/c/resource/';
         console.log('siteResource>>>', siteResource + custFaq);
         getUser({ userId: userId })
            .then(result => {
                if(result && result.Profile.Name){
                    this.profileName = result.Profile.Name;
                    console.log('Profile Name>>>', this.profileName);
                    if(this.pageName == 'faq'){
                        document.title = FAQ;
                        this.iframeURL = (this.profileName == customerProfileName) 
                            ? (custFaq.includes('?') ? custFaq : custFaq + '?') + '#toolbar=0'
                            : (aeFaq.includes('?') ? aeFaq : aeFaq + '?') + '#toolbar=0';
                    }else if(this.pageName == 'quickguides'){
                        document.title = UserGuide;
                         this.iframeURL = (this.profileName == customerProfileName) 
                            ? (custQuickguide.includes('?') ? custQuickguide : custQuickguide + '?') + '#toolbar=0'
                            : (aeQuickguide.includes('?') ? aeQuickguide : aeQuickguide + '?') + '#toolbar=0';
                    }
                }
            })
            .catch(error => {
                console.log("getUser header" + JSON.stringify(error));
            })
    }

    getUrlParamValue(url, key) {
        return new URL(url).searchParams.get(key);
    }
    
}