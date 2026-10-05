Feature: Job offer expiration date
  In order to reject applicants for expired offers
  As a job offerer
  I want to set an expiration date for each offer

  Background:
    Given I am logged in as job offerer
    And Today is "2026-10-01"

  Rule: The offer must have a valid expiration date
    @wip
    Scenario: JOED1 - Offer is created with a future expiration date
      When I create a new offer with expiration date "2026-10-15"
      Then I should see an offer created with expiration date "2026-10-15"
    @wip
    Scenario: JOED2 - Offer is created with tomorrow as expiration date
      When I create a new offer with expiration date "2026-10-02"
      Then I should see an offer created with expiration date "2026-10-02"
    @wip
    Scenario: JOED3 - Offer is not created with a past expiration date
      When I create a new offer with expiration date "2026-09-20"
      Then I should see an error message
      And the offer should not be created
    @wip
    Scenario: JOED4 - Offer is not created with today as expiration date
      When I create a new offer with expiration date "2026-10-01"
      Then I should see an error message
      And the offer should not be created
    @wip
    Scenario: JOED5 - Offerer sees the expiration date in my offers
      Given I have an offer with expiration date "2026-10-15"
      Then I should see the offer with expiration date "2026-10-15" in my offers list

  Rule: The expiration date is a mandatory field
    @wip
    Scenario: JOED6 - Offer is not created without an expiration date
      When I create a new offer with expiration date ""
      Then I should see an error message
      And the offer should not be created

  Rule: Applying to an expired offer is not allowed
    @wip
    Scenario: JOED7 - Applicant sees the expiration date in the job offers list
      Given there is an offer with expiration date "2026-10-15"
      Then I should see the offer with expiration date "2026-10-15"
    @wip
    Scenario: JOED8 - Applicant applies to an active offer
      Given there is an offer with expiration date "2026-10-15"
      When I apply to the offer
      Then I should see an application sent confirmation message
    @wip
    Scenario: JOED9 - Applicant cannot apply to an expired offer
      Given there is an offer with expiration date "2026-09-01"
      When I apply to the offer
      Then I should see an error message
    @wip
    Scenario: JOED10 - Applicant can apply on the expiration date
      Given there is an offer with expiration date "2026-10-01"
      When I apply to the offer
      Then I should see an application sent confirmation message