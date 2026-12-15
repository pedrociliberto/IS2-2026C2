Feature: Age Restriction
  In order to ensure only legal adult candidates apply
  As a job offerer
  I want to restrict applicants who are at least 18 years old

Background:
     Given only a "Web Programmer" offer exists in the offers list
     And Today is "2026-01-01"
     And I access the offers list page

Rule: The applicant must be at least 18 years old
  Scenario: AR1 - Can apply if applicant is at least 18 years old
    When I apply with birthdate "1970-01-01"
    Then I should see a confirmation message

  Scenario: AR2 - Cannot apply if applicant is less than 18 years old
    When I apply with birthdate "2015-01-01"
    Then I should see an error message for underage applicant