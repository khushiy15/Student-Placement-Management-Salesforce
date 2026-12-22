public with sharing class JobApplicationHandler {

    // 1. Check CGPA Eligibility before saving application
    public static void validateEligibility(List<Job_Application__c> applications) {
        Set<Id> studentIds = new Set<Id>();
        for (Job_Application__c app : applications) {
            if (app.Student__c != null) {
                studentIds.add(app.Student__c);
            }
        }

        if (studentIds.isEmpty()) return;

        Map<Id, Student__c> studentMap = new Map<Id, Student__c>(
            [SELECT Id, Name, CGPA__c FROM Student__c WHERE Id IN :studentIds]
        );

        for (Job_Application__c app : applications) {
            if (app.Student__c != null && studentMap.containsKey(app.Student__c)) {
                Decimal studentCgpa = studentMap.get(app.Student__c).CGPA__c;
                if (studentCgpa != null && app.Min_CGPA_Required__c != null && studentCgpa < app.Min_CGPA_Required__c) {
                    app.addError('Student is not eligible. Required CGPA: ' + app.Min_CGPA_Required__c + ', Student CGPA: ' + studentCgpa);
                }
            }
        }
    }

    // 2. Automatically mark Student as Placed when selected
    public static void updateStudentPlacementStatus(List<Job_Application__c> applications) {
        Set<Id> placedStudentIds = new Set<Id>();
        for (Job_Application__c app : applications) {
            if (app.Status__c == 'Selected' && app.Student__c != null) {
                placedStudentIds.add(app.Student__c);
            }
        }

        if (placedStudentIds.isEmpty()) return;

        List<Student__c> studentsToUpdate = new List<Student__c>();
        for (Id sId : placedStudentIds) {
            studentsToUpdate.add(new Student__c(
                Id = sId,
                Placement_Status__c = 'Placed'
            ));
        }

        if (!studentsToUpdate.isEmpty()) {
            update studentsToUpdate;
        }
    }
}
