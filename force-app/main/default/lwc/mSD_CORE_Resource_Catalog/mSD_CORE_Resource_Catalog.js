import { LightningElement, wire, track } from 'lwc';
import { NavigationMixin, CurrentPageReference } from 'lightning/navigation';
import { loadStyle } from 'lightning/platformResourceLoader';
import USER_ID from '@salesforce/user/Id';

import banner from '@salesforce/resourceUrl/PurpleBanner';
import MHEE_blue_cross_icon from '@salesforce/resourceUrl/MHEE_blue_cross_icon';
import MHEEImages from '@salesforce/resourceUrl/MHEEImages';

import DASHBOARD_LABEL from '@salesforce/label/c.MSD_CORE_MHEE_Dashboard_Label';
import ALL_RESOURCES_LABEL from '@salesforce/label/c.MSD_CORE_MHEE_All_Resources_Label';
import RESOURCE_CATALOG_LABEL from '@salesforce/label/c.MSD_CORE_MHEE_Resource_Catalog';
import RESOURCE_CATALOG_HEADER_LABEL from '@salesforce/label/c.MSD_CORE_MHEE_Resource_Catalog_Header';
import RESOURCES_DESCRIPTION_LABEL from '@salesforce/label/c.MSD_CORE_MHEE_Resources_Description';
import RESOURCES_CATALOG_DESCRIPTION_LABEL from '@salesforce/label/c.MSD_CORE_MHEE_Resource_Catalog_Desc';
import pipelineDescLn1 from '@salesforce/label/c.MSD_CORE_MHEE_Pipeline_Desc_Ln1';
import pipelineDescLn2 from '@salesforce/label/c.MSD_CORE_MHEE_Pipeline_Desc_Ln2';
import pipelineDescLn3 from '@salesforce/label/c.MSD_CORE_MHEE_Pipeline_Desc_Ln3';
import MSD_Core_MHEE_Congress_Presentations from '@salesforce/label/c.MSD_Core_MHEE_Congress_Presentations';

import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';
import getHeadingsWithCounts from '@salesforce/apex/MSD_CORE_Dashboard.getHeadingsWithCounts';
import getAllSiteNameAndAPINames from '@salesforce/apex/MSD_CORE_MHEESitePageConfiguration.getAllSiteNameAndAPINames';

const LAST_INTERACTION_KEY = 'lastInteractionTime';


export default class MSD_CORE_Resource_Catalog extends NavigationMixin(LightningElement) {

    @track contactrole = '';
    @track showResponse = false;
    //@track headingcard = 'heading-cardplain';
    @track selectedId = null; // Tracks the currently selected div ID

    MHEEImages = MHEEImages;
    dashboard = DASHBOARD_LABEL;
    allResources = ALL_RESOURCES_LABEL;
    resourceCatalog = RESOURCE_CATALOG_LABEL;
    resourceCatalogHeader = RESOURCE_CATALOG_HEADER_LABEL;
    resourcesDescription = RESOURCES_DESCRIPTION_LABEL;
    resourcesCatalogDescription = RESOURCES_CATALOG_DESCRIPTION_LABEL;
    pipelineDescLn1 = pipelineDescLn1;
    pipelineDescLn2 = pipelineDescLn2;
    pipelineDescLn3 = pipelineDescLn3;
    MHEE_blue_cross_icon = MHEE_blue_cross_icon;
    bannerimg = banner;
    MSD_Core_MHEE_Congress_Presentations = MSD_Core_MHEE_Congress_Presentations;
    siteAPINames;
    siteNames;
    headings = [];
    error;
    tabname;

    get showAMCP() { return this.tabname == 'AMCP dossiers request'; }
    get showPresentationRequest() { return this.tabname == 'PIE Act Presentation Request'; }
    get showDisease() { return this.tabname == 'Disease information'; }
    get showPublications() { return this.tabname == 'Publications'; }
    get showCongressPresentations() { return this.tabname == this.MSD_Core_MHEE_Congress_Presentations; }

    connectedCallback() {
        // this.loadCustomCSS();
    }

    closeResponse() {
        this.showResponse = false;
    }

    // loadCustomCSS(){

    //     Promise.all([
    //         loadStyle(this, ResourceCatalogCSS)
    //     ]).then(() => {

    //         console.log('CSS file :ResourceCatalogCSS loaded');
    //     })
    //     .catch(error => {
    //         console.log(error.body.message);
    //     });

    // }

    @wire(getHeadingsWithCounts)
    wiredHeadings({ error, data }) {
        if (data) {
            this.headings = data;
            this.error = undefined;
            this.headings = data.map(config => {
                return {
                    ...config,
                    imagelink: `${MHEEImages}/MHEE images/${config.ImageLink}`,
                    hoverimagelink: `${MHEEImages}/MHEE images/${config.Hoverimagelink}`,
                    recordcount: config.RecordCount === 1 ? `1 resource` : `${config.RecordCount} resources`

                };
            });
            console.log('Updated configurations:', JSON.stringify(this.headings));
        } else if (error) {
            this.error = error;
            this.headings = [];
        }
    }

    ontabclick(event) {
        const clickedId = event.currentTarget.dataset.id; // Get clicked div ID
        this.tabname = event.currentTarget.dataset.tabname;
        // alert('tabname>>' + this.tabname);

        if (this.tabname == 'AMCP dossiers request') {
            this.fireDataLayerEvent('button', '', 'AMCP Dossiers Request', '', 'All Resources', '/all-resources');
        }
        if (this.tabname == 'PIE Act Presentation Request') {
            const lastInteractionTime = sessionStorage.getItem(LAST_INTERACTION_KEY);
            console.log('LAST_INTERACTION_KEY--->' + lastInteractionTime);
            if (!lastInteractionTime || this.isTimeElapsed(lastInteractionTime)) {
                this.showResponse = true;
                sessionStorage.setItem(LAST_INTERACTION_KEY, String(Date.now()));
            }
            this.fireDataLayerEvent('button', '', 'PIE Act Presentation Request', '', 'All Resources', '/all-resources');
        }
        if (this.tabname == 'Disease information') {
            this.fireDataLayerEvent('button', '', 'Disease information', '', 'All Resources', '/all-resources');
        }
        if (this.tabname == this.MSD_Core_MHEE_Congress_Presentations) {
            this.fireDataLayerEvent('button', '', 'Congress presentations', '', 'All Resources', '/all-resources');
        }
        if (this.tabname == 'Publications') {
            this.fireDataLayerEvent('button', '', 'Publications', 'Publications', 'All Resources', '/all-resources');
        }
        this.headings = this.headings.map(heading => {
            return {
                ...heading,
                Hovercls: heading.Id === clickedId ? 'heading-cardblue' : 'heading-cardplain'
            };
        });
    }

    isTimeElapsed(lastInteractionTime) {
        const currentTime = Date.now();
        const thirtyminsinMS = 30 * 60 * 1000;
        const lastInteractionTimeInMS = parseInt(lastInteractionTime);
        return (currentTime - lastInteractionTimeInMS) >= thirtyminsinMS;
    }

    @wire(getContactRole, { userId: USER_ID })
    wiredgetContactRole(value) {
        console.log({ value });
        const { data, error } = value;
        if (data) {
            console.log({ data });
            this.contactrole = data;
        }
        if (error) {
            console.log({ error });
        }
    }

    @wire(CurrentPageReference)
    handlePageReference() {
    }

    @wire(getAllSiteNameAndAPINames)
    handleSiteNames({ error, data }) {
        if (data) {
            this.siteAPINames = data.siteAPINames;
            this.siteNames = data.siteNames;
        } else if (error) {
            console.error('Error fetching site names:', error);
        }
    }

    handleNavigateDashboard() {
        this.fireDataLayerEvent('top_nav_breadcrumb', '', 'dashboard', 'navigation', 'All Resources', '/all-resources');
    }

    // Analytics Events
    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl) {
        this.dispatchEvent(new CustomEvent('datalayereventmodule', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'all resources',
                page_purpose: 'all resources',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: linkedtext,
                link_url: linkedurl,
                content_count: '',
                content_saved: '',
                content_appointments: '',
                content_requests: '',
                content_name: '',
                page_localproductname: '',
                sfmc_id: USER_ID,
                sfmc_audience: this.contactrole,
                page_url: location.href,
                page_title: 'all resources',

            },
            bubbles: true,
            composed: true
        }));
    }

    //Google Analytics Event
    fireOnLoadEvent() {
        console.log('EVENT TRIGGERED');
        this.dispatchEvent(new CustomEvent('fireOnLoadEvent', {
            detail: {
                data_design_category: '',
                data_design_action: '',
                data_design_label: '',
                data_design_module: '',
                page_type: 'homepage',
                page_purpose: 'homepage',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: 'Home',
                link_url: '/merckmhee',
                content_saved: '',
                content_appointments: '',
                content_requests: '',
                content_name: '',
                page_localproductname: '',
                content_count: '',
                sfmc_id: USER_ID,
                sfmc_audience: this.contactrole,
                page_url: location.href,
                page_title: 'dashboard',
            },
            bubbles: true,
            composed: true
        }));
    } //  

}