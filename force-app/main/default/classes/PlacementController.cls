public with sharing class PlacementController {

    @AuraEnabled(cacheable=true)
    public static List<Student__c> getStudents() {
        return [
            SELECT Id, Name, Roll_Number__c, Branch__c, CGPA__c, Email__c, Placement_Status__c
            FROM Student__c
            ORDER BY Name ASC
        ];
    }

    @AuraEnabled(cacheable=true)
    public static List<Job_Application__c> getApplications() {
        return [
            SELECT Id, Name, Student__c, Student__r.Name, Company_Name__c, Role__c, Min_CGPA_Required__c, Status__c
            FROM Job_Application__c
            ORDER BY CreatedDate DESC
        ];
    }

    @AuraEnabled
    public static Job_Application__c createApplication(Id studentId, String companyName, String role, Decimal minCgpa) {
        Job_Application__c app = new Job_Application__c(
            Student__c = studentId,
            Company_Name__c = companyName,
            Role__c = role,
            Min_CGPA_Required__c = minCgpa,
            Status__c = 'Applied'
        );
        insert app;
        return app;
    }

    @AuraEnabled
    public static void updateApplicationStatus(Id applicationId, String newStatus) {
        Job_Application__c app = new Job_Application__c(
            Id = applicationId,
            Status__c = newStatus
        );
        update app;
    }
}
