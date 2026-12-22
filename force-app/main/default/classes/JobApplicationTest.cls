@isTest
private class JobApplicationTest {

    @testSetup
    static void setupData() {
        List<Student__c> students = new List<Student__c>{
            new Student__c(
                Name = 'Eligible Student',
                Roll_Number__c = '101',
                Branch__c = 'CSE',
                CGPA__c = 8.5,
                Email__c = 'eligible@example.com',
                Placement_Status__c = 'Unplaced'
            ),
            new Student__c(
                Name = 'Low CGPA Student',
                Roll_Number__c = '102',
                Branch__c = 'CSE',
                CGPA__c = 6.0,
                Email__c = 'low@example.com',
                Placement_Status__c = 'Unplaced'
            )
        };
        insert students;
    }

    @isTest
    static void testEligibleApplicationAndPlacementStatus() {
        Student__c stu = [SELECT Id FROM Student__c WHERE Roll_Number__c = '101' LIMIT 1];

        Test.startTest();
        // Controller ke through application create
        Job_Application__c app = PlacementController.createApplication(stu.Id, 'Infosys', 'Software Engineer', 7.5);
        
        // Controller read methods verify
        List<Student__c> studentList = PlacementController.getStudents();
        List<Job_Application__c> appList = PlacementController.getApplications();
        
        // Status ko Selected update karein -> Trigger student ko Placed karega
        PlacementController.updateApplicationStatus(app.Id, 'Selected');
        Test.stopTest();

        System.assertEquals(2, studentList.size(), 'Both students should be returned');
        System.assertEquals(1, appList.size(), 'One application should be returned');

        Student__c updatedStu = [SELECT Placement_Status__c FROM Student__c WHERE Id = :stu.Id];
        System.assertEquals('Placed', updatedStu.Placement_Status__c, 'Student should be marked as Placed when selected');
    }

    @isTest
    static void testIneligibleStudentBlocked() {
        Student__c stu = [SELECT Id FROM Student__c WHERE Roll_Number__c = '102' LIMIT 1];

        Boolean errorThrown = false;
        Test.startTest();
        try {
            PlacementController.createApplication(stu.Id, 'TCS', 'Developer', 7.5);
        } catch (DmlException e) {
            errorThrown = true;
        }
        Test.stopTest();

        System.assertEquals(true, errorThrown, 'Application for student with low CGPA should be blocked');
    }
}
