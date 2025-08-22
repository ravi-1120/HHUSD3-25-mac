import { LightningElement, api, wire, track } from 'lwc';

import pagination from '@salesforce/resourceUrl/pagination';
import { loadScript, loadStyle } from 'lightning/platformResourceLoader';
import USER_ID from "@salesforce/user/Id";
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';

export default class Pagination extends LightningElement {
  @api pageSize;
  @api totalCount
  @api productName;
  @api parentname;
  @track contactrole = '';
  @track pagetype;
  @track pagepurpose;
  //pageNumber;

  connectedCallback() {
    Promise.all([
      loadStyle(this, pagination + '/pagination/pagination.css'),
      loadScript(this, pagination + '/pagination/jquery-1.8.2.min.js'),
    ]).then(() => {
      loadScript(this, pagination + '/pagination/pagination.min.js'),

        setTimeout(() => {
          this.nextclick();
        }, 1000);

      setTimeout(() => {
        const { host, hostname, href, origin, pathname, port, protocol, search } = window.location;
        let urltext = pathname.split('/');
        let linktext = urltext[urltext.length-1]+'__c';
        this.initializePagination(this, this.pageSize, parseInt(this.totalCount), this.productName, pathname,linktext);
      }, 1000);

    });

  }

  @wire(getContactRole, { userId: USER_ID })
  wiredgetContactRole(value) {
    const { data, error } = value;
    if (data) {
      this.contactrole = data;
    }
    if (error) {
      console.log({ error });
    }
  }

  nextclick() {
    const nextEle = this.template.querySelector('.nextText[c-doPagination_doPagination]');
    const nextEle1 = this.template.querySelector('nextText[c-doPagination_doPagination]');
    const nextEle2 = this.template.querySelectorAll('.paginationjs-next.J-paginationjs-next');
    const nextEle3 = this.template.querySelectorAll('paginationjs-next.J-paginationjs-next');
    nextbuttonclick();
    function nextbuttonclick() {
      $(nextEle).click(function () {
        console.log('next clicked');
      });
    }
  }

  displayEvent(pageNumber) {
    this.changeHandler(pageNumber, this.productName);
  }

  initializePagination(lwcInstance, pageSize, totalCount, productName, url, urltext) {
    const paginationelement = this.template.querySelector('div.pagination-container');
    
    let pageCollections = [];
    for (let ctr = 1; ctr <= totalCount; ctr++) {
      pageCollections.push(ctr);
    }
    
    jQuery(function () {
      jQuery(paginationelement).pagination({
        dataSource: pageCollections,
        pageSize: pageSize,
        callback: function (data, currentPage, nextText, nextText1, eventName, productName, url, urltext) {
          window.displayPageNO = currentPage.pageNumber;
          lwcInstance.displayEvent(displayPageNO);
          if (eventName != undefined) {
            let _eventName = '';
            if (eventName == 'pagenumber') {
              _eventName = currentPage.pageNumber;
            } else {
              _eventName = eventName;
            }
            lwcInstance.fireDataClickEvent("pagination", '', _eventName, '', urltext, url, productName);
          }
        },
        // productName:this.productName
        productName: productName,
        url: url,
        urltext: urltext
      })
    });
  }
  changeHandler(pageNumber, productName) {
    const selectedEvent = new CustomEvent("mycustomevent", {
      detail: pageNumber,
      proddetail: productName
    });

    this.dispatchEvent(selectedEvent);
  }

  fireDataClickEvent(category, action, label, module, linkedtext, linkedurl, prdtname) {
    if (this.parentname == 'mheenotification'){
      this.pagetype = 'menu';
      this.pagepurpose = 'notifications';
    }else {
      this.pagetype = 'resource';
      this.pagepurpose = 'product resource';
    }
    this.dispatchEvent(new CustomEvent('fireDataClickEvent', {

      detail: {
        data_design_category: category,
        data_design_action: action,
        data_design_label: label,
        data_design_module: module,
        page_type: this.pagetype,
        page_purpose: this.pagepurpose,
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
        page_title: 'pagination',

      },
      bubbles: true,
      composed: true
    }));
  }

  @api
  passAPICall(totalCount){
    this.totalCount = totalCount;
    let pathname = '';
    let linktext = '';
    this.initializePagination(this, this.pageSize, parseInt(this.totalCount), this.productName, pathname,linktext);
  }
}