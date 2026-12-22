trigger JobApplicationTrigger on Job_Application__c (before insert, before update, after insert, after update) {
    if (Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)) {
        JobApplicationHandler.validateEligibility(Trigger.new);
    }
    if (Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate)) {
        JobApplicationHandler.updateStudentPlacementStatus(Trigger.new);
    }
}
