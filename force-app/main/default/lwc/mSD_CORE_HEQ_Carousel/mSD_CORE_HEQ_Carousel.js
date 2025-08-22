import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { loadStyle } from 'lightning/platformResourceLoader';
import FORM_FACTOR from '@salesforce/client/formFactor';
import communityPath from '@salesforce/community/basePath';

//Apex Classes
import getBannerConfig from '@salesforce/apex/MSD_CORE_HEQ_BannerController.getBannerConfig';

// Static Resource
import BANNER_STYLES from '@salesforce/resourceUrl/MSD_CORE_HEQ_Carousel';

export default class MSD_CORE_HEQ_Carousel extends NavigationMixin(LightningElement) {

    @track banners = [];

    connectedCallback() {
        this.loadStyles();
        this.loadBannerConfig();
    }

    loadStyles() {
        loadStyle(this, BANNER_STYLES)
            .then(() => {
                console.log('Styles loaded successfully for Carousel Component.');
            })
            .catch(error => {
                console.error('Error loading styles for Carousel Component:', error);
            });
    }

    loadBannerConfig() {
        getBannerConfig()
            .then(result => {
                console.log('Banner Config Result>>>', JSON.stringify(result));

                this.banners = result.map(item => {
                    return {
                        label: item.MasterLabel || 'Default Label',
                        imageName: FORM_FACTOR === "Large" ? `${item.ImageName}` : `${item.TabVersionImageName}`,
                        url: (item.RedirectURL && typeof item.RedirectURL === 'string' && item.RedirectURL.trim() !== "")
                            ? (item.RedirectURL.startsWith('http://') || item.RedirectURL.startsWith('https://'))
                                ? item.RedirectURL
                                : `${item.RedirectURL}`
                            : null
                    };
                });

                console.log('Banner Config banners>>>', JSON.stringify(this.banners));
            })
            .catch(error => {
                console.error('Banner Config Error>>>', error.message);
            });
    }

     handleBanner(event){

        if(event.key === 'Enter'){
            this.handleBannerClick(event);
        }

    }

    handleBannerClick(event) {
        const url = event.currentTarget.dataset.url;

        if (url != undefined && url != null) {
            if ((url.startsWith('http://') || url.startsWith('https://'))) {
                window.open(url, '_blank');
            } else {
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: url
                    }
                });
            }
        }
    }
}