import { LightningElement, wire, track } from 'lwc';
import { NavigationMixin, CurrentPageReference } from 'lightning/navigation';
import banner from '@salesforce/resourceUrl/PurpleBanner';
import dossiersInfo from '@salesforce/resourceUrl/MHEEDossiersInfo';
import getAllSiteNameAndAPINames from '@salesforce/apex/MSD_CORE_MHEESitePageConfiguration.getAllSiteNameAndAPINames';
import USER_ID from "@salesforce/user/Id";
import domainurl from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import AMCP_DOSSIERS_TITLE from '@salesforce/label/c.MSD_CORE_MHEE_AMCP_Dossiers_Sentence_case';
import HEADER_DESCRIPTION from '@salesforce/label/c.MSD_CORE_MHEE_AMCP_Header_Description';
import ALL_RESOURCES_LABEL from '@salesforce/label/c.MSD_CORE_MHEE_All_Resources_Label';
import DASHBOARD_LABEL from '@salesforce/label/c.MSD_CORE_MHEE_Dashboard_Label';
import MHEEDOMAIN from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import ALLRESOURCESENDPOINT from '@salesforce/label/c.MSD_CORE_MHEE_All_Resources_Endpoint';
import httpProtocol from '@salesforce/label/c.MSD_CORE_MHEE_Http_Protocol';
import RESOURCE_CATALOG_LABEL from '@salesforce/label/c.MSD_CORE_MHEE_Resource_Catalog';
import MHEEDossiersInfo from '@salesforce/label/c.MHEEDossiersInfo';
import MHEEDossiersAdditionalInfo from '@salesforce/label/c.MHEEDossiersAdditionalInfo';
import MHEEDossiersContactNumber from '@salesforce/label/c.MHEEDossiersContactNumber';
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';

export default class MSD_CORE_AMCP_Dossiers extends LightningElement {
    bannerimg = banner;
    dossiersInfoImg = dossiersInfo;
    siteAPINames;
    siteNames;
    domainurl = domainurl;
    allResources = ALL_RESOURCES_LABEL;
    amcpdossierstitle = AMCP_DOSSIERS_TITLE;
    amcpheaderdescription = HEADER_DESCRIPTION;
    dashboard = DASHBOARD_LABEL;
    resourceCatalog = RESOURCE_CATALOG_LABEL;
    mheeDossiersInfo = MHEEDossiersInfo;
    mheeDossiersAdditionalInfo = MHEEDossiersAdditionalInfo;
    mheeDossiersContactNumber = MHEEDossiersContactNumber;
    mheedomain = MHEEDOMAIN;
    @track contactrole = '';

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

    @wire(getContactRole, { userId: USER_ID })
    wiredgetContactRole(value) {
        console.log({ value });
        const { data, error } = value;
        if (data) {
        
            this.contactrole = data;
           
        }
        else{
            this.contactrole = '';
           
        }
        if (error) {
            console.log({ error });
        }

        this.fireOnLoadEvent();
    }

    handleNavigateDashboard() {
        this.fireDataLayerEvent('top_nav_breadcrumb', '', 'Dashboard', 'navigation', 'amcp-dossiers', '/amcp-dossiers');
    }

    handleNavigateAllResources() {
       this.fireDataLayerEvent('top_nav_breadcrumb', '', 'Resource catalog', 'navigation', 'amcp-dossiers', '/amcp-dossiers');
       this.navigateToUrl(ALLRESOURCESENDPOINT, false);
    }

    navigateToUrl(endpoint, openInNewTab) {
        const url = endpoint.startsWith(httpProtocol) ? endpoint : `${this.mheedomain}${endpoint}`;

        if (openInNewTab) {
            const a = document.createElement('a');
            a.href = url;
            a.target = '_blank';
            a.rel = 'noopener noreferrer';
            a.click();
        } else {
            window.location.href = url;
        }
    }
    
    // Analytics Events
    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl) {
        this.dispatchEvent(new CustomEvent('datalayereventmodule', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'resources',
                page_purpose: 'product resources',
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
                page_title: 'AMCP',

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
                page_title: 'AMCP',
            },
            bubbles: true,
            composed: true
        }));
    } //  <!-- Mukesh -->
}