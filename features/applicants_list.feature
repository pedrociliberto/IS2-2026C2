Feature: Applicants List for Job Offer
As an offerer
I want to see the applicants list for each of my offers
To assess all candidates that applied

Background:
Given I am logged in as job offerer
Given I create a new offer with "Python Developer" as the title
Given I access the my offers list page

Scenario: AL1 - There are no job applicants
When I see the applicants list for "Python Developer"
Then I shouldn't see the postulant list

Scenario: AL2 - There are job applicants
Given someone applied with the email "dario_perez@gmail.com"
And someone applied with the email "juan_fernandez@gmail.com"
When I see the applicants list for "Python Developer"
Then I see the applicant with email "dario_perez@gmail.com" listed
And I see the applicant with email "juan_fernandez@gmail.com" listed