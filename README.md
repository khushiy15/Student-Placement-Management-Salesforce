# Student Placement Management System (Salesforce)

A full-stack Salesforce application built to automate campus placement workflows, enforce CGPA eligibility criteria, and manage student job applications through a custom Lightning Web Component (LWC) dashboard.

## Features
- **Custom Data Model:** Relational schema connecting Student__c and Job_Application__c via a Lookup relationship.
- **Automated Eligibility Validation:** Apex Trigger (JobApplicationTrigger) and Handler (JobApplicationHandler) block applications when a student's CGPA is below the job's Min_CGPA_Required__c.
- **Automated Placement Status Updates:** Automatically updates a student's Placement_Status__c to Placed when any of their job applications is updated to Selected.
- **Interactive LWC Dashboard:** Custom placementDashboard component allowing users to submit new applications, view submitted applications in real time, and update application statuses via dropdowns.
- **Unit Testing:** Apex test class (JobApplicationTest) covering positive (eligible application & status update) and negative (low CGPA validation) scenarios with a **100% pass rate**.

## Tech Stack
- **Platform:** Salesforce Lightning Platform (Developer Edition)
- **Backend:** Apex, Triggers, SOQL, Apex Test Classes
- **Frontend:** Lightning Web Components (LWC), HTML5, JavaScript, SLDS
- **Tools:** Salesforce Web Console / SFDX

## Project Structure
```text
force-app/main/default/
├── classes/
│   ├── JobApplicationHandler.cls      # Trigger handler for validation & status updates
│   ├── PlacementController.cls        # Apex controller for LWC (@AuraEnabled)
│   └── JobApplicationTest.cls         # Unit tests (100% pass rate)
├── lwc/
│   └── placementDashboard/            # Custom UI for submitting & tracking applications
│       ├── placementDashboard.html
│       ├── placementDashboard.js
│       └── placementDashboard.js-meta.xml
└── triggers/
    └── JobApplicationTrigger.trigger  # Before/After trigger on Job_Application__c
```
## Key Data Model

### Student__c
- Name (Student Name)
- Roll_Number__c
- Branch__c
- CGPA__c
- Placement_Status__c (Unplaced, Placed)
- Email__c

### Job_Application__c
- Name (Auto-number App ID)
- Student__c (Lookup to Student__c)
- Company_Name__c
- Role__c
- Min_CGPA_Required__c
- Status__c (Applied, Shortlisted, Interview, Selected, Rejected)

## Testing & Verification
- Ran JobApplicationTest via SFDX: Run Apex Tests (3/3 passed, *100% pass rate*).
  - testEligibleApplicationAndPlacementStatus — *Pass*
  - testIneligibleStudentBlocked — *Pass*
- End-to-end UI testing performed on the Lightning Experience *Placement Dashboard* tab for both ineligible and eligible student records.
