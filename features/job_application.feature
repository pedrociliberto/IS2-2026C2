Feature: Application Form
  In order to get a job
  As a candidate
  I want to apply to an offer

  Background:
  	Given only a "Web Programmer" offer exists in the offers list
    Given I access the offers list page

  Rule: Must apply with first and last name, email and birth date

    Scenario: AF1 - Apply to job offer with valid fields
      When I apply as "John" "Doe" with email "applicant@test.com" born on "1970-01-01"
      Then I should see a confirmation message

    Scenario: AF2 - Receive an email after applying to job offer
      When I apply as "John" "Doe" with email "applicant@test.com" born on "1970-01-01"
      Then I should receive a mail with offerer info

    Scenario: AF3 - Cannot apply with blank fields
      When I apply with name ""
      Then I should see an error message

    Scenario: AF4 - Cannot apply with whitespace fields
      When I apply with name "   "
      Then I should see an error message

    Scenario: AF5 - Cannot apply with invalid email
      When I apply with email "applicant@test"
      Then I should see an error message

    Scenario: AF6 - Cannot apply with invalid birth date
      When I apply with birthdate "1970-13-01"
      Then I should see an error message
  
  Rule: An applicant cannot apply the same offer with the same email twice

    Scenario: AF7 - Cannot apply the same offer with the same email twice
      Given I apply with email "applicant@test.com"
      When I apply with email "applicant@test.com"
      Then I should see an error message for repeated email

    Scenario: AF8 - Apply to different offers with the same email
      Given A "Software Engineer" offer exists in the offers list
      Given I apply to "Web Programmer" offer with email "applicant@test.com"
      When I apply to "Software Engineer" offer with email "applicant@test.com"
      Then I should receive two emails with offerer info

  Rule: The applicant mail must be considered case insensitive

    Scenario: AF9 - Apply with uppercase email
      When I apply with email "APPLICANT@TEST.COM"
      Then I should see a confirmation message

    Scenario: AF10 - Cannot apply the same offer with the same email twice with different case
      Given I apply with email "applicant@test.com"
      When I apply with email "AppliCANT@test.COM"
      Then I should see an error message for repeated email

  Rule: The applicant must be at least 18 years old

    Scenario: Can apply if applicant is at least 18 years old
      Given Today is "2026-01-01"
      And I access the offers list page
      When I apply as "John" "Doe" with email "applicant@test.com" born on "1970-01-01"
      Then I should receive a mail with offerer info

    Scenario: Cannot apply if applicant is less than 18 years old
      Given Today is "2026-01-01"
      And I access the offers list page
      When I apply as "John" "Doe" with email "applicant@test.com" born on "2010-01-01"
      Then I receive an error message "Must be at least 18 years old to apply"