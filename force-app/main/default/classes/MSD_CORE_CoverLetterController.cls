public class MSD_CORE_CoverLetterController {
    public String currentDate { get; set; }
    public String productName { get; set; }
    public String searchedTerm { get; set; }
    public String type { get; set; }

    public MSD_CORE_CoverLetterController() {
        currentDate = System.today().format();  // Get today's date
        productName = ApexPages.currentPage().getParameters().get('productName');  // Replace with actual product name
        searchedTerm = ApexPages.currentPage().getParameters().get('searchedTerm');  // Replace with actual searched term
        type = ApexPages.currentPage().getParameters().get('type');
    }
}