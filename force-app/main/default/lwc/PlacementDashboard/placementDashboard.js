import { LightningElement, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import getStudents from '@salesforce/apex/PlacementController.getStudents';
import getApplications from '@salesforce/apex/PlacementController.getApplications';
import createApplication from '@salesforce/apex/PlacementController.createApplication';
import updateApplicationStatus from '@salesforce/apex/PlacementController.updateApplicationStatus';

export default class PlacementDashboard extends LightningElement {
    students = [];
    applications = [];
    wiredStudentsResult;
    wiredApplicationsResult;

    // Form fields
    selectedStudentId = '';
    companyName = '';
    role = '';
    minCgpa = '';

    @wire(getStudents)
    wiredStudents(result) {
        this.wiredStudentsResult = result;
        if (result.data) {
            this.students = result.data;
        }
    }

    @wire(getApplications)
    wiredApplications(result) {
        this.wiredApplicationsResult = result;
        if (result.data) {
            this.applications = result.data.map(app => ({
                ...app,
                studentName: app.Student__r ? app.Student__r.Name : ''
            }));
        }
    }

    get studentOptions() {
        return this.students.map(student => ({
            label: `${student.Name}(CGPA: ${student.CGPA__c || 'N/ A'})`,
            value: student.Id
        }));
    }

    get statusOptions() {
        return [
            { label: 'Applied', value: 'Applied' },
            { label: 'Shortlisted', value: 'Shortlisted' },
            { label: 'Interview', value: 'Interview' },
            { label: 'Selected', value: 'Selected' },
            { label: 'Rejected', value: 'Rejected' }
        ];
    }

    handleStudentChange(event) { this.selectedStudentId = event.detail.value; }
    handleCompanyChange(event) { this.companyName = event.target.value; }
    handleRoleChange(event) { this.role = event.target.value; }
    handleCgpaChange(event) { this.minCgpa = event.target.value; }

    handleSubmit() {
        if (!this.selectedStudentId || !this.companyName || !this.role || !this.minCgpa) {
            this.showToast('Error', 'Please fill all fields', 'error');
            return;
        }

        createApplication({
            studentId: this.selectedStudentId,
            companyName: this.companyName,
            role: this.role,
            minCgpa: parseFloat(this.minCgpa)
        })
            .then(() => {
                this.showToast('Success', 'Application created!', 'success');
                this.selectedStudentId = '';
                this.companyName = '';
                this.role = '';
                this.minCgpa = '';
                return Promise.all([
                    refreshApex(this.wiredApplicationsResult),
                    refreshApex(this.wiredStudentsResult)
                ]);
            })
            .catch(error => {
                const msg = error.body && error.body.message ? error.body.message : 'Something went wrong';
                this.showToast('Error', msg, 'error');
            });
    }

    handleStatusChange(event) {
        const appId = event.target.dataset.id;
        const newStatus = event.detail.value;

        updateApplicationStatus({ applicationId: appId, newStatus })
            .then(() => {
                this.showToast('Success', 'Status updated!', 'success');
                return Promise.all([
                    refreshApex(this.wiredApplicationsResult),
                    refreshApex(this.wiredStudentsResult)
                ]);
            })
            .catch(error => {
                const msg = error.body && error.body.message ? error.body.message : 'Error updating status';
                this.showToast('Error', msg, 'error');
            });
    }
