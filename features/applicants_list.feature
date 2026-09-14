Feature: Applicants List for Job Offer
  As an offerer
  I want to see the applicants list for each of my offers
  To assess all candidates that applied

Background:
  Given only a "Python Developer" offer exists in the offers list
  Given I am logged in as job offerer
  @wip
  Scenario: AL1 - There are no job applicants
    When I see the applicants list for "Python Developer"
    Then There are no applicants listed
  @wip
  Scenario: AL2 - There are job applicants
    Given Someone applied with email "dario_perez@gmail.com"
    And Someone applied with email "juan_fernandez@gmail.com"
    When I see the applicants list for "Python Developer"
    Then The applicant with email "dario_perez@gmail.com" is listed
    And The applicant with email "juan_fernandez@gmail.com" is listed