@wip
Feature: Job Offer Inquiry
  In order to resolve my doubts about an offer
  As a job applicant
  I want to inquire about job offers

  Background:
    Given there is an offer "Java Developer" created by a job offerer
    And I am on the inquiry page of the offer "Java Developer"

  @wip
  Rule: All fields are required
    Scenario: CO1 - All fields are filled
      When I inquire with name "Juan", last name "Allegri", email "juan.allegri@gmail.com" and description "Is the position remote?"
      Then I should see an inquiry sent confirmation message
      And the job offerer should receive an email about the offer "Java Developer" containing:
        | name        | Juan                    |
        | last name   | Allegri                 |
        | email       | juan.allegri@gmail.com  |
        | description | Is the position remote? |
    
    @wip
    Scenario: CO2 - Name is missing
      When I inquire with name "", last name "Allegri", email "juan.allegri@gmail.com" and description "Is the position remote?"
      Then I should see an error message indicating that fields cannot be left empty
      And the job offerer should not receive an email

    @wip
    Scenario: CO3 - Last name is missing
      When I inquire with name "Juan", last name "", email "juan.allegri@gmail.com" and description "Is the position remote?"
      Then I should see an error message indicating that fields cannot be left empty
      And the job offerer should not receive an email

    @wip
    Scenario: CO4 - Description is missing
      When I inquire with name "Juan", last name "Allegri", email "juan.allegri@gmail.com" and description ""
      Then I should see an error message indicating that fields cannot be left empty
      And the job offerer should not receive an email

    @wip
    Scenario: CO5 - Email is missing
      When I inquire with name "Juan", last name "Allegri", email "" and description "Is the position remote?"
      Then I should see an error message indicating that fields cannot be left empty
      And the job offerer should not receive an email

  Rule: Description must not be longer than 500 characters

    @wip
    Scenario: CO6 - Description is exactly 500 characters long
      When I inquire with a description of 500 characters
      Then I should see an inquiry sent confirmation message
      And the job offerer should receive an email

    @wip
    Scenario: CO7 - Description is longer than 500 characters
      When I inquire with a description of 501 characters
      Then I should see an error message indicating the description cannot be longer than 500 characters
      And the job offerer should not receive an email
      