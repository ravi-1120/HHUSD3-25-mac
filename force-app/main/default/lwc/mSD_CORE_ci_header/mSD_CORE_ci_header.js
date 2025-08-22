import { LightningElement } from 'lwc';
import AMO_FONTS from '@salesforce/resourceUrl/AMO_Fonts'
import Merck_logo from '@salesforce/label/c.Merck_Logo';
import headerstatement from '@salesforce/label/c.MSD_CORE_ci_headerstat';
import { NavigationMixin } from 'lightning/navigation';
export default class MSD_CORE_ci_header extends NavigationMixin(LightningElement) {
    imageUrl = Merck_logo;
    fontsBaseUrl = AMO_FONTS;
    headerstatement = headerstatement;
    navigateToHome() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/Home'
            }
        });
    }
}