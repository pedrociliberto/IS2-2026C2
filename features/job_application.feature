Feature: Job Application
  In order to get a job
  As a candidate
  I want to apply to an offer

  Background:
  	Given only a "Web Programmer" offer exists in the offers list

  Rule: Must apply with first and last name, email and birth date

    Scenario: Apply to job offer filling all required fields
      Given I access the offers list page
      When I apply as "John" "Doe" with email "applicant@test.com" born on "1970-01-01"
      Then I should receive a mail with offerer info

    Scenario: Cannot apply with missing fields
      Given I access the offers list page
      When I apply as "John" "" with email "applicant@test.com" born on "1970-01-01"
      Then I receive an error message "can't be blank"

    Scenario: Cannot apply with invalid email
      Given I access the offers list page
      When I apply as "John" "Doe" with email "applicant@test" born on "1970-01-01"
      Then I receive an error message "is invalid"
  
  Rule: An applicant cannot apply the same offer with the same email twice

    Scenario: Cannot apply the same offer with the same email twice
      Given I access the offers list page
      Given I apply as "John" "Doe" with email "applicant@test.com" born on "1970-01-01"
      When I apply as "Alan" "Turing" with email "applicant@test.com" born on "1912-06-23"
      Then I receive an error message "Already applied with this email"

  Rule: The applicant mail must be considered case insensitive

    Scenario: Cannot apply the same offer with the same email twice with different case
      Given I access the offers list page
      Given I apply as "John" "Doe" with email "applicant@test.com" born on "1970-01-01"
      When I apply as "John" "Doe" with email "AppliCANT@test.COM" born on "1970-01-01"
      Then I receive an error message "Already applied with this email"

  Rule: The applicant must be at least 18 years old
    @wip
    Scenario: Can apply if applicant is at least 18 years old
      Given Today is "2026-01-01"
      And I access the offers list page
      When I apply as "John" "Doe" with email "applicant@test.com" born on "1970-01-01"
      Then I should receive a mail with offerer info
    @wip
    Scenario: Cannot apply if applicant is less than 18 years old
      Given Today is "2026-01-01"
      And I access the offers list page
      When I apply as "John" "Doe" with email "applicant@test.com" born on "2010-01-01"
      Then I receive an error message "Must be at least 18 years old to apply"