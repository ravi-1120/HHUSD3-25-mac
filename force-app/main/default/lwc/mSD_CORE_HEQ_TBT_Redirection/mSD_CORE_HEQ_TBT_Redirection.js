import { LightningElement, track, wire, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getSessionId from '@salesforce/apex/MSD_CORE_HEQ_TBT_RedirectionHandler.getSessionId';
import getResourceData from '@salesforce/apex/MSD_CORE_HEQ_PreviewController.getContentVersionsByJobCode';



//customlabels
import home from '@salesforce/label/c.MSD_CORE_HEQ_Home';
import tbtURL from '@salesforce/label/c.MSD_CORE_HEQ_TBT_App_URL'


export default class SessionIframeComponent extends NavigationMixin(LightningElement) {  
    @track error;
    iframeUrl = tbtURL + '/personalized-resource/';
    @track user_role;
    @track template_id = '';
    @track job_code;
    @track session_id = '';
    @track finalIframeUrl;
    @track resourceName;
    contentVersions=[];
    // topicId;
    // recordId;

    @api recordId; 
    resourceData;
    errorMessage;
    

    labels={
        home,
        tbtURL
    }

    

    getUrlParamValue(url, key) {
        return new URL(url).searchParams.get(key);
    }

    connectedCallback() {
        this.getSession();
        this.template_id = this.getUrlParamValue(window.location.href, 'template_id');
        this.job_code = this.getUrlParamValue(window.location.href, 'job_code');
        this.user_role = this.getUrlParamValue(window.location.href, 'user_role');
        console.log('FINAL URL::--->>>' + this.iframeUrl);
        this.fetchResourceData();



        
    }

    async getSession(){
        try{
            let session_id = await getSessionId();
            this.session_id = session_id;
            this.finalIframeUrl = this.iframeUrl + '?authtoken=' + this.session_id +'&idp=SF'+'&role='+this.user_role+'&templateid=' + this.template_id + '&jobcode='+ this.job_code;
            console.log('session_id--->>'+this.finalIframeUrl);

        }
        catch(e){
            console.log('e--->>'+JSON.stringify(e));
        }
        
    }

     redirectToHome() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/home'
            }
        });
    }

    fetchResourceData() {
        getResourceData({ jobCode: this.job_code })
            .then((data) => {
                this.contentVersions = data.map(cv => ({
                    id: cv.Id,
                    title: cv.Title.replace(/\.[^/.]+$/, ''),
                    fileType: cv.FileType
                }));

                console.log('this.contentVersions---------->'+JSON.stringify(this.contentVersions));

                if (this.contentVersions.length > 0) {
                    this.title = this.contentVersions[0].title;
                }
                this.error = undefined;
            })
            .catch(error => {
                this.errorMessage = error.body ? error.body.message : 'An unknown error occurred';
                this.resourceData = null;
            });
    }

    // @a(getSessionId)
    // wiredSessionId({error, data }){
    //     if(data){
    //         console.log('data==>>'+data);
    //         session_id = data;
    //     }
    //     else if(error){
    //         console.log('error==>>'+error.message);
    //         session_id = null;
    //     }
    // }

    // Fetch url using Apex method
    //@wire(getRedirectURL)
    // wiredRedirectURL({ error, data }) {
    //     if (data) {
    //         console.log('data==>>'+data);            
    //         //Here we append the session ID as a query parameter to the iframe URL
    //         this.iframeUrl = data;
    //         console.log('IFrame URL: ' + this.iframeUrl );
    //     } else if (error) {
    //         console.log('error==>>'+error.message);
    //         this.error = error;
    //     }
    // }
}