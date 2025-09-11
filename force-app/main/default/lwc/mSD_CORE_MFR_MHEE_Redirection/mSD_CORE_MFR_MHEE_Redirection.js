import { LightningElement, track, api, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

/*STATIC RESOURCES */
import MSD_CORE_MFR_MHEE_IMAGE from '@salesforce/resourceUrl/MSD_CORE_MFR_MHEE_IMAGE';
import MSD_CORE_MFR_MHEE_IMAGE_MOBILE from '@salesforce/resourceUrl/MSD_CORE_MFR_MHEE_IMAGE_MOBILE';
import MSD_CORE_MFR_MHEE_DASHBOARD_ICON from '@salesforce/resourceUrl/MSD_CORE_MFR_MHEE_DASHBOARD_ICON';
import MSD_CORE_MFR_MHEE_UP_ARROW from '@salesforce/resourceUrl/MSD_CORE_MFR_MHEE_UP_ARROW';
import MSD_CORE_MFR_MHEE_DOWN_ARROW from '@salesforce/resourceUrl/MSD_CORE_MFR_MHEE_DOWN_ARROW';
import MSD_CORE_MFR_MHEE_RIGHT_ARROW from '@salesforce/resourceUrl/MSD_CORE_MFR_MHEE_RIGHT_ARROW';
import HeaderArrow from '@salesforce/resourceUrl/HeaderArrow';
import crossmark from '@salesforce/resourceUrl/cross';

/*CUSTOM LABELS */
import jobcode from '@salesforce/label/c.nonbrandjobcode';
import MSD_CORE_Show_More from '@salesforce/label/c.MSD_CORE_Show_More';
import MSD_CORE_Insights from '@salesforce/label/c.MSD_CORE_Insights';
import MSD_CORE_Load_Description from '@salesforce/label/c.MSD_CORE_Load_Description';
import MSD_CORE_Load_Description_More from '@salesforce/label/c.MSD_CORE_Load_Description_More';
import MheeHeading from '@salesforce/label/c.MheeHeading';
import MSD_CORE_Load_Banner from '@salesforce/label/c.MSD_CORE_Load_Banner';
import MSD_CORE_Show_Less from '@salesforce/label/c.MSD_CORE_Show_Less';
import MSD_CORE_Load_Search from '@salesforce/label/c.MSD_CORE_Load_Search';
import MSD_CORE_You_Leaving from '@salesforce/label/c.MSD_CORE_You_Leaving';
import MSD_CORE_Continue_To from '@salesforce/label/c.MSD_CORE_Continue_To';
import MSD_CORE_Return_To from '@salesforce/label/c.MSD_CORE_Return_To';

import getBannerPreference from '@salesforce/apex/MSD_CORE_RegistrationController.getBannerPreference';
import saveBannerPreference from '@salesforce/apex/MSD_CORE_RegistrationController.saveBannerPreference';
import getMHEEURL from '@salesforce/apex/MSD_CORE_MFRSitePageConfiguration.getMHEEURL';

export default class MSD_CORE_MFR_MHEE_Redirection extends NavigationMixin(LightningElement) {

  @api recordId; // MSD_CORE_Eligibility__c Id

  @track isExpanded = true;
  @track isCollapsed = false;
  @track showResponse = false;
  @track showLoader = false;
  @track containercls = 'container';
  @track collapsed = false; // Default expanded
  @track isCollapsedByDefault = true;
  @track checkboxChecked = false;

  bannerImage = MSD_CORE_MFR_MHEE_IMAGE;
  MSD_CORE_MFR_MHEE_IMAGE = MSD_CORE_MFR_MHEE_IMAGE;
  MSD_CORE_MFR_MHEE_IMAGE_MOBILE = MSD_CORE_MFR_MHEE_IMAGE_MOBILE;
  MSD_CORE_MFR_MHEE_DASHBOARD_ICON = MSD_CORE_MFR_MHEE_DASHBOARD_ICON;
  MSD_CORE_MFR_MHEE_UP_ARROW = MSD_CORE_MFR_MHEE_UP_ARROW;
  MSD_CORE_MFR_MHEE_DOWN_ARROW = MSD_CORE_MFR_MHEE_DOWN_ARROW;
  MSD_CORE_MFR_MHEE_RIGHT_ARROW = MSD_CORE_MFR_MHEE_RIGHT_ARROW;
  HeaderArrow = HeaderArrow;
  cross = crossmark;
  MSD_CORE_Show_More = MSD_CORE_Show_More
  MSD_CORE_Insights = MSD_CORE_Insights;
  MSD_CORE_Load_Description = MSD_CORE_Load_Description;
  MSD_CORE_Load_Description_More = MSD_CORE_Load_Description_More;
  MheeHeading	= MheeHeading;
  MSD_CORE_Load_Banner = MSD_CORE_Load_Banner;
  MSD_CORE_Show_Less = MSD_CORE_Show_Less;
  MSD_CORE_Load_Search  = MSD_CORE_Load_Search;
  MSD_CORE_You_Leaving = MSD_CORE_You_Leaving;
  MSD_CORE_Continue_To = MSD_CORE_Continue_To
  MSD_CORE_Return_To = MSD_CORE_Return_To;

  domain;
  label = { jobcode };

  connectedCallback() {
    this.loadPreference();
    this.setImageSource();
    window.addEventListener('resize', this.setImageSource.bind(this));
  }

  disconnectedCallback() {
    window.removeEventListener('resize', this.setImageSource.bind(this));
  }

  loadPreference() {
    getBannerPreference()
      .then(result => {
        // result is the MSD_CORE_Load_the_Banner__c value
        this.isCollapsedByDefault = result ? true : false;
        this.collapsed = this.isCollapsedByDefault; // control banner display
      })
      .catch(error => {
        console.error('Error loading preference:', error);
        this.isCollapsedByDefault = false;
        this.collapsed = false;
      });
  }


  @wire(getMHEEURL, {})
  wiredgetdomain(value) {
    const { data, error } = value;
    if (data) {
      console.log(data);
      this.domain = data;

    }
    else if (error) {
      console.log(error);

    }
  }

  handleMHEERedirectionBtnClick() {
    this.showResponse = true;
  }

  collapseAll() {
    this.isExpanded = false;
    this.isCollapsed = true;
  }

  expandAll() {
    this.isExpanded = true;
    this.isCollapsed = false;
  }

  handleCheckbox(event) {
    this.isCollapsedByDefault = event.target.checked;
    this.collapsed = this.isCollapsedByDefault; // instantly reflect change

    saveBannerPreference({ collapsed: this.isCollapsedByDefault })
      .then(() => {
        console.log('Preference saved:', this.isCollapsedByDefault);
      })
      .catch(error => {
        console.error('Error saving preference:', error);
      });
  }

  setImageSource = () => {
    if (window.innerWidth <= 768) {
      this.imageSrc = MSD_CORE_MFR_MHEE_IMAGE_MOBILE;
    } else {
      this.imageSrc = MSD_CORE_MFR_MHEE_IMAGE;
    }
  }

  toggleBanner() {
    this.collapsed = !this.collapsed;
  }

  closeResponse(event) {
    var lablelname = event.currentTarget.dataset.label;
    if (lablelname == 'back to screen_X') {
      this.showResponse = false;
    } else {
      this.showResponse = false;
    }
  }

  handleHealthEconomicEvidence() {
    console.log('baseurl --- ' + this.domain);
    window.open(this.domain);
  }

}