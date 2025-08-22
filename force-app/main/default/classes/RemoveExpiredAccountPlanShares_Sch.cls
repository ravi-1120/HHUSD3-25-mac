global class RemoveExpiredAccountPlanShares_Sch implements schedulable
{
    global void execute(SchedulableContext sc)
    {
    RemoveExpiredAccountPlanShares b = new RemoveExpiredAccountPlanShares(); //ur batch class
      database.executebatch(b);
    }
}