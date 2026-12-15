Feature: Job Offer Required Experience
  In order to specify applicant requirements
  As a job offerer
  I want to set the required experience to apply

  Background:
    Given I am logged in as job offerer
    And Today is "2025-01-01"

  Rule: Required experience must be a natural number
    Scenario: RE1 - Required experience is a natural number
      When I create a new offer with "5" years of required experience
      Then I should see the offer created with "5" years of required experience

    Scenario: RE2 - Required experience is 1 year
      When I create a new offer with 1 year of required experience
      Then I should see the offer created with 1 year of required experience

    Scenario: RE3 - Required experience is 0 years
      When I create a new offer with "0" years of required experience
      Then I should see the offer created with no required experience
 
    Scenario: RE4 - Required experience is a negative number
      When I create a new offer with "-1" years of required experience
      Then I should see an error message indicating the required experience is not a natural number
    
    Scenario: RE5 - Required experience is a decimal number
      When I create a new offer with "2.5" years of required experience
      Then I should see an error message indicating the required experience is not a natural number

    Scenario: RE6 - Required experience is not a number
      When I create a new offer with "five" years of required experience
      Then I should see an error message indicating the required experience is not a natural number

  Rule: Required experience must not be greater than 40 years

    Scenario: RE7 - Required experience is lower than 40 years
      When I create a new offer with "39" years of required experience
      Then I should see the offer created with "39" years of required experience

    Scenario: RE8 - Required experience is exactly 40 years
      When I create a new offer with "40" years of required experience
      Then I should see the offer created with "40" years of required experience

    Scenario: RE9 - Required experience is greater than 40 years
      When I create a new offer with "41" years of required experience
      Then I should see an error message indicating the required experience cannot be greater than 40 years

  Rule: Required experience is optional
    Scenario: RE10 - Required experience defaults to 0 years if not filled
      When I create a new offer without required experience
      Then I should see the offer created with no required experience

  Scenario: RE11 - Required experience is shown in the offers list
      Given I create a new offer with "5" years of required experience
      When I activate the offer
      And I access the offers list page
      Then I should see the offer with "5" years of required experience