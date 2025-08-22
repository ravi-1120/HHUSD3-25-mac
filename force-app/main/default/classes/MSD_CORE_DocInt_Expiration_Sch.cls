global class MSD_CORE_DocInt_Expiration_Sch implements schedulable
{
    global void execute(SchedulableContext sc)
    {
    MSD_CORE_DocInt_Expiration b = new MSD_CORE_DocInt_Expiration(); 
      database.executebatch(b);
    }
}