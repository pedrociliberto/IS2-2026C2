Feature: Job Offers CRUD
  In order to get employees
  As a job offerer
  I want to manage my offers

  Background:
  	Given I am logged in as job offerer
    And Today is "2025-01-01"

  Scenario: JO1 - Create new offer
    When I create a new offer with "Programmer vacancy" as the title
    Then I should see a offer created confirmation message
    And I should see "Programmer vacancy" in my offers list

  Scenario: JO2 - Update offer
    Given I have "Programmer vacancy" offer in my offers list
    When I change the title to "Programmer vacancy!!!"
    Then I should see a offer updated confirmation message
    And I should see "Programmer vacancy!!!" in my offers list

  Scenario: JO3 - Delete offer
    Given I have "Programmer vacancy" offer in my offers list
    When I delete it
    Then I should see a offer deleted confirmation message
    And I should not see "Programmer vacancy" in my offers list

  Scenario: JO4 - Delete offer with applications
    Given I have "Programmer vacancy" offer in my offers list
    And There is an application for "Programmer vacancy"
    When I delete it
    Then I should see a offer deleted confirmation message
    And I should not see "Programmer vacancy" in my offers list